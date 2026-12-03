-- =============================================================================
-- Tikéo — Tests : badges d'accès, base (migration 7200, ADR 0062)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email) values
  ('aaaaaaaa-7200-0000-0000-000000000001', 'promoteur-badges@test.local'),
  ('aaaaaaaa-7200-0000-0000-000000000002', 'controleur-badges@test.local'),
  ('aaaaaaaa-7200-0000-0000-000000000003', 'autre-structure-badges@test.local'),
  ('aaaaaaaa-7200-0000-0000-000000000004', 'controleur-libre-badges@test.local');

set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select (public.create_organization('Studio Badges Kpz')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Festival Badges Kpz', now() + interval '1 day',
                            now() + interval '4 days')).id as ev \gset
select (public.create_event(:'org', 'Forum Badges Kpz', now() + interval '1 day',
                            now() + interval '4 days')).id as ev2 \gset
select (public.create_checkpoint(:'ev', 'Entrée artistes')).id as cp \gset
select (public.create_checkpoint(:'ev', 'Entrée presse')).id as cp_b \gset
select (public.create_checkpoint(:'ev2', 'Entrée')).id as cp2 \gset
select public.create_ticket_category(:'ev2', 'Standard') \gset ignored_
select (public.create_ticket_category(:'ev', 'Standard')).id as tcat \gset
select test.complete_event(:'ev') \gset ignored_
select test.complete_event(:'ev2') \gset ignored_
select test.login('aaaaaaaa-7200-0000-0000-000000000003');
select (public.create_organization('Autre Badges Kpz')::jsonb)->>'id' as org_b \gset
select (public.create_event(:'org_b', 'Soirée Badges Kpz', now() + interval '1 day',
                            now() + interval '4 days')).id as ev_b \gset

-- Événement du test : d'hier à après-demain (fuseau de l'événement).
reset role;
update public.events set starts_at = now() - interval '1 day', ends_at = now() + interval '2 days'
 where id in (:'ev', :'ev2');
select (now() at time zone timezone)::date as today,
       (now() at time zone timezone)::date - 1 as yesterday,
       (now() at time zone timezone)::date + 1 as tomorrow,
       (now() at time zone timezone)::date + 2 as last_day
  from public.events where id = :'ev' \gset
insert into public.organization_members (organization_id, user_id, role) values
  (:'org', 'aaaaaaaa-7200-0000-0000-000000000002', 'controller'),
  (:'org', 'aaaaaaaa-7200-0000-0000-000000000004', 'controller');
insert into public.event_assignments (event_id, user_id, checkpoint_id) values
  (:'ev', 'aaaaaaaa-7200-0000-0000-000000000002', null),
  (:'ev2', 'aaaaaaaa-7200-0000-0000-000000000002', null);

-- Catégories -------------------------------------------------------------------
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select (public.create_badge_category(:'ev', '  Staff ', '#006b5b')).id as staff \gset
select (public.create_badge_category(:'ev', 'Presse', '#1F4FB8', true)).id as presse \gset
select (public.create_badge_category(:'ev', 'Artiste', '#5B21B6', false, :'tomorrow'::date,
                                     :'last_day'::date)).id as artiste \gset
select (public.create_badge_category(:'ev', 'Vide', '#8A5A00')).id as vide \gset
select test.check('Catégories : nom nettoyé, couleur en capitales, validité par défaut',
  (select string_agg((c->>'name') || ':' || (c->>'color') || ':' || (c->>'photo_required') || ':'
                     || coalesce(c->>'valid_from', '-'), ',' order by c->>'name')
     from jsonb_array_elements((public.event_badge_setup(:'ev'))->'categories') c),
  'Artiste:#5B21B6:false:' || :'tomorrow' || ',Presse:#1F4FB8:true:-,Staff:#006B5B:false:-,'
  || 'Vide:#8A5A00:false:-');
select test.expect_error('Catégorie : même nom (casse ignorée) refusé',
  format('select public.create_badge_category(%L, %L, %L)', :'ev', 'staff', '#000000'),
  'badge_category_exists');
select test.expect_error('Catégorie : couleur invalide refusée',
  format('select public.create_badge_category(%L, %L, %L)', :'ev', 'Sécurité', 'rouge'),
  'badge_category_color_invalid');
select test.expect_error('Catégorie : validité hors de l''événement refusée',
  format('select public.create_badge_category(%L, %L, %L, false, %L::date)', :'ev', 'Sécurité',
         '#B02A37', (:'yesterday'::date - 1)::text),
  'badge_period_invalid');
select test.check('Catégorie : renommée',
  (public.update_badge_category(:'vide', 'Prestataire', '#8a5a00', false)).name, 'Prestataire');

select test.login('aaaaaaaa-7200-0000-0000-000000000002');
select test.expect_error('Catégorie : réservée aux gestionnaires (contrôleur refusé)',
  format('select public.create_badge_category(%L, %L, %L)', :'ev', 'Sécurité', '#B02A37'),
  'event_not_found');
select test.login('aaaaaaaa-7200-0000-0000-000000000003');
select test.expect_error('Catégorie : autre structure refusée',
  format('select public.create_badge_category(%L, %L, %L)', :'ev', 'Sécurité', '#B02A37'),
  'event_not_found');

