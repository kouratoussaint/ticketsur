-- =============================================================================
-- 6900 — Badge « Structure vérifiée » (ADR 0059)
--
-- L'équipe Tikéo vérifie une structure hors de l'app puis la marque vérifiée
-- depuis la console (permission « org_status »). Le badge s'affiche sur la
-- fiche publique d'un événement, la page de la structure et le Profil.
-- Changer le nom d'une structure vérifiée retire le badge (contre l'usurpation).
--
--   P0002 organization_not_found ; 22023 reason_required (motif de retrait)
-- =============================================================================

alter table public.organizations
  add column verified_at timestamptz,
  add column verified_by uuid references public.profiles (id) on delete set null;

-- Le badge tombe quand le nom change.
create function private.organizations_verification_lapse()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if old.verified_at is not null and new.name is distinct from old.name
     and new.verified_at is not distinct from old.verified_at then
    new.verified_at := null;
    new.verified_by := null;
    insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
    values (new.id, auth.uid(), 'organization.verification_lapsed', 'organization', new.id, '{}'::jsonb);
  end if;
  return new;
end;
$$;
revoke all on function private.organizations_verification_lapse() from public, anon, authenticated;
create trigger organizations_verification_lapse
  before update of name on public.organizations
  for each row execute function private.organizations_verification_lapse();

create function public.admin_set_organization_verified(
  p_organization_id uuid,
  p_verified boolean,
  p_reason text default null,
  p_notify boolean default null
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_org public.organizations%rowtype;
  v_reason text;
begin
  perform private.require_admin('org_status');
  v_org := private.lock_console_organization(p_organization_id);
  -- Retirer le badge demande un motif ; le donner, non (motif facultatif).
  if coalesce(p_verified, false) then
    v_reason := nullif(btrim(coalesce(p_reason, '')), '');
    -- Le journal de la console exige un motif : texte par défaut.
    v_reason := case when v_reason is null then 'Structure vérifiée'
                     else private.clean_admin_reason(v_reason) end;
  else
    v_reason := private.clean_admin_reason(p_reason);
  end if;
  if coalesce(p_verified, false) = (v_org.verified_at is not null) then
    return jsonb_build_object('verified', v_org.verified_at is not null,
                              'verified_at', v_org.verified_at);
  end if;
  update public.organizations o
     set verified_at = case when p_verified then now() end,
         verified_by = case when p_verified then auth.uid() end,
         updated_at = now()
   where o.id = p_organization_id
  returning * into v_org;
  perform private.log_admin_action(
    case when p_verified then 'admin.organization_verified' else 'admin.organization_unverified' end,
    'organization', p_organization_id, v_reason, '{}'::jsonb, p_organization_id);
  if private.should_notify(p_notify) then
    if p_verified then
      perform private.notify_user(v_org.owner_id,
        'Structure vérifiée', 'Organization verified',
        '« ' || v_org.name || ' » porte maintenant le badge « Structure vérifiée » sur Tikéo.',
        '“' || v_org.name || '” now shows the “Verified organization” badge on Tikéo.');
    else
      perform private.notify_user(v_org.owner_id,
        'Badge retiré', 'Badge removed',
        'L''équipe Tikéo a retiré le badge « Structure vérifiée » de « ' || v_org.name || ' ». Motif : ' || v_reason,
        'The Tikéo team removed the “Verified organization” badge from “' || v_org.name || '”. Reason: ' || v_reason);
    end if;
  end if;
  return jsonb_build_object('verified', v_org.verified_at is not null,
                            'verified_at', v_org.verified_at);
end;
$$;
revoke all on function public.admin_set_organization_verified(uuid, boolean, text, boolean) from public, anon;
grant execute on function public.admin_set_organization_verified(uuid, boolean, text, boolean) to authenticated;

-- Fiche publique et page de la structure (corps de 5500 et 5700).
create or replace function public.public_event(p_event_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype;
  v_org public.organizations%rowtype;
begin
  select * into v_event from public.events e where e.id = p_event_id;
  if not found or not private.is_listed(v_event) then
    raise exception 'event_not_found'
      using errcode = '42501', detail = 'Événement introuvable ou non public.';
  end if;
  select * into v_org from public.organizations o where o.id = v_event.organization_id;
  return jsonb_build_object(
    'id', v_event.id,
    'title', v_event.title,
    'kind', v_event.kind,
    'description', v_event.description,
    'starts_at', v_event.starts_at,
    'ends_at', v_event.ends_at,
    'timezone', v_event.timezone,
    'venue', v_event.venue,
    'venue_address', v_event.venue_address,
    'city', v_event.city,
    'latitude', v_event.latitude,
    'longitude', v_event.longitude,
    'cover_path', v_event.cover_path,
    'status', v_event.status,
    'organization', jsonb_build_object(
      'id', v_org.id,
      'name', v_org.name,
      'logo_path', v_org.logo_path,
      'public_phone', v_org.public_phone,
      'verified', v_org.verified_at is not null),
    'categories', coalesce((
      select jsonb_agg(jsonb_build_object('name', c.name, 'indicative_price', c.indicative_price)
                       order by c.created_at, c.name)
      from public.ticket_categories c
      where c.event_id = v_event.id and not c.is_invitation), '[]'::jsonb)
  );
end;
$$;

create or replace function public.public_organization(p_organization_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_org public.organizations%rowtype;
begin
  select * into v_org from public.organizations o
   where o.id = p_organization_id and o.status = 'active';
  if not found then
    raise exception 'organization_not_found'
      using errcode = 'P0002', detail = 'Structure introuvable.';
  end if;
  return jsonb_build_object(
    'id', v_org.id,
    'name', v_org.name,
    'city', v_org.city,
    'logo_path', v_org.logo_path,
    'public_phone', v_org.public_phone,
    'created_at', v_org.created_at,
    'description', v_org.public_description,
    'facebook_url', v_org.facebook_url,
    'instagram_url', v_org.instagram_url,
    'tiktok_url', v_org.tiktok_url,
    'verified', v_org.verified_at is not null,
    'verified_at', v_org.verified_at,
    'followers', (select count(*) from public.organization_followers f
                   where f.organization_id = v_org.id),
    'following', auth.uid() is not null and exists (
                   select 1 from public.organization_followers f
                    where f.organization_id = v_org.id and f.user_id = auth.uid()),
    'past_events', (
      select count(*) from public.events e
       where e.organization_id = v_org.id
         and e.is_public and e.public_blocked_at is null
         and e.status in ('published', 'in_progress', 'closed', 'archived')
         and e.ends_at <= now()),
    'events', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', e.id, 'title', e.title, 'kind', e.kind,
               'starts_at', e.starts_at, 'ends_at', e.ends_at, 'timezone', e.timezone,
               'venue', e.venue, 'city', e.city, 'cover_path', e.cover_path,
               'organization_name', v_org.name,
               'min_price', (select min(c.indicative_price) from public.ticket_categories c
                              where c.event_id = e.id and not c.is_invitation))
             order by e.starts_at, e.title, e.id)
        from (select * from public.events e
               where e.organization_id = v_org.id and private.is_listed(e)
               order by e.starts_at, e.title, e.id
               limit 50) e), '[]'::jsonb));
