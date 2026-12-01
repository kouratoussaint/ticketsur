-- =============================================================================
-- Tikéo — Tests : tableau de bord en temps réel et alertes (migration 7000)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email, created_at) values
  ('aaaaaaaa-7000-0000-0000-000000000001', 'proprio-direct@test.local', now()),
  ('aaaaaaaa-7000-0000-0000-000000000002', 'gestion-direct@test.local', now()),
  ('aaaaaaaa-7000-0000-0000-000000000003', 'gestion-muet-direct@test.local', now()),
  ('aaaaaaaa-7000-0000-0000-000000000004', 'controle-direct@test.local', now());
update private.console_settings s set value = '15'::jsonb where s.key = 'double_scan_seconds';

set role authenticated;
select test.login('aaaaaaaa-7000-0000-0000-000000000001');
select (public.create_organization('Direct Prod Wx')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Concert Wx', now() + interval '1 hour',
                            now() + interval '5 hours')).id as ev \gset
select (public.create_ticket_category(:'ev', 'Standard')).id as std \gset
select test.complete_event(:'ev') \gset ignored_
select public.set_event_status(:'ev', 'published') \gset ignored_
select public.set_event_status(:'ev', 'in_progress') \gset ignored_
select array_agg(ticket_id) as tks from public.issue_tickets(:'ev', :'std', 12) \gset

reset role;
update public.events set capacity = 10 where id = :'ev';
insert into public.organization_members (organization_id, user_id, role, active) values
  (:'org', 'aaaaaaaa-7000-0000-0000-000000000002', 'manager', true),
  (:'org', 'aaaaaaaa-7000-0000-0000-000000000003', 'manager', true),
  (:'org', 'aaaaaaaa-7000-0000-0000-000000000004', 'controller', true);
insert into public.checkpoints (event_id, name) values (:'ev', 'Porte Wx')
returning id as door \gset

-- Réglage personnel : le second gestionnaire coupe ses alertes.
set role authenticated;
select test.login('aaaaaaaa-7000-0000-0000-000000000003');
select test.check('Réglage : alertes coupées',
  public.set_dashboard_alerts(false)::text, 'false');
select test.check('Réglage relu par le profil',
  (select dashboard_alerts::text from public.my_profile()), 'false');
select test.login('aaaaaaaa-7000-0000-0000-000000000001');
select test.check('Réglage : alertes actives par défaut',
  (select dashboard_alerts::text from public.my_profile()), 'true');
select test.expect_error('Réglage : choix manquant',
  'select public.set_dashboard_alerts(null)', 'alerts_invalid');

-- Entrées : la i-ème entrée met à jour son ticket puis enregistre la tentative.
reset role;
create function pg_temp.enter_wx(p_ticket uuid, p_door uuid) returns void
language sql as $$
  update public.tickets t set status = 'redeemed', entries_used = 1, redeemed_at = now(),
         redeemed_by = 'aaaaaaaa-7000-0000-0000-000000000004', last_entry_at = now(),
         last_entry_checkpoint_id = p_door
   where t.id = p_ticket;
  insert into public.scan_attempts (actor_id, event_id, ticket_id, checkpoint_id, outcome, server_time)
  select 'aaaaaaaa-7000-0000-0000-000000000004', t.event_id, t.id, p_door, 'accepted', now()
    from public.tickets t where t.id = p_ticket;
$$;
create function pg_temp.alerts_wx(p_event uuid, p_title text) returns text
language sql as $$
  select count(*)::text || '|' || coalesce(string_agg(distinct o.route, ','), '-')
    from public.push_outbox o
   where o.user_id in ('aaaaaaaa-7000-0000-0000-000000000001',
                       'aaaaaaaa-7000-0000-0000-000000000002',
                       'aaaaaaaa-7000-0000-0000-000000000003')
     and o.title = p_title
$$;

select count(pg_temp.enter_wx(t, :'door')) from unnest((:'tks'::uuid[])[1:8]) t \gset ignored_
select test.check('8 entrées sur 10 : pas d''alerte',
  pg_temp.alerts_wx(:'ev', '90 % de la capacité'), '0|-');
select pg_temp.enter_wx((:'tks'::uuid[])[9], :'door') \gset ignored_
select test.check('9 sur 10 : 90 %, propriétaire et gestionnaire (pas celui qui a coupé)',
  pg_temp.alerts_wx(:'ev', '90 % de la capacité'),
  '2|/evenements/' || :'ev' || '/tableau-de-bord');
select pg_temp.enter_wx((:'tks'::uuid[])[10], :'door') \gset ignored_
select pg_temp.enter_wx((:'tks'::uuid[])[11], :'door') \gset ignored_
select test.check('10 puis 11 sur 10 : capacité atteinte, une seule fois',
  pg_temp.alerts_wx(:'ev', 'Capacité atteinte') || '|'
  || pg_temp.alerts_wx(:'ev', '90 % de la capacité'),
  '2|/evenements/' || :'ev' || '/tableau-de-bord|2|/evenements/' || :'ev' || '/tableau-de-bord');

