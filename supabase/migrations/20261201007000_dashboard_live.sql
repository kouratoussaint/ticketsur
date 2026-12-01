-- =============================================================================
-- 7000 — Tableau de bord en temps réel et alertes (ADR 0060)
--
-- Chaque tentative de scan :
--   1. envoie un signal sur le canal privé Realtime `dashboard:<événement>`
--      (aucune donnée : l'app relit `event_dashboard`) ; seuls le
--      propriétaire et les gestionnaires peuvent l'écouter ;
--   2. vérifie les alertes du promoteur : 90 % puis 100 % de la capacité
--      (une fois par événement), pic de refus à une porte (5 refus en
--      5 minutes, doubles scans exclus ; au plus une alerte par porte et par
--      30 minutes). Propriétaire et gestionnaires sont prévenus (réglage
--      personnel « Alertes du tableau de bord », activé par défaut).
-- Ni le signal ni les alertes ne peuvent faire échouer un scan.
--
--   22023 alerts_invalid
-- =============================================================================

-- Réglage personnel -------------------------------------------------------------
alter table public.profiles add column dashboard_alerts boolean not null default true;

create function public.set_dashboard_alerts(p_enabled boolean)
returns boolean
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_actor uuid := private.require_wallet_user();
begin
  if p_enabled is null then
    raise exception 'alerts_invalid'
      using errcode = '22023', detail = 'Choix des alertes manquant.';
  end if;
  update public.profiles p set dashboard_alerts = p_enabled where p.id = v_actor;
  return p_enabled;
end;
$$;
revoke all on function public.set_dashboard_alerts(boolean) from public, anon;
grant execute on function public.set_dashboard_alerts(boolean) to authenticated;

-- Profil (corps de 3500 + alertes).
drop function public.my_profile();
create function public.my_profile()
returns table (
  id uuid, display_name text, avatar_path text, phone text, locale text,
  deletion_requested_at timestamptz, event_reminders boolean, dashboard_alerts boolean
)
language sql
stable
security invoker
set search_path = ''
as $$
  select p.id, p.display_name, p.avatar_path, p.phone, p.locale, p.deletion_requested_at,
         p.event_reminders, p.dashboard_alerts
  from public.profiles p
  where p.id = auth.uid()
$$;
revoke all on function public.my_profile() from public, anon;
grant execute on function public.my_profile() to authenticated;

-- Alertes ----------------------------------------------------------------------------
create table private.dashboard_alerts (
  id bigint generated always as identity primary key,
  event_id uuid not null references public.events (id) on delete cascade,
  kind text not null check (kind in ('capacity_90', 'capacity_full', 'refusal_spike')),
  checkpoint_id uuid references public.checkpoints (id) on delete set null,
  value integer not null,
  created_at timestamptz not null default now()
);
-- Capacité : une alerte de chaque sorte par événement.
create unique index dashboard_alerts_capacity_once
  on private.dashboard_alerts (event_id, kind) where kind <> 'refusal_spike';
create index dashboard_alerts_event_idx on private.dashboard_alerts (event_id, created_at desc);

-- Envoi immédiat de la file des notifications (sans attendre la tâche des
-- 5 minutes) ; pg_net absent (local, CI) : rien.
create function private.push_kick()
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_url text;
  v_key text;
begin
  select s.value into v_url from private.app_settings s where s.key = 'push_dispatch_url';
  select s.value into v_key from private.app_settings s where s.key = 'publishable_key';
  if v_url is null or v_key is null
     or not exists (select 1 from pg_proc pr join pg_namespace n on n.oid = pr.pronamespace
                     where n.nspname = 'net' and pr.proname = 'http_post') then
    return;
  end if;
  execute 'select net.http_post(url := $1, body := $2, headers := $3, timeout_milliseconds := 30000)'
    using v_url, '{}'::jsonb,
          jsonb_build_object('content-type', 'application/json',
                             'apikey', v_key, 'authorization', 'Bearer ' || v_key);
end;
$$;
revoke all on function private.push_kick() from public, anon, authenticated;

-- Message aux propriétaires et gestionnaires qui gardent les alertes.
create function private.notify_dashboard_alert(
  p_event public.events, p_title_fr text, p_title_en text, p_body_fr text, p_body_en text,
  p_tag text
)
returns integer
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_user uuid;
  v_count integer := 0;
begin
  for v_user in
    select m.user_id from public.organization_members m
      join public.profiles p on p.id = m.user_id
     where m.organization_id = p_event.organization_id and m.active
       and m.role in ('owner', 'manager')
       and p.deleted_at is null and p.dashboard_alerts
  loop
    perform private.notify_user_tagged(v_user, p_title_fr, p_title_en, p_body_fr, p_body_en,
      '/evenements/' || p_event.id || '/tableau-de-bord', p_tag);
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;
revoke all on function private.notify_dashboard_alert(public.events, text, text, text, text, text)
  from public, anon, authenticated;

create function private.dashboard_check_alerts(p_attempt public.scan_attempts)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype;
  v_admitted integer;
  v_kind text;
  v_refused integer;
  v_door text;
  v_sent integer := 0;
begin
  select * into v_event from public.events e where e.id = p_attempt.event_id;
  if not found or v_event.status <> 'in_progress' then
    return;
  end if;

  if p_attempt.outcome = 'accepted' then
    if v_event.capacity is null
       or (select count(*) from private.dashboard_alerts d
            where d.event_id = v_event.id and d.kind <> 'refusal_spike') >= 2 then
      return;
    end if;
    -- Personnes entrées (comme le tableau de bord : un pass compte une fois).
    select count(*) into v_admitted from public.tickets t
     where t.event_id = v_event.id and t.status <> 'revoked' and t.entries_used > 0;
    v_kind := case when v_admitted >= v_event.capacity then 'capacity_full'
                   when v_admitted * 10 >= v_event.capacity * 9 then 'capacity_90' end;
    if v_kind is null then
      return;
    end if;
    -- Capacité atteinte d'un coup : l'alerte des 90 % n'arrivera plus après.
    if v_kind = 'capacity_full' then
      insert into private.dashboard_alerts (event_id, kind, value)
      values (v_event.id, 'capacity_90', v_admitted)
      on conflict do nothing;
    end if;
    insert into private.dashboard_alerts (event_id, kind, value)
    values (v_event.id, v_kind, v_admitted)
    on conflict do nothing;
    if not found then
      return;
    end if;
    if v_kind = 'capacity_full' then
      v_sent := private.notify_dashboard_alert(v_event,
        'Capacité atteinte', 'Capacity reached',
        '« ' || v_event.title || ' » : ' || v_admitted || ' personnes entrées, la capacité ('
          || v_event.capacity || ') est atteinte.',
        '“' || v_event.title || '”: ' || v_admitted || ' people in, capacity ('
          || v_event.capacity || ') reached.',
        'dash-cap-' || v_event.id);
    else
      v_sent := private.notify_dashboard_alert(v_event,
        '90 % de la capacité', '90% of capacity',
        '« ' || v_event.title || ' » : ' || v_admitted || ' personnes entrées sur '
          || v_event.capacity || '.',
        '“' || v_event.title || '”: ' || v_admitted || ' people in out of '
          || v_event.capacity || '.',
        'dash-cap-' || v_event.id);
    end if;
  else
    if p_attempt.checkpoint_id is null
       or exists (select 1 from private.dashboard_alerts d
                   where d.event_id = v_event.id and d.kind = 'refusal_spike'
                     and d.checkpoint_id = p_attempt.checkpoint_id
                     and d.created_at > now() - interval '30 minutes') then
      return;
    end if;
    -- Refus des 5 dernières minutes à cette porte, doubles scans exclus (ADR 0057).
    select count(*) into v_refused
      from public.scan_attempts sa
      left join public.tickets t on t.id = sa.ticket_id
     where sa.event_id = v_event.id
       and sa.checkpoint_id = p_attempt.checkpoint_id
       and sa.outcome <> 'accepted'
       and sa.server_time > now() - interval '5 minutes'
       and not (sa.outcome = 'already_used' and t.last_entry_at is not null
                and sa.server_time >= t.last_entry_at
                and sa.server_time < t.last_entry_at
                                     + make_interval(secs => private.double_scan_seconds()));
    if v_refused < 5 then
      return;
    end if;
    select c.name into v_door from public.checkpoints c where c.id = p_attempt.checkpoint_id;
    insert into private.dashboard_alerts (event_id, kind, checkpoint_id, value)
    values (v_event.id, 'refusal_spike', p_attempt.checkpoint_id, v_refused);
    v_sent := private.notify_dashboard_alert(v_event,
      'Refus en hausse', 'Refusals rising',
      '« ' || v_event.title || ' », ' || coalesce(v_door, 'porte') || ' : ' || v_refused
        || ' refus en 5 minutes.',
      '“' || v_event.title || '”, ' || coalesce(v_door, 'gate') || ': ' || v_refused
        || ' refusals in 5 minutes.',
      'dash-door-' || p_attempt.checkpoint_id);
  end if;
  if v_sent > 0 then
    perform private.push_kick();
  end if;
end;
$$;
revoke all on function private.dashboard_check_alerts(public.scan_attempts)
  from public, anon, authenticated;

-- Après chaque tentative : alertes puis signal Realtime, sans jamais bloquer le scan.
create function private.scan_attempt_live()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  begin
    perform private.dashboard_check_alerts(new);
  exception when others then
    raise warning 'dashboard_check_alerts: %', sqlerrm;
  end;
  if to_regprocedure('realtime.send(jsonb,text,text,boolean)') is not null then
    begin
      execute 'select realtime.send($1, $2, $3, true)'
        using '{}'::jsonb, 'scan', 'dashboard:' || new.event_id::text;
    exception when others then
      raise warning 'realtime.send: %', sqlerrm;
    end;
  end if;
  return null;
end;
$$;
revoke all on function private.scan_attempt_live() from public, anon, authenticated;
create trigger scan_attempts_live
  after insert on public.scan_attempts
  for each row execute function private.scan_attempt_live();

-- Canal `dashboard:<événement>` : propriétaire et gestionnaires seulement.
create function private.can_watch_dashboard(p_topic text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce((
    select private.has_org_role(e.organization_id,
                                array['owner', 'manager']::public.member_role[])
      from public.events e
     where p_topic ~ '^dashboard:[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
       and e.id = substr(p_topic, 11)::uuid), false)
$$;
revoke all on function private.can_watch_dashboard(text) from public, anon;
grant execute on function private.can_watch_dashboard(text) to authenticated;

do $$
begin
  if to_regclass('realtime.messages') is not null then
    execute $p$
      create policy tikeo_dashboard_live on realtime.messages
        for select to authenticated
        using (realtime.messages.extension = 'broadcast'
               and private.can_watch_dashboard((select realtime.topic())))
    $p$;
  end if;
end;
$$;

-- Alertes affichées par le tableau de bord ----------------------------------------
create function private.dashboard_alerts_json(p_event_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
           'kind', a.kind, 'at', a.created_at, 'value', a.value,
           'checkpoint', c.name) order by a.created_at desc, a.id desc), '[]'::jsonb)
    from (
      -- Capacité : la plus haute ; refus : les 30 dernières minutes.
      (select * from private.dashboard_alerts d
        where d.event_id = p_event_id and d.kind <> 'refusal_spike'
        order by d.kind = 'capacity_full' desc
        limit 1)
      union all
      (select * from private.dashboard_alerts d
        where d.event_id = p_event_id and d.kind = 'refusal_spike'
          and d.created_at > now() - interval '30 minutes'
        order by d.created_at desc
        limit 5)
    ) a
    left join public.checkpoints c on c.id = a.checkpoint_id
$$;
revoke all on function private.dashboard_alerts_json(uuid) from public, anon, authenticated;

-- Tableau de bord (corps de 6700 + alertes).
create or replace function public.event_dashboard(p_event_id uuid)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_result jsonb := private.event_dashboard_core(p_event_id);
begin
  -- Droits vérifiés par le corps ; le pack ensuite.
  perform private.billing_require_event(p_event_id, 'live_dashboard');
  return v_result || jsonb_build_object('money', private.event_money(p_event_id),
                                        'alerts', private.dashboard_alerts_json(p_event_id));
end;
$$;
