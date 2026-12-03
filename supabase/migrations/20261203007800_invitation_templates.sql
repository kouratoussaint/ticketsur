-- =============================================================================
-- Tikéo — Modèles d'invitation : 8 modèles, 3 formats (ADR 0073)
-- =============================================================================
-- PR 3a de `claude/specification-invitations-impression.md` (section 4). Un
-- modèle d'invitation (`kind = 'invitation'`, `invitation_design` 1 à 8) se
-- choisit pour une catégorie d'invitations, dans un format : carte A6 paysage,
-- carte A6 portrait ou bande (format d'un ticket). L'import d'un design
-- d'invitation viendra ensuite (PR 3b). Rien ne change pour les jetons, la
-- validation, les quotas ni la facturation.

alter table public.ticket_category_templates
  drop constraint ticket_category_templates_kind_check,
  drop constraint ticket_category_templates_check,
  add column invitation_design smallint check (invitation_design between 1 and 8),
  add column format text not null default 'band'
    check (format in ('band', 'a6_landscape', 'a6_portrait')),
  add constraint ticket_category_templates_kind_check
    check (kind in ('builtin', 'custom', 'invitation')),
  add constraint ticket_category_templates_check check (
    (kind = 'builtin' and builtin_theme is not null and image_path is null
     and invitation_design is null and format = 'band')
    or (kind = 'custom' and builtin_theme is null and invitation_design is null
        and format = 'band' and image_path is not null
        and image_width is not null and image_height is not null
        and qr_x is not null and qr_y is not null and qr_size is not null
        and ref_x is not null and ref_y is not null)
    or (kind = 'invitation' and invitation_design is not null and builtin_theme is null
        and image_path is null)
  );

-- Modèle en JSON : modèle d'invitation et format en plus (corps de 3200).
create or replace function private.template_json(p_category_id uuid)
returns jsonb
language sql
stable
security definer
set search_path = ''
as $$
  select jsonb_strip_nulls(jsonb_build_object(
           'kind', m.kind, 'builtin_theme', m.builtin_theme,
           'single_font_title', m.single_font_title,
           'image_path', m.image_path, 'image_width', m.image_width,
           'image_height', m.image_height, 'qr_x', m.qr_x, 'qr_y', m.qr_y,
           'qr_size', m.qr_size, 'ref_x', m.ref_x, 'ref_y', m.ref_y,
           'holder_x', m.holder_x, 'holder_y', m.holder_y,
           'cover_x', m.cover_x, 'cover_y', m.cover_y, 'cover_zoom', m.cover_zoom,
           'invitation_design', m.invitation_design,
           'format', case when m.kind = 'invitation' then m.format end))
    from public.ticket_category_templates m
   where m.category_id = p_category_id
$$;

-- Enregistrement : modèle d'invitation en plus (corps de 3200).
create or replace function public.set_ticket_template(p_category_id uuid, p_template jsonb)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_event public.events%rowtype;
  v_event_id uuid;
  v_kind text := p_template->>'kind';
  v_theme integer;
  v_path text;
  v_w integer;
  v_h integer;
  v_qr_x real;
  v_qr_y real;
  v_qr_size real;
  v_ref_x real;
  v_ref_y real;
  v_holder_x real;
  v_holder_y real;
  v_cover_x real;
  v_cover_y real;
  v_cover_zoom real;
  v_is_invitation boolean;
  v_design integer;
  v_format text;
begin
  select c.event_id, c.is_invitation into v_event_id, v_is_invitation
    from public.ticket_categories c where c.id = p_category_id;
  if v_event_id is null then
    raise exception 'category_not_found'
      using errcode = '42501', detail = 'Catégorie introuvable ou droits insuffisants.';
  end if;
  v_event := private.lock_managed_event(v_event_id);
  if v_event.status in ('closed', 'archived', 'cancelled') then
    raise exception 'event_locked'
      using errcode = '55000', detail = 'Événement clôturé, annulé ou archivé.';
  end if;

  if p_template is null then
    delete from public.ticket_category_templates m where m.category_id = p_category_id;
    v_kind := 'default';
  elsif v_kind = 'builtin' then
    begin
      v_theme := (p_template->>'builtin_theme')::integer;
    exception when others then
      v_theme := null;
    end;
    if v_theme is null or v_theme not between 1 and 12 then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Modèle inconnu.';
    end if;
    v_cover_x := private.template_share(p_template, 'cover_x', 0, 1);
    v_cover_y := private.template_share(p_template, 'cover_y', 0, 1);
    v_cover_zoom := private.template_share(p_template, 'cover_zoom', 1, 3);
    insert into public.ticket_category_templates
      (category_id, kind, builtin_theme, single_font_title, cover_x, cover_y, cover_zoom,
       updated_by, updated_at)
    values (p_category_id, 'builtin', v_theme,
            coalesce((p_template->>'single_font_title')::boolean, false),
            v_cover_x, v_cover_y, v_cover_zoom, v_actor, now())
    on conflict (category_id) do update
      set kind = 'builtin', builtin_theme = excluded.builtin_theme,
          single_font_title = excluded.single_font_title,
          cover_x = excluded.cover_x, cover_y = excluded.cover_y,
          cover_zoom = excluded.cover_zoom,
          image_path = null, image_width = null, image_height = null,
          qr_x = null, qr_y = null, qr_size = null, ref_x = null, ref_y = null,
          holder_x = null, holder_y = null, invitation_design = null, format = 'band',
          updated_by = v_actor, updated_at = now();
  elsif v_kind = 'invitation' then
    -- Modèle d'invitation (ADR 0073) : catégories d'invitations seulement.
    if not v_is_invitation then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Modèle réservé aux catégories d''invitations.';
    end if;
    begin
      v_design := (p_template->>'invitation_design')::integer;
    exception when others then
      v_design := null;
    end;
    v_format := coalesce(p_template->>'format', 'a6_landscape');
    if v_design is null or v_design not between 1 and 8
       or v_format not in ('band', 'a6_landscape', 'a6_portrait') then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Modèle d''invitation inconnu.';
    end if;
    insert into public.ticket_category_templates
      (category_id, kind, single_font_title, invitation_design, format, updated_by, updated_at)
    values (p_category_id, 'invitation', false, v_design, v_format, v_actor, now())
    on conflict (category_id) do update
      set kind = 'invitation', builtin_theme = null, single_font_title = false,
          invitation_design = excluded.invitation_design, format = excluded.format,
          image_path = null, image_width = null, image_height = null,
          qr_x = null, qr_y = null, qr_size = null, ref_x = null, ref_y = null,
          holder_x = null, holder_y = null, cover_x = null, cover_y = null, cover_zoom = null,
          updated_by = v_actor, updated_at = now();
  elsif v_kind = 'custom' then
    v_path := p_template->>'image_path';
    begin
      v_w := (p_template->>'image_width')::integer;
      v_h := (p_template->>'image_height')::integer;
      v_qr_x := (p_template->>'qr_x')::real;
      v_qr_y := (p_template->>'qr_y')::real;
      v_qr_size := (p_template->>'qr_size')::real;
      v_ref_x := (p_template->>'ref_x')::real;
      v_ref_y := (p_template->>'ref_y')::real;
    exception when others then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Placement invalide.';
    end;
    v_holder_x := private.template_share(p_template, 'holder_x', 0, 1);
    v_holder_y := private.template_share(p_template, 'holder_y', 0, 1);
    if (v_holder_x is null) <> (v_holder_y is null) then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Placement invalide.';
    end if;
    if v_path is null
       or split_part(v_path, '/', 1) <> v_event.organization_id::text
       or split_part(v_path, '/', 2) <> v_event.id::text
       or not private.can_manage_event_cover(v_path)
       or not exists (select 1 from storage.objects o
                       where o.bucket_id = 'event-covers' and o.name = v_path) then
      raise exception 'template_image_invalid'
        using errcode = '22023', detail = 'Image du modèle introuvable ou mal placée.';
    end if;
    if v_w is null or v_h is null or v_w not between 200 and 6000 or v_h not between 100 and 6000
       or v_qr_x is null or v_qr_y is null or v_qr_size is null
       or v_ref_x is null or v_ref_y is null
       or v_qr_x < 0 or v_qr_y < 0 or v_ref_x not between 0 and 1 or v_ref_y not between 0 and 1 then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Placement invalide.';
    end if;
    if v_qr_size < 0.35 then
      raise exception 'template_qr_too_small'
        using errcode = '22023', detail = 'Le QR doit occuper au moins 35 % de la hauteur du ticket.';
    end if;
    if v_qr_y + v_qr_size > 1.0001 or v_qr_x + v_qr_size * v_h / v_w > 1.0001 then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Le QR dépasse du ticket.';
    end if;
    insert into public.ticket_category_templates
      (category_id, kind, single_font_title, image_path, image_width, image_height,
       qr_x, qr_y, qr_size, ref_x, ref_y, holder_x, holder_y, updated_by, updated_at)
    values (p_category_id, 'custom', false, v_path, v_w, v_h,
            v_qr_x, v_qr_y, v_qr_size, v_ref_x, v_ref_y, v_holder_x, v_holder_y, v_actor, now())
    on conflict (category_id) do update
      set kind = 'custom', builtin_theme = null, single_font_title = false,
          image_path = excluded.image_path, image_width = excluded.image_width,
          image_height = excluded.image_height, qr_x = excluded.qr_x, qr_y = excluded.qr_y,
          qr_size = excluded.qr_size, ref_x = excluded.ref_x, ref_y = excluded.ref_y,
          holder_x = excluded.holder_x, holder_y = excluded.holder_y,
          cover_x = null, cover_y = null, cover_zoom = null,
          invitation_design = null, format = 'band',
          updated_by = v_actor, updated_at = now();
  else
    raise exception 'template_invalid'
      using errcode = '22023', detail = 'Modèle inconnu.';
  end if;

  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, v_actor, 'ticket_template.updated', 'event', v_event.id,
          jsonb_strip_nulls(jsonb_build_object('kind', v_kind, 'design', v_design,
                                               'format', v_format)));
end;
$$;

-- Duplication : modèles d'invitation recopiés comme les thèmes (corps de 7700).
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

  -- Thèmes intégrés et modèles d'invitation (ADR 0073), catégorie retrouvée
  -- par son nom (unique par événement).
  insert into public.ticket_category_templates
    (category_id, kind, builtin_theme, single_font_title, cover_x, cover_y, cover_zoom,
     invitation_design, format, updated_by, updated_at)
  select n.id, m.kind, m.builtin_theme, m.single_font_title, m.cover_x, m.cover_y,
         m.cover_zoom, m.invitation_design, m.format, v_actor, now()
    from public.ticket_category_templates m
    join public.ticket_categories o on o.id = m.category_id and o.event_id = p_event_id
    join public.ticket_categories n on n.event_id = v_id and n.name = o.name
   where m.kind in ('builtin', 'invitation');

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
