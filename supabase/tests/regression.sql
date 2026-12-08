-- Teste regresioni për logjikën e bazës (Java 7). Çdo test përdor ASSERT; dështimi ndalon me mesazh të qartë.
\set ON_ERROR_STOP on
\set QUIET on
CREATE TEMP TABLE ctx (k text PRIMARY KEY, v text);
GRANT ALL ON ctx TO PUBLIC;

DO $$
DECLARE
  _a uuid := gen_random_uuid(); _b uuid := gen_random_uuid(); _host uuid := gen_random_uuid();
  _l uuid; _room uuid; _room_small uuid; _bk uuid; _bk2 uuid; _n int; _msg text; _p numeric;
  _in date := CURRENT_DATE + 40; _out date := CURRENT_DATE + 43;
BEGIN
  INSERT INTO auth.users (id, raw_user_meta_data) VALUES (_a, '{}'), (_b, '{}'), (_host, '{}');
  SELECT id INTO _l FROM public.listings LIMIT 1;
  UPDATE public.listings SET owner_id = _host, is_demo = false, status = 'approved' WHERE id = _l;
  INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price, min_price, max_price)
    VALUES (_l, 'T1', 'standard', 4, 100, 70, 180) RETURNING id INTO _room;
  INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price)
    VALUES (_l, 'T2', 'standard', 1, 50) RETURNING id INTO _room_small;
  INSERT INTO ctx VALUES ('a', _a), ('b', _b), ('host', _host), ('l', _l), ('room', _room), ('small', _room_small);

  -- T1: përdorues i ri merr rol guest dhe profil automatikisht
  SELECT count(*) INTO _n FROM public.user_roles WHERE user_id = _a AND role = 'guest';
  ASSERT _n = 1, 'T1: roli guest mungon pas regjistrimit';

  -- T2: pa kyçje nuk rezervohet
  PERFORM set_config('app.uid', '', false);
  BEGIN PERFORM public.create_booking(_room, _in, _out, 2, 'X', 'x@x.com'); ASSERT false, 'T2: rezervim pa kyçje u pranua';
  EXCEPTION WHEN raise_exception THEN NULL; END;

  -- T3: rezervim i vlefshëm; totali = subtotal + tarifa
  PERFORM set_config('app.uid', _a::text, false);
  _bk := public.create_booking(_room, _in, _out, 2, 'Ana', 'ana@x.com');
  SELECT subtotal + service_fee INTO _p FROM public.bookings WHERE id = _bk;
  ASSERT _p = (SELECT total_price FROM public.bookings WHERE id = _bk), 'T3: total_price nuk përputhet';
  ASSERT (SELECT status FROM public.bookings WHERE id = _bk) = 'pending', 'T3: statusi fillestar duhet pending';

  -- T4: mbivendosja e datave refuzohet (edhe pjesërisht)
  PERFORM set_config('app.uid', _b::text, false);
  BEGIN PERFORM public.create_booking(_room, _in + 1, _out + 2, 2, 'Beni', 'b@x.com'); ASSERT false, 'T4: mbivendosja u pranua';
  EXCEPTION WHEN raise_exception THEN GET STACKED DIAGNOSTICS _msg = MESSAGE_TEXT; ASSERT _msg LIKE '%nuk është e lirë%', 'T4: mesazh i papritur: ' || _msg; END;

  -- T5: back-to-back lejohet (check-out = check-in i tjetrit)
  _bk2 := public.create_booking(_room, _out, _out + 2, 2, 'Beni', 'b@x.com');
  ASSERT _bk2 IS NOT NULL, 'T5: back-to-back u refuzua';

  -- T6: kapaciteti, datat e së kaluarës, qëndrimi > 30 net, mysafirë 0
  BEGIN PERFORM public.create_booking(_room_small, _in, _out, 2, 'B', 'b@x.com'); ASSERT false, 'T6a'; EXCEPTION WHEN raise_exception THEN NULL; END;
  BEGIN PERFORM public.create_booking(_room, CURRENT_DATE - 1, CURRENT_DATE + 1, 1, 'B', 'b@x.com'); ASSERT false, 'T6b'; EXCEPTION WHEN raise_exception THEN NULL; END;
  BEGIN PERFORM public.create_booking(_room, _in + 100, _in + 140, 1, 'B', 'b@x.com'); ASSERT false, 'T6c'; EXCEPTION WHEN raise_exception THEN NULL; END;
  BEGIN PERFORM public.create_booking(_room, _in + 100, _in + 102, 0, 'B', 'b@x.com'); ASSERT false, 'T6d'; EXCEPTION WHEN raise_exception THEN NULL; END;

  -- T7: check_availability sheh rezervimet e të tjerëve (SECURITY DEFINER), pra dhoma e zënë nuk shfaqet
  SELECT count(*) INTO _n FROM public.check_availability(_l, _in, _out, 1) WHERE room_id = _room;
  ASSERT _n = 0, 'T7: dhoma e zënë del e lirë';
  SELECT count(*) INTO _n FROM public.check_availability(_l, _in + 60, _in + 62, 1) WHERE room_id = _room;
  ASSERT _n = 1, 'T7: dhoma e lirë nuk del';

  -- T8: çmimi respekton min/max me rregulla ekstreme
  INSERT INTO public.pricing_rules (listing_id, name, kind, start_date, end_date, multiplier)
    VALUES (_l, 'x5', 'season', _in + 200, _in + 210, 5.00);
  _p := public.nightly_price(_room, _in + 205);
  ASSERT _p <= 180 AND _p >= 70, 'T8: çmimi jashtë kufijve: ' || _p;
