-- =============================================================================
-- Tikéo — Informations affichées sur les tickets et les invitations (ADR 0072)
-- =============================================================================
-- PR 2 de `claude/specification-invitations-impression.md` (section 5).
-- Réglage de l'événement pour les tickets et pour les invitations, que
-- chaque catégorie garde (null = comme l'événement) ou personnalise. Clés
-- fixes et booléennes ; textes `free_text_value` (80) et `formula_value`
-- (120). Le titre, le logo Tikéo et le QR ne se désactivent pas. Les valeurs
-- par défaut sont celles de l'application (null = rien de réglé).

alter table public.events
  add column ticket_fields jsonb,
  add column invitation_fields jsonb;
alter table public.ticket_categories add column display_fields jsonb;

-- Réglage nettoyé : clés connues seulement, booléens, textes resserrés.
create function private.clean_ticket_fields(p_fields jsonb)
returns jsonb
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_keys text[] := array['photo', 'title', 'tagline', 'datetime', 'venue', 'category_name',
                         'price', 'holder', 'org_logo', 'org_name', 'scan_here', 'number',
                         'reference', 'personal_notice', 'free_text', 'formula', 'entries',
                         'invitation_mention', 'tikeo_logo', 'qr'];
  v_out jsonb := '{}'::jsonb;
  v_key text;
  v_text text;
  v_max integer;
begin
  if p_fields is null or jsonb_typeof(p_fields) = 'null' then
    return null;
  end if;
  if jsonb_typeof(p_fields) <> 'object' then
    raise exception 'ticket_fields_invalid'
      using errcode = '22023', detail = 'Informations affichées illisibles.';
  end if;
  foreach v_key in array v_keys loop
    if p_fields ? v_key then
      if jsonb_typeof(p_fields->v_key) <> 'boolean' then
        raise exception 'ticket_fields_invalid'
          using errcode = '22023', detail = 'Informations affichées illisibles.';
      end if;
      v_out := v_out || jsonb_build_object(v_key, (p_fields->>v_key)::boolean);
    end if;
  end loop;
  if v_out->>'title' = 'false' or v_out->>'qr' = 'false' or v_out->>'tikeo_logo' = 'false' then
    raise exception 'ticket_fields_invalid'
      using errcode = '22023',
            detail = 'Le titre, le logo Tikéo et le QR restent toujours sur le ticket.';
  end if;
  foreach v_key in array array['free_text_value', 'formula_value'] loop
    if p_fields ? v_key and jsonb_typeof(p_fields->v_key) <> 'null' then
      if jsonb_typeof(p_fields->v_key) <> 'string' then
        raise exception 'ticket_fields_invalid'
          using errcode = '22023', detail = 'Informations affichées illisibles.';
      end if;
      v_max := case v_key when 'free_text_value' then 80 else 120 end;
      v_text := private.normalize_text(p_fields->>v_key);
      if char_length(v_text) > v_max then
        raise exception 'ticket_fields_text_too_long'
          using errcode = '22023',
                detail = case v_key
                           when 'free_text_value' then 'Mention libre : 80 caractères au plus.'
                           else 'Formule d''invitation : 120 caractères au plus.'
                         end;
      end if;
      if v_text is not null then
        v_out := v_out || jsonb_build_object(v_key, v_text);
      end if;
    end if;
  end loop;
  return v_out;
end;
$$;
revoke all on function private.clean_ticket_fields(jsonb) from public, anon, authenticated;

-- Ce qu'il faut pour dessiner un ticket d'une catégorie : réglage effectif
-- (catégorie, sinon événement selon tickets ou invitations ; null = valeurs
-- par défaut de l'application), prix indicatif et règle d'entrée.
create function private.ticket_display(p_category public.ticket_categories, p_event public.events)
returns jsonb
language sql
stable
set search_path = ''
as $$
  select jsonb_strip_nulls(jsonb_build_object(
           'fields', coalesce(p_category.display_fields,
                              case when p_category.is_invitation then p_event.invitation_fields
                                   else p_event.ticket_fields end),
           'price', p_category.indicative_price,
           'entry_policy', p_category.entry_policy,
           'max_entries', p_category.max_entries))
$$;
revoke all on function private.ticket_display(public.ticket_categories, public.events)
  from public, anon, authenticated;

-- Réglages d'un événement (propriétaires et gestionnaires) : tickets,
-- invitations, et pour chaque catégorie son réglage propre (null = comme
-- l'événement), son prix indicatif et sa règle d'entrée.
create function public.event_ticket_display(p_event_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype;
begin
  select * into v_event from public.events e where e.id = p_event_id;
  if not found
     or not private.has_org_role(v_event.organization_id,
                                 array['owner','manager']::public.member_role[]) then
    raise exception 'event_not_found'
      using errcode = '42501', detail = 'Événement introuvable ou droits insuffisants.';
  end if;
  -- Sans les valeurs nulles : réglage absent = valeurs par défaut.
  return jsonb_strip_nulls(jsonb_build_object(
    'tickets', v_event.ticket_fields,
    'invitations', v_event.invitation_fields,
    'categories', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'invitation', c.is_invitation, 'fields', c.display_fields,
               'price', c.indicative_price, 'entry_policy', c.entry_policy,
               'max_entries', c.max_entries) order by c.created_at, c.id)
        from public.ticket_categories c
       where c.event_id = p_event_id), '[]'::jsonb)));
