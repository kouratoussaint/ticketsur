-- =============================================================================
-- Tikéo — Tests : design d'invitation importé (migration 7900, ADR 0074)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email) values
  ('aaaaaaaa-7900-0000-0000-000000000001', 'proprio-carton-importe@test.local');

set role authenticated;
select test.login('aaaaaaaa-7900-0000-0000-000000000001');
select (public.create_organization('Studio Import Qtw')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Baptême Import Qtw', now() + interval '5 days',
                            now() + interval '5 days 6 hours')).id as ev \gset
select (public.create_ticket_category(:'ev', 'Invités')).id as guests \gset
select (public.create_ticket_category(:'ev', 'Standard')).id as std \gset
select test.complete_event(:'ev') \gset ignored_
select public.set_event_status(:'ev', 'published') \gset ignored_
reset role;
update public.ticket_categories set is_invitation = true where id = :'guests';
select :'org' || '/' || :'ev' || '/Modele_79000001.jpg' as img \gset
insert into storage.objects (bucket_id, name) values ('event-covers', :'img');
select set_config('test.img', :'img', false) \gset ignored_
select set_config('test.guests', :'guests', false) \gset ignored_
select set_config('test.std', :'std', false) \gset ignored_
set role authenticated;
select test.login('aaaaaaaa-7900-0000-0000-000000000001');

-- Carte A6 paysage (1748 × 1240) : QR de 0,25 de la hauteur = 2,6 cm.
select public.set_ticket_template(:'guests', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 1748, 'image_height', 1240,
  'format', 'a6_landscape', 'qr_x', 0.78, 'qr_y', 0.7, 'qr_size', 0.25,
  'ref_x', 0.86, 'ref_y', 0.55, 'holder_x', 0.4, 'holder_y', 0.6,
  'holder_color', 'gold', 'holder_font', 'script', 'number_color', 'auto_white')) \gset ignored_
select test.check('Carte paysage enregistrée : format, couleurs, police',
  (select concat_ws('|', template->>'kind', template->>'format', template->>'holder_color',
                    template->>'holder_font', template->>'number_color', template->>'holder_x')
     from public.event_ticket_templates(:'ev') where category_id = :'guests'),
  'custom|a6_landscape|gold|script|auto_white|0.4');
reset role;
select test.check('Journal : type et format de la carte',
  (select details::text from public.audit_logs
    where action = 'ticket_template.updated' and resource_id = :'ev'
      and details->>'kind' = 'custom'),
  '{"kind": "custom", "format": "a6_landscape"}');
set role authenticated;
select test.login('aaaaaaaa-7900-0000-0000-000000000001');

-- Mes tickets : le design suit l'invitation.
select array_agg(ticket_id)::text as guest_tickets from public.issue_tickets(:'ev', :'guests', 1) \gset
reset role;
update public.tickets set holder_user_id = 'aaaaaaaa-7900-0000-0000-000000000001'
 where id = any(:'guest_tickets'::uuid[]);
set role authenticated;
select test.login('aaaaaaaa-7900-0000-0000-000000000001');
select test.check('Mes tickets : carte importée, format et police',
  (select concat_ws('|', template->>'kind', template->>'format', template->>'holder_font')
     from public.my_tickets() where ticket_id = any(:'guest_tickets'::uuid[])),
  'custom|a6_landscape|script');

-- Refus --------------------------------------------------------------------------------
do $$
declare
  v_card jsonb := jsonb_build_object(
    'kind', 'custom', 'image_path', current_setting('test.img'),
    'image_width', 1240, 'image_height', 1748, 'format', 'a6_portrait',
    'qr_x', 0.1, 'qr_y', 0.75, 'qr_size', 0.18, 'ref_x', 0.6, 'ref_y', 0.8,
    'holder_x', 0.5, 'holder_y', 0.55,
    'holder_color', 'nuit', 'holder_font', 'elegant', 'number_color', 'nuit');
  v_case record;
