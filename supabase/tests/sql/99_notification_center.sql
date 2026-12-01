-- =============================================================================
-- Tikéo — Tests : centre de notifications (migration 7100)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email, created_at) values
  ('aaaaaaaa-7100-0000-0000-000000000001', 'centre-a@test.local', now()),
  ('aaaaaaaa-7100-0000-0000-000000000002', 'centre-b@test.local', now());

-- Messages déjà envoyés (titres en « Nc » pour ne lire que les nôtres).
insert into public.push_outbox (user_id, topic_condition, title, body, route, created_at, sent_at, tag) values
  ('aaaaaaaa-7100-0000-0000-000000000001', null, 'Nc perso A', 'Pour A', '/profil',
   now() - interval '1 hour', now(), null),
  ('aaaaaaaa-7100-0000-0000-000000000002', null, 'Nc perso B', 'Pour B', '/profil',
   now() - interval '1 hour', now(), null),
  (null, '''tikeo_users'' in topics', 'Nc annonce comptes', 'Annonce', '/',
   now() - interval '2 hours', now(), null),
  (null, '''tikeo_promoters'' in topics', 'Nc annonce promoteurs', 'Annonce', '/',
   now() - interval '2 hours', now(), null),
  (null, '''tikeo_visitors'' in topics', 'Nc annonce visiteurs', 'Annonce', '/',
   now() - interval '2 hours', now(), null),
  (null, '''tikeo_city_ouaga_nc'' in topics || ''tikeo_city_all'' in topics', 'Nc nouvel événement',
   'Concert', '/evenement/aaaaaaaa-7100-0000-0000-0000000000e1', now() - interval '3 hours', now(), null),
  -- Même événement : message personnel (abonné) puis modification par sujet,
  -- même tag : seul le plus récent reste.
  ('aaaaaaaa-7100-0000-0000-000000000001', null, 'Nc ancien du tag', 'Avant', '/portefeuille',
   now() - interval '5 hours', now(), 'evt-nc'),
  (null, '''tikeo_event_aaaaaaaa-7100-0000-0000-0000000000e1'' in topics', 'Nc récent du tag',
   'Après', '/portefeuille', now() - interval '4 hours', now(), 'evt-nc'),
  -- Trop ancien : 40 jours.
  ('aaaaaaaa-7100-0000-0000-000000000001', null, 'Nc trop ancien', 'Vieux', '/profil',
   now() - interval '40 days', now() - interval '40 days', null);

set role authenticated;
select test.login('aaaaaaaa-7100-0000-0000-000000000001');
select test.check('Compte A : personnel, annonce des comptes, ville, événement (tag dédoublé)',
  (select string_agg(title || ':' || personal::text, ',' order by created_at desc, id desc)
     from public.my_notifications(array['tikeo_city_ouaga_nc',
                                        'tikeo_event_aaaaaaaa-7100-0000-0000-0000000000e1',
                                        'tikeo_promoters', 'pas un sujet']) n
    where title like 'Nc %'),
  'Nc perso A:true,Nc annonce comptes:false,Nc nouvel événement:false,Nc récent du tag:false');
select test.check('Compte A : sujets d''événements non passés, rien de plus',
  (select string_agg(title, ',' order by created_at desc, id desc)
     from public.my_notifications() n where title like 'Nc %'),
  'Nc perso A,Nc annonce comptes,Nc ancien du tag');
select test.check('Limite',
  (select count(*)::text from public.my_notifications(p_limit => 1)), '1');
select test.login(null);
reset role;

set role anon;
select string_agg(title, ',' order by created_at desc, id desc) as anon_titles
  from public.my_notifications(array['tikeo_city_ouaga_nc']) n where title like 'Nc %' \gset
reset role;
select test.check('Visiteur : annonce des visiteurs et ville, rien de personnel',
  :'anon_titles', 'Nc annonce visiteurs,Nc nouvel événement');