-- Refus à la porte : 4 refus, un double scan (exclu), puis le 5e déclenche ---------
insert into public.scan_attempts (actor_id, event_id, ticket_id, checkpoint_id, outcome, server_time)
select 'aaaaaaaa-7000-0000-0000-000000000004', :'ev', null, :'door', 'not_found', now()
  from generate_series(1, 3);
update public.tickets set last_entry_at = now() - interval '10 minutes'
 where id = (:'tks'::uuid[])[1];
insert into public.scan_attempts (actor_id, event_id, ticket_id, checkpoint_id, outcome, server_time)
values ('aaaaaaaa-7000-0000-0000-000000000004', :'ev', (:'tks'::uuid[])[1], :'door',
        'already_used', now());
-- Double scan : le ticket 2 vient d'entrer (moins de 15 s).
insert into public.scan_attempts (actor_id, event_id, ticket_id, checkpoint_id, outcome, server_time)
values ('aaaaaaaa-7000-0000-0000-000000000004', :'ev', (:'tks'::uuid[])[2], :'door',
        'already_used', now());
select test.check('4 refus et un double scan : pas d''alerte',
  pg_temp.alerts_wx(:'ev', 'Refus en hausse'), '0|-');
update public.tickets set status = 'revoked', revoked_at = now() where id = (:'tks'::uuid[])[12];
insert into public.scan_attempts (actor_id, event_id, ticket_id, checkpoint_id, outcome, server_time)
values ('aaaaaaaa-7000-0000-0000-000000000004', :'ev', (:'tks'::uuid[])[12], :'door',
        'revoked', now());
insert into public.scan_attempts (actor_id, event_id, ticket_id, checkpoint_id, outcome, server_time)
values ('aaaaaaaa-7000-0000-0000-000000000004', :'ev', null, :'door', 'not_found', now());
select test.check('5e refus : une alerte par porte, pas de seconde dans les 30 min',
  pg_temp.alerts_wx(:'ev', 'Refus en hausse'),
  '2|/evenements/' || :'ev' || '/tableau-de-bord');
select test.check('Alerte de porte : texte sans donnée personnelle',
  (select min(body) from public.push_outbox
    where user_id = 'aaaaaaaa-7000-0000-0000-000000000001' and title = 'Refus en hausse'),
  '« Concert Wx », Porte Wx : 5 refus en 5 minutes.');

-- Tableau de bord : alertes affichées ----------------------------------------------
set role authenticated;
select test.login('aaaaaaaa-7000-0000-0000-000000000002');
select test.check('Tableau de bord : refus puis capacité atteinte',
  (select string_agg((a->>'kind') || ':' || (a->>'value') || ':' || coalesce(a->>'checkpoint', '-'),
                     ',' order by o)
     from jsonb_array_elements(public.event_dashboard(:'ev')->'alerts') with ordinality x(a, o)),
  'refusal_spike:5:Porte Wx,capacity_full:10:-');

-- Canal temps réel : propriétaire et gestionnaires seulement -----------------------
select test.check('Canal : gestionnaire autorisé',
  private.can_watch_dashboard('dashboard:' || :'ev')::text, 'true');
select test.login('aaaaaaaa-7000-0000-0000-000000000004');
select test.check('Canal : contrôleur refusé, sujet invalide refusé',
  private.can_watch_dashboard('dashboard:' || :'ev')::text || '|'
  || private.can_watch_dashboard('dashboard:pas-un-id')::text || '|'
  || private.can_watch_dashboard('autre:' || :'ev')::text,
  'false|false|false');
select test.login(null);
reset role;

-- Sur Supabase : signal envoyé à chaque tentative, politique en place ---------------
create function pg_temp.realtime_wx(p_topic text) returns text
language plpgsql as $$
declare
  v_count integer;
  v_policy integer;
begin
  if to_regclass('realtime.messages') is null then
    return 'absent';
  end if;
  select count(*) into v_policy from pg_policies
   where schemaname = 'realtime' and tablename = 'messages' and policyname = 'tikeo_dashboard_live';
  -- Le service Realtime crée la partition du jour quand un client se connecte :
  -- sans elle, realtime.send n'écrit rien (avertissement), le scan passe.
  if not exists (
    select 1 from pg_inherits i join pg_class c on c.oid = i.inhrelid
     where i.inhparent = 'realtime.messages'::regclass
       and c.relname = 'messages_' || to_char(now() at time zone 'UTC', 'YYYY_MM_DD')) then
    return case when v_policy = 1 then 'ok' else 'politique ' || v_policy end;
  end if;
  execute 'select count(*) from realtime.messages where topic = $1 and extension = ''broadcast'''
    into v_count using p_topic;
  return case when v_count > 0 and v_policy = 1 then 'ok'
              else 'messages ' || v_count || ', politique ' || v_policy end;
end;
$$;
select test.check('Realtime : signal et politique (Supabase seulement)',
  (select case when r in ('ok', 'absent') then 'ok' else r end
     from pg_temp.realtime_wx('dashboard:' || :'ev') r), 'ok');
