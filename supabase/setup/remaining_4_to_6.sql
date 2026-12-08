-- KosovaBnB: pjesa e mbetur (migrimet 4-6). Migrimet 1-3 janë zbatuar tashmë në projektin e ri.

-- ===== 20261110010000_booking_payment_pricing_functions.sql =====
-- =====================================================================
-- KosovaBNB – Funksione për rezervim, pagesë të simuluar, rekomandim çmimi dhe role
-- Varet nga 20261110000000_hotel_management_schema.sql
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Çmime të miratuara për një natë të caktuar (nga rekomandimi AI ose manualisht)
-- ---------------------------------------------------------------------
CREATE TABLE public.room_price_overrides (
  room_id    UUID NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  stay_date  DATE NOT NULL,
  price      NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  source     TEXT NOT NULL DEFAULT 'manual' CHECK (source IN ('manual', 'ai')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (room_id, stay_date)
);
ALTER TABLE public.room_price_overrides ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Overrides are publicly readable" ON public.room_price_overrides FOR SELECT USING (true);
CREATE POLICY "Hosts manage overrides of own rooms" ON public.room_price_overrides
  FOR ALL USING (
    public.has_role(auth.uid(), 'admin')
    OR EXISTS (SELECT 1 FROM public.rooms r JOIN public.listings l ON l.id = r.listing_id
               WHERE r.id = room_id AND l.owner_id = auth.uid())
  ) WITH CHECK (
    public.has_role(auth.uid(), 'admin')
    OR EXISTS (SELECT 1 FROM public.rooms r JOIN public.listings l ON l.id = r.listing_id
               WHERE r.id = room_id AND l.owner_id = auth.uid())
  );

-- nightly_price: çmimi i miratuar për datën ka përparësi mbi rregullat
CREATE OR REPLACE FUNCTION public.nightly_price(_room_id UUID, _night DATE)
RETURNS NUMERIC LANGUAGE plpgsql STABLE AS $$
DECLARE
  _room public.rooms%ROWTYPE;
  _override NUMERIC;
  _mult NUMERIC := 1;
  _price NUMERIC;
BEGIN
  SELECT * INTO _room FROM public.rooms WHERE id = _room_id;
  IF NOT FOUND THEN RETURN NULL; END IF;

  SELECT price INTO _override FROM public.room_price_overrides
  WHERE room_id = _room_id AND stay_date = _night;
  IF _override IS NOT NULL THEN RETURN _override; END IF;

  SELECT COALESCE(exp(sum(ln(pr.multiplier))), 1) INTO _mult
  FROM public.pricing_rules pr
  WHERE pr.is_active
    AND (pr.listing_id IS NULL OR pr.listing_id = _room.listing_id)
    AND (
      (pr.kind IN ('season', 'holiday') AND _night BETWEEN pr.start_date AND pr.end_date)
      OR (pr.kind = 'weekend' AND extract(isodow FROM _night) IN (5, 6))
      OR (pr.kind = 'last_minute' AND _night - CURRENT_DATE BETWEEN 0 AND 3)
    );

  _price := round(_room.base_price * _mult, 2);
  IF _room.min_price IS NOT NULL THEN _price := GREATEST(_price, _room.min_price); END IF;
  IF _room.max_price IS NOT NULL THEN _price := LEAST(_price, _room.max_price); END IF;
  RETURN _price;
END;
$$;

-- check_availability: rezervimet "pending" më të vjetra se 30 minuta nuk e bllokojnë dhomën.
-- SECURITY DEFINER: duhet t'i shohë rezervimet e të gjithë përdoruesve (RLS i fsheh), por kthen vetëm të dhëna dhome.
CREATE OR REPLACE FUNCTION public.check_availability(
  _listing_id UUID, _check_in DATE, _check_out DATE, _guests INTEGER DEFAULT 1
) RETURNS TABLE (room_id UUID, room_name TEXT, room_type TEXT, capacity INTEGER, base_price NUMERIC)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT r.id, r.name, r.room_type, r.capacity, r.base_price
  FROM public.rooms r
  WHERE r.listing_id = _listing_id
    AND r.is_active
    AND r.capacity >= _guests
    AND NOT EXISTS (
      SELECT 1 FROM public.bookings b
      WHERE b.room_id = r.id
        AND (b.status = 'confirmed' OR (b.status = 'pending' AND b.created_at > now() - interval '30 minutes'))
        AND daterange(b.check_in, b.check_out, '[)') && daterange(_check_in, _check_out, '[)')
    )
  ORDER BY r.base_price;
$$;

-- ---------------------------------------------------------------------
-- 2. Roli "host"
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.become_host()
RETURNS VOID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Duhet të kyçeni'; END IF;
  INSERT INTO public.user_roles (user_id, role) VALUES (auth.uid(), 'host') ON CONFLICT DO NOTHING;
END;
$$;

-- ---------------------------------------------------------------------
-- 3. Krijimi i rezervimit (çmimi llogaritet në server, jo nga klienti)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.create_booking(
  _room_id UUID, _check_in DATE, _check_out DATE, _guests INTEGER,
  _guest_name TEXT, _guest_email TEXT, _guest_phone TEXT DEFAULT NULL,
  _source TEXT DEFAULT 'web'
) RETURNS UUID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  _uid UUID := auth.uid();
  _room public.rooms%ROWTYPE;
  _q RECORD;
  _id UUID;
BEGIN
  IF _uid IS NULL THEN RAISE EXCEPTION 'Duhet të kyçeni për të rezervuar'; END IF;
  IF _source NOT IN ('web', 'chatbot') THEN RAISE EXCEPTION 'Burim i pavlefshëm'; END IF;
  IF _check_in IS NULL OR _check_out IS NULL OR _check_out <= _check_in THEN
    RAISE EXCEPTION 'Datat nuk janë të vlefshme';
  END IF;
  IF _check_in < CURRENT_DATE THEN RAISE EXCEPTION 'Data e check-in nuk mund të jetë në të kaluarën'; END IF;
  IF _check_out - _check_in > 30 THEN RAISE EXCEPTION 'Qëndrimi maksimal është 30 net'; END IF;
  IF _guests IS NULL OR _guests < 1 THEN RAISE EXCEPTION 'Numri i mysafirëve nuk është i vlefshëm'; END IF;
  IF coalesce(trim(_guest_name), '') = '' OR coalesce(trim(_guest_email), '') = '' THEN
    RAISE EXCEPTION 'Emri dhe email-i janë të detyrueshëm';
  END IF;

  SELECT * INTO _room FROM public.rooms WHERE id = _room_id AND is_active;
  IF NOT FOUND THEN RAISE EXCEPTION 'Dhoma nuk ekziston'; END IF;
  IF _guests > _room.capacity THEN
    RAISE EXCEPTION 'Dhoma pranon maksimumi % mysafirë', _room.capacity;
  END IF;

  -- liro dhomat nga rezervimet pending të vjetruara
  UPDATE public.bookings SET status = 'cancelled'
  WHERE status = 'pending' AND created_at < now() - interval '30 minutes';

  SELECT * INTO _q FROM public.quote_stay(_room_id, _check_in, _check_out);

  BEGIN
    INSERT INTO public.bookings (
      listing_id, room_id, guest_id, guest_name, guest_email, guest_phone,
      check_in, check_out, guests, price_per_night, subtotal, service_fee, total_price, status, source
    ) VALUES (
      _room.listing_id, _room_id, _uid, trim(_guest_name), trim(_guest_email), _guest_phone,
      _check_in, _check_out, _guests, round(_q.subtotal / _q.nights, 2), _q.subtotal, _q.service_fee, _q.total,
      'pending', _source
    ) RETURNING id INTO _id;
  EXCEPTION WHEN exclusion_violation THEN
    RAISE EXCEPTION 'Dhoma nuk është e lirë në këto data';
  END;

  RETURN _id;
END;
$$;

-- ---------------------------------------------------------------------
-- 4. Pagesa e simuluar. Asnjë e dhënë reale: ruhen vetëm brand dhe 4 shifrat e fundit.
--    Karta provë: 4242424242424242 = sukses, 4000000000000002 = refuzuar,
--                 4000000000009995 = fonde të pamjaftueshme.
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.simulate_payment(
  _booking_id UUID, _card_number TEXT, _expiry TEXT
) RETURNS TABLE (payment_id UUID, status public.payment_status, message TEXT)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  _b public.bookings%ROWTYPE;
  _digits TEXT := regexp_replace(coalesce(_card_number, ''), '\D', '', 'g');
  _status public.payment_status := 'succeeded';
  _reason TEXT := NULL;
  _brand TEXT;
  _pid UUID;
  _exp_m INTEGER;
  _exp_y INTEGER;
  _sum INTEGER := 0;
  _i INTEGER;
  _d INTEGER;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Duhet të kyçeni'; END IF;

  SELECT * INTO _b FROM public.bookings WHERE id = _booking_id AND guest_id = auth.uid();
  IF NOT FOUND THEN RAISE EXCEPTION 'Rezervimi nuk u gjet'; END IF;
  IF _b.status <> 'pending' THEN RAISE EXCEPTION 'Rezervimi nuk është në pritje të pagesës'; END IF;

  _brand := CASE left(_digits, 1) WHEN '4' THEN 'visa' WHEN '5' THEN 'mastercard' ELSE 'other' END;

  IF length(_digits) <> 16 THEN
    _status := 'failed'; _reason := 'Numri i kartës duhet të ketë 16 shifra';
  ELSIF _expiry !~ '^(0[1-9]|1[0-2])/[0-9]{2}$' THEN
    _status := 'failed'; _reason := 'Data e skadimit duhet të jetë në formatin MM/VV';
  ELSE
    _exp_m := split_part(_expiry, '/', 1)::INTEGER;
    _exp_y := 2000 + split_part(_expiry, '/', 2)::INTEGER;
    IF make_date(_exp_y, _exp_m, 1) + interval '1 month' <= CURRENT_DATE THEN
      _status := 'failed'; _reason := 'Karta ka skaduar';
    ELSIF _digits = '4000000000000002' THEN
      _status := 'failed'; _reason := 'Karta u refuzua nga banka (simulim)';
    ELSIF _digits = '4000000000009995' THEN
      _status := 'failed'; _reason := 'Fonde të pamjaftueshme (simulim)';
    ELSE
      -- kontrolli Luhn për numra të tjerë
      FOR _i IN 1..16 LOOP
        _d := substr(reverse(_digits), _i, 1)::INTEGER;
        IF _i % 2 = 0 THEN
          _d := _d * 2;
          IF _d > 9 THEN _d := _d - 9; END IF;
        END IF;
        _sum := _sum + _d;
      END LOOP;
      IF _sum % 10 <> 0 THEN
        _status := 'failed'; _reason := 'Numri i kartës nuk është i vlefshëm';
      END IF;
    END IF;
  END IF;

  INSERT INTO public.payments (booking_id, amount, currency, method, status, card_brand, card_last4,
                               provider_ref, failure_reason, is_simulated)
  VALUES (_b.id, _b.total_price, 'EUR', 'card_simulated', _status, _brand, right(_digits, 4),
          'SIM-' || to_char(now(), 'YYYYMMDD') || '-' || substr(md5(random()::text), 1, 6),
          _reason, true)
  RETURNING id INTO _pid;

  IF _status = 'succeeded' THEN
    UPDATE public.bookings SET status = 'confirmed' WHERE id = _b.id;
  END IF;

  RETURN QUERY SELECT _pid, _status,
    CASE WHEN _status = 'succeeded' THEN 'Pagesa (simulim) u krye me sukses' ELSE _reason END;
END;
$$;

-- ---------------------------------------------------------------------
-- 5. Rekomandimi i çmimit (statistikë + rregulla; shpjegimi në shqip)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.generate_price_recommendations(_listing_id UUID, _days INTEGER DEFAULT 30)
RETURNS INTEGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  _room public.rooms%ROWTYPE;
  _day DATE;
  _nrooms INTEGER;
  _booked NUMERIC;
  _occ NUMERIC;
  _lead INTEGER;
  _adj NUMERIC;
  _cur NUMERIC;
  _rec NUMERIC;
  _why TEXT;
  _count INTEGER := 0;
BEGIN
  IF NOT (public.has_role(auth.uid(), 'admin')
          OR EXISTS (SELECT 1 FROM public.listings WHERE id = _listing_id AND owner_id = auth.uid())) THEN
    RAISE EXCEPTION 'Nuk keni leje për këtë pronë';
  END IF;
  _days := LEAST(GREATEST(coalesce(_days, 30), 1), 90);

  SELECT COUNT(*) INTO _nrooms FROM public.rooms WHERE listing_id = _listing_id AND is_active;
  IF _nrooms = 0 THEN RETURN 0; END IF;

  -- sugjerimet e vjetra, ende të pavendosura, zëvendësohen
  DELETE FROM public.price_recommendations pr USING public.rooms r
  WHERE pr.room_id = r.id AND r.listing_id = _listing_id
    AND pr.status = 'suggested' AND pr.model_version = 'rules-v1';

  FOR _room IN SELECT * FROM public.rooms WHERE listing_id = _listing_id AND is_active LOOP
    FOR _day IN SELECT d::date FROM generate_series(CURRENT_DATE, CURRENT_DATE + (_days - 1), interval '1 day') d LOOP
      -- nuk sugjerojmë çmim për natë tashmë të rezervuar
      IF EXISTS (SELECT 1 FROM public.bookings b
                 WHERE b.room_id = _room.id AND b.status IN ('pending', 'confirmed')
                   AND _day >= b.check_in AND _day < b.check_out) THEN
        CONTINUE;
      END IF;

      -- zënia e dritares ±7 ditë në nivel prone (net të rezervuara / net të disponueshme)
      SELECT COALESCE(SUM(LEAST(b.check_out, _day + 7) - GREATEST(b.check_in, _day - 7)), 0)
        INTO _booked
      FROM public.bookings b JOIN public.rooms rm ON rm.id = b.room_id
      WHERE rm.listing_id = _listing_id AND b.status IN ('pending', 'confirmed')
        AND b.check_in < _day + 7 AND b.check_out > _day - 7;
      _occ := least(1, _booked / (_nrooms * 14.0));
      _lead := _day - CURRENT_DATE;

      _adj := 1;
      IF _occ >= 0.8 THEN _adj := 1.15;
      ELSIF _occ >= 0.6 THEN _adj := 1.08;
      ELSIF _occ < 0.25 AND _lead <= 14 THEN _adj := 0.90;
      ELSIF _occ < 0.4 AND _lead <= 30 THEN _adj := 0.95;
      END IF;

      _cur := public.nightly_price(_room.id, _day);
      _rec := round(_cur * _adj, 2);
      IF _room.min_price IS NOT NULL THEN _rec := GREATEST(_rec, _room.min_price); END IF;
      IF _room.max_price IS NOT NULL THEN _rec := LEAST(_rec, _room.max_price); END IF;
      IF abs(_rec - _cur) < 1 THEN CONTINUE; END IF;

      _why := format('Çmimi sugjerohet më %s: zënia e dritares 14-ditore është %s%% dhe mbeten %s ditë deri në qëndrim.',
                     CASE WHEN _rec > _cur THEN 'i lartë' ELSE 'i ulët' END,
                     round(_occ * 100), _lead);

      INSERT INTO public.price_recommendations
        (room_id, stay_date, current_price, recommended_price, confidence, factors, explanation, model_version)
      VALUES (_room.id, _day, _cur, _rec,
              CASE WHEN _booked > 0 THEN 0.70 ELSE 0.45 END,
              jsonb_build_object('occupancy', round(_occ, 3), 'lead_days', _lead, 'demand_multiplier', _adj,
                                 'booked_room_nights', _booked),
              _why, 'rules-v1')
      ON CONFLICT (room_id, stay_date, model_version) DO UPDATE
        SET current_price = EXCLUDED.current_price, recommended_price = EXCLUDED.recommended_price,
            confidence = EXCLUDED.confidence, factors = EXCLUDED.factors,
            explanation = EXCLUDED.explanation, status = 'suggested', decided_at = NULL
        WHERE public.price_recommendations.status = 'suggested';
      _count := _count + 1;
    END LOOP;
  END LOOP;

  RETURN _count;
END;
$$;

CREATE OR REPLACE FUNCTION public.decide_price_recommendation(_id UUID, _accept BOOLEAN)
RETURNS VOID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  _r public.price_recommendations%ROWTYPE;
BEGIN
  SELECT pr.* INTO _r FROM public.price_recommendations pr
  JOIN public.rooms rm ON rm.id = pr.room_id
  JOIN public.listings l ON l.id = rm.listing_id
  WHERE pr.id = _id AND (l.owner_id = auth.uid() OR public.has_role(auth.uid(), 'admin'));
  IF NOT FOUND THEN RAISE EXCEPTION 'Rekomandimi nuk u gjet ose nuk keni leje'; END IF;
  IF _r.status <> 'suggested' THEN RAISE EXCEPTION 'Rekomandimi është vendosur tashmë'; END IF;

  UPDATE public.price_recommendations
  SET status = CASE WHEN _accept THEN 'accepted'::public.recommendation_status ELSE 'rejected'::public.recommendation_status END,
      decided_at = now()
  WHERE id = _id;

  IF _accept THEN
    INSERT INTO public.room_price_overrides (room_id, stay_date, price, source)
    VALUES (_r.room_id, _r.stay_date, _r.recommended_price, 'ai')
    ON CONFLICT (room_id, stay_date) DO UPDATE SET price = EXCLUDED.price, source = 'ai';
  END IF;
END;
$$;

-- ---------------------------------------------------------------------
-- 6. Të drejtat e ekzekutimit
-- ---------------------------------------------------------------------
REVOKE ALL ON FUNCTION public.become_host() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.create_booking(UUID, DATE, DATE, INTEGER, TEXT, TEXT, TEXT, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.simulate_payment(UUID, TEXT, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.generate_price_recommendations(UUID, INTEGER) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.decide_price_recommendation(UUID, BOOLEAN) FROM PUBLIC;

GRANT EXECUTE ON FUNCTION public.become_host() TO authenticated;
GRANT EXECUTE ON FUNCTION public.create_booking(UUID, DATE, DATE, INTEGER, TEXT, TEXT, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.simulate_payment(UUID, TEXT, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.generate_price_recommendations(UUID, INTEGER) TO authenticated;
GRANT EXECUTE ON FUNCTION public.decide_price_recommendation(UUID, BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.check_availability(UUID, DATE, DATE, INTEGER) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.quote_stay(UUID, DATE, DATE) TO anon, authenticated;
GRANT EXECUTE ON FUNCTION public.nightly_price(UUID, DATE) TO anon, authenticated;

-- ---------------------------------------------------------------------
-- 7. Prona mund të krijojë vetëm host ose admin (jo çdo përdorues i kyçur)
-- ---------------------------------------------------------------------
DROP POLICY IF EXISTS "Hosts manage own listings" ON public.listings;
CREATE POLICY "Hosts manage own listings" ON public.listings
  FOR ALL
  USING (owner_id = auth.uid() OR public.has_role(auth.uid(), 'admin'))
  WITH CHECK (
    (owner_id = auth.uid() AND public.has_role(auth.uid(), 'host'))
    OR public.has_role(auth.uid(), 'admin')
  );

-- ===== 20261117000000_more_listings.sql =====
-- Shton vendbanime shtesë në të gjithë Kosovën (të përsëritshme: nuk shton dy herë të njëjtin titull).
-- Ekzekuto te Supabase → SQL Editor, ose me `supabase db push`.

INSERT INTO public.listings (title, type, price, rating, location, distance, dates, images_url, description, host_name, guests, bedrooms, bathrooms, amenities, lat, lng)
SELECT v.* FROM (VALUES
  ('Kamp Royal Prishtinë', 'Kamping', 18, 4.52, 'Prishtinë, Kosovë', 'Në qendër', '12-17 Dhjetor', ARRAY['https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Prishtinë.', 'Kujtim H.', 5, 1, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.65062, 21.16324),
  ('Apartament Liria në Prishtinë', 'Apartamente', 75, 4.43, 'Prishtinë, Kosovë', 'Në qendër', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Prishtinë.', 'Arben M.', 6, 1, 2, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.66047, 21.16672),
  ('Shtëpi Royal Prishtinë', 'Dizajn', 157, 4.77, 'Prishtinë, Kosovë', 'Në qendër', '7-12 Shkurt', ARRAY['https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800','https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800','https://images.unsplash.com/photo-']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Prishtinë.', 'Teuta R.', 6, 3, 1, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.66483, 21.16907),
  ('Vila Lulet në Prishtinë', 'Vila', 199, 4.61, 'Prishtinë, Kosovë', 'Në qendër', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Prishtinë.', 'Besnik K.', 11, 4, 2, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.66513, 21.16626),
  ('Hotel Vëllezërit Prishtinë', 'Hotele', 112, 4.7, 'Prishtinë, Kosovë', 'Në qendër', '20-25 Dhjetor', ARRAY['https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Prishtinë.', 'Valdete G.', 2, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.64908, 21.17055),
  ('Motel Kalaja Prishtinë', 'Motele', 36, 4.89, 'Prishtinë, Kosovë', 'Në qendër', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1455587734955-081b22074882?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Prishtinë.', 'Lirije D.', 4, 1, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.66983, 21.15979),
  ('Studio Premium Prizren', 'Apartamente', 42, 4.69, 'Prizren, Kosovë', '85 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800']::text[], 'Studio e ndritshme për qëndrime të shkurtra në Prizren.', 'Fatmir B.', 2, 0, 1, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar']::text[], 42.21063, 20.75084),
  ('Hotel Arbëria Prizren', 'Hotele', 112, 4.88, 'Prizren, Kosovë', '85 km larg', '15-20 Maj', ARRAY['https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800','https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Prizren.', 'Fatmir B.', 4, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.21938, 20.73611),
  ('Shtëpi Rilindja Prizren', 'Dizajn', 80, 4.41, 'Prizren, Kosovë', '85 km larg', '2-7 Qershor', ARRAY['https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800','https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Prizren.', 'Besnik K.', 4, 2, 1, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.20327, 20.74074),
  ('Motel Rilindja Prizren', 'Motele', 41, 4.63, 'Prizren, Kosovë', '85 km larg', '14-19 Mars', ARRAY['https://images.unsplash.com/photo-1455587734955-081b22074882?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1455587734955-081b22074882?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Prizren.', 'Kujtim H.', 2, 2, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.20077, 20.72672),
  ('Vila Burimi në Prizren', 'Vila', 131, 4.46, 'Prizren, Kosovë', '85 km larg', '2-7 Qershor', ARRAY['https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Prizren.', 'Besnik K.', 10, 3, 3, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.21731, 20.72681),
  ('Kamp Alpin Prizren', 'Kamping', 27, 4.75, 'Prizren, Kosovë', '85 km larg', '4-9 Prill', ARRAY['https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Prizren.', 'Teuta R.', 2, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.21331, 20.73406),
  ('Kamp Gurra Pejë', 'Kamping', 20, 4.49, 'Pejë, Kosovë', '85 km larg', '15-20 Maj', ARRAY['https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Pejë.', 'Arben M.', 6, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.66519, 20.28153),
  ('Shtëpi Arbëria Pejë', 'Dizajn', 115, 4.59, 'Pejë, Kosovë', '85 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Pejë.', 'Mimoza Z.', 3, 1, 2, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.6665, 20.2805),
  ('Vila Lumi në Pejë', 'Vila', 97, 4.55, 'Pejë, Kosovë', '85 km larg', '8-13 Gusht', ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Pejë.', 'Mimoza Z.', 8, 6, 4, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.67394, 20.30235),
  ('Motel Panorama Pejë', 'Motele', 32, 4.6, 'Pejë, Kosovë', '85 km larg', '4-9 Prill', ARRAY['https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Pejë.', 'Mimoza Z.', 4, 1, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.67158, 20.28402),
  ('Apartament Lulet në Pejë', 'Apartamente', 42, 4.68, 'Pejë, Kosovë', '85 km larg', '20-25 Dhjetor', ARRAY['https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Pejë.', 'Kujtim H.', 4, 1, 2, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.65819, 20.296),
  ('Hotel Vëllezërit Pejë', 'Hotele', 75, 4.74, 'Pejë, Kosovë', '85 km larg', '4-9 Prill', ARRAY['https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Pejë.', 'Agron L.', 2, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.64898, 20.29015),
  ('Hotel Bjeshka Gjakovë', 'Hotele', 82, 4.69, 'Gjakovë, Kosovë', '90 km larg', '2-7 Qershor', ARRAY['https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Gjakovë.', 'Valdete G.', 3, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.36713, 20.438),
  ('Vila Lulet në Gjakovë', 'Vila', 197, 4.7, 'Gjakovë, Kosovë', '90 km larg', '4-9 Prill', ARRAY['https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Gjakovë.', 'Besnik K.', 10, 3, 2, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.37047, 20.43),
  ('Motel Royal Gjakovë', 'Motele', 26, 4.72, 'Gjakovë, Kosovë', '90 km larg', '12-17 Dhjetor', ARRAY['https://images.unsplash.com/photo-1455587734955-081b22074882?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Gjakovë.', 'Shpend A.', 2, 1, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.37361, 20.43897),
  ('Kamp Royal Gjakovë', 'Kamping', 15, 4.96, 'Gjakovë, Kosovë', '90 km larg', '2-7 Qershor', ARRAY['https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Gjakovë.', 'Shpend A.', 3, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.38054, 20.44002),
  ('Shtëpi Rilindja Mitrovicë', 'Dizajn', 123, 4.44, 'Mitrovicë, Kosovë', '40 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Mitrovicë.', 'Kujtim H.', 2, 1, 2, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.89992, 20.87791),
  ('Apartament Gurra në Mitrovicë', 'Apartamente', 58, 4.53, 'Mitrovicë, Kosovë', '40 km larg', '12-17 Dhjetor', ARRAY['https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800','https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Mitrovicë.', 'Kujtim H.', 5, 1, 1, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.88124, 20.86395),
  ('Vila Kalaja në Mitrovicë', 'Vila', 197, 4.82, 'Mitrovicë, Kosovë', '40 km larg', '5-10 Dhjetor', ARRAY['https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Mitrovicë.', 'Valdete G.', 10, 6, 3, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.89749, 20.86253),
  ('Motel Sunny Mitrovicë', 'Motele', 27, 4.45, 'Mitrovicë, Kosovë', '40 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1455587734955-081b22074882?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Mitrovicë.', 'Arben M.', 2, 2, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.90099, 20.87649),
  ('Kamp Panorama Ferizaj', 'Kamping', 23, 4.65, 'Ferizaj, Kosovë', '45 km larg', '12-17 Dhjetor', ARRAY['https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Ferizaj.', 'Fatmir B.', 2, 1, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.35771, 21.16599),
  ('Hotel Nëna Terezë Ferizaj', 'Hotele', 70, 4.64, 'Ferizaj, Kosovë', '45 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Ferizaj.', 'Mimoza Z.', 2, 1, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.38334, 21.16938),
  ('Studio Qendra Ferizaj', 'Apartamente', 33, 4.71, 'Ferizaj, Kosovë', '45 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800','https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800']::text[], 'Studio e ndritshme për qëndrime të shkurtra në Ferizaj.', 'Fatmir B.', 3, 0, 1, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar']::text[], 42.36561, 21.14084),
  ('Vila Qendra në Ferizaj', 'Vila', 93, 4.97, 'Ferizaj, Kosovë', '45 km larg', '15-20 Maj', ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Ferizaj.', 'Lirije D.', 7, 6, 2, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.37495, 21.1598),
  ('Apartament Liria në Gjilan', 'Apartamente', 56, 4.63, 'Gjilan, Kosovë', '50 km larg', '7-12 Shkurt', ARRAY['https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Gjilan.', 'Arben M.', 3, 1, 1, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.46726, 21.4808),
  ('Hotel Arbëria Gjilan', 'Hotele', 62, 4.79, 'Gjilan, Kosovë', '50 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Gjilan.', 'Mimoza Z.', 2, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.46228, 21.45913),
  ('Motel Premium Gjilan', 'Motele', 33, 4.54, 'Gjilan, Kosovë', '50 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1455587734955-081b22074882?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Gjilan.', 'Drita S.', 3, 1, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.45856, 21.45692),
  ('Kamp Sunny Gjilan', 'Kamping', 35, 4.45, 'Gjilan, Kosovë', '50 km larg', '12-17 Dhjetor', ARRAY['https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Gjilan.', 'Besnik K.', 5, 1, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.44917, 21.46353),
  ('Vila Vëllezërit në Deçan', 'Vila', 216, 4.77, 'Deçan, Kosovë', '90 km larg', '5-10 Dhjetor', ARRAY['https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Deçan.', 'Zana P.', 10, 6, 4, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.54603, 20.29017),
  ('Kamp Lulet Deçan', 'Kamping', 33, 4.48, 'Deçan, Kosovë', '90 km larg', '7-12 Shkurt', ARRAY['https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Deçan.', 'Teuta R.', 5, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.54383, 20.29379),
  ('Shtëpi Ylli Deçan', 'Dizajn', 103, 4.92, 'Deçan, Kosovë', '90 km larg', '12-17 Dhjetor', ARRAY['https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Deçan.', 'Agron L.', 6, 1, 2, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.53257, 20.27723),
  ('Vila Pylli në Brezovicë', 'Vila', 109, 4.76, 'Brezovicë, Kosovë', '75 km larg', '10-15 Korrik', ARRAY['https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Brezovicë.', 'Drita S.', 6, 4, 3, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.21262, 20.9773),
  ('Kamp Alpin Brezovicë', 'Kamping', 33, 4.68, 'Brezovicë, Kosovë', '75 km larg', '10-15 Korrik', ARRAY['https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Brezovicë.', 'Teuta R.', 3, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.22627, 20.96357),
  ('Hotel Burimi Brezovicë', 'Hotele', 70, 4.41, 'Brezovicë, Kosovë', '75 km larg', '4-9 Prill', ARRAY['https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Brezovicë.', 'Teuta R.', 4, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.21661, 20.9825),
  ('Shtëpi Panorama Brezovicë', 'Dizajn', 144, 4.55, 'Brezovicë, Kosovë', '75 km larg', '7-12 Shkurt', ARRAY['https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800','https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800','https://images.unsplash.com/photo-','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Brezovicë.', 'Besnik K.', 6, 3, 2, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.23161, 20.9761),
  ('Kamp Premium Rugovë', 'Kamping', 30, 4.64, 'Rugovë, Kosovë', '100 km larg', '14-19 Mars', ARRAY['https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Rugovë.', 'Valdete G.', 2, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.73474, 20.14515),
  ('Vila Dielli në Rugovë', 'Vila', 140, 4.62, 'Rugovë, Kosovë', '100 km larg', '14-19 Mars', ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Rugovë.', 'Kujtim H.', 12, 3, 3, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.75276, 20.15767),
  ('Shtëpi Nëna Terezë Rugovë', 'Dizajn', 83, 4.77, 'Rugovë, Kosovë', '100 km larg', '20-25 Dhjetor', ARRAY['https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Rugovë.', 'Drita S.', 4, 2, 2, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.7307, 20.1462),
  ('Motel Premium Rugovë', 'Motele', 45, 4.82, 'Rugovë, Kosovë', '100 km larg', '5-10 Dhjetor', ARRAY['https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Rugovë.', 'Zana P.', 3, 2, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.74433, 20.14359),
  ('Motel Kalaja Kaçanik', 'Motele', 34, 4.64, 'Kaçanik, Kosovë', '55 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1455587734955-081b22074882?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Kaçanik.', 'Fatmir B.', 3, 2, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.22002, 21.23985),
  ('Vila Sunny në Kaçanik', 'Vila', 217, 4.65, 'Kaçanik, Kosovë', '55 km larg', '15-20 Maj', ARRAY['https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Kaçanik.', 'Drita S.', 7, 3, 2, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.22526, 21.23773),
  ('Shtëpi Lumi Kaçanik', 'Dizajn', 103, 4.62, 'Kaçanik, Kosovë', '55 km larg', '8-13 Gusht', ARRAY['https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800','https://images.unsplash.com/photo-','https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Kaçanik.', 'Shpend A.', 3, 2, 2, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.22515, 21.23686),
  ('Hotel Nëna Terezë Vushtrri', 'Hotele', 86, 4.65, 'Vushtrri, Kosovë', '30 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Vushtrri.', 'Arben M.', 2, 1, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.82939, 20.97937),
  ('Vila Garden në Vushtrri', 'Vila', 215, 4.9, 'Vushtrri, Kosovë', '30 km larg', '4-9 Prill', ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Vushtrri.', 'Drita S.', 12, 3, 2, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.81273, 20.96817),
  ('Apartament Vëllezërit në Vushtrri', 'Apartamente', 64, 4.85, 'Vushtrri, Kosovë', '30 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Vushtrri.', 'Mimoza Z.', 2, 3, 2, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.83697, 20.97129),
  ('Hotel Sunny Podujevë', 'Hotele', 129, 4.86, 'Podujevë, Kosovë', '30 km larg', '5-10 Dhjetor', ARRAY['https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Podujevë.', 'Arben M.', 4, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.90336, 21.18449),
  ('Motel Ylli Podujevë', 'Motele', 41, 4.96, 'Podujevë, Kosovë', '30 km larg', '8-13 Gusht', ARRAY['https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1455587734955-081b22074882?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Podujevë.', 'Agron L.', 3, 1, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.90082, 21.20155),
  ('Shtëpi Panorama Podujevë', 'Dizajn', 102, 4.53, 'Podujevë, Kosovë', '30 km larg', '5-10 Dhjetor', ARRAY['https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800','https://images.unsplash.com/photo-','https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800']::text[], 'Shtëpi me dizajn unik, e pajisur me shije dhe detaje lokale në Podujevë.', 'Zana P.', 4, 3, 2, ARRAY['Wi-Fi','Kuzhinë','Oborr','Ajër i kondicionuar']::text[], 42.90587, 21.18689),
  ('Kamp Dardania Istog', 'Kamping', 39, 4.55, 'Istog, Kosovë', '70 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Istog.', 'Teuta R.', 6, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.79189, 20.47955),
  ('Hotel Alpin Istog', 'Hotele', 73, 4.96, 'Istog, Kosovë', '70 km larg', '20-25 Dhjetor', ARRAY['https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Istog.', 'Kujtim H.', 2, 1, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.7768, 20.49195),
  ('Vila Vëllezërit në Istog', 'Vila', 118, 4.51, 'Istog, Kosovë', '70 km larg', '15-20 Maj', ARRAY['https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Istog.', 'Zana P.', 9, 3, 3, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.78493, 20.47636),
  ('Hotel Panorama Shtërpcë', 'Hotele', 90, 4.73, 'Shtërpcë, Kosovë', '70 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Shtërpcë.', 'Kujtim H.', 3, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.22763, 21.02616),
  ('Kamp Lumi Shtërpcë', 'Kamping', 32, 4.83, 'Shtërpcë, Kosovë', '70 km larg', '4-9 Prill', ARRAY['https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Shtërpcë.', 'Arben M.', 5, 1, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.22622, 21.00605),
  ('Apartament Qendra në Shtërpcë', 'Apartamente', 51, 4.6, 'Shtërpcë, Kosovë', '70 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Shtërpcë.', 'Valdete G.', 6, 1, 2, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.24739, 21.02569),
  ('Hotel Liria Malishevë', 'Hotele', 68, 4.86, 'Malishevë, Kosovë', '45 km larg', '14-19 Mars', ARRAY['https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800']::text[], 'Hotel i rehatshëm me mëngjes të përfshirë dhe recepsion 24 orë në Malishevë.', 'Lirije D.', 2, 2, 1, ARRAY['Mëngjes','Wi-Fi','Parking','Restorant','Recepsion 24h']::text[], 42.46746, 20.75873),
  ('Vila Gurra në Malishevë', 'Vila', 128, 4.61, 'Malishevë, Kosovë', '45 km larg', '2-7 Qershor', ARRAY['https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Malishevë.', 'Teuta R.', 10, 4, 3, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.48979, 20.73822),
  ('Kamp Ura Malishevë', 'Kamping', 16, 4.49, 'Malishevë, Kosovë', '45 km larg', '14-19 Mars', ARRAY['https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Malishevë.', 'Teuta R.', 2, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.47345, 20.74343),
  ('Kamp Burimi Drenas', 'Kamping', 34, 4.85, 'Drenas, Kosovë', '25 km larg', '10-15 Janar', ARRAY['https://images.unsplash.com/photo-1526491109672-74740652b963?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800']::text[], 'Kamp në natyrë me pamje malore, ajër i pastër dhe zjarr kampi në Drenas.', 'Fatmir B.', 4, 2, 1, ARRAY['Zjarr kampi','Tualete','Parking','Pamje malore']::text[], 42.61962, 20.88681),
  ('Motel Liria Drenas', 'Motele', 30, 4.91, 'Drenas, Kosovë', '25 km larg', '2-7 Qershor', ARRAY['https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Drenas.', 'Drita S.', 3, 1, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.61955, 20.88638),
  ('Apartament Ura në Drenas', 'Apartamente', 41, 4.68, 'Drenas, Kosovë', '25 km larg', '3-8 Janar', ARRAY['https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Drenas.', 'Lirije D.', 4, 1, 2, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.61899, 20.88051),
  ('Motel Burimi Lipjan', 'Motele', 44, 4.46, 'Lipjan, Kosovë', '20 km larg', '2-7 Qershor', ARRAY['https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800','https://images.unsplash.com/photo-1455587734955-081b22074882?w=800','https://images.unsplash.com/photo-1455587734955-081b22074882?w=800']::text[], 'Motel i pastër dhe me çmim të volitshëm, ideal për udhëtarë në Lipjan.', 'Zana P.', 4, 2, 1, ARRAY['Wi-Fi','Parking','Ajër i kondicionuar']::text[], 42.51612, 21.1152),
  ('Vila Bjeshka në Lipjan', 'Vila', 155, 4.87, 'Lipjan, Kosovë', '20 km larg', '7-12 Shkurt', ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800','https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800']::text[], 'Vilë e gjerë me oborr dhe hapësirë për familje e grupe në Lipjan.', 'Kujtim H.', 11, 5, 2, ARRAY['Oborr','Kuzhinë','Wi-Fi','Qebaptore','Parking']::text[], 42.53363, 21.10734),
  ('Apartament Ylli në Lipjan', 'Apartamente', 70, 4.86, 'Lipjan, Kosovë', '20 km larg', '10-15 Korrik', ARRAY['https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800','https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800']::text[], 'Apartament modern me ballkon, afër qendrës në Lipjan.', 'Shpend A.', 3, 3, 1, ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Parking']::text[], 42.53459, 21.11693)
) AS v(title,type,price,rating,location,distance,dates,images_url,description,host_name,guests,bedrooms,bathrooms,amenities,lat,lng)
WHERE NOT EXISTS (SELECT 1 FROM public.listings l WHERE l.title = v.title);

-- Dhomat për pronat e reja (njësoj si në migrimin kryesor)
INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price, min_price, max_price)
SELECT l.id, CASE WHEN l.type = 'Hotele' THEN 'Dhomë standarde' ELSE 'Njësi e plotë' END,
       CASE WHEN l.type = 'Hotele' THEN 'standard' ELSE 'entire_place' END,
       COALESCE(l.guests, 2), l.price, round(l.price * 0.7, 2), round(l.price * 1.8, 2)
FROM public.listings l
WHERE NOT EXISTS (SELECT 1 FROM public.rooms r WHERE r.listing_id = l.id);

INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price, min_price, max_price)
SELECT l.id, 'Dhomë deluxe', 'deluxe', 3, round(l.price * 1.3, 2), round(l.price * 0.9, 2), round(l.price * 2.2, 2)
FROM public.listings l WHERE l.type = 'Hotele'
  AND NOT EXISTS (SELECT 1 FROM public.rooms r WHERE r.listing_id = l.id AND r.room_type = 'deluxe');

-- ===== 20261206000000_business_accounts_admin.sql =====
-- Llogari biznesi (host) dhe funksione për panelin e adminit.

-- 1. Profili i biznesit: plotësohet kur një përdorues regjistrohet si biznes
CREATE TABLE IF NOT EXISTS public.business_profiles (
  user_id        UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  business_name  TEXT NOT NULL CHECK (char_length(business_name) BETWEEN 2 AND 120),
  phone          TEXT CHECK (phone IS NULL OR char_length(phone) <= 40),
  city           TEXT CHECK (city IS NULL OR char_length(city) <= 80),
  property_type  TEXT CHECK (property_type IS NULL OR property_type IN ('Apartamente','Vila','Hotele','Motele','Kamping','Dizajn')),
  description    TEXT CHECK (description IS NULL OR char_length(description) <= 1000),
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
ALTER TABLE public.business_profiles ENABLE ROW LEVEL SECURITY;
DROP TRIGGER IF EXISTS business_profiles_updated_at ON public.business_profiles;
CREATE TRIGGER business_profiles_updated_at BEFORE UPDATE ON public.business_profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
DROP POLICY IF EXISTS "Own business profile" ON public.business_profiles;
CREATE POLICY "Own business profile" ON public.business_profiles
  FOR SELECT USING (user_id = auth.uid() OR public.has_role(auth.uid(), 'admin'));
DROP POLICY IF EXISTS "Own business profile update" ON public.business_profiles;
CREATE POLICY "Own business profile update" ON public.business_profiles
  FOR UPDATE USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
-- Shkrimi fillestar vetëm përmes register_business (më poshtë)

-- 2. Regjistrimi si biznes: ruan profilin dhe jep rolin host (kurrë admin)
CREATE OR REPLACE FUNCTION public.register_business(
  _name TEXT, _phone TEXT DEFAULT NULL, _city TEXT DEFAULT NULL,
  _property_type TEXT DEFAULT NULL, _description TEXT DEFAULT NULL
) RETURNS VOID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Duhet të kyçeni'; END IF;
  IF _name IS NULL OR char_length(btrim(_name)) < 2 THEN RAISE EXCEPTION 'Emri i biznesit është i detyrueshëm'; END IF;
  INSERT INTO public.business_profiles (user_id, business_name, phone, city, property_type, description)
  VALUES (auth.uid(), btrim(_name), NULLIF(btrim(_phone), ''), NULLIF(btrim(_city), ''), NULLIF(_property_type, ''), NULLIF(btrim(_description), ''))
  ON CONFLICT (user_id) DO UPDATE SET business_name = EXCLUDED.business_name, phone = EXCLUDED.phone,
    city = EXCLUDED.city, property_type = EXCLUDED.property_type, description = EXCLUDED.description;
  INSERT INTO public.user_roles (user_id, role) VALUES (auth.uid(), 'host') ON CONFLICT DO NOTHING;
END;
$$;
REVOKE ALL ON FUNCTION public.register_business(TEXT, TEXT, TEXT, TEXT, TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.register_business(TEXT, TEXT, TEXT, TEXT, TEXT) TO authenticated;

-- 3. Statistika për adminin (vetëm admin)
CREATE OR REPLACE FUNCTION public.admin_overview()
RETURNS JSON LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE result JSON;
BEGIN
  IF NOT public.has_role(auth.uid(), 'admin') THEN RAISE EXCEPTION 'Vetëm administratori'; END IF;
  SELECT json_build_object(
    'users',      (SELECT count(*) FROM auth.users),
    'hosts',      (SELECT count(DISTINCT user_id) FROM public.user_roles WHERE role = 'host'),
    'listings',   (SELECT count(*) FROM public.listings),
    'rooms',      (SELECT count(*) FROM public.rooms),
    'bookings',   (SELECT count(*) FROM public.bookings),
    'confirmed',  (SELECT count(*) FROM public.bookings WHERE status = 'confirmed'),
    'pending',    (SELECT count(*) FROM public.bookings WHERE status = 'pending'),
    'cancelled',  (SELECT count(*) FROM public.bookings WHERE status = 'cancelled'),
    'revenue',    COALESCE((SELECT sum(amount) FROM public.payments WHERE status = 'succeeded'), 0),
    'by_type',    COALESCE((SELECT json_agg(t) FROM (SELECT type, count(*) AS n FROM public.listings GROUP BY type ORDER BY n DESC) t), '[]'::json),
    'by_city',    COALESCE((SELECT json_agg(t) FROM (SELECT split_part(location, ',', 1) AS city, count(*) AS n FROM public.listings GROUP BY 1 ORDER BY n DESC LIMIT 8) t), '[]'::json),
    'recent',     COALESCE((SELECT json_agg(t) FROM (
                    SELECT b.id, b.guest_name, b.check_in, b.check_out, b.total_price, b.status, l.title
                    FROM public.bookings b JOIN public.listings l ON l.id = b.listing_id
                    ORDER BY b.created_at DESC LIMIT 8) t), '[]'::json)
  ) INTO result;
  RETURN result;
END;
$$;

-- 4. Lista e përdoruesve me email dhe role (vetëm admin; email lexohet nga auth.users)
CREATE OR REPLACE FUNCTION public.admin_list_users()
RETURNS TABLE (id UUID, email TEXT, full_name TEXT, roles TEXT[], business_name TEXT, created_at TIMESTAMPTZ)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT public.has_role(auth.uid(), 'admin') THEN RAISE EXCEPTION 'Vetëm administratori'; END IF;
  RETURN QUERY
  SELECT u.id, u.email::TEXT, p.full_name,
         COALESCE((SELECT array_agg(r.role::TEXT ORDER BY r.role::TEXT) FROM public.user_roles r WHERE r.user_id = u.id), ARRAY[]::TEXT[]),
         b.business_name, u.created_at
  FROM auth.users u
  LEFT JOIN public.profiles p ON p.id = u.id
  LEFT JOIN public.business_profiles b ON b.user_id = u.id
  ORDER BY u.created_at DESC LIMIT 500;
END;
$$;

-- 5. Dhënia/heqja e rolit nga admini; admini nuk mund t'ia heqë vetes rolin admin
CREATE OR REPLACE FUNCTION public.admin_set_role(_user UUID, _role public.app_role, _grant BOOLEAN)
RETURNS VOID LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF NOT public.has_role(auth.uid(), 'admin') THEN RAISE EXCEPTION 'Vetëm administratori'; END IF;
  IF _role = 'guest' THEN RAISE EXCEPTION 'Roli guest nuk ndryshohet'; END IF;
  IF _grant THEN
    INSERT INTO public.user_roles (user_id, role) VALUES (_user, _role) ON CONFLICT DO NOTHING;
  ELSE
    IF _user = auth.uid() AND _role = 'admin' THEN RAISE EXCEPTION 'Nuk mund ta heqësh vetes rolin admin'; END IF;
    DELETE FROM public.user_roles WHERE user_id = _user AND role = _role;
  END IF;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_overview() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.admin_list_users() FROM PUBLIC;
REVOKE ALL ON FUNCTION public.admin_set_role(UUID, public.app_role, BOOLEAN) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.admin_overview() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_list_users() TO authenticated;
GRANT EXECUTE ON FUNCTION public.admin_set_role(UUID, public.app_role, BOOLEAN) TO authenticated;
