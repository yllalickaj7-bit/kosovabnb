-- KosovaBnB: konfigurimi i plotë i bazës (ekzekuto një herë te Supabase → SQL Editor të projektit të ri)

-- ===== 20260219221210_3484ead2-7f17-4851-aeb5-6e255180477b.sql =====

-- Create listings table
CREATE TABLE public.listings (
  id UUID NOT NULL DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  type TEXT NOT NULL CHECK (type IN ('Apartamente', 'Hotele', 'Motele', 'Vila', 'Kamping', 'Dizajn')),
  price INTEGER NOT NULL,
  rating NUMERIC(3,2) NOT NULL DEFAULT 4.50,
  location TEXT NOT NULL,
  distance TEXT NOT NULL DEFAULT '200 km larg',
  dates TEXT NOT NULL DEFAULT '15-20 Gusht',
  images_url TEXT[] NOT NULL DEFAULT '{}',
  description TEXT,
  host_name TEXT DEFAULT 'Host',
  host_avatar TEXT,
  guests INTEGER DEFAULT 2,
  bedrooms INTEGER DEFAULT 1,
  bathrooms INTEGER DEFAULT 1,
  amenities TEXT[] DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT now()
);

-- Enable RLS
ALTER TABLE public.listings ENABLE ROW LEVEL SECURITY;

-- Public read access (listings are public)
CREATE POLICY "Listings are publicly readable"
ON public.listings
FOR SELECT
USING (true);

