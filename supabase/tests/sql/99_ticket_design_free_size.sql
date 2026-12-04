-- =============================================================================
-- Tikéo — Tests : design de ticket importé aux proportions libres
-- (migration 8100, ADR 0076)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email) values
  ('aaaaaaaa-8100-0000-0000-000000000001', 'proprio-ticket-libre@test.local');

set role authenticated;
select test.login('aaaaaaaa-8100-0000-0000-000000000001');
select (public.create_organization('Studio Ticket Libre Qtw')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Concert Libre Qtw', now() + interval '5 days',
                            now() + interval '5 days 6 hours')).id as ev \gset
select (public.create_ticket_category(:'ev', 'Standard')).id as std \gset
select test.complete_event(:'ev') \gset ignored_
reset role;
select :'org' || '/' || :'ev' || '/Modele_81000001.jpg' as img \gset
insert into storage.objects (bucket_id, name) values ('event-covers', :'img');
select set_config('test.img', :'img', false) \gset ignored_
select set_config('test.std', :'std', false) \gset ignored_
set role authenticated;
select test.login('aaaaaaaa-8100-0000-0000-000000000001');

-- Ticket en hauteur (800 × 1600) : QR de 0,2 de la hauteur = 40 % de la largeur.
select public.set_ticket_template(:'std', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 800, 'image_height', 1600,
  'qr_x', 0.3, 'qr_y', 0.7, 'qr_size', 0.2, 'ref_x', 0.5, 'ref_y', 0.92)) \gset ignored_
select test.check('Ticket en hauteur accepté',
  (select concat_ws('|', template->>'kind', template->>'image_width', template->>'qr_size',
                    coalesce(template->>'format', '-'))
     from public.event_ticket_templates(:'ev') where category_id = :'std'),
  'custom|800|0.2|-');

-- Ticket carré (1200 × 1200) : 35 % du côté.
select public.set_ticket_template(:'std', jsonb_build_object(
  'kind', 'custom', 'image_path', :'img', 'image_width', 1200, 'image_height', 1200,
  'qr_x', 0.6, 'qr_y', 0.6, 'qr_size', 0.35, 'ref_x', 0.3, 'ref_y', 0.8)) \gset ignored_
select test.check('Ticket carré accepté',
  (select template->>'image_height' from public.event_ticket_templates(:'ev')
    where category_id = :'std'), '1200');

do $$
declare
  v_ticket jsonb := jsonb_build_object(
    'kind', 'custom', 'image_path', current_setting('test.img'),
    'image_width', 800, 'image_height', 1600,
    'qr_x', 0.3, 'qr_y', 0.7, 'qr_size', 0.2, 'ref_x', 0.5, 'ref_y', 0.92);
  v_case record;
begin
  for v_case in
    select * from (values
      -- 0,15 × 1600 = 240 px, 30 % de la largeur.
      ('QR sous 35 % du petit côté refusé', '{"qr_size": 0.15}'::jsonb,
        'template_qr_too_small'),
      ('Carré : QR sous 35 % refusé',
        '{"image_width": 1200, "image_height": 1200, "qr_x": 0.6, "qr_y": 0.6,
          "qr_size": 0.3}'::jsonb, 'template_qr_too_small'),
      ('Bande : règle des 35 % de la hauteur inchangée',
        '{"image_width": 2400, "image_height": 1000, "qr_x": 0.78, "qr_y": 0.2,
          "qr_size": 0.34}'::jsonb, 'template_qr_too_small'),
      ('Proportions extrêmes refusées',
        '{"image_width": 5000, "image_height": 1000, "qr_x": 0.9, "qr_y": 0.3,
          "qr_size": 0.5}'::jsonb, 'template_format_invalid')
    ) as t(label, patch, code)
  loop
    begin
      perform public.set_ticket_template(current_setting('test.std')::uuid,
                                         v_ticket || v_case.patch);
      raise exception 'ÉCHEC  %', v_case.label;
    exception when invalid_parameter_value then
      if sqlerrm <> v_case.code then raise; end if;
      raise notice 'OK    %', v_case.label;
    end;
  end loop;
end $$;
reset role;