END $$;

-- T9–T12: pagesat (si përdoruesi a)
DO $$
DECLARE _a uuid := (SELECT v::uuid FROM ctx WHERE k='a'); _room uuid := (SELECT v::uuid FROM ctx WHERE k='room');
  _bk uuid; _r record; _n int; _in date := CURRENT_DATE + 80;
BEGIN
  PERFORM set_config('app.uid', _a::text, false);
  -- refuzim
  _bk := public.create_booking(_room, _in, _in + 2, 2, 'Ana', 'ana@x.com');
  SELECT * INTO _r FROM public.simulate_payment(_bk, '4000 0000 0000 0002', '12/30');
  ASSERT _r.status = 'failed', 'T9: karta e refuzuar duhej të dështonte, u kthye ' || _r.status;
  ASSERT (SELECT status FROM public.bookings WHERE id = _bk) = 'pending', 'T9: rezervimi duhet të mbetet pending';
  -- fonde të pamjaftueshme
  SELECT * INTO _r FROM public.simulate_payment(_bk, '4000 0000 0000 9995', '12/30');
  ASSERT _r.status = 'failed', 'T10: fonde të pamjaftueshme';
  -- skaduar
  SELECT * INTO _r FROM public.simulate_payment(_bk, '4242 4242 4242 4242', '01/20');
  ASSERT _r.status = 'failed', 'T10b: kartë e skaduar duhej të dështonte';
  -- sukses
  SELECT * INTO _r FROM public.simulate_payment(_bk, '4242 4242 4242 4242', '12/30');
  ASSERT _r.status = 'succeeded', 'T11: pagesa duhej të kalonte';
  ASSERT (SELECT status FROM public.bookings WHERE id = _bk) = 'confirmed', 'T11: rezervimi duhej të konfirmohet';
  -- asnjëherë numri i plotë
  SELECT count(*) INTO _n FROM public.payments WHERE booking_id = _bk AND card_last4 = '4242' AND is_simulated;
  ASSERT _n >= 1, 'T12: card_last4/is_simulated mungon';
  ASSERT NOT EXISTS (SELECT 1 FROM public.payments p WHERE to_jsonb(p)::text LIKE '%4242424242424242%' OR to_jsonb(p)::text LIKE '%4242 4242%'), 'T12: numri i plotë i kartës u ruajt!';
  -- pagesë e dytë mbi rezervim të konfirmuar
  BEGIN PERFORM * FROM public.simulate_payment(_bk, '4242 4242 4242 4242', '12/30'); ASSERT false, 'T12b: pagesë e dyfishtë u pranua';
  EXCEPTION WHEN raise_exception THEN NULL; END;