begin
  for v_case in
    select * from (values
      ('Carte importée sur une catégorie de tickets refusée', 'std', '{}'::jsonb,
        'template_invalid'),
      ('Style du nom sur une bande de ticket refusé', 'std',
        '{"format": "band", "image_width": 2400, "image_height": 1000, "qr_x": 0.78,
          "qr_y": 0.2, "qr_size": 0.5}'::jsonb, 'template_invalid'),
      ('Carte sans couleur du nom refusée', 'guests', '{"holder_color": null}'::jsonb,
        'template_invalid'),
      ('Couleur inconnue refusée', 'guests', '{"number_color": "rose"}'::jsonb,
        'template_invalid'),
      ('Police inconnue refusée', 'guests', '{"holder_font": "gothique"}'::jsonb,
        'template_invalid'),
      ('Carte sans place pour le nom refusée', 'guests',
        '{"holder_x": null, "holder_y": null}'::jsonb, 'template_invalid'),
      -- Proportions libres depuis la migration 8000 (ADR 0075).
      ('Proportions extrêmes refusées', 'guests', '{"image_height": 6000}'::jsonb,
        'template_format_invalid'),
      ('Image de moins de 400 px refusée', 'guests',
        '{"image_width": 280, "image_height": 395}'::jsonb, 'template_format_invalid'),
      -- 0,16 × 148 mm = 2,37 cm.
      ('QR de moins de 2,5 cm refusé', 'guests', '{"qr_size": 0.16}'::jsonb,
        'template_qr_too_small')
    ) as t(label, category, patch, code)
  loop
    begin
      perform public.set_ticket_template(current_setting('test.' || v_case.category)::uuid,
                                         jsonb_strip_nulls(v_card || v_case.patch));
      raise exception 'ÉCHEC  %', v_case.label;
    exception when invalid_parameter_value then
      if sqlerrm <> v_case.code then raise; end if;
      raise notice 'OK    %', v_case.label;
    end;
  end loop;
end $$;

-- Carte portrait (1240 × 1748, 6 % plus étroite au plus) : QR de 0,17 → 2,5 cm.
select public.set_ticket_template(:'guests', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 1200, 'image_height', 1748,
  'format', 'a6_portrait', 'qr_x', 0.1, 'qr_y', 0.75, 'qr_size', 0.172,
  'ref_x', 0.6, 'ref_y', 0.8, 'holder_x', 0.5, 'holder_y', 0.55,
  'holder_color', 'auto_nuit', 'holder_font', 'elegant', 'number_color', 'nuit')) \gset ignored_
select test.check('Carte portrait enregistrée',
  (select concat_ws('|', template->>'format', template->>'holder_color')
     from public.event_ticket_templates(:'ev') where category_id = :'guests'),
  'a6_portrait|auto_nuit');

-- Bande d'invitation importée : règle des tickets (35 % de la hauteur).
select public.set_ticket_template(:'guests', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 2400, 'image_height', 1000,
  'format', 'band', 'qr_x', 0.78, 'qr_y', 0.2, 'qr_size', 0.5,
  'ref_x', 0.9, 'ref_y', 0.75, 'holder_x', 0.3, 'holder_y', 0.6,
  'holder_color', 'white', 'holder_font', 'simple', 'number_color', 'white')) \gset ignored_
select test.check('Bande d''invitation importée : pas de format dans le JSON, style gardé',
  (select concat_ws('|', coalesce(template->>'format', '-'), template->>'holder_color')
     from public.event_ticket_templates(:'ev') where category_id = :'guests'),
  '-|white');

-- Design de ticket importé : inchangé (bande, ni couleur ni police).
select public.set_ticket_template(:'std', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 2400, 'image_height', 1000,
  'qr_x', 0.78, 'qr_y', 0.2, 'qr_size', 0.5, 'ref_x', 0.9, 'ref_y', 0.75)) \gset ignored_
select test.check('Design de ticket importé inchangé',
  (select concat_ws('|', template->>'kind', coalesce(template->>'format', '-'),
                    coalesce(template->>'holder_color', '-'))
     from public.event_ticket_templates(:'ev') where category_id = :'std'),
  'custom|-|-');

-- Thème intégré : style du design importé effacé.
select public.set_ticket_template(:'guests', '{"kind": "builtin", "builtin_theme": 4}')
  \gset ignored_
reset role;
select test.check('Thème de ticket : format bande, couleurs et police effacées',
  (select concat_ws('|', kind, format, coalesce(holder_color, '-'), coalesce(holder_font, '-'),
                    coalesce(number_color, '-'))
     from public.ticket_category_templates where category_id = :'guests'),
  'builtin|band|-|-|-');