end;
$$;
revoke all on function public.event_ticket_display(uuid) from public, anon;
grant execute on function public.event_ticket_display(uuid) to authenticated;

-- Enregistre un réglage : de l'événement ([p_category_id] null ; tickets ou
-- invitations selon [p_invitation]) ou d'une catégorie ([p_fields] null =
-- comme l'événement). Journal : noms des clés changées, jamais les textes.
create function public.set_ticket_fields(
  p_event_id uuid,
  p_category_id uuid,
  p_invitation boolean,
  p_fields jsonb
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_event public.events%rowtype := private.lock_managed_event(p_event_id);
  v_fields jsonb := private.clean_ticket_fields(p_fields);
  v_old jsonb;
  v_category public.ticket_categories%rowtype;
  v_keys text[];
begin
  if v_event.status in ('closed', 'archived', 'cancelled') then
    raise exception 'event_locked'
      using errcode = '55000', detail = 'Événement clôturé, annulé ou archivé.';
  end if;
  if p_category_id is null then
    if p_invitation then
      v_old := v_event.invitation_fields;
      update public.events e set invitation_fields = v_fields where e.id = p_event_id;
    else
      v_old := v_event.ticket_fields;
      update public.events e set ticket_fields = v_fields where e.id = p_event_id;
    end if;
  else
    select * into v_category
      from public.ticket_categories c
     where c.id = p_category_id and c.event_id = p_event_id
       for update;
    if not found then
      raise exception 'category_not_found'
        using errcode = '42501', detail = 'Catégorie introuvable ou droits insuffisants.';
    end if;
    v_old := v_category.display_fields;
    update public.ticket_categories c set display_fields = v_fields where c.id = p_category_id;
  end if;
  select coalesce(array_agg(k order by k collate "C"), array[]::text[]) into v_keys
    from (select jsonb_object_keys(coalesce(v_old, '{}'::jsonb)) as k
          union
          select jsonb_object_keys(coalesce(v_fields, '{}'::jsonb))) keys
   where coalesce(v_old, '{}'::jsonb)->k is distinct from coalesce(v_fields, '{}'::jsonb)->k;
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, v_actor, 'ticket_fields.updated', 'event', v_event.id,
          jsonb_build_object(
            'scope', case when p_category_id is null then 'event' else 'category' end,
            'invitation', case when p_category_id is null then coalesce(p_invitation, false)
                               else v_category.is_invitation end,
            'inherit', p_category_id is not null and v_fields is null,
            'fields', to_jsonb(v_keys)));
  return public.event_ticket_display(p_event_id);
end;
$$;
revoke all on function public.set_ticket_fields(uuid, uuid, boolean, jsonb) from public, anon;
grant execute on function public.set_ticket_fields(uuid, uuid, boolean, jsonb) to authenticated;

-- « Mes tickets » : réglage effectif, prix et règle d'entrée de chaque
-- ticket (colonne `display` ajoutée à la fin ; corps de la migration 5600).
drop function public.my_tickets();
create function public.my_tickets()
returns table (
  ticket_id uuid,
  public_reference text,
  status public.ticket_status,
  redeemed_at timestamptz,
  category_name text,
  is_invitation boolean,
  holder_name text,
  qr_token text,
  event_id uuid,
  event_title text,
  event_status public.event_status,
  starts_at timestamptz,
  ends_at timestamptz,
  timezone text,
  venue text,
  city text,
  kind public.event_kind,
  cover_path text,
  organization_name text,
  event_number integer,
  tagline text,
  organization_logo_path text,
  template jsonb,
  organization_id uuid,
  event_listed boolean,
  display jsonb
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_actor uuid := private.require_wallet_user();
  v_key text := private.vault_secret('ticketsur_qr_encryption_key');
begin
  return query
    select t.id, t.public_reference, t.status, t.redeemed_at, c.name, c.is_invitation,
           t.holder_name,
           case when t.status = 'issued'
                then extensions.pgp_sym_decrypt(s.token_ciphertext, v_key) end,
           e.id, e.title, e.status, e.starts_at, e.ends_at, e.timezone, e.venue, e.city,
           e.kind, e.cover_path, o.name,
           t.event_number, e.tagline, o.logo_path, private.template_json(c.id),
           o.id, private.is_listed(e), private.ticket_display(c, e)
      from public.tickets t
      join public.events e on e.id = t.event_id
      join public.organizations o on o.id = e.organization_id
      join public.ticket_categories c on c.id = t.category_id
      join private.ticket_secrets s on s.ticket_id = t.id
     where t.holder_user_id = v_actor
     order by (e.ends_at < now()), e.starts_at, t.public_reference
     limit 200;
end;
$$;
revoke all on function public.my_tickets() from public, anon;
grant execute on function public.my_tickets() to authenticated;

-- Duplication : réglages de l'événement et des catégories recopiés (corps de
-- la migration 7200).
create or replace function public.duplicate_event(
  p_event_id uuid,
  p_title text,
  p_starts_at timestamptz,
  p_ends_at timestamptz
)
returns uuid
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_source public.events%rowtype;
  v_title text := private.normalize_text(p_title);
  v_id uuid;