END $$;

-- T13: përdoruesi tjetër nuk paguan rezervimin e dikujt
DO $$
DECLARE _a uuid := (SELECT v::uuid FROM ctx WHERE k='a'); _b uuid := (SELECT v::uuid FROM ctx WHERE k='b');
  _room uuid := (SELECT v::uuid FROM ctx WHERE k='room'); _bk uuid;
BEGIN
  PERFORM set_config('app.uid', _a::text, false);
  _bk := public.create_booking(_room, CURRENT_DATE + 120, CURRENT_DATE + 122, 2, 'Ana', 'ana@x.com');
  PERFORM set_config('app.uid', _b::text, false);
  BEGIN PERFORM * FROM public.simulate_payment(_bk, '4242 4242 4242 4242', '12/30'); ASSERT false, 'T13: pagesë nga përdorues i huaj u pranua';
  EXCEPTION WHEN raise_exception THEN NULL; END;
END $$;

-- T14: RLS: përdoruesi b nuk i sheh rezervimet e a-së; hosti i sheh ato të pronës së vet
DO $$
DECLARE _a uuid := (SELECT v::uuid FROM ctx WHERE k='a'); _b uuid := (SELECT v::uuid FROM ctx WHERE k='b'); _h uuid := (SELECT v::uuid FROM ctx WHERE k='host'); _n int;
BEGIN
  SET LOCAL ROLE authenticated;
  PERFORM set_config('app.uid', _b::text, true);
  SELECT count(*) INTO _n FROM public.bookings WHERE guest_id = _a;
  ASSERT _n = 0, 'T14: b sheh rezervimet e a: ' || _n;
  PERFORM set_config('app.uid', _h::text, true);
  SELECT count(*) INTO _n FROM public.bookings;
  ASSERT _n >= 3, 'T14: hosti nuk i sheh rezervimet e pronës së vet: ' || _n;
  PERFORM set_config('app.uid', _a::text, true);
  BEGIN INSERT INTO public.payments (booking_id, amount, status, is_simulated) SELECT id, 1, 'succeeded', true FROM public.bookings LIMIT 1;
    ASSERT false, 'T14: klienti shkroi direkt te payments';
  EXCEPTION WHEN insufficient_privilege OR check_violation THEN NULL; END;
  RESET ROLE;
END $$;

-- T15: rekomandimet e çmimit dhe vendimi
DO $$
DECLARE _h uuid := (SELECT v::uuid FROM ctx WHERE k='host'); _a uuid := (SELECT v::uuid FROM ctx WHERE k='a');
  _l uuid := (SELECT v::uuid FROM ctx WHERE k='l'); _n int; _id uuid; _room uuid := (SELECT v::uuid FROM ctx WHERE k='room'); _p numeric; _d date;
BEGIN
  PERFORM set_config('app.uid', _a::text, false);
  BEGIN PERFORM public.generate_price_recommendations(_l, 14); ASSERT false, 'T15a: jo-host gjeneroi rekomandime';
  EXCEPTION WHEN raise_exception OR insufficient_privilege THEN NULL; END;
  PERFORM set_config('app.uid', _h::text, false);
  _n := public.generate_price_recommendations(_l, 14);
  ASSERT _n > 0, 'T15b: asnjë rekomandim u krijua';
  ASSERT NOT EXISTS (SELECT 1 FROM public.price_recommendations pr JOIN public.rooms r ON r.id = pr.room_id
                     WHERE pr.recommended_price < coalesce(r.min_price, 0) OR pr.recommended_price > coalesce(r.max_price, 1e9)),
         'T15c: rekomandim jashtë kufijve min/max';
  SELECT id, stay_date, room_id, recommended_price INTO _id, _d, _room, _p FROM public.price_recommendations WHERE status = 'suggested' LIMIT 1;
  PERFORM public.decide_price_recommendation(_id, true);
  ASSERT (SELECT status FROM public.price_recommendations WHERE id = _id) = 'accepted', 'T15d: statusi nuk u bë accepted';
  ASSERT public.nightly_price(_room, _d) = _p, 'T15e: çmimi i pranuar nuk zbatohet te nightly_price';