-- Design et informations affichées ---------------------------------------------
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.check('Réglages par défaut : design 01, informations par défaut',
  (select (s->'design')::text || '|' || (s->'fields'->>'personal_notice') || '|'
          || (s->'fields'->>'seal') || '|' || jsonb_array_length(s->'categories')
     from public.event_badge_setup(:'ev') s),
  '{"kind": "builtin", "design": 1}|false|true|4');
select test.expect_error('Design : numéro 14 inconnu',
  format('select public.set_badge_design(%L, null, %L, null)', :'ev', '{"kind": "builtin", "design": 14}'),
  'badge_design_invalid');
select test.expect_error('Informations : le nom n''est pas réglable',
  format('select public.set_badge_design(%L, null, null, %L)', :'ev', '{"name": false}'),
  'badge_fields_invalid');
select test.check('Design 05 et sceau masqué enregistrés pour l''événement',
  (select (s->'design'->>'design') || '|' || (s->'fields'->>'seal') || '|' || (s->'fields'->>'photo')
     from public.set_badge_design(:'ev', null, '{"kind": "builtin", "design": 5}',
                                  '{"seal": false}') s),
  '5|false|true');
select test.check('Design 11 pour la catégorie Artiste, le reste hérite',
  (select string_agg(c->>'name' || ':' || coalesce(c->'design'->>'design', '-'), ','
                     order by c->>'name')
     from jsonb_array_elements((public.set_badge_design(:'ev', :'artiste',
            '{"kind": "builtin", "design": 11}', null))->'categories') c),
  'Artiste:11,Presse:-,Prestataire:-,Staff:-');

-- Design importé : image déposée dans le dossier de la structure.
reset role;
insert into storage.objects (bucket_id, name) values
  ('badge-designs', :'org' || '/design-a6-test.png'),
  ('badge-designs', :'org' || '/design-cr80-test.png'),
  ('badge-designs', :'org_b' || '/design-autre-test.png');
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select set_config('test.design', json_build_object(
  'kind', 'custom', 'auto_band', true,
  'a6', json_build_object('image_path', :'org' || '/design-a6-test.png',
                          'image_width', 1240, 'image_height', 1748,
                          'elements', json_build_object(
                            'name', json_build_object('x', 0.1, 'y', 0.5, 'w', 0.8, 'h', 0.06,
                                                      'color', 'white', 'align', 'center'),
                            'photo', json_build_object('x', 0.3, 'y', 0.15, 'w', 0.4, 'h', 0.28,
                                                       'shape', 'round'),
                            'qr', json_build_object('x', 0.6, 'y', 0.7, 'w', 0.3))),
  'cr80', json_build_object('image_path', :'org' || '/design-cr80-test.png',
                            'image_width', 638, 'image_height', 1011,
                            'elements', json_build_object(
                              'name', json_build_object('x', 0.05, 'y', 0.05, 'w', 0.9, 'h', 0.08),
                              'qr', json_build_object('x', 0.2, 'y', 0.5, 'w', 0.6))))::text,
  false) \gset ignored_
select test.check('Design importé : A6 et carte enregistrés, réglages normalisés',
  (select (s->'design'->>'kind') || '|' || (s->'design'->'a6'->'elements'->'name'->>'color') || '|'
          || (s->'design'->'a6'->'elements'->'photo'->>'shape') || '|'
          || ((s->'design'->'a6'->'elements'->'qr') ? 'h')::text || '|'
          || (s->'design'->'cr80'->'elements'->'name'->>'align')
     from public.set_badge_design(:'ev', null, current_setting('test.design')::jsonb, null) s),
  'custom|white|round|false|center');
select test.expect_error('Design importé : QR de moins de 3 cm refusé',
  format('select public.set_badge_design(%L, null, %L, null)', :'ev',
         jsonb_set(current_setting('test.design')::jsonb, '{a6,elements,qr,w}', '0.2')),
  'badge_design_qr_too_small');
select test.expect_error('Design importé : format carré refusé',
  format('select public.set_badge_design(%L, null, %L, null)', :'ev',
         jsonb_set(current_setting('test.design')::jsonb, '{a6,image_height}', '1240')),
  'badge_design_format');
select test.expect_error('Design importé : image trop petite refusée',
  format('select public.set_badge_design(%L, null, %L, null)', :'ev',
         jsonb_set(jsonb_set(current_setting('test.design')::jsonb, '{a6,image_width}', '400'),
                   '{a6,image_height}', '564')),
  'badge_design_resolution');
select test.expect_error('Design importé : image d''une autre structure refusée',
  format('select public.set_badge_design(%L, null, %L, null)', :'ev',
         jsonb_set(current_setting('test.design')::jsonb, '{a6,image_path}',
                   to_jsonb(:'org_b' || '/design-autre-test.png'))),
  'badge_design_image_invalid');
