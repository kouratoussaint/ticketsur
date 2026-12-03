-- =============================================================================
-- Tikéo — Tests : modèles d'invitation (migration 7800, ADR 0073)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email) values
  ('aaaaaaaa-7800-0000-0000-000000000001', 'proprio-carton@test.local');

set role authenticated;
select test.login('aaaaaaaa-7800-0000-0000-000000000001');
select (public.create_organization('Studio Carton Qtw')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Mariage Carton Qtw', now() + interval '5 days',
                            now() + interval '5 days 6 hours')).id as ev \gset
select (public.create_ticket_category(:'ev', 'Invités')).id as guests \gset
select (public.create_ticket_category(:'ev', 'Standard')).id as std \gset
select test.complete_event(:'ev') \gset ignored_
select public.set_event_status(:'ev', 'published') \gset ignored_
reset role;
update public.ticket_categories set is_invitation = true where id = :'guests';
select set_config('test.guests', :'guests', false) \gset ignored_
select set_config('test.std', :'std', false) \gset ignored_
set role authenticated;
select test.login('aaaaaaaa-7800-0000-0000-000000000001');

-- Enregistrement et lecture ------------------------------------------------------
select public.set_ticket_template(:'guests',
  '{"kind": "invitation", "invitation_design": 5, "format": "a6_portrait"}') \gset ignored_
select test.check('Modèle d''invitation enregistré : modèle et format',
  (select template::text from public.event_ticket_templates(:'ev') where category_id = :'guests'),
  '{"kind": "invitation", "format": "a6_portrait", "invitation_design": 5, "single_font_title": false}');
reset role;
select test.check('Journal : type, modèle et format',
  (select details::text from public.audit_logs
    where action = 'ticket_template.updated' and resource_id = :'ev'
      and details->>'kind' = 'invitation'),
  '{"kind": "invitation", "design": 5, "format": "a6_portrait"}');
set role authenticated;
select test.login('aaaaaaaa-7800-0000-0000-000000000001');
select public.set_ticket_template(:'guests', '{"kind": "invitation", "invitation_design": 2}')
  \gset ignored_
select test.check('Format par défaut : carte paysage',
  (select template->>'format' from public.event_ticket_templates(:'ev')
    where category_id = :'guests'),
  'a6_landscape');

-- Mes tickets : le modèle suit le ticket -------------------------------------------
select array_agg(ticket_id)::text as guest_tickets from public.issue_tickets(:'ev', :'guests', 1) \gset
reset role;
update public.tickets set holder_user_id = 'aaaaaaaa-7800-0000-0000-000000000001'
 where id = any(:'guest_tickets'::uuid[]);
set role authenticated;
select test.login('aaaaaaaa-7800-0000-0000-000000000001');
select test.check('Mes tickets : modèle d''invitation et format',
  (select (template->>'kind') || '|' || (template->>'invitation_design') || '|' || (template->>'format')
     from public.my_tickets() where ticket_id = any(:'guest_tickets'::uuid[])),
  'invitation|2|a6_landscape');

-- Refus --------------------------------------------------------------------------------
do $$
declare
  v_case record;
begin
  for v_case in
    select * from (values
      ('Modèle d''invitation sur une catégorie de tickets refusé', 'std',
        '{"kind": "invitation", "invitation_design": 1}'::jsonb),
      ('Modèle 9 refusé', 'guests', '{"kind": "invitation", "invitation_design": 9}'::jsonb),
      ('Modèle illisible refusé', 'guests', '{"kind": "invitation", "invitation_design": "x"}'::jsonb),
      ('Format inconnu refusé', 'guests',
        '{"kind": "invitation", "invitation_design": 1, "format": "a5"}'::jsonb)
    ) as t(label, category, template)
  loop
    begin
      perform public.set_ticket_template(current_setting('test.' || v_case.category)::uuid,
                                         v_case.template);
      raise exception 'ÉCHEC  %', v_case.label;
    exception when invalid_parameter_value then
      if sqlerrm <> 'template_invalid' then raise; end if;
      raise notice 'OK    %', v_case.label;
    end;
  end loop;
end $$;

-- Retour à un thème de ticket : modèle et format effacés --------------------------------
select public.set_ticket_template(:'guests', '{"kind": "builtin", "builtin_theme": 3}')
  \gset ignored_
reset role;
select test.check('Thème de ticket : modèle d''invitation effacé, format bande',
  (select coalesce(invitation_design::text, '-') || '|' || format || '|' || kind
     from public.ticket_category_templates where category_id = :'guests'),
  '-|band|builtin');
set role authenticated;
select test.login('aaaaaaaa-7800-0000-0000-000000000001');

-- Duplication : modèles d'invitation recopiés -----------------------------------------
select public.set_ticket_template(:'guests',
  '{"kind": "invitation", "invitation_design": 8, "format": "band"}') \gset ignored_
select public.set_ticket_template(:'std', '{"kind": "builtin", "builtin_theme": 7}') \gset ignored_
select public.duplicate_event(:'ev', 'Mariage Carton Qtw (copie)', now() + interval '12 days',
                              now() + interval '12 days 6 hours') as copy \gset
select test.check('Duplication : thème et modèle d''invitation recopiés',
  (select string_agg(coalesce(template->>'invitation_design', template->>'builtin_theme')
                     || ':' || coalesce(template->>'format', '-'), ','
                     order by template->>'kind')
     from public.event_ticket_templates(:'copy')),
  '7:-,8:band');
reset role;