END $$;

-- T16: llogari biznesi dhe funksionet e adminit
DO $$
DECLARE _a uuid := (SELECT v::uuid FROM ctx WHERE k='a'); _adm uuid := gen_random_uuid(); _j jsonb; _n int;
BEGIN
  INSERT INTO auth.users (id) VALUES (_adm);
  INSERT INTO public.user_roles (user_id, role) VALUES (_adm, 'admin') ON CONFLICT DO NOTHING;
  -- pa kyçje nuk regjistrohet biznes
  PERFORM set_config('app.uid', '', false);
  BEGIN PERFORM public.register_business('Hotel Test'); ASSERT false, 'T16a: regjistrim pa kyçje';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  -- emër shumë i shkurtër refuzohet
  PERFORM set_config('app.uid', _a::text, false);
  BEGIN PERFORM public.register_business('x'); ASSERT false, 'T16b: emër i shkurtër pranua';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  -- regjistrimi jep host, kurrë admin
  PERFORM public.register_business('Vila Test', '+38344111222', 'Prizren', 'Vila', 'përshkrim');
  ASSERT public.has_role(_a, 'host'), 'T16c: roli host nuk u dha';
  ASSERT NOT public.has_role(_a, 'admin'), 'T16d: biznesi mori rol admin';
  -- jo-admini nuk i përdor funksionet e adminit
  BEGIN PERFORM public.admin_overview(); ASSERT false, 'T16e: jo-admin lexoi statistikat';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  BEGIN PERFORM public.admin_list_users(); ASSERT false, 'T16f: jo-admin lexoi përdoruesit';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  BEGIN PERFORM public.admin_set_role(_a, 'admin', true); ASSERT false, 'T16g: jo-admin e bëri veten admin';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  -- admini punon
  PERFORM set_config('app.uid', _adm::text, false);
  _j := public.admin_overview()::jsonb;
  ASSERT (_j->>'listings')::int > 0 AND (_j->>'users')::int >= 2, 'T16h: statistika të pasakta';
  SELECT count(*) INTO _n FROM public.admin_list_users();
  ASSERT _n >= 2, 'T16i: lista e përdoruesve bosh';
  PERFORM public.admin_set_role(_a, 'host', false);
  ASSERT NOT public.has_role(_a, 'host'), 'T16j: roli host nuk u hoq';
  BEGIN PERFORM public.admin_set_role(_adm, 'admin', false); ASSERT false, 'T16k: admini ia hoqi vetes rolin';
  EXCEPTION WHEN raise_exception THEN NULL; END;
END $$;

-- Grupi 17: gatishmëria për lansim (demo, miratim, pagesë në mbërritje, njoftim)
DO $$
DECLARE
  _g uuid := gen_random_uuid(); _h uuid := gen_random_uuid(); _adm uuid := gen_random_uuid();
  _demo uuid; _real uuid; _room_d uuid; _room_r uuid; _bk uuid; _j json; _st text; _in date := CURRENT_DATE + 100;