end;
$$;

-- Mes structures (corps de 5700) et console (corps de 5000).
drop function public.my_organizations();
create function public.my_organizations()
returns table (
  id uuid, name text, slug text, role public.member_role,
  logo_path text, phone text, contact_email text, city text, public_phone text,
  public_description text, facebook_url text, instagram_url text, tiktok_url text,
  verified_at timestamptz
)
language sql
stable
security invoker
set search_path = ''
as $$
  select o.id, o.name, o.slug, m.role, o.logo_path, o.phone, o.contact_email, o.city,
         o.public_phone, o.public_description, o.facebook_url, o.instagram_url, o.tiktok_url,
         o.verified_at
  from public.organization_members m
  join public.organizations o on o.id = m.organization_id
  where m.user_id = auth.uid()
    and m.active
    and o.status = 'active'
  order by o.created_at, o.name
$$;
revoke all on function public.my_organizations() from public, anon;
grant execute on function public.my_organizations() to authenticated;

drop function public.admin_organizations(text, public.account_status, integer, integer);
create function public.admin_organizations(
  p_search text default null,
  p_status public.account_status default null,
  p_limit integer default 30,
  p_offset integer default 0
)
returns table (
  id uuid,
  name text,
  slug text,
  status public.account_status,
  created_at timestamptz,
  owner_name text,
  members integer,
  events integer,
  tickets integer,
  last_event_at timestamptz,
  disabled_at timestamptz,
  disabled_reason text,
  closed_at timestamptz,
  verified_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_search text := nullif(private.fold(trim(coalesce(p_search, ''))), '');
begin
  perform private.require_platform_admin();
  if p_limit is null or p_limit not between 1 and 50 or p_offset is null or p_offset < 0 then
    raise exception 'page_invalid' using errcode = '22023', detail = 'Page invalide.';
  end if;
  return query
  select o.id, o.name, o.slug, o.status, o.created_at,
         pr.display_name,
         (select count(*)::integer from public.organization_members m
           where m.organization_id = o.id and m.active),
         (select count(*)::integer from public.events e where e.organization_id = o.id),
         (select count(*)::integer from public.tickets t
           join public.events e on e.id = t.event_id where e.organization_id = o.id),
         (select max(e.starts_at) from public.events e where e.organization_id = o.id),
         o.disabled_at, o.disabled_reason, o.closed_at, o.verified_at
    from public.organizations o
    join public.profiles pr on pr.id = o.owner_id
   where o.trashed_at is null and o.purged_at is null
     and (p_status is null or o.status = p_status)
     and (v_search is null
          or private.fold(o.name) like '%' || v_search || '%'
          or o.slug like '%' || v_search || '%')
   order by o.created_at desc, o.id
   limit p_limit offset p_offset;
end;
$$;
revoke all on function public.admin_organizations(text, public.account_status, integer, integer) from public, anon;
grant execute on function public.admin_organizations(text, public.account_status, integer, integer) to authenticated;

create or replace function public.admin_organization_detail(p_organization_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_org public.organizations%rowtype;
  v_plan jsonb;
begin
  perform private.require_platform_admin();
  select * into v_org from public.organizations o where o.id = p_organization_id;
  if not found then
    raise exception 'organization_not_found'
      using errcode = 'P0002', detail = 'Structure introuvable.';
  end if;
  v_plan := private.billing_account_plan(v_org.owner_id);
  return jsonb_build_object(
    'id', v_org.id,
    'name', v_org.name,
    'slug', v_org.slug,
    'status', v_org.status,
    'created_at', v_org.created_at,
    'logo_path', v_org.logo_path,
    'phone', v_org.phone,
    'contact_email', v_org.contact_email,
    'city', v_org.city,
    'public_phone', v_org.public_phone,
    'disabled_at', v_org.disabled_at,
    'disabled_reason', v_org.disabled_reason,
    'closed_at', v_org.closed_at,
    'verified_at', v_org.verified_at,
    'trashed_at', v_org.trashed_at,
    'purged_at', v_org.purged_at,
    'purge_due_at', v_org.trashed_at + interval '30 days',
    'owner', (select jsonb_build_object('id', p.id, 'display_name', p.display_name,
                                        'email', u.email)
                from public.profiles p left join auth.users u on u.id = p.id
               where p.id = v_org.owner_id),
    'members', coalesce((
      select jsonb_agg(jsonb_build_object(
               'user_id', m.user_id, 'display_name', p.display_name, 'email', u.email,
               'role', m.role, 'active', m.active, 'joined_at', m.created_at)
             order by m.active desc,
                      case m.role when 'owner' then 0 when 'manager' then 1 else 2 end,
                      p.display_name)
        from public.organization_members m
        join public.profiles p on p.id = m.user_id
        left join auth.users u on u.id = m.user_id
       where m.organization_id = v_org.id), '[]'::jsonb),
    'invitations', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', i.id, 'role', i.role, 'code_hint', i.code_hint,
               'created_at', i.created_at, 'expires_at', i.expires_at,
               'uses', i.uses, 'max_uses', i.max_uses) order by i.created_at desc)
        from public.organization_invitations i
       where i.organization_id = v_org.id and i.revoked_at is null
         and i.expires_at > now() and i.uses < i.max_uses), '[]'::jsonb),
    'events_total', (select count(*) from public.events e where e.organization_id = v_org.id),
    'events_upcoming', (select count(*) from public.events e
                         where e.organization_id = v_org.id and e.ends_at > now()
                           and e.status in ('draft', 'published', 'in_progress')),
    'events', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', x.id, 'title', x.title, 'status', x.status, 'starts_at', x.starts_at,
               'tickets', x.tickets, 'admitted', x.admitted)
             order by x.starts_at desc)
        from (select e.id, e.title, e.status, e.starts_at,
                     (select count(*) from public.tickets t where t.event_id = e.id) as tickets,
                     (select count(*) from public.tickets t
                       where t.event_id = e.id and t.status <> 'revoked'
                         and t.entries_used > 0) as admitted
                from public.events e where e.organization_id = v_org.id
               order by e.starts_at desc limit 20) x), '[]'::jsonb),
    'tickets_issued', (select count(*) from public.tickets t
                        join public.events e on e.id = t.event_id
                       where e.organization_id = v_org.id),
    'tickets_admitted', (select count(*) from public.tickets t
                          join public.events e on e.id = t.event_id
                         where e.organization_id = v_org.id and t.status <> 'revoked'
                           and t.entries_used > 0),
    'pack_name', v_plan->'snapshot'->>'name',
    'pack_ends_at', case when v_plan->>'subscription_id' is not null
                         then v_plan->>'period_end' end,
    'invoices', (select count(*) from public.billing_invoices b
                   join public.events e on e.id = b.event_id
                  where e.organization_id = v_org.id),
    'invoices_due', (select count(*) from public.billing_invoices b
                       join public.events e on e.id = b.event_id
                      where e.organization_id = v_org.id and b.status = 'due'),
    'actions', coalesce((
      select jsonb_agg(jsonb_build_object(
               'action', a.action, 'at', a.created_at, 'reason', a.reason,
               'by', coalesce(p.display_name, '—')) order by a.created_at desc, a.id desc)
        from (select * from private.admin_action_log l
               where l.target_id = v_org.id
               order by l.created_at desc, l.id desc limit 20) a
        left join public.profiles p on p.id = a.actor_id), '[]'::jsonb));
end;
$$;
