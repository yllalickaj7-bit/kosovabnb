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

-- ---------------------------------------------------------------------
-- Si bëhet administrator i parë (ekzekuto vetëm këtë, me emailin tënd):
--   INSERT INTO public.user_roles (user_id, role)
--   SELECT id, 'admin' FROM auth.users WHERE email = 'EMAILI_YT@shembull.com'
--   ON CONFLICT DO NOTHING;
-- ---------------------------------------------------------------------
