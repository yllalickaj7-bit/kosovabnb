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