select test.expect_error('Design importé : nom obligatoire sur le badge',
  format('select public.set_badge_design(%L, null, %L, null)', :'ev',
         current_setting('test.design')::jsonb #- '{a6,elements,name}'),
  'badge_design_invalid');
select test.expect_error('Design importé : élément qui dépasse refusé',
  format('select public.set_badge_design(%L, null, %L, null)', :'ev',
         jsonb_set(current_setting('test.design')::jsonb, '{a6,elements,qr,x}', '0.8')),
  'badge_design_invalid');

-- Options de pack : design importé indisponible, 6 badges au plus.
reset role;
insert into public.billing_pack_options (pack_id, option_key, included, state)
select id, 'badge_custom_design', null, 'unavailable' from public.billing_packs where code = 'decouverte';
insert into public.billing_pack_options (pack_id, option_key, included, state)
select id, 'access_badges', 6, null from public.billing_packs where code = 'decouverte';
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.expect_error('Pack : design importé indisponible',
  format('select public.set_badge_design(%L, %L, %L, null)', :'ev', :'staff',
         current_setting('test.design')),
  'billing_option_badge_custom_design');
select test.check('Réglages : quota du pack et design importé lus',
  (select (s->'quota'->>'limit') || '|' || (s->'quota'->>'used') || '|' || (s->>'custom_design')
     from public.event_badge_setup(:'ev') s),
  '6|0|false');

-- Badges -----------------------------------------------------------------------
reset role;
insert into storage.objects (bucket_id, name) values
  ('badge-photos', :'org' || '/' || :'ev' || '/photo-awa-test.jpg'),
  ('badge-photos', :'org' || '/' || :'ev' || '/photo-ibra-test.jpg');
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
create temporary table badges_made (label text primary key, id uuid, number integer, ref text);
grant all on badges_made to authenticated;
insert into badges_made
select (array['awa', 'ibra', 'kader'])[row_number() over ()], badge_id, badge_number, public_reference
  from public.create_access_badges(:'ev', jsonb_build_array(
    jsonb_build_object('category_id', :'staff', 'holder_name', ' Awa  Ouédraogo ',
                       'job_title', 'Régie', 'phone', '70 11 22 33',
                       'photo_path', :'org' || '/' || :'ev' || '/photo-awa-test.jpg'),
    jsonb_build_object('category_id', :'staff', 'holder_name', 'Ibrahim Kaboré',
                       'company', 'Sono Plus', 'valid_until', :'today'),
    jsonb_build_object('category_id', :'presse', 'holder_name', 'Abdoul Kader Sawadogo',
                       'company', 'Radio Kpz')));
insert into badges_made
select 'artiste', badge_id, badge_number, public_reference
  from public.create_access_badges(:'ev', jsonb_build_array(
    jsonb_build_object('category_id', :'artiste', 'holder_name', 'Fatou Diallo')));
select test.check('Création : numéros 1 à 4, références TB-',
  (select string_agg(number || ':' || (ref ~ '^TB-[2-9A-HJ-NP-Z]{4}-[2-9A-HJ-NP-Z]{4}$')::text, ','
                     order by number) from badges_made),
  '1:true,2:true,3:true,4:true');
select id as b_awa from badges_made where label = 'awa' \gset
select id as b_ibra from badges_made where label = 'ibra' \gset
select id as b_kader from badges_made where label = 'kader' \gset
select id as b_artiste from badges_made where label = 'artiste' \gset
select test.check('Création : textes nettoyés, téléphone international, validités',
  (select string_agg(holder_name || '|' || coalesce(holder_phone, '-') || '|'
                     || coalesce(valid_from::text, '-') || '|' || coalesce(valid_until::text, '-'),
                     ',' order by badge_number)
     from public.event_access_badges(:'ev')),
  'Awa Ouédraogo|+22670112233|-|-,Ibrahim Kaboré|-|-|' || :'today' || ',Abdoul Kader Sawadogo|-|-|-,'
  || 'Fatou Diallo|-|' || :'tomorrow' || '|' || :'last_day');
reset role;
select test.check('Création : un secret par badge, aucun jeton en clair',
  (select count(*)::text from private.badge_secrets s
     join public.access_badges b on b.id = s.badge_id where b.event_id = :'ev'), '4');
select test.check('Création : aucun badge ne compte dans les tickets',
  (select count(*)::text from public.tickets where event_id = :'ev'), '0');
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.expect_error('Création : ligne fautive signalée dans un lot',
  format('select public.create_access_badges(%L, %L)', :'ev',
         jsonb_build_array(jsonb_build_object('category_id', :'staff', 'holder_name', 'A B'),
                           jsonb_build_object('category_id', :'staff', 'holder_name', 'C D',
                                              'phone', '12'))),
  'holder_phone_invalid', 'Ligne 2 : numéro de téléphone invalide.');
select test.expect_error('Création : catégorie d''un autre événement refusée',
  format('select public.create_access_badges(%L, %L)', :'ev2',
         jsonb_build_array(jsonb_build_object('category_id', :'staff', 'holder_name', 'A B'))),
  'badge_category_not_found');
select test.expect_error('Création : validité hors de l''événement refusée',
  format('select public.create_access_badges(%L, %L)', :'ev',
         jsonb_build_array(jsonb_build_object('category_id', :'staff', 'holder_name', 'A B',
                                              'valid_until', (:'last_day'::date + 1)::text))),
  'badge_period_invalid');
select test.expect_error('Création : photo non déposée refusée',
  format('select public.create_access_badges(%L, %L)', :'ev',
         jsonb_build_array(jsonb_build_object('category_id', :'staff', 'holder_name', 'A B',
                                              'photo_path', :'org' || '/' || :'ev' || '/absente-1.jpg'))),
  'badge_photo_invalid');
select test.expect_error('Création : 501 badges refusés',
  format('select public.create_access_badges(%L, %L)', :'ev',
         (select jsonb_agg(jsonb_build_object('category_id', :'staff', 'holder_name', 'N ' || n))
            from generate_series(1, 501) n)),
  'badges_params_invalid');
select test.expect_error('Pack : 6 badges par événement au plus (rien de créé)',
  format('select public.create_access_badges(%L, %L)', :'ev',
         jsonb_build_array(jsonb_build_object('category_id', :'staff', 'holder_name', 'E F'),
                           jsonb_build_object('category_id', :'staff', 'holder_name', 'G H'),
                           jsonb_build_object('category_id', :'staff', 'holder_name', 'I J'))),
  'billing_limit_access_badges', 'Votre pack permet 6 badges d''accès par événement.');
select test.check('Pack : aucun badge créé par l''appel refusé',
  (select count(*)::text from public.event_access_badges(:'ev')), '4');
reset role;
delete from public.billing_pack_options
 where pack_id = (select id from public.billing_packs where code = 'decouverte')
   and option_key in ('access_badges', 'badge_custom_design');
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');

-- Modification et photo ---------------------------------------------------------
select public.update_access_badge(:'b_ibra', jsonb_build_object('job_title', 'Son', 'category_id', :'presse')) \gset ignored_
select test.check('Modification : fonction et catégorie changées, le reste gardé',
  (select job_title || '|' || company || '|' || (category_id = :'presse')::text
     from public.event_access_badges(:'ev') where id = :'b_ibra'),
  'Son|Sono Plus|true');
select test.expect_error('Modification : clé inconnue refusée',
  format('select public.update_access_badge(%L, %L)', :'b_ibra', '{"status": "active"}'),
  'badges_params_invalid');

-- QR : export journalisé, photo exigée par la catégorie Presse.
select test.expect_error('Export : badge sans photo d''une catégorie qui l''exige refusé',
  format('select public.export_access_badges(array[%L, %L]::uuid[])', :'b_awa', :'b_kader'),
  'badge_photo_missing', '1 badge(s) sans photo dans une catégorie qui l''exige.');
select test.expect_error('Photo : chemin d''un autre événement refusé',
  format('select public.set_access_badge_photo(%L, %L)', :'b_kader',
         :'org' || '/' || :'ev2' || '/photo-ibra-test.jpg'),
  'badge_photo_invalid');
select public.set_access_badge_photo(:'b_kader', :'org' || '/' || :'ev' || '/photo-ibra-test.jpg') \gset ignored_
select public.set_access_badge_photo(:'b_ibra', :'org' || '/' || :'ev' || '/photo-ibra-test.jpg') \gset ignored_
create temporary table badge_tokens (id uuid primary key, token text);
grant all on badge_tokens to authenticated;
insert into badge_tokens
select badge_id, qr_token
  from public.export_access_badges(array[:'b_awa', :'b_ibra', :'b_kader', :'b_artiste']::uuid[]);
select test.check('Export : 4 QR « TB1. » + 43 caractères, tous différents',
  (select count(*) || '|' || count(distinct token) || '|'
          || bool_and(token ~ '^TB1\.[A-Za-z0-9_-]{43}$')::text from badge_tokens),
  '4|4|true');
select token as t_awa from badge_tokens where id = :'b_awa' \gset
select token as t_ibra from badge_tokens where id = :'b_ibra' \gset
select token as t_kader from badge_tokens where id = :'b_kader' \gset
select token as t_artiste from badge_tokens where id = :'b_artiste' \gset
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
select test.expect_error('Export : refusé au contrôleur',
  format('select public.export_access_badges(array[%L]::uuid[])', :'b_awa'),
  'badge_not_found');
select test.expect_error('Liste : refusée au contrôleur',
  format('select public.event_access_badges(%L)', :'ev'), 'event_not_found');

-- Scan ----------------------------------------------------------------------------
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select public.set_event_status(:'ev', 'published') \gset ignored_
select public.set_event_status(:'ev2', 'published') \gset ignored_
select ticket_id as tk, qr_token as qt from public.issue_tickets(:'ev', :'tcat', 1) \gset
select public.set_event_status(:'ev', 'in_progress') \gset ignored_
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
create temporary table badge_scans (label text primary key, response jsonb);
grant all on badge_scans to authenticated;
select gen_random_uuid() as req1 \gset
insert into badge_scans select 'awa-1', public.validate_scan(:'req1', :'ev', :'cp', :'t_awa');
insert into badge_scans select 'awa-2', public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_awa');
insert into badge_scans select 'awa-3', public.validate_scan(gen_random_uuid(), :'ev', :'cp_b', :'t_awa');
insert into badge_scans select 'awa-replay', public.validate_scan(:'req1', :'ev', :'cp', :'t_awa');
select test.check('Scan : badge accepté, passages illimités numérotés, porte indiquée',
  (select string_agg((response->>'result') || ':' || (response->'badge'->>'passage') || ':'
                     || (response->>'checkpoint_label'), ',' order by label)
     from badge_scans where label in ('awa-1', 'awa-2', 'awa-3')),
  'accepted:1:Entrée artistes,accepted:2:Entrée artistes,accepted:3:Entrée presse');
select test.check('Scan : le contrôleur voit photo, nom, fonction et catégorie',
  (select concat_ws('|', response->>'kind', response->'badge'->>'holder_name',
                    response->'badge'->>'job_title', response->'badge'->>'category',
                    response->'badge'->>'color',
                    (response->'badge'->>'photo_path' like '%/photo-awa-test.jpg')::text,
                    response->'badge'->>'valid_until', (response ? 'ticket')::text)
     from badge_scans where label = 'awa-1'),
  'badge|Awa Ouédraogo|Régie|Staff|#006B5B|true|' || :'last_day' || '|false');
select test.check('Scan : rejeu du même request_id, même réponse, aucun passage de plus',
  (select (a.response = b.response)::text from badge_scans a, badge_scans b
    where a.label = 'awa-1' and b.label = 'awa-replay'), 'true');

-- Période : Ibrahim jusqu'à aujourd'hui (accepté), Fatou à partir de demain.
insert into badge_scans select 'ibra-1', public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_ibra');
insert into badge_scans select 'artiste-1', public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_artiste');
select test.check('Période : dernier jour accepté, avant le premier jour refusé (hors période)',
  (select string_agg(label || ':' || (response->>'result') || ':'
                     || coalesce(response->'badge'->>'valid_from', '-'), ',' order by label)
     from badge_scans where label in ('ibra-1', 'artiste-1')),
  'artiste-1:expired:' || :'tomorrow' || ',ibra-1:accepted:' || :'yesterday');
reset role;
update public.access_badges set valid_until = :'yesterday'::date where id = :'b_ibra';
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
insert into badge_scans select 'ibra-2', public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_ibra');
select test.check('Période : après le dernier jour refusé',
  (select response->>'result' from badge_scans where label = 'ibra-2'), 'expired');

-- Autre événement, inconnu, événement non contrôlé, contrôleur non affecté.
insert into badge_scans select 'wrong-event', public.validate_scan(gen_random_uuid(), :'ev2', :'cp2', :'t_awa');
insert into badge_scans select 'unknown', public.validate_scan(gen_random_uuid(), :'ev', :'cp',
  'TB1.' || repeat('Z', 43));
select test.check('Scan : badge d''un autre événement (contrôle non démarré) refusé',
  (select response->>'result' from badge_scans where label = 'wrong-event'), 'event_inactive');
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select public.set_event_status(:'ev2', 'in_progress') \gset ignored_
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
insert into badge_scans select 'wrong-event-2', public.validate_scan(gen_random_uuid(), :'ev2', :'cp2', :'t_awa');
select test.check('Scan : autre événement refusé sans rien révéler du badge',
  (select (response->>'result') || '|' || (response ? 'badge')::text
     from badge_scans where label = 'wrong-event-2'), 'wrong_event|false');
select test.check('Scan : QR de badge inconnu',
  (select (response->>'result') || '|' || (response->>'kind')
     from badge_scans where label = 'unknown'), 'not_found|badge');
select test.login('aaaaaaaa-7200-0000-0000-000000000004');
select test.check('Scan : contrôleur non affecté refusé',
  (public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_awa'))->>'result', 'unauthorized');

-- Tickets inchangés ; passages exclus des entrées réelles (facturation).
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
insert into badge_scans select 'ticket', public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'qt');
select test.check('Ticket : toujours accepté une fois, sans « kind »',
  (select (response->>'result') || '|' || (response ? 'kind')::text
     from badge_scans where label = 'ticket'), 'accepted|false');

-- Historique du contrôleur (migration 7400, ADR 0066) : passages de badges
-- avec la référence et la catégorie, rien de plus.
select test.check('Historique : passages de badges et tickets, colonne « kind »',
  (select string_agg(kind || ':' || outcome::text, ',' order by kind, outcome::text)
     from public.my_recent_scans(100) where event_id in (:'ev', :'ev2')),
  'badge:accepted,badge:accepted,badge:accepted,badge:accepted,badge:expired,badge:expired,'
  || 'badge:not_found,badge:wrong_event,ticket:accepted,ticket:event_inactive');
reset role;
select public_reference as awa_ref from public.access_badges where id = :'b_awa' \gset
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
select test.check('Historique : badge avec référence, catégorie et porte',
  (select string_agg(category_name || ':' || checkpoint_name, ',' order by checkpoint_name collate "C")
     from public.my_recent_scans(100) r
    where r.kind = 'badge' and r.outcome = 'accepted' and r.public_reference = :'awa_ref'),
  'Staff:Entrée artistes,Staff:Entrée artistes,Staff:Entrée presse');
select test.check('Historique : badge d''un autre événement ou inconnu, rien révélé',
  (select string_agg(outcome::text || ':' || coalesce(public_reference, '-') || ':'
                     || coalesce(category_name, '-'), ',' order by outcome::text)
     from public.my_recent_scans(100) where kind = 'badge' and outcome in ('wrong_event', 'not_found')),
  'not_found:-:-,wrong_event:-:-');

-- Tableau de bord des badges (migration 7500, ADR 0068) : compteurs séparés
-- des entrées du public, réservés au promoteur.
select test.expect_error('Tableau de bord des badges : refusé au contrôleur',
  format('select public.event_badge_stats(%L)', :'ev'), 'event_not_found',
  'Événement introuvable ou droits insuffisants.');
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select public.event_badge_stats(:'ev') as badge_stats \gset
select test.check('Tableau de bord des badges : aujourd''hui et depuis le début',
  (select concat_ws('|', s->'today'->>'passages', s->'today'->>'people', s->'today'->>'refused',
                    s->'total'->>'passages', (s->>'last_passage_at' is not null)::text)
     from (select :'badge_stats'::jsonb as s) x),
  '4|2|3|4|true');
select test.check('Tableau de bord des badges : par catégorie et par porte',
  (select (select string_agg((c->>'name') || ':' || (c->>'passages_today') || ':'
                             || (c->>'people_today'), ',' order by c->>'name' collate "C")
             from jsonb_array_elements(s->'categories') c where (c->>'passages')::int > 0)
          || ' / ' ||
          (select string_agg((d->>'name') || ':' || (d->>'passages_today'), ','
                             order by d->>'name' collate "C")
             from jsonb_array_elements(s->'doors') d)
     from (select :'badge_stats'::jsonb as s) x),
  'Presse:1:1,Staff:3:1 / Entrée artistes:3,Entrée presse:1');
select test.check('Tableau de bord des badges : aucune donnée personnelle',
  (select (:'badge_stats'::text ~* '(Awa|Ibrahim|photo|holder|phone|TB1)')::text), 'false');
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
reset role;
select test.check('Facturation : seule l''entrée du ticket compte',
  private.billing_entries(:'ev')::text, '1');
select test.check('Journal du public : aucun passage de badge (ticket et refus « non affecté »)',
  (select string_agg(outcome::text, ',' order by outcome::text)
     from public.scan_attempts where event_id = :'ev'), 'accepted,unauthorized');
select test.check('Journal des passages : 4 acceptés numérotés, refus journalisés',
  (select string_agg(outcome::text || ':' || coalesce(passage_number::text, '-'), ','
                     order by outcome::text, passage_number)
     from public.badge_passages where event_id = :'ev'),
  'accepted:1,accepted:1,accepted:2,accepted:3,expired:-,expired:-,not_found:-');
select test.check('Badge : compteurs de passages',
  (select passages_count || '/' || passages_on_day from public.access_badges where id = :'b_awa'),
  '3/3');

-- Le lendemain : numérotation du jour recommencée, total conservé.
update public.access_badges set passage_day = passage_day - 1 where id = :'b_awa';
update public.badge_passages set passage_day = passage_day - 1 where badge_id = :'b_awa';
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
select test.check('Jour suivant : passage n° 1 du jour',
  (public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_awa'))->'badge'->>'passage', '1');
reset role;
select test.check('Jour suivant : 4 passages au total',
  (select passages_count::text from public.access_badges where id = :'b_awa'), '4');

-- Révocation pendant le contrôle ------------------------------------------------------
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.check('Révocation : 1 badge révoqué',
  public.revoke_access_badges(array[:'b_kader']::uuid[], '  Perdu  ')::text, '1');
select test.check('Révocation : déjà révoqué, rien de plus',
  public.revoke_access_badges(array[:'b_kader']::uuid[], 'Encore')::text, '0');
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
insert into badge_scans select 'kader', public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_kader');
select test.check('Révocation : badge refusé aussitôt, motif et date affichés',
  (select concat_ws('|', response->>'result', response->'badge'->>'holder_name',
                    response->'badge'->>'category', response->'badge'->>'revoked_reason',
                    (response->'badge' ? 'revoked_at')::text, (response->'badge' ? 'passage')::text)
     from badge_scans where label = 'kader'),
  'revoked|Abdoul Kader Sawadogo|Presse|Perdu|true|false');
select test.login('aaaaaaaa-7200-0000-0000-000000000003');
select test.expect_error('Révocation : badge d''une autre structure refusé',
  format('select public.revoke_access_badges(array[%L]::uuid[])', :'b_awa'), 'badge_not_found');

-- Réémission : nouveau badge, nouveau QR ; l'ancien reste révoqué.
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select badge_id as b_awa2, badge_number as n_awa2 from public.reissue_access_badge(:'b_awa', 'Volé') \gset
select test.check('Réémission : nouveau numéro, ancien badge révoqué avec le motif',
  (select string_agg(badge_number || ':' || status || ':' || coalesce(revoked_reason, '-'), ','
                     order by badge_number)
     from public.event_access_badges(:'ev') where id in (:'b_awa', :'b_awa2')),
  '1:revoked:Volé,5:active:-');
select test.expect_error('Réémission : une seule fois',
  format('select public.reissue_access_badge(%L)', :'b_awa'), 'badge_already_reissued');
select test.expect_error('Modification : badge révoqué refusé',
  format('select public.update_access_badge(%L, %L)', :'b_awa', '{"job_title": "X"}'),
  'badge_revoked');
select qr_token as t_awa2 from public.export_access_badges(array[:'b_awa2']::uuid[]) \gset
select test.check('Réémission : nouveau QR',
  (:'t_awa2' <> :'t_awa')::text, 'true');
select test.check('Export : badge révoqué jamais réimprimé',
  (select count(*)::text from public.export_access_badges(array[:'b_awa', :'b_awa2']::uuid[])), '1');
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
select test.check('Réémission : ancien QR refusé, nouveau accepté (photo gardée)',
  ((public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_awa'))->>'result') || '|'
  || ((public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_awa2'))->'badge'->>'photo_path'
      like '%/photo-awa-test.jpg')::text,
  'revoked|true');
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.check('Historique : porte et numéro des passages',
  (select string_agg(passage_number || ':' || checkpoint_name, ',' order by passage_day, passage_number)
     from public.access_badge_passages(:'b_awa')),
  '1:Entrée artistes,2:Entrée artistes,3:Entrée presse,1:Entrée artistes');

-- Badges sans nom (ADR 0065) : générés par lot, nom ajouté plus tard --------------------
create temporary table badges_anonymous as
select badge_id, badge_number
  from public.create_access_badges(:'ev', (
    select jsonb_agg(jsonb_build_object('category_id', :'staff'))
      from generate_series(1, 3)));
grant all on badges_anonymous to authenticated;
select test.check('Sans nom : 3 badges générés en lot, numéros suivants',
  (select string_agg(badge_number::text, ',' order by badge_number) from badges_anonymous),
  '6,7,8');
select test.check('Sans nom : nom, fonction et téléphone vides',
  (select count(*)::text from public.event_access_badges(:'ev')
    where holder_name is null and job_title is null and holder_phone is null), '3');
select badge_id as b_anon from badges_anonymous where badge_number = 6 \gset
select badge_id as b_anon2 from badges_anonymous where badge_number = 7 \gset
select public.update_access_badge(:'b_anon',
  jsonb_build_object('holder_name', ' Moussa  Traoré ', 'job_title', 'Bénévole')) \gset ignored_
select test.check('Sans nom : nom ajouté plus tard',
  (select holder_name || '|' || job_title from public.event_access_badges(:'ev')
    where id = :'b_anon'), 'Moussa Traoré|Bénévole');
select public.update_access_badge(:'b_anon', '{"holder_name": null}') \gset ignored_
select test.check('Sans nom : nom retiré de nouveau',
  (select coalesce(holder_name, '-') || '|' || job_title from public.event_access_badges(:'ev')
    where id = :'b_anon'), '-|Bénévole');
select qr_token as t_anon from public.export_access_badges(array[:'b_anon2']::uuid[]) \gset
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
select public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_anon') as anon_scan \gset
select test.check('Sans nom : accepté au scan, sans nom dans la réponse',
  (select concat_ws('|', r->>'result', r->'badge'->>'category', r->'badge'->>'number',
                    (r->'badge' ? 'holder_name')::text)
     from (select :'anon_scan'::jsonb as r) x),
  'accepted|Staff|7|false');
select test.login('aaaaaaaa-7200-0000-0000-000000000001');

-- Copie vers un autre événement de la même structure ---------------------------------
select (public.create_badge_category(:'ev2', 'Média', '#1F4FB8')).id as media \gset
select test.check('Copie : 2 badges copiés',
  (public.copy_access_badges(array[:'b_awa2', :'b_ibra']::uuid[], :'ev2',
                             jsonb_build_object(:'presse', :'media')))->>'copied', '2');
reset role;
select test.check('Copie : catégorie Staff créée, Presse vers Média, validité de l''événement cible',
  (select string_agg(c.name || ':' || b.holder_name || ':' || coalesce(b.valid_until::text, '-')
                     || ':' || (b.photo_path is not null)::text, ',' order by b.badge_number)
     from public.access_badges b join public.badge_categories c on c.id = b.category_id
    where b.event_id = :'ev2'),
  'Média:Ibrahim Kaboré:-:true,Staff:Awa Ouédraogo:-:true');
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.check('Copie : déjà copiés, ignorés',
  (public.copy_access_badges(array[:'b_awa2', :'b_ibra']::uuid[], :'ev2'))->>'skipped', '2');
select test.expect_error('Copie : vers le même événement refusée',
  format('select public.copy_access_badges(array[%L]::uuid[], %L)', :'b_awa2', :'ev'),
  'badge_copy_same_event');
select test.login('aaaaaaaa-7200-0000-0000-000000000003');
select test.expect_error('Copie : vers une autre structure refusée',
  format('select public.copy_access_badges(array[%L]::uuid[], %L)', :'b_awa2', :'ev_b'),
  'badge_not_found');
reset role;
select b.id as b_copy from public.access_badges b
 where b.event_id = :'ev2' and b.copied_from_badge_id = :'b_awa2' \gset
set role authenticated;
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select qr_token as t_copy from public.export_access_badges(array[:'b_copy']::uuid[]) \gset
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
select test.check('Copie : nouveau QR valable sur l''événement cible seulement',
  ((public.validate_scan(gen_random_uuid(), :'ev2', :'cp2', :'t_copy'))->>'result') || '|'
  || ((public.validate_scan(gen_random_uuid(), :'ev', :'cp', :'t_copy'))->>'result')
  || '|' || (:'t_copy' <> :'t_awa2')::text,
  'accepted|wrong_event|true');

-- Photos : espace privé, dossier de l'événement ----------------------------------------
select test.check('Photo : visible du contrôleur affecté pendant le contrôle',
  private.can_view_badge_photo(:'org' || '/' || :'ev' || '/photo-awa-test.jpg')::text, 'true');
select test.check('Photo : dépôt réservé aux gestionnaires',
  private.can_manage_badge_photos(:'org' || '/' || :'ev' || '/nouvelle-photo.jpg')::text, 'false');
select test.login('aaaaaaaa-7200-0000-0000-000000000004');
select test.check('Photo : invisible d''un contrôleur non affecté',
  private.can_view_badge_photo(:'org' || '/' || :'ev' || '/photo-awa-test.jpg')::text, 'false');
select test.login('aaaaaaaa-7200-0000-0000-000000000003');
select test.check('Photo et design : invisibles d''une autre structure',
  (private.can_view_badge_photo(:'org' || '/' || :'ev' || '/photo-awa-test.jpg')
   or private.can_manage_badge_photos(:'org' || '/' || :'ev' || '/nouvelle-photo.jpg')
   or private.can_manage_badge_designs(:'org' || '/design-a6-test.png'))::text, 'false');
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.check('Photo et design : dossiers du gestionnaire',
  (private.can_manage_badge_photos(:'org' || '/' || :'ev' || '/nouvelle-photo.jpg')
   and private.can_manage_badge_designs(:'org' || '/design-a6-test.png')
   and not private.can_manage_badge_photos(:'org' || '/' || :'ev' || '/../x.jpg'))::text, 'true');
select test.login('aaaaaaaa-7200-0000-0000-000000000002');
do $$
begin
  begin
    perform 1 from public.access_badges;
    raise exception 'ÉCHEC  table des badges lisible directement';
  exception when insufficient_privilege then
    raise notice 'OK    Tables des badges : aucun accès direct (fonctions seulement)';
  end;
end $$;

-- Catégories : suppression, duplication d'un événement --------------------------------
select test.login('aaaaaaaa-7200-0000-0000-000000000001');
select test.expect_error('Catégorie utilisée : suppression refusée',
  format('select public.delete_badge_category(%L)', :'staff'), 'badge_category_in_use');
select public.delete_badge_category(:'vide') \gset ignored_
select public.duplicate_event(:'ev', 'Festival Badges Kpz bis', now() + interval '10 days',
                              now() + interval '11 days') as ev3 \gset
select test.check('Duplication : catégories et design copiés, aucun badge',
  (select string_agg(c->>'name' || ':' || coalesce(c->'design'->>'design', '-')
                     || ':' || coalesce(c->>'valid_from', '-'), ',' order by c->>'name')
          || '|' || (s->'design'->>'kind') || '|' || (s->'quota'->>'used')
     from public.event_badge_setup(:'ev3') s, jsonb_array_elements(s->'categories') c
    group by s),
  'Artiste:11:-,Presse:-:-,Staff:-:-|custom|0');

-- Journal d'audit : compteurs seulement, aucune donnée personnelle ni QR.
reset role;
select test.check('Audit : actions des badges journalisées',
  (select string_agg(a, ',' order by a collate "C")
     from (select distinct action as a from public.audit_logs
            where organization_id = :'org' and action like 'badge%') x),
  'badge.reissued,badge.updated,badge_category.created,badge_category.deleted,'
  || 'badge_category.updated,badge_design.updated,badges.copied,badges.created,badges.exported,'
  || 'badges.revoked');
select test.check('Audit : ni nom, ni téléphone, ni QR, ni motif',
  (select count(*)::text from public.audit_logs
    where organization_id = :'org'
      and (details::text ~ '(Awa|Ibrahim|Kader|Fatou|Moussa|2267011|TB1\.|Perdu|Volé)')), '0');
select test.check('Fonctions des badges : aucune colonne de jeton hors export',
  (select count(*)::text from pg_catalog.pg_proc p, unnest(p.proargnames) n
    where p.proname in ('event_access_badges', 'access_badge_passages', 'create_access_badges',
                        'reissue_access_badge', 'event_badge_setup')
      and n like '%token%'), '0');

-- Effacement de la structure (corbeille, 30 jours) : badges anonymisés.
select test.login(null);
select private.purge_trashed_organization(:'org', 'Test des badges') \gset ignored_
select test.check('Effacement de la structure : nom, téléphone, photo des badges effacés',
  (select string_agg(distinct holder_name || '|' || coalesce(holder_phone, '-') || '|'
                     || coalesce(photo_path, '-') || '|' || coalesce(job_title, '-'), ',')
     from public.access_badges where event_id in (:'ev', :'ev2')),
  'Titulaire effacé|-|-|-');
select test.check('Effacement de la structure : réponses de scan sans données du badge',
  (select count(*)::text from public.scan_requests
    where event_id in (:'ev', :'ev2') and response ? 'badge'), '0');
set role authenticated;
select test.login(null);
