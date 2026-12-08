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
