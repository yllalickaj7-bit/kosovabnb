-- Gatishmëria për përdorues realë: listime demo, miratim nga admini, pagesë në mbërritje, njoftime me email.

-- 1. Listimet: demo + statusi i miratimit
ALTER TABLE public.listings ADD COLUMN IF NOT EXISTS is_demo BOOLEAN NOT NULL DEFAULT false;
ALTER TABLE public.listings ADD COLUMN IF NOT EXISTS status TEXT NOT NULL DEFAULT 'pending'
  CHECK (status IN ('pending', 'approved', 'rejected'));
-- Listimet ekzistuese pa pronar janë të dhëna demonstruese: shfaqen me shenjën "Demo" dhe nuk rezervohen
UPDATE public.listings SET is_demo = true, status = 'approved' WHERE owner_id IS NULL;

DROP POLICY IF EXISTS "Listings are publicly readable" ON public.listings;
DROP POLICY IF EXISTS "Approved listings are public" ON public.listings;
CREATE POLICY "Approved listings are public" ON public.listings
  FOR SELECT USING (status = 'approved' OR owner_id = auth.uid() OR public.has_role(auth.uid(), 'admin'));

-- Vetëm admini mund të miratojë ose të shënojë demo; pronari nuk mund ta ndryshojë statusin e vet
CREATE OR REPLACE FUNCTION public.listings_guard() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND NOT public.has_role(auth.uid(), 'admin') THEN
    IF TG_OP = 'INSERT' THEN
      NEW.status := 'pending'; NEW.is_demo := false;
    ELSE
      NEW.status := OLD.status; NEW.is_demo := OLD.is_demo;
    END IF;
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS listings_guard_trg ON public.listings;
CREATE TRIGGER listings_guard_trg BEFORE INSERT OR UPDATE ON public.listings
  FOR EACH ROW EXECUTE FUNCTION public.listings_guard();

-- Rezervimet pranohen vetëm për listime reale të miratuara
CREATE OR REPLACE FUNCTION public.bookings_guard() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  IF auth.uid() IS NOT NULL AND EXISTS (
    SELECT 1 FROM public.listings l WHERE l.id = NEW.listing_id AND (l.is_demo OR l.status <> 'approved')
  ) THEN
    RAISE EXCEPTION 'Ky listim është demonstrues ose ende nuk është miratuar dhe nuk pranon rezervime';
  END IF;
  RETURN NEW;
END;
$$;
DROP TRIGGER IF EXISTS bookings_guard_trg ON public.bookings;
CREATE TRIGGER bookings_guard_trg BEFORE INSERT ON public.bookings
  FOR EACH ROW EXECUTE FUNCTION public.bookings_guard();

-- 2. Pagesa në mbërritje
ALTER TABLE public.bookings ADD COLUMN IF NOT EXISTS notified_at TIMESTAMPTZ;

CREATE OR REPLACE FUNCTION public.confirm_pay_on_arrival(_booking_id UUID) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE _b public.bookings%ROWTYPE;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Duhet të kyçeni'; END IF;
  SELECT * INTO _b FROM public.bookings WHERE id = _booking_id AND guest_id = auth.uid() FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Rezervimi nuk u gjet'; END IF;
  IF _b.status <> 'pending' THEN RAISE EXCEPTION 'Rezervimi nuk është në pritje të konfirmimit'; END IF;
  IF _b.created_at < now() - interval '30 minutes' THEN RAISE EXCEPTION 'Rezervimi ka skaduar, provoni përsëri'; END IF;
  INSERT INTO public.payments (booking_id, amount, currency, method, status, is_simulated)
  VALUES (_b.id, _b.total_price, 'EUR', 'cash_on_arrival', 'pending', false);
  UPDATE public.bookings SET status = 'confirmed' WHERE id = _b.id;
END;
$$;

-- 3. Njoftimet me email: merr (një herë) të dhënat e rezervimit të konfirmuar për dërgim
CREATE OR REPLACE FUNCTION public.claim_booking_notice(_booking_id UUID) RETURNS JSON
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE _r JSON;
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'Duhet të kyçeni'; END IF;
  WITH u AS (
    UPDATE public.bookings b SET notified_at = now()
    WHERE b.id = _booking_id AND b.guest_id = auth.uid() AND b.notified_at IS NULL AND b.status = 'confirmed'
    RETURNING b.id, b.listing_id, b.guest_name, b.guest_email, b.check_in, b.check_out, b.guests, b.nights, b.total_price
  )
  SELECT json_build_object(
    'booking_id', u.id, 'guest_name', u.guest_name, 'guest_email', u.guest_email,
    'check_in', u.check_in, 'check_out', u.check_out, 'guests', u.guests, 'nights', u.nights, 'total', u.total_price,
    'listing_title', l.title, 'location', l.location,
    'host_email', h.email, 'host_name', COALESCE(bp.business_name, l.host_name), 'host_phone', bp.phone
  ) INTO _r
  FROM u JOIN public.listings l ON l.id = u.listing_id
  LEFT JOIN auth.users h ON h.id = l.owner_id
  LEFT JOIN public.business_profiles bp ON bp.user_id = l.owner_id;
  RETURN _r;
END;
$$;

CREATE OR REPLACE FUNCTION public.release_booking_notice(_booking_id UUID) RETURNS VOID
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  UPDATE public.bookings SET notified_at = NULL WHERE id = _booking_id AND guest_id = auth.uid();
END;
$$;

REVOKE ALL ON FUNCTION public.confirm_pay_on_arrival(UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.claim_booking_notice(UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.release_booking_notice(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.confirm_pay_on_arrival(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.claim_booking_notice(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.release_booking_notice(UUID) TO authenticated;
