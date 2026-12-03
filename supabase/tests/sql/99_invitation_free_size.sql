-- =============================================================================
-- Tikéo — Tests : design d'invitation importé, proportions libres et taille à
-- l'impression (migration 8000, ADR 0075)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email) values
  ('aaaaaaaa-8000-0000-0000-000000000001', 'proprio-carton-libre@test.local');

set role authenticated;
select test.login('aaaaaaaa-8000-0000-0000-000000000001');
select (public.create_organization('Studio Libre Qtw')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Gala Libre Qtw', now() + interval '5 days',
                            now() + interval '5 days 6 hours')).id as ev \gset
select (public.create_ticket_category(:'ev', 'Invités')).id as guests \gset
select test.complete_event(:'ev') \gset ignored_
select public.set_event_status(:'ev', 'published') \gset ignored_
reset role;
update public.ticket_categories set is_invitation = true where id = :'guests';
select :'org' || '/' || :'ev' || '/Modele_80000001.jpg' as img \gset
insert into storage.objects (bucket_id, name) values ('event-covers', :'img');
select set_config('test.img', :'img', false) \gset ignored_
select set_config('test.guests', :'guests', false) \gset ignored_
set role authenticated;
select test.login('aaaaaaaa-8000-0000-0000-000000000001');

-- Carte carrée (1500 × 1500) en A5 : cadre 210 × 148 mm, image de 148 mm ;
-- QR de 0,17 → 2,5 cm (en A6, il faudrait 0,24).
select public.set_ticket_template(:'guests', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 1500, 'image_height', 1500,
  'format', 'a6_landscape', 'card_size', 'a5', 'qr_x', 0.78, 'qr_y', 0.78, 'qr_size', 0.17,
  'ref_x', 0.5, 'ref_y', 0.9, 'holder_x', 0.5, 'holder_y', 0.5,
  'holder_color', 'nuit', 'holder_font', 'elegant', 'number_color', 'nuit')) \gset ignored_
select test.check('Carte carrée en A5 : taille et format',
  (select concat_ws('|', template->>'format', template->>'card_size', template->>'qr_size')
     from public.event_ticket_templates(:'ev') where category_id = :'guests'),
  'a6_landscape|a5|0.17');
reset role;
select test.check('Journal : format et taille de la carte',
  (select details::text from public.audit_logs
    where action = 'ticket_template.updated' and resource_id = :'ev'
      and details->>'size' = 'a5'),
  '{"kind": "custom", "size": "a5", "format": "a6_landscape"}');
set role authenticated;
select test.login('aaaaaaaa-8000-0000-0000-000000000001');

do $$
declare
  v_card jsonb := jsonb_build_object(
    'kind', 'custom', 'image_path', current_setting('test.img'),
    'image_width', 1500, 'image_height', 1500, 'format', 'a6_landscape',
    'qr_x', 0.78, 'qr_y', 0.78, 'qr_size', 0.17, 'ref_x', 0.5, 'ref_y', 0.9,
    'holder_x', 0.5, 'holder_y', 0.5,
    'holder_color', 'nuit', 'holder_font', 'elegant', 'number_color', 'nuit');
  v_case record;
begin
  for v_case in
    select * from (values
      -- Même image en A6 : cadre 148 × 105, image de 105 mm ; 0,17 → 1,8 cm.
      ('QR de 1,8 cm en A6 refusé', '{"card_size": "a6"}'::jsonb, 'template_qr_too_small'),
      ('Taille inconnue refusée', '{"card_size": "a3"}'::jsonb, 'template_invalid'),
      ('Taille sur une bande refusée',
        '{"card_size": "a5", "format": "band", "image_width": 2400, "image_height": 1000,
          "qr_x": 0.78, "qr_y": 0.2, "qr_size": 0.5}'::jsonb, 'template_invalid')
    ) as t(label, patch, code)
  loop
    begin
      perform public.set_ticket_template(current_setting('test.guests')::uuid,
                                         v_card || v_case.patch);
      raise exception 'ÉCHEC  %', v_case.label;
    exception when invalid_parameter_value then
      if sqlerrm <> v_case.code then raise; end if;
      raise notice 'OK    %', v_case.label;
    end;
  end loop;
end $$;

-- Affiche A4 en hauteur (1240 × 2000, plus étroite que l'A4) : 297 mm de haut ;
-- QR de 0,09 → 2,7 cm.
select public.set_ticket_template(:'guests', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 1240, 'image_height', 2000,
  'format', 'a6_portrait', 'card_size', 'a4', 'qr_x', 0.1, 'qr_y', 0.85, 'qr_size', 0.09,
  'ref_x', 0.6, 'ref_y', 0.9, 'holder_x', 0.5, 'holder_y', 0.6,
  'holder_color', 'gold', 'holder_font', 'script', 'number_color', 'white')) \gset ignored_
select test.check('Carte A4 en hauteur aux proportions libres',
  (select concat_ws('|', template->>'format', template->>'card_size')
     from public.event_ticket_templates(:'ev') where category_id = :'guests'),
  'a6_portrait|a4');

-- Carte A6 : pas de taille dans le JSON (comme avant).
select public.set_ticket_template(:'guests', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 1748, 'image_height', 1240,
  'format', 'a6_landscape', 'qr_x', 0.78, 'qr_y', 0.7, 'qr_size', 0.25,
  'ref_x', 0.86, 'ref_y', 0.55, 'holder_x', 0.4, 'holder_y', 0.6,
  'holder_color', 'gold', 'holder_font', 'script', 'number_color', 'auto_white')) \gset ignored_
select test.check('Carte A6 : taille absente du JSON',
  (select coalesce(template->>'card_size', '-')
     from public.event_ticket_templates(:'ev') where category_id = :'guests'), '-');

-- Thème de ticket : taille remise à A6.
select public.set_ticket_template(:'guests', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 1500, 'image_height', 1500,
  'format', 'a6_landscape', 'card_size', 'a4', 'qr_x', 0.78, 'qr_y', 0.78, 'qr_size', 0.17,
  'ref_x', 0.5, 'ref_y', 0.9, 'holder_x', 0.5, 'holder_y', 0.5,
  'holder_color', 'nuit', 'holder_font', 'elegant', 'number_color', 'nuit')) \gset ignored_
select public.set_ticket_template(:'guests', '{"kind": "builtin", "builtin_theme": 2}')
  \gset ignored_
reset role;
select test.check('Thème de ticket : taille A6',
  (select kind || '|' || card_size
     from public.ticket_category_templates where category_id = :'guests'), 'builtin|a6');
