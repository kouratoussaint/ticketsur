-- =============================================================================
-- Tikéo — Tests : informations affichées des tickets et des invitations
-- (migration 7700, ADR 0072)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email) values
  ('aaaaaaaa-7700-0000-0000-000000000001', 'proprio-infos@test.local'),
  ('aaaaaaaa-7700-0000-0000-000000000002', 'controleur-infos@test.local');

set role authenticated;
select test.login('aaaaaaaa-7700-0000-0000-000000000001');
select (public.create_organization('Studio Infos Qtw')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Gala Infos Qtw', now() + interval '3 days',
                            now() + interval '3 days 3 hours')).id as ev \gset
select (public.create_ticket_category(:'ev', 'VIP')).id as vip \gset
select (public.create_ticket_category(:'ev', 'Invités')).id as guests \gset
select (public.create_event(:'org', 'Autre Infos Qtw', now() + interval '4 days',
                            now() + interval '4 days 3 hours')).id as other \gset
select (public.create_ticket_category(:'other', 'Standard')).id as foreign_cat \gset
select test.complete_event(:'ev') \gset ignored_
select public.set_event_status(:'ev', 'published') \gset ignored_
reset role;
update public.ticket_categories set indicative_price = 5000 where id = :'vip';
update public.ticket_categories set is_invitation = true where id = :'guests';
insert into public.organization_members (organization_id, user_id, role)
values (:'org', 'aaaaaaaa-7700-0000-0000-000000000002', 'controller');
select set_config('test.ev', :'ev', false) \gset ignored_
select set_config('test.vip', :'vip', false) \gset ignored_
select set_config('test.foreign_cat', :'foreign_cat', false) \gset ignored_
set role authenticated;

-- Rien de réglé : valeurs par défaut de l'application ---------------------------
select test.login('aaaaaaaa-7700-0000-0000-000000000001');
select test.check('Sans réglage : tickets et invitations à null',
  (select (d->'tickets') is null and (d->'invitations') is null
          and jsonb_array_length(d->'categories') = 2
     from public.event_ticket_display(:'ev') d)::text, 'true');
select test.check('Catégories : prix et invitation',
  (select string_agg((c->>'invitation') || ':' || coalesce(c->>'price', '-'), ','
                     order by c->>'invitation')
     from jsonb_array_elements(public.event_ticket_display(:'ev')->'categories') c),
  'false:5000,true:-');

-- Réglage des tickets de l'événement ----------------------------------------------
select public.set_ticket_fields(:'ev', null, false,
  '{"price": true, "personal_notice": true, "free_text": true,
    "free_text_value": "  Tenue   correcte  exigée ", "inconnue": true, "title": true}')
  \gset ignored_
reset role;
select test.check('Réglage des tickets : clés connues, texte resserré',
  (select ticket_fields::text from public.events where id = :'ev'),
  '{"price": true, "title": true, "free_text": true, "free_text_value": "Tenue correcte exigée", "personal_notice": true}');
select test.check('Journal : noms des clés changées, jamais le texte',
  (select (details->>'scope') || '|' || (details->>'invitation') || '|' || (details->'fields')::text
          || '|' || (position('Tenue' in details::text) = 0)::text
     from public.audit_logs
    where action = 'ticket_fields.updated' and resource_id = :'ev'
      and details->>'scope' = 'event'),
  'event|false|["free_text", "free_text_value", "personal_notice", "price", "title"]|true');
set role authenticated;
select test.login('aaaaaaaa-7700-0000-0000-000000000001');

-- Réglage des invitations et d'une catégorie ---------------------------------------
select public.set_ticket_fields(:'ev', null, true,
  '{"entries": false, "formula_value": "Faso Live vous attend au", "personal_notice": true}')
  \gset ignored_
select public.set_ticket_fields(:'ev', :'vip', null, '{"number": false, "reference": false}')
  \gset ignored_
select test.check('Lecture : invitations et catégorie personnalisée',
  (select (d->'invitations'->>'formula_value') || '|' || (d->'invitations'->>'entries') || '|'
          || (select (c->'fields')::text from jsonb_array_elements(d->'categories') c
               where c->>'id' = :'vip')
     from public.event_ticket_display(:'ev') d),
  'Faso Live vous attend au|false|{"number": false, "reference": false}');
reset role;
select test.check('Journal d''une catégorie : portée et type',
  (select (details->>'scope') || '|' || (details->>'invitation') || '|' || (details->>'inherit')
     from public.audit_logs
    where action = 'ticket_fields.updated' and resource_id = :'ev'
      and details->>'scope' = 'category'),
  'category|false|false');
set role authenticated;
select test.login('aaaaaaaa-7700-0000-0000-000000000001');

-- Mes tickets : réglage effectif de chaque ticket -----------------------------------
select array_agg(ticket_id)::text as vip_tickets from public.issue_tickets(:'ev', :'vip', 1) \gset
select array_agg(ticket_id)::text as guest_tickets from public.issue_tickets(:'ev', :'guests', 1) \gset
reset role;
update public.tickets set holder_user_id = 'aaaaaaaa-7700-0000-0000-000000000001'
 where id = any(:'vip_tickets'::uuid[] || :'guest_tickets'::uuid[]);