-- Seed with Kosovo listings data
INSERT INTO public.listings (title, type, price, rating, location, distance, dates, images_url, description, host_name, guests, bedrooms, bathrooms, amenities) VALUES
('Apartament Luksoz në Qendër', 'Apartamente', 65, 4.92, 'Prishtinë, Kosovë', '5 km larg', '12-17 Gusht', ARRAY['https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800', 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800', 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800', 'https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800'], 'Apartament i bukur në zemër të Prishtinës me pamje të mahnitshme', 'Ardian H.', 4, 2, 1, ARRAY['Wi-Fi', 'Kuzhinë', 'Lavatriçe', 'Parking', 'Ajër i kondicionuar']),
('Hotel Boutique Dukagjini', 'Hotele', 89, 4.87, 'Pejë, Kosovë', '130 km larg', '8-13 Shtator', ARRAY['https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800', 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800', 'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800'], 'Hotel 4-ylësh me pamje mahnitëse mbi Alpet Shqiptare', 'Blerim D.', 2, 1, 1, ARRAY['Restorant', 'Pishinë', 'Spa', 'Wi-Fi', 'Parking']),
('Vila Tradicionale Prizrenase', 'Vila', 120, 4.95, 'Prizren, Kosovë', '85 km larg', '20-25 Korrik', ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800', 'https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800', 'https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800', 'https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800'], 'Vila e vjetër prizrenase e renovuar me oborr privat dhe pamje mbi kalanë', 'Vjosa K.', 8, 4, 2, ARRAY['Oborr', 'Kuzhinë', 'Wi-Fi', 'Qebaptore', 'Parking']),
('Motel Alpine Rugova', 'Motele', 45, 4.73, 'Grykë Rugovës, Kosovë', '140 km larg', '1-6 Shtator', ARRAY['https://images.unsplash.com/photo-1455587734955-081b22074882?w=800', 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800', 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800', 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'], 'Motel i qetë në zemër të Grykës së Rugovës, rrethuar nga pyje', 'Mehmet A.', 2, 1, 1, ARRAY['Wi-Fi', 'Parking', 'Kafe falas', 'Pishinë']),
('Shtëpi Kamping Brezovicë', 'Kamping', 28, 4.81, 'Brezovicë, Kosovë', '160 km larg', '15-20 Gusht', ARRAY['https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800', 'https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800', 'https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800', 'https://images.unsplash.com/photo-1526491109672-74740652b963?w=800'], 'Eksperiencë kamping origjinale në malin e Brezovicës me pamje të jashtëzakonshme', 'Liridon M.', 4, 2, 1, ARRAY['Zjarr kamping', 'Wi-Fi', 'Tualete', 'Natyrë']),
('Design Studio Gjakova', 'Dizajn', 95, 4.98, 'Gjakovë, Kosovë', '110 km larg', '3-8 Tetor', ARRAY['https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800', 'https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800', 'https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800', 'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800'], 'Studio minimalist e dizajnuar nga arkitektë me çdo detaj të menduar mirë', 'Rina B.', 2, 1, 1, ARRAY['Wi-Fi', 'Smart TV', 'Kuzhinë', 'Lavatriçe', 'Ajër i kondicionuar']),
('Apartament me Pamje Kalaja', 'Apartamente', 75, 4.89, 'Prizren, Kosovë', '85 km larg', '10-15 Gusht', ARRAY['https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800', 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800', 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800', 'https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800'], 'Apartament me pamje direkte mbi Kalanë e Prizrenit, lokacion i rrallë', 'Drita S.', 3, 2, 1, ARRAY['Wi-Fi', 'Kuzhinë', 'Ballkon', 'Ajër i kondicionuar']),
('Hotel Grand Pristina', 'Hotele', 110, 4.76, 'Prishtinë, Kosovë', '3 km larg', '5-10 Tetor', ARRAY['https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800', 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800', 'https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800'], 'Hotel 5-ylësh në qendër të Prishtinës me restorant dhe qendër wellness', 'Grand Hotels', 2, 1, 1, ARRAY['Restorant', 'Gym', 'Spa', 'Wi-Fi', 'Parking', 'Room service']),
('Vila Malet e Sharrit', 'Vila', 150, 4.94, 'Sharr, Kosovë', '170 km larg', '18-23 Korrik', ARRAY['https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800', 'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800', 'https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800', 'https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800'], 'Vila luksoze në malin e Sharrit me pistë ski dhe natyrë mahnitëse', 'Faton G.', 10, 5, 3, ARRAY['Pishinë', 'Sauna', 'Kuzhinë', 'Wi-Fi', 'Parking', 'Zjarr']),
('Motel Drini Gjakovë', 'Motele', 38, 4.65, 'Gjakovë, Kosovë', '110 km larg', '22-27 Gusht', ARRAY['https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800', 'https://images.unsplash.com/photo-1455587734955-081b22074882?w=800', 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800', 'https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800'], 'Motel pranë lumit Drini me ambient të qetë dhe çmim të volitshëm', 'Skender T.', 2, 1, 1, ARRAY['Wi-Fi', 'Parking', 'Kafe falas']),
('Eco Kamping Bjeshkët', 'Kamping', 22, 4.88, 'Bjeshkët e Nemuna, Kosovë', '180 km larg', '5-10 Shtator', ARRAY['https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800', 'https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800', 'https://images.unsplash.com/photo-1526491109672-74740652b963?w=800', 'https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800'], 'Kamping eco-friendly në Bjeshkët e Nemuna me udhëzues lokal', 'Nita R.', 6, 3, 2, ARRAY['Natyrë', 'Udhëzues', 'Zjarr kamping']),
('Penthouse Design Mitrovicë', 'Dizajn', 105, 4.91, 'Mitrovicë, Kosovë', '50 km larg', '12-17 Tetor', ARRAY['https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800', 'https://images.unsplash.com/photo-'||'586023492125-27b2c045efd7?w=800', 'https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800', 'https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800'], 'Penthouse i dizajnuar çmimtar me tarracë panoramike mbi qytet', 'Kushtrim P.', 4, 2, 2, ARRAY['Tarracë', 'Smart Home', 'Wi-Fi', 'Kuzhinë', 'Parkim']);

-- ===== 20260315174253_d955ccb3-e009-48af-9061-d8f2e7e17a2a.sql =====
ALTER TABLE public.listings ADD COLUMN IF NOT EXISTS lat double precision;
ALTER TABLE public.listings ADD COLUMN IF NOT EXISTS lng double precision;

UPDATE public.listings SET lat = 42.6629, lng = 21.1655 WHERE location ILIKE '%prishtinë%' OR location ILIKE '%prishtine%';
UPDATE public.listings SET lat = 42.2139, lng = 20.7397 WHERE location ILIKE '%prizren%';
UPDATE public.listings SET lat = 42.6583, lng = 20.2889 WHERE location ILIKE '%pejë%' OR location ILIKE '%peje%';
UPDATE public.listings SET lat = 42.3803, lng = 20.4308 WHERE location ILIKE '%gjakovë%' OR location ILIKE '%gjakove%';
UPDATE public.listings SET lat = 42.8914, lng = 20.8660 WHERE location ILIKE '%mitrovicë%' OR location ILIKE '%mitrovice%';
UPDATE public.listings SET lat = 42.3700, lng = 21.1553 WHERE location ILIKE '%ferizaj%';
UPDATE public.listings SET lat = 42.4631, lng = 21.4694 WHERE location ILIKE '%gjilan%';
UPDATE public.listings SET lat = 42.5714, lng = 20.9675 WHERE location ILIKE '%vushtrri%';
UPDATE public.listings SET lat = 42.5, lng = 21.0 WHERE lat IS NULL;
-- ===== 20261110000000_hotel_management_schema.sql =====
-- =====================================================================
-- KosovaBNB – Sistem Inteligjent për Menaxhimin e Hotelit
-- Migrimi: roles, dhoma, rezervime, pagesa (simulim), çmime dinamike, chatbot AI
-- Varet nga tabela ekzistuese public.listings (pronat/hotelet).
-- =====================================================================

CREATE EXTENSION IF NOT EXISTS btree_gist;   -- për EXCLUDE (parandalon rezervime të mbivendosura)

-- ---------------------------------------------------------------------
-- 0. Funksion i përbashkët: updated_at
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

-- ---------------------------------------------------------------------
-- 1. Rolet dhe profilet
--    (zëvendëson fjalëkalimin e koduar te edge function "admin-auth")
-- ---------------------------------------------------------------------
CREATE TYPE public.app_role AS ENUM ('guest', 'host', 'admin');

CREATE TABLE public.user_roles (
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  role    public.app_role NOT NULL,
  PRIMARY KEY (user_id, role)
);
ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

-- SECURITY DEFINER: shmang rekursionin e RLS kur policy-t pyesin për rolin
CREATE OR REPLACE FUNCTION public.has_role(_user_id UUID, _role public.app_role)
RETURNS BOOLEAN LANGUAGE sql STABLE SECURITY DEFINER SET search_path = public AS $$
  SELECT EXISTS (SELECT 1 FROM public.user_roles WHERE user_id = _user_id AND role = _role);
$$;

CREATE POLICY "Users read own roles" ON public.user_roles
  FOR SELECT USING (user_id = auth.uid() OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Admins manage roles" ON public.user_roles
  FOR ALL USING (public.has_role(auth.uid(), 'admin'))
  WITH CHECK (public.has_role(auth.uid(), 'admin'));

CREATE TABLE public.profiles (
  id         UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name  TEXT,
  phone      TEXT,
  language   TEXT NOT NULL DEFAULT 'sq' CHECK (language IN ('sq', 'en')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
CREATE TRIGGER profiles_updated_at BEFORE UPDATE ON public.profiles
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE POLICY "Users read own profile" ON public.profiles
  FOR SELECT USING (id = auth.uid() OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users insert own profile" ON public.profiles
  FOR INSERT WITH CHECK (id = auth.uid());
CREATE POLICY "Users update own profile" ON public.profiles
  FOR UPDATE USING (id = auth.uid());

-- Krijo profil + rol "guest" automatikisht kur regjistrohet përdoruesi
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
BEGIN
  INSERT INTO public.profiles (id, full_name)
  VALUES (NEW.id, NEW.raw_user_meta_data ->> 'full_name');
  INSERT INTO public.user_roles (user_id, role) VALUES (NEW.id, 'guest');
  RETURN NEW;
END;
$$;
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- ---------------------------------------------------------------------
-- 2. Listings: pronari (host) dhe monedha
-- ---------------------------------------------------------------------
ALTER TABLE public.listings
  ADD COLUMN IF NOT EXISTS owner_id UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  ADD COLUMN IF NOT EXISTS currency CHAR(3) NOT NULL DEFAULT 'EUR',
  ADD COLUMN IF NOT EXISTS is_active BOOLEAN NOT NULL DEFAULT true;

CREATE POLICY "Hosts manage own listings" ON public.listings
  FOR ALL USING (owner_id = auth.uid() OR public.has_role(auth.uid(), 'admin'))
  WITH CHECK (owner_id = auth.uid() OR public.has_role(auth.uid(), 'admin'));

-- ---------------------------------------------------------------------
-- 3. Dhomat (njësitë e rezervueshme brenda një prone)
-- ---------------------------------------------------------------------
CREATE TABLE public.rooms (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id UUID NOT NULL REFERENCES public.listings(id) ON DELETE CASCADE,
  name       TEXT NOT NULL,
  room_type  TEXT NOT NULL DEFAULT 'standard'
             CHECK (room_type IN ('standard', 'deluxe', 'suite', 'family', 'entire_place')),
  capacity   INTEGER NOT NULL DEFAULT 2 CHECK (capacity > 0),
  base_price NUMERIC(10,2) NOT NULL CHECK (base_price >= 0),
  min_price  NUMERIC(10,2),            -- kufiri i poshtëm për rekomandimin e çmimit
  max_price  NUMERIC(10,2),            -- kufiri i sipërm
  is_active  BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (min_price IS NULL OR max_price IS NULL OR min_price <= max_price)
);
CREATE INDEX idx_rooms_listing ON public.rooms(listing_id);
ALTER TABLE public.rooms ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Rooms are publicly readable" ON public.rooms FOR SELECT USING (true);
CREATE POLICY "Hosts manage rooms of own listings" ON public.rooms
  FOR ALL USING (
    EXISTS (SELECT 1 FROM public.listings l WHERE l.id = listing_id
            AND (l.owner_id = auth.uid() OR public.has_role(auth.uid(), 'admin')))
  ) WITH CHECK (
    EXISTS (SELECT 1 FROM public.listings l WHERE l.id = listing_id
            AND (l.owner_id = auth.uid() OR public.has_role(auth.uid(), 'admin')))
  );

-- ---------------------------------------------------------------------
-- 4. Rezervimet
-- ---------------------------------------------------------------------
CREATE TYPE public.booking_status AS ENUM ('pending', 'confirmed', 'cancelled', 'completed');

CREATE TABLE public.bookings (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id      UUID NOT NULL REFERENCES public.listings(id) ON DELETE RESTRICT,
  room_id         UUID NOT NULL REFERENCES public.rooms(id) ON DELETE RESTRICT,
  guest_id        UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  guest_name      TEXT NOT NULL,
  guest_email     TEXT NOT NULL,
  guest_phone     TEXT,
  check_in        DATE NOT NULL,
  check_out       DATE NOT NULL,
  guests          INTEGER NOT NULL DEFAULT 1 CHECK (guests > 0),
  nights          INTEGER GENERATED ALWAYS AS (check_out - check_in) STORED,
  price_per_night NUMERIC(10,2) NOT NULL CHECK (price_per_night >= 0),  -- snapshot në momentin e rezervimit
  subtotal        NUMERIC(10,2) NOT NULL CHECK (subtotal >= 0),
  service_fee     NUMERIC(10,2) NOT NULL DEFAULT 0 CHECK (service_fee >= 0),
  total_price     NUMERIC(10,2) NOT NULL CHECK (total_price >= 0),
  status          public.booking_status NOT NULL DEFAULT 'pending',
  source          TEXT NOT NULL DEFAULT 'web' CHECK (source IN ('web', 'chatbot', 'admin')),
  notes           TEXT,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at      TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (check_out > check_in),
  -- Një dhomë nuk mund të ketë dy rezervime aktive që mbivendosen
  CONSTRAINT no_overlapping_bookings EXCLUDE USING gist (
    room_id WITH =,
    daterange(check_in, check_out, '[)') WITH &&
  ) WHERE (status IN ('pending', 'confirmed'))
);
CREATE INDEX idx_bookings_listing_dates ON public.bookings(listing_id, check_in, check_out);
CREATE INDEX idx_bookings_guest ON public.bookings(guest_id);
ALTER TABLE public.bookings ENABLE ROW LEVEL SECURITY;
CREATE TRIGGER bookings_updated_at BEFORE UPDATE ON public.bookings
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE POLICY "Guests read own bookings" ON public.bookings
  FOR SELECT USING (guest_id = auth.uid());
CREATE POLICY "Hosts read bookings of own listings" ON public.bookings
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.listings l WHERE l.id = listing_id AND l.owner_id = auth.uid())
    OR public.has_role(auth.uid(), 'admin')
  );
CREATE POLICY "Guests create own bookings" ON public.bookings
  FOR INSERT WITH CHECK (guest_id = auth.uid() AND status = 'pending');
CREATE POLICY "Guests cancel own bookings" ON public.bookings
  FOR UPDATE USING (guest_id = auth.uid()) WITH CHECK (guest_id = auth.uid() AND status = 'cancelled');
CREATE POLICY "Hosts update bookings of own listings" ON public.bookings
  FOR UPDATE USING (
    EXISTS (SELECT 1 FROM public.listings l WHERE l.id = listing_id AND l.owner_id = auth.uid())
    OR public.has_role(auth.uid(), 'admin')
  );

-- ---------------------------------------------------------------------
-- 5. Pagesat (SIMULIM – pa procesues real; asnjë e dhënë reale karte)
-- ---------------------------------------------------------------------
CREATE TYPE public.payment_status AS ENUM ('pending', 'succeeded', 'failed', 'refunded');

CREATE TABLE public.payments (
  id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id     UUID NOT NULL REFERENCES public.bookings(id) ON DELETE CASCADE,
  amount         NUMERIC(10,2) NOT NULL CHECK (amount >= 0),
  currency       CHAR(3) NOT NULL DEFAULT 'EUR',
  method         TEXT NOT NULL DEFAULT 'card_simulated'
                 CHECK (method IN ('card_simulated', 'cash_on_arrival', 'bank_transfer_simulated')),
  status         public.payment_status NOT NULL DEFAULT 'pending',
  card_brand     TEXT,                               -- p.sh. 'visa' (nga numri provë)
  card_last4     CHAR(4),                            -- vetëm 4 shifrat e fundit; kurrë numri i plotë
  provider_ref   TEXT,                               -- ID e simuluar, p.sh. 'SIM-20261110-ab12cd'
  failure_reason TEXT,
  is_simulated   BOOLEAN NOT NULL DEFAULT true,
  created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at     TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_payments_booking ON public.payments(booking_id);
ALTER TABLE public.payments ENABLE ROW LEVEL SECURITY;
CREATE TRIGGER payments_updated_at BEFORE UPDATE ON public.payments
  FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

-- Klienti lexon vetëm; shkrimi bëhet nga edge function "simulate-payment" (service role)
CREATE POLICY "Guests read own payments" ON public.payments
  FOR SELECT USING (EXISTS (SELECT 1 FROM public.bookings b
                            WHERE b.id = booking_id AND b.guest_id = auth.uid()));
CREATE POLICY "Hosts and admins read payments" ON public.payments
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.bookings b JOIN public.listings l ON l.id = b.listing_id
            WHERE b.id = booking_id AND l.owner_id = auth.uid())
    OR public.has_role(auth.uid(), 'admin')
  );

-- ---------------------------------------------------------------------
-- 6. Rregullat e çmimit (sezon, fundjavë, festa, last-minute)
-- ---------------------------------------------------------------------
CREATE TABLE public.pricing_rules (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  listing_id UUID REFERENCES public.listings(id) ON DELETE CASCADE,  -- NULL = rregull global
  name       TEXT NOT NULL,
  kind       TEXT NOT NULL CHECK (kind IN ('season', 'weekend', 'holiday', 'last_minute', 'long_stay')),
  start_date DATE,
  end_date   DATE,
  multiplier NUMERIC(4,2) NOT NULL CHECK (multiplier > 0 AND multiplier <= 5),
  is_active  BOOLEAN NOT NULL DEFAULT true,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  CHECK (start_date IS NULL OR end_date IS NULL OR start_date <= end_date)
);
CREATE INDEX idx_pricing_rules_listing ON public.pricing_rules(listing_id);
ALTER TABLE public.pricing_rules ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Pricing rules are publicly readable" ON public.pricing_rules FOR SELECT USING (is_active);
CREATE POLICY "Hosts manage own pricing rules" ON public.pricing_rules
  FOR ALL USING (
    public.has_role(auth.uid(), 'admin')
    OR EXISTS (SELECT 1 FROM public.listings l WHERE l.id = listing_id AND l.owner_id = auth.uid())
  ) WITH CHECK (
    public.has_role(auth.uid(), 'admin')
    OR EXISTS (SELECT 1 FROM public.listings l WHERE l.id = listing_id AND l.owner_id = auth.uid())
  );

-- ---------------------------------------------------------------------
-- 7. Rekomandimet e çmimit nga AI
-- ---------------------------------------------------------------------
CREATE TYPE public.recommendation_status AS ENUM ('suggested', 'accepted', 'rejected');

CREATE TABLE public.price_recommendations (
  id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_id           UUID NOT NULL REFERENCES public.rooms(id) ON DELETE CASCADE,
  stay_date         DATE NOT NULL,
  current_price     NUMERIC(10,2) NOT NULL,
  recommended_price NUMERIC(10,2) NOT NULL CHECK (recommended_price >= 0),
  confidence        NUMERIC(3,2) CHECK (confidence BETWEEN 0 AND 1),
  factors           JSONB NOT NULL DEFAULT '{}',   -- p.sh. {"occupancy":0.82,"season":1.2,"weekend":1.1,"lead_days":4}
  explanation       TEXT,                          -- shpjegim në gjuhë natyrore (LLM)
  model_version     TEXT NOT NULL DEFAULT 'rules-v1',
  status            public.recommendation_status NOT NULL DEFAULT 'suggested',
  created_at        TIMESTAMPTZ NOT NULL DEFAULT now(),
  decided_at        TIMESTAMPTZ,
  UNIQUE (room_id, stay_date, model_version)
);
CREATE INDEX idx_price_reco_room_date ON public.price_recommendations(room_id, stay_date);
ALTER TABLE public.price_recommendations ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Hosts and admins read recommendations" ON public.price_recommendations
  FOR SELECT USING (
    public.has_role(auth.uid(), 'admin')
    OR EXISTS (SELECT 1 FROM public.rooms r JOIN public.listings l ON l.id = r.listing_id
               WHERE r.id = room_id AND l.owner_id = auth.uid())
  );
CREATE POLICY "Hosts and admins decide recommendations" ON public.price_recommendations
  FOR UPDATE USING (
    public.has_role(auth.uid(), 'admin')
    OR EXISTS (SELECT 1 FROM public.rooms r JOIN public.listings l ON l.id = r.listing_id
               WHERE r.id = room_id AND l.owner_id = auth.uid())
  );

-- ---------------------------------------------------------------------
-- 8. Chatbot AI: bisedat dhe mesazhet
-- ---------------------------------------------------------------------
CREATE TABLE public.chat_conversations (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id    UUID REFERENCES auth.users(id) ON DELETE SET NULL,   -- NULL = vizitor anonim
  session_id TEXT,                                                 -- identifikues i shfletuesit për anonimët
  listing_id UUID REFERENCES public.listings(id) ON DELETE SET NULL,
  language   TEXT NOT NULL DEFAULT 'sq',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_chat_conv_user ON public.chat_conversations(user_id);
ALTER TABLE public.chat_conversations ENABLE ROW LEVEL SECURITY;

CREATE TABLE public.chat_messages (
  id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  conversation_id UUID NOT NULL REFERENCES public.chat_conversations(id) ON DELETE CASCADE,
  role            TEXT NOT NULL CHECK (role IN ('user', 'assistant', 'tool')),
  content         TEXT NOT NULL,
  tool_name       TEXT,        -- p.sh. 'check_availability', 'create_booking', 'get_price_quote'
  tool_payload    JSONB,
  created_at      TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_chat_msg_conv ON public.chat_messages(conversation_id, created_at);
ALTER TABLE public.chat_messages ENABLE ROW LEVEL SECURITY;

-- Edge function "chat" shkruan me service role; përdoruesi i kyçur lexon bisedat e veta
CREATE POLICY "Users read own conversations" ON public.chat_conversations
  FOR SELECT USING (user_id = auth.uid() OR public.has_role(auth.uid(), 'admin'));
CREATE POLICY "Users read own messages" ON public.chat_messages
  FOR SELECT USING (
    EXISTS (SELECT 1 FROM public.chat_conversations c
            WHERE c.id = conversation_id
              AND (c.user_id = auth.uid() OR public.has_role(auth.uid(), 'admin')))
  );

-- ---------------------------------------------------------------------
-- 9. Vlerësimet
-- ---------------------------------------------------------------------
CREATE TABLE public.reviews (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  booking_id UUID NOT NULL UNIQUE REFERENCES public.bookings(id) ON DELETE CASCADE,
  listing_id UUID NOT NULL REFERENCES public.listings(id) ON DELETE CASCADE,
  guest_id   UUID REFERENCES auth.users(id) ON DELETE SET NULL,
  rating     INTEGER NOT NULL CHECK (rating BETWEEN 1 AND 5),
  comment    TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_reviews_listing ON public.reviews(listing_id);
ALTER TABLE public.reviews ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Reviews are publicly readable" ON public.reviews FOR SELECT USING (true);
CREATE POLICY "Guests review own completed bookings" ON public.reviews
  FOR INSERT WITH CHECK (
    guest_id = auth.uid()
    AND EXISTS (SELECT 1 FROM public.bookings b
                WHERE b.id = booking_id AND b.guest_id = auth.uid() AND b.status = 'completed')
  );

-- ---------------------------------------------------------------------
-- 10. Funksione ndihmëse (përdoren nga chatbot-i dhe widget-i i rezervimit)
-- ---------------------------------------------------------------------

-- Dhomat e lira për një prone në një periudhë
CREATE OR REPLACE FUNCTION public.check_availability(
  _listing_id UUID, _check_in DATE, _check_out DATE, _guests INTEGER DEFAULT 1
) RETURNS TABLE (room_id UUID, room_name TEXT, room_type TEXT, capacity INTEGER, base_price NUMERIC)
LANGUAGE sql STABLE AS $$
  SELECT r.id, r.name, r.room_type, r.capacity, r.base_price
  FROM public.rooms r
  WHERE r.listing_id = _listing_id
    AND r.is_active
    AND r.capacity >= _guests
    AND NOT EXISTS (
      SELECT 1 FROM public.bookings b
      WHERE b.room_id = r.id
        AND b.status IN ('pending', 'confirmed')
        AND daterange(b.check_in, b.check_out, '[)') && daterange(_check_in, _check_out, '[)')
    )
  ORDER BY r.base_price;
$$;

-- Çmimi për një natë = çmimi bazë × shumëzuesit e rregullave aktive, brenda [min_price, max_price]
CREATE OR REPLACE FUNCTION public.nightly_price(_room_id UUID, _night DATE)
RETURNS NUMERIC LANGUAGE plpgsql STABLE AS $$
DECLARE
  _room public.rooms%ROWTYPE;
  _mult NUMERIC := 1;
  _price NUMERIC;
BEGIN
  SELECT * INTO _room FROM public.rooms WHERE id = _room_id;
  IF NOT FOUND THEN RETURN NULL; END IF;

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

-- Çmimi total i qëndrimit (shuma e çmimeve ditore) + tarifa e shërbimit 12%
CREATE OR REPLACE FUNCTION public.quote_stay(_room_id UUID, _check_in DATE, _check_out DATE)
RETURNS TABLE (nights INTEGER, subtotal NUMERIC, service_fee NUMERIC, total NUMERIC)
LANGUAGE sql STABLE AS $$
  WITH s AS (
    SELECT COUNT(*)::INTEGER AS n,
           COALESCE(SUM(public.nightly_price(_room_id, d::date)), 0) AS sub
    FROM generate_series(_check_in, _check_out - 1, interval '1 day') AS d
  )
  SELECT n, sub, round(sub * 0.12, 2), sub + round(sub * 0.12, 2) FROM s;
$$;

-- Zënia (occupancy) e çdo prone për 30 ditët e ardhshme – hyrje për rekomandimin e çmimit
CREATE OR REPLACE VIEW public.listing_occupancy_30d AS
SELECT l.id AS listing_id,
       COUNT(DISTINCT r.id) AS rooms,
       COALESCE(SUM(
         LEAST(b.check_out, CURRENT_DATE + 30) - GREATEST(b.check_in, CURRENT_DATE)
       ) FILTER (WHERE b.status IN ('pending', 'confirmed')
                  AND b.check_in < CURRENT_DATE + 30 AND b.check_out > CURRENT_DATE), 0) AS booked_nights,
       CASE WHEN COUNT(DISTINCT r.id) = 0 THEN 0
            ELSE round(
              COALESCE(SUM(
                LEAST(b.check_out, CURRENT_DATE + 30) - GREATEST(b.check_in, CURRENT_DATE)
              ) FILTER (WHERE b.status IN ('pending', 'confirmed')
                         AND b.check_in < CURRENT_DATE + 30 AND b.check_out > CURRENT_DATE), 0)::numeric
              / (COUNT(DISTINCT r.id) * 30), 3)
       END AS occupancy_rate
FROM public.listings l
LEFT JOIN public.rooms r ON r.listing_id = l.id AND r.is_active
LEFT JOIN public.bookings b ON b.room_id = r.id
GROUP BY l.id;

-- ---------------------------------------------------------------------
-- 11. Seed: një dhomë për çdo prone ekzistuese + rregulla çmimi globale
-- ---------------------------------------------------------------------
INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price, min_price, max_price)
SELECT l.id,
       CASE WHEN l.type = 'Hotele' THEN 'Dhomë standarde' ELSE l.title END,
       CASE WHEN l.type = 'Hotele' THEN 'standard' ELSE 'entire_place' END,
       COALESCE(l.guests, 2),
       l.price,
       round(l.price * 0.7, 2),
       round(l.price * 1.8, 2)
FROM public.listings l
WHERE NOT EXISTS (SELECT 1 FROM public.rooms r WHERE r.listing_id = l.id);

-- Hotelet marrin edhe një dhomë deluxe dhe një suite (demonstron shumë dhoma për pronë)
INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price, min_price, max_price)
SELECT l.id, 'Dhomë deluxe', 'deluxe', 3, round(l.price * 1.3, 2), round(l.price * 0.9, 2), round(l.price * 2.2, 2)
FROM public.listings l WHERE l.type = 'Hotele'
  AND NOT EXISTS (SELECT 1 FROM public.rooms r WHERE r.listing_id = l.id AND r.room_type = 'deluxe');
INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price, min_price, max_price)
SELECT l.id, 'Suite', 'suite', 4, round(l.price * 2.0, 2), round(l.price * 1.4, 2), round(l.price * 3.2, 2)
FROM public.listings l WHERE l.type = 'Hotele'
  AND NOT EXISTS (SELECT 1 FROM public.rooms r WHERE r.listing_id = l.id AND r.room_type = 'suite');

INSERT INTO public.pricing_rules (listing_id, name, kind, start_date, end_date, multiplier) VALUES
  (NULL, 'Sezoni i lartë verë',        'season',  DATE '2027-06-15', DATE '2027-08-31', 1.25),
  (NULL, 'Sezoni i skive (dimër)',     'season',  DATE '2026-12-15', DATE '2027-02-28', 1.20),
  (NULL, 'Dita e Pavarësisë (17 Shk)', 'holiday', DATE '2027-02-15', DATE '2027-02-18', 1.30),
  (NULL, 'Fundjava',                   'weekend', NULL, NULL, 1.10),
  (NULL, 'Last-minute (0-3 ditë)',     'last_minute', NULL, NULL, 0.90);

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

-- ===== 20261208000000_launch_readiness.sql =====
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

-- ===== 20261208010000_api_grants.sql =====
-- Projektet e reja Supabase nuk u japin automatikisht rolet anon/authenticated të drejta mbi tabelat e krijuara me SQL.
-- Këto GRANT-e janë të nevojshme që API-ja (PostgREST) t'i shohë tabelat; RLS vendos se kush çka lexon ose ndryshon.
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT SELECT ON public.listings, public.rooms, public.pricing_rules, public.reviews, public.room_price_overrides TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.listings, public.rooms, public.pricing_rules, public.room_price_overrides TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.bookings TO authenticated;
GRANT SELECT ON public.payments, public.chat_conversations, public.chat_messages, public.price_recommendations TO authenticated;
GRANT UPDATE ON public.price_recommendations TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.profiles TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.user_roles TO authenticated;
GRANT SELECT, UPDATE ON public.business_profiles TO authenticated;
GRANT SELECT, INSERT ON public.reviews TO authenticated;

-- ===== 20261208020000_more_demo_listings.sql =====
-- 60 listime demonstruese shtesë (shënohen Demo; nuk pranojnë rezervime). Gjenerohen deterministikisht; titujt ekzistues nuk dyfishohen.
INSERT INTO public.listings (title, type, price, rating, location, distance, dates, images_url, description, host_name, guests, bedrooms, bathrooms, amenities, lat, lng, is_demo, status)
SELECT DISTINCT ON (title) title, type, price, rating, city || ', Kosovë', dist, dates, images, descr, host, guests, beds, GREATEST(1, beds), amen, lat, lng, true, 'approved'
FROM (
  SELECT g.n,
         t.names[1 + (g.n / 6) % array_length(t.names, 1)] || ' ' || c.city AS title,
         t.type, c.city, c.dist, t.descr,
         t.lo + abs(hashtext(g.n::text || 'p')) % (t.hi - t.lo + 1) AS price,
         round((4.4 + (abs(hashtext(g.n::text || 'r')) % 56) / 100.0)::numeric, 2) AS rating,
         (ARRAY['10-15 Janar','3-8 Shkurt','14-19 Mars','4-9 Prill','15-20 Maj','2-7 Qershor','20-25 Korrik','8-13 Gusht','1-6 Shtator','12-17 Tetor'])[1 + abs(hashtext(g.n::text || 'd')) % 10] AS dates,
         ARRAY(SELECT t.imgs[1 + (g.n + k) % array_length(t.imgs, 1)] FROM generate_series(0, 3) k) AS images,
         ARRAY(SELECT t.amen[1 + (g.n + k) % array_length(t.amen, 1)] FROM generate_series(0, 3) k) AS amen,
         (ARRAY['Arben K.','Besa M.','Dardan H.','Era S.','Flamur B.','Gentiana D.','Hana R.','Ilir T.','Jeta G.','Kreshnik L.','Lirije P.','Mentor V.','Nora A.','Orgesa Z.','Petrit C.'])[1 + abs(hashtext(g.n::text || 'h')) % 15] AS host,
         t.g1 + abs(hashtext(g.n::text || 'g')) % (t.g2 - t.g1 + 1) AS guests,
         CASE t.type WHEN 'Vila' THEN 3 + abs(hashtext(g.n::text || 'b')) % 3 WHEN 'Apartamente' THEN 1 + abs(hashtext(g.n::text || 'b')) % 2 WHEN 'Dizajn' THEN 1 + abs(hashtext(g.n::text || 'b')) % 2 ELSE 1 END AS beds,
         round((c.lat + ((abs(hashtext(g.n::text || 'x')) % 400) - 200) / 10000.0)::numeric, 4)::double precision AS lat,
         round((c.lng + ((abs(hashtext(g.n::text || 'y')) % 400) - 200) / 10000.0)::numeric, 4)::double precision AS lng
  FROM generate_series(1, 60) AS g(n)
  JOIN (VALUES
  ('Apartamente',35,85,2,5,ARRAY['Apartament Panorama','Apartament Dielli','Studio Qendra','Apartament Lumi','Apartament Rrugica'],'Apartament i pastër dhe i rregulluar mirë, afër kafeneve, dyqaneve dhe transportit.',ARRAY['https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800','https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=800','https://images.unsplash.com/photo-1560448204-e02f11c3d0e2?w=800','https://images.unsplash.com/photo-1484154218962-a197022b5858?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800'],ARRAY['Wi-Fi','Kuzhinë','Ajër i kondicionuar','Lavatriçe','Parking','Ballkon']),
  ('Hotele',55,140,2,3,ARRAY['Hotel Dardania','Hotel Park','Hotel Sharri','Hotel Iliria','Hotel Pashtriku'],'Hotel i qetë me staf mikpritës, dhoma të rehatshme dhe mëngjes të përgatitur me produkte vendase.',ARRAY['https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800','https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800','https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800','https://images.unsplash.com/photo-1445019980597-93fa8acb246c?w=800','https://images.unsplash.com/photo-1564501049412-61c2a3083791?w=800'],ARRAY['Wi-Fi','Mëngjes','Restorant','Parking','Recepsion 24h','Ajër i kondicionuar']),
  ('Vila',95,230,6,12,ARRAY['Vila Pyjet','Vila Mali','Vila Përroi','Vila Livadhi','Vila Bukuria'],'Vilë e gjerë për familje dhe grupe, me oborr privat dhe pamje nga natyra përreth.',ARRAY['https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=800','https://images.unsplash.com/photo-1523217582562-09d0def993a6?w=800','https://images.unsplash.com/photo-1505873242700-f289a29e1724?w=800','https://images.unsplash.com/photo-1516455590571-18256e5bb9ff?w=800','https://images.unsplash.com/photo-1416331108676-a22ccb276e35?w=800'],ARRAY['Oborr','Qebaptore','Wi-Fi','Parking','Kuzhinë','Zjarr','Pishinë']),
  ('Motele',28,55,2,3,ARRAY['Motel Rruga e Vjetër','Motel Kryqi','Motel Lumbardhi','Motel Fusha'],'Motel i thjeshtë dhe i pastër për qëndrime të shkurtra, me parkim falas pranë dhomës.',ARRAY['https://images.unsplash.com/photo-1455587734955-081b22074882?w=800','https://images.unsplash.com/photo-1611892440504-42a792e24d32?w=800','https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800','https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800'],ARRAY['Wi-Fi','Parking','Kafe falas','Ajër i kondicionuar']),
  ('Kamping',12,35,2,6,ARRAY['Kamping Bjeshka','Kamping Liqeni','Kamping Pylli','Kamping Syri i Kaltër'],'Hapësirë kampingu mes natyrës, me vend për zjarr dhe akses te shtigjet e ecjes.',ARRAY['https://images.unsplash.com/photo-1504280390367-361c6d9f38f4?w=800','https://images.unsplash.com/photo-1537225228614-56cc3556d7ed?w=800','https://images.unsplash.com/photo-1510672981848-a1c4f1cb5ccf?w=800','https://images.unsplash.com/photo-1526491109672-74740652b963?w=800'],ARRAY['Zjarr kamping','Tualete','Natyrë','Ujë i pijshëm','Parking']),
  ('Dizajn',70,160,2,4,ARRAY['Loft Industrial','Studio Minimal','Shtëpi Moderne','Penthouse Vista'],'Hapësirë e dizajnuar me kujdes, me ndriçim të bukur dhe detaje bashkëkohore.',ARRAY['https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=800','https://images.unsplash.com/photo-1554995207-c18c203602cb?w=800','https://images.unsplash.com/photo-1507089947368-19c1da9775ae?w=800','https://images.unsplash.com/photo-1493809842364-78817add7ffb?w=800'],ARRAY['Wi-Fi','Smart TV','Kuzhinë','Ajër i kondicionuar','Tarracë'])
  ) AS t(type, lo, hi, g1, g2, names, descr, imgs, amen) ON t.type = (ARRAY['Apartamente','Hotele','Vila','Motele','Kamping','Dizajn'])[1 + g.n % 6]
  JOIN (VALUES
  ('Prishtinë',42.6629,21.1655,'Në qendër'),
  ('Prizren',42.2139,20.7397,'85 km larg'),
  ('Pejë',42.6583,20.2889,'85 km larg'),
  ('Gjakovë',42.3803,20.4308,'90 km larg'),
  ('Mitrovicë',42.8914,20.866,'40 km larg'),
  ('Ferizaj',42.37,21.1553,'35 km larg'),
  ('Gjilan',42.4631,21.4694,'50 km larg'),
  ('Vushtrri',42.8231,20.9675,'30 km larg'),
  ('Rugovë',42.7167,20.15,'100 km larg'),
  ('Brezovicë',42.22,21.03,'75 km larg'),
  ('Shtërpcë',42.24,21.02,'70 km larg'),
  ('Podujevë',42.91,21.19,'30 km larg'),
  ('Deçan',42.54,20.29,'95 km larg'),
  ('Istog',42.78,20.49,'75 km larg'),
  ('Kaçanik',42.23,21.26,'50 km larg')
  ) AS c(city, lat, lng, dist) ON c.city = (ARRAY['Prishtinë','Prizren','Pejë','Gjakovë','Mitrovicë','Ferizaj','Gjilan','Vushtrri','Rugovë','Brezovicë','Shtërpcë','Podujevë','Deçan','Istog','Kaçanik'])[1 + (g.n * 7 + g.n / 6) % 15]
) s
WHERE NOT EXISTS (SELECT 1 FROM public.listings l WHERE l.title = s.title)
ORDER BY title, n;

INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price, min_price, max_price)
SELECT l.id, CASE WHEN l.type = 'Hotele' THEN 'Dhomë standarde' ELSE 'Njësi e plotë' END,
       CASE WHEN l.type = 'Hotele' THEN 'standard' ELSE 'entire_place' END,
       COALESCE(l.guests, 2), l.price, round(l.price * 0.7, 2), round(l.price * 1.8, 2)
FROM public.listings l WHERE NOT EXISTS (SELECT 1 FROM public.rooms r WHERE r.listing_id = l.id);