BEGIN
  INSERT INTO auth.users (id, raw_user_meta_data) VALUES (_g, '{}'), (_h, '{}'), (_adm, '{}');
  INSERT INTO public.user_roles (user_id, role) VALUES (_h, 'host'), (_adm, 'admin');
  SELECT l.id INTO _demo FROM public.listings l WHERE l.is_demo LIMIT 1;
  ASSERT _demo IS NOT NULL, 'T17a: nuk ka listime demo';
  SELECT id INTO _room_d FROM public.rooms WHERE listing_id = _demo LIMIT 1;
  -- T17b: demo nuk rezervohet
  PERFORM set_config('app.uid', _g::text, false);
  BEGIN PERFORM public.create_booking(_room_d, _in, _in + 2, 1, 'G', 'g@x.com'); ASSERT false, 'T17b: listimi demo u rezervua';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  -- T17c: pronari krijon listim: gjithmonë pending, jo demo, edhe nëse përpiqet ta miratojë vetë
  PERFORM set_config('app.uid', _h::text, false);
  INSERT INTO public.listings (title, type, price, location, owner_id, status, is_demo)
    VALUES ('Prona ime', 'Apartamente', 50, 'Prizren, Kosovë', _h, 'approved', true) RETURNING id INTO _real;
  SELECT status INTO _st FROM public.listings WHERE id = _real;
  ASSERT _st = 'pending' AND NOT (SELECT is_demo FROM public.listings WHERE id = _real), 'T17c: pronari e miratoi vetë listimin';
  UPDATE public.listings SET status = 'approved' WHERE id = _real;
  ASSERT (SELECT status FROM public.listings WHERE id = _real) = 'pending', 'T17c2: update i statusit nga pronari kaloi';
  INSERT INTO public.rooms (listing_id, name, room_type, capacity, base_price) VALUES (_real, 'D1', 'standard', 2, 50) RETURNING id INTO _room_r;
  -- T17d: listimi në pritje nuk rezervohet dhe nuk është publik
  PERFORM set_config('app.uid', _g::text, false);
  BEGIN PERFORM public.create_booking(_room_r, _in, _in + 2, 1, 'G', 'g@x.com'); ASSERT false, 'T17d: listimi në pritje u rezervua';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  -- T17e: admini e miraton; tani rezervohet
  PERFORM set_config('app.uid', _adm::text, false);
  UPDATE public.listings SET status = 'approved' WHERE id = _real;
  PERFORM set_config('app.uid', _g::text, false);
  _bk := public.create_booking(_room_r, _in, _in + 2, 1, 'Gent', 'g@x.com');
  -- T17f: pagesa në mbërritje konfirmon dhe krijon pagesë të pambledhur
  PERFORM public.confirm_pay_on_arrival(_bk);
  ASSERT (SELECT status FROM public.bookings WHERE id = _bk) = 'confirmed', 'T17f: nuk u konfirmua';
  ASSERT (SELECT method || status::text FROM public.payments WHERE booking_id = _bk) = 'cash_on_arrivalpending', 'T17f: pagesa e gabuar';
  BEGIN PERFORM public.confirm_pay_on_arrival(_bk); ASSERT false, 'T17f2: konfirmim i dyfishtë';
  EXCEPTION WHEN raise_exception THEN NULL; END;
  -- T17g: njoftimi merret vetëm një herë dhe vetëm nga mysafiri
  PERFORM set_config('app.uid', _h::text, false);
  ASSERT public.claim_booking_notice(_bk) IS NULL, 'T17g: pronari mori njoftimin e mysafirit';
  PERFORM set_config('app.uid', _g::text, false);
  _j := public.claim_booking_notice(_bk);
  ASSERT _j IS NOT NULL AND _j->>'listing_title' = 'Prona ime', 'T17g: njoftimi mungon';
  ASSERT public.claim_booking_notice(_bk) IS NULL, 'T17g2: njoftimi u dha dy herë';
  PERFORM public.release_booking_notice(_bk);
  ASSERT public.claim_booking_notice(_bk) IS NOT NULL, 'T17h: release nuk e ktheu njoftimin';
END $$;

\echo 'TESTET SQL: 17 grupe kontrollesh, të gjitha kaluan'