set role authenticated;
select test.login('aaaaaaaa-7700-0000-0000-000000000001');
select test.check('Mes tickets : catégorie personnalisée, prix, règle d''entrée',
  (select (display->'fields')::text || '|' || (display->>'price') || '|' || (display->>'entry_policy')
     from public.my_tickets() where ticket_id = any(:'vip_tickets'::uuid[])),
  '{"number": false, "reference": false}|5000|single');
select test.check('Mes tickets : invitation, réglage des invitations de l''événement',
  (select (display->'fields'->>'formula_value') || '|' || (display ? 'price')::text
     from public.my_tickets() where ticket_id = any(:'guest_tickets'::uuid[])),
  'Faso Live vous attend au|false');

-- Retour au réglage de l'événement --------------------------------------------------
select public.set_ticket_fields(:'ev', :'vip', null, null) \gset ignored_
select test.check('Catégorie remise « comme l''événement »',
  (select (display->'fields'->>'free_text_value')
     from public.my_tickets() where ticket_id = any(:'vip_tickets'::uuid[])),
  'Tenue correcte exigée');

-- Refus ----------------------------------------------------------------------------
do $$
declare
  v_ev uuid := current_setting('test.ev')::uuid;
  v_case record;
begin
  for v_case in
    select * from (values
      ('Titre désactivé refusé', '{"title": false}'::jsonb, 'ticket_fields_invalid'),
      ('QR désactivé refusé', '{"qr": false}'::jsonb, 'ticket_fields_invalid'),
      ('Logo Tikéo désactivé refusé', '{"tikeo_logo": false}'::jsonb, 'ticket_fields_invalid'),
      ('Valeur non booléenne refusée', '{"price": "oui"}'::jsonb, 'ticket_fields_invalid'),
      ('Réglage qui n''est pas un objet refusé', '[true]'::jsonb, 'ticket_fields_invalid'),
      ('Mention libre de 81 caractères refusée',
        jsonb_build_object('free_text_value', repeat('x', 81)), 'ticket_fields_text_too_long'),
      ('Formule de 121 caractères refusée',
        jsonb_build_object('formula_value', repeat('x', 121)), 'ticket_fields_text_too_long')
    ) as t(label, fields, code)
  loop
    begin
      perform public.set_ticket_fields(v_ev, null, false, v_case.fields);
      raise exception 'ÉCHEC  %', v_case.label;
    exception when invalid_parameter_value then
      if sqlerrm <> v_case.code then raise; end if;
      raise notice 'OK    %', v_case.label;
    end;
  end loop;
  begin
    perform public.set_ticket_fields(v_ev, current_setting('test.foreign_cat')::uuid, null,
                                     '{"price": true}');
    raise exception 'ÉCHEC  catégorie d''un autre événement acceptée';
  exception when insufficient_privilege then
    if sqlerrm <> 'category_not_found' then raise; end if;
    raise notice 'OK    Catégorie d''un autre événement refusée';
  end;
end $$;
select test.check('Limites exactes acceptées (80 et 120 caractères)',
  (select (d->'tickets'->>'free_text_value' = repeat('a', 80))::text
     from public.set_ticket_fields(:'ev', null, false,
            jsonb_build_object('free_text_value', repeat('a', 80),
                               'formula_value', repeat('b', 120))) d),
  'true');

select test.login('aaaaaaaa-7700-0000-0000-000000000002');
do $$
begin
  begin
    perform public.event_ticket_display(current_setting('test.ev')::uuid);
    raise exception 'ÉCHEC  réglages lus par un contrôleur';
  exception when insufficient_privilege then
    raise notice 'OK    Réglages réservés aux gestionnaires (lecture)';
  end;
  begin
    perform public.set_ticket_fields(current_setting('test.ev')::uuid, null, false, '{}');
    raise exception 'ÉCHEC  réglages modifiés par un contrôleur';
  exception when insufficient_privilege then
    raise notice 'OK    Réglages réservés aux gestionnaires (écriture)';
  end;
end $$;

-- Duplication : réglages recopiés ---------------------------------------------------
select test.login('aaaaaaaa-7700-0000-0000-000000000001');
select public.set_ticket_fields(:'ev', :'vip', null, '{"holder": false}') \gset ignored_
select public.duplicate_event(:'ev', 'Gala Infos Qtw (copie)', now() + interval '10 days',
                              now() + interval '10 days 3 hours') as copy \gset
select test.check('Duplication : réglages de l''événement et des catégories recopiés',
  (select (d->'tickets'->>'free_text_value' = repeat('a', 80))::text || '|'
          || (d->'invitations'->>'formula_value') || '|'
          || (select (c->'fields')::text from jsonb_array_elements(d->'categories') c
               where c->>'price' = '5000')
     from public.event_ticket_display(:'copy') d),
  'true|Faso Live vous attend au|{"holder": false}');

-- Événement clôturé : réglages figés --------------------------------------------------
select public.set_event_status(:'ev', 'closed') \gset ignored_
do $$
begin
  begin
    perform public.set_ticket_fields(current_setting('test.ev')::uuid, null, false, '{}');
    raise exception 'ÉCHEC  réglage modifié sur un événement clôturé';
  exception when object_not_in_prerequisite_state then
    if sqlerrm <> 'event_locked' then raise; end if;
    raise notice 'OK    Événement clôturé : réglages figés';
  end;
end $$;
reset role;