begin
  select * into v_source from public.events e where e.id = p_event_id;
  if v_actor is null or not found
     or not private.has_org_role(v_source.organization_id,
                                 array['owner','manager']::public.member_role[]) then
    raise exception 'event_not_found'
      using errcode = '42501', detail = 'Événement introuvable ou droits insuffisants.';
  end if;
  perform private.check_event_fields(v_title, v_source.venue, v_source.timezone,
                                     p_starts_at, p_ends_at, v_source.capacity);

  insert into public.events (organization_id, title, venue, timezone, starts_at, ends_at,
                             capacity, status, created_by, city, country_code, venue_address,
                             latitude, longitude, description, kind, is_public, tagline,
                             ticket_fields, invitation_fields)
  values (v_source.organization_id, v_title, v_source.venue, v_source.timezone, p_starts_at,
          p_ends_at, v_source.capacity, 'draft', v_actor, v_source.city, v_source.country_code,
          v_source.venue_address, v_source.latitude, v_source.longitude, v_source.description,
          v_source.kind, v_source.is_public and v_source.public_blocked_at is null,
          v_source.tagline, v_source.ticket_fields, v_source.invitation_fields)
  returning id into v_id;

  -- Informations affichées comprises (ADR 0072).
  insert into public.ticket_categories (event_id, name, capacity, is_invitation, indicative_price,
                                       entry_policy, max_entries, display_fields)
  select v_id, c.name, c.capacity, c.is_invitation, c.indicative_price, c.entry_policy,
         c.max_entries, c.display_fields
    from public.ticket_categories c where c.event_id = p_event_id;

  -- Thèmes intégrés, catégorie retrouvée par son nom (unique par événement).
  insert into public.ticket_category_templates
    (category_id, kind, builtin_theme, single_font_title, cover_x, cover_y, cover_zoom,
     updated_by, updated_at)
  select n.id, 'builtin', m.builtin_theme, m.single_font_title, m.cover_x, m.cover_y,
         m.cover_zoom, v_actor, now()
    from public.ticket_category_templates m
    join public.ticket_categories o on o.id = m.category_id and o.event_id = p_event_id
    join public.ticket_categories n on n.event_id = v_id and n.name = o.name
   where m.kind = 'builtin';

  -- Badges : catégories (design et informations affichées compris, validité
  -- par défaut remise aux dates du nouvel événement) et réglages ; jamais les
  -- badges eux-mêmes (ADR 0062).
  insert into public.badge_categories (event_id, name, color, photo_required, design, fields)
  select v_id, c.name, c.color, c.photo_required, c.design, c.fields
    from public.badge_categories c where c.event_id = p_event_id;
  insert into public.badge_event_settings (event_id, design, fields, updated_by, updated_at)
  select v_id, s.design, s.fields, v_actor, now()
    from public.badge_event_settings s where s.event_id = p_event_id;

  insert into public.checkpoints (event_id, name, active)
  select v_id, c.name, c.active from public.checkpoints c where c.event_id = p_event_id;

  -- Affectations actives, porte retrouvée par son nom.
  insert into public.event_assignments (event_id, user_id, checkpoint_id, active)
  select v_id, a.user_id, n.id, true
    from public.event_assignments a
    left join public.checkpoints o on o.id = a.checkpoint_id
    left join public.checkpoints n on n.event_id = v_id and n.name = o.name
   where a.event_id = p_event_id and a.active
  on conflict do nothing;

  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_source.organization_id, v_actor, 'event.duplicated', 'event', v_id,
          jsonb_build_object('source', p_event_id));
  return v_id;
end;
$$;
