-- =============================================================================
-- Tikéo — Design d'invitation importé (ADR 0074)
-- =============================================================================
-- PR 3b de `claude/specification-invitations-impression.md` (section 4.3). Un
-- design importé (`kind = 'custom'`) peut être une carte A6 paysage ou
-- portrait, ou une bande, pour une catégorie d'invitations. Le nom de
-- l'invité est écrit sur l'image dans une couleur (`holder_color`) et une
-- police (`holder_font`) choisies, le numéro et la référence dans une
-- couleur (`number_color`). « Auto » est enregistré avec la couleur retenue
-- (`auto_nuit`, `auto_white`). Sur une carte, le QR mesure au moins 2,5 cm à
-- l'impression. Les designs de tickets importés ne changent pas. Rien ne
-- change pour les jetons, la validation, les quotas ni la facturation (même
-- option `custom_design` que les tickets).

-- Le QR d'une carte peut faire moins de 35 % de sa hauteur (2,5 cm au moins,
-- contrôlé par `set_ticket_template`) ; une bande garde la règle des tickets.
alter table public.ticket_category_templates
  drop constraint ticket_category_templates_qr_size_check,
  drop constraint ticket_category_templates_check,
  add constraint ticket_category_templates_qr_size_check
    check (qr_size between 0.1 and 1 and (format <> 'band' or qr_size >= 0.35)),
  add column holder_color text
    check (holder_color in ('auto_nuit', 'auto_white', 'nuit', 'white', 'gold')),
  add column holder_font text check (holder_font in ('simple', 'elegant', 'script')),
  add column number_color text
    check (number_color in ('auto_nuit', 'auto_white', 'nuit', 'white', 'gold')),
  add constraint ticket_category_templates_check check (
    (kind = 'builtin' and builtin_theme is not null and image_path is null
     and invitation_design is null and format = 'band'
     and holder_color is null and holder_font is null and number_color is null)
    or (kind = 'custom' and builtin_theme is null and invitation_design is null
        and image_path is not null
        and image_width is not null and image_height is not null
        and qr_x is not null and qr_y is not null and qr_size is not null
        and ref_x is not null and ref_y is not null
        and (holder_color is null) = (holder_font is null)
        and (holder_color is null) = (number_color is null)
        and (format = 'band' or holder_color is not null))
    or (kind = 'invitation' and invitation_design is not null and builtin_theme is null
        and image_path is null
        and holder_color is null and holder_font is null and number_color is null)
  );

-- Modèle en JSON : format d'un design importé en carte, couleurs et police
-- (corps de 7800).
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
           'format', case when m.kind = 'invitation' or m.format <> 'band' then m.format end,
           'holder_color', m.holder_color, 'holder_font', m.holder_font,
           'number_color', m.number_color))
    from public.ticket_category_templates m
   where m.category_id = p_category_id
$$;

-- Enregistrement : design d'invitation importé (corps de 7800).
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
  v_holder_color text;
  v_holder_font text;
  v_number_color text;
  v_card_w real;
  v_card_h real;
  v_ratio real;
  v_printed_h real;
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
          holder_color = null, holder_font = null, number_color = null,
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
          holder_color = null, holder_font = null, number_color = null,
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
    -- Design d'invitation importé (ADR 0074) : format carte A6 ou bande,
    -- couleur et police du nom de l'invité, couleur du numéro.
    v_format := coalesce(p_template->>'format', 'band');
    v_holder_color := p_template->>'holder_color';
    v_holder_font := p_template->>'holder_font';
    v_number_color := p_template->>'number_color';
    if v_format not in ('band', 'a6_landscape', 'a6_portrait')
       or v_holder_color not in ('auto_nuit', 'auto_white', 'nuit', 'white', 'gold')
       or v_number_color not in ('auto_nuit', 'auto_white', 'nuit', 'white', 'gold')
       or v_holder_font not in ('simple', 'elegant', 'script')
       or (v_holder_color is null) <> (v_holder_font is null)
       or (v_holder_color is null) <> (v_number_color is null)
       or (v_format <> 'band' and v_holder_color is null)
       or (v_holder_color is not null and v_holder_x is null) then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Placement invalide.';
    end if;
    if (v_format <> 'band' or v_holder_color is not null) and not v_is_invitation then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Design réservé aux catégories d''invitations.';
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
    if v_format = 'band' then
      if v_qr_size < 0.35 then
        raise exception 'template_qr_too_small'
          using errcode = '22023', detail = 'Le QR doit occuper au moins 35 % de la hauteur du ticket.';
      end if;
    else
      -- Carte A6 : proportions à 6 % près, 600 px sur le grand côté, QR d'au
      -- moins 2,5 cm une fois la carte imprimée à taille réelle (l'image est
      -- posée dans la carte sans être déformée).
      v_card_w := case v_format when 'a6_landscape' then 148 else 105 end;
      v_card_h := case v_format when 'a6_landscape' then 105 else 148 end;
      v_ratio := (v_w::real / v_h) / (v_card_w / v_card_h);
      if v_ratio not between 0.94 and 1.06 or greatest(v_w, v_h) < 600 then
        raise exception 'template_format_invalid'
          using errcode = '22023',
                detail = 'Image aux proportions d''une carte A6 attendue (600 px au moins).';
      end if;
      v_printed_h := least(v_card_h, v_card_w * v_h / v_w);
      if v_qr_size * v_printed_h < 24.99 then
        raise exception 'template_qr_too_small'
          using errcode = '22023', detail = 'Le QR doit mesurer au moins 2,5 cm à l''impression.';
      end if;
    end if;
    if v_qr_y + v_qr_size > 1.0001 or v_qr_x + v_qr_size * v_h / v_w > 1.0001 then
      raise exception 'template_invalid'
        using errcode = '22023', detail = 'Le QR dépasse du ticket.';
    end if;
    insert into public.ticket_category_templates
      (category_id, kind, single_font_title, image_path, image_width, image_height,
       qr_x, qr_y, qr_size, ref_x, ref_y, holder_x, holder_y, format,
       holder_color, holder_font, number_color, updated_by, updated_at)
    values (p_category_id, 'custom', false, v_path, v_w, v_h,
            v_qr_x, v_qr_y, v_qr_size, v_ref_x, v_ref_y, v_holder_x, v_holder_y, v_format,
            v_holder_color, v_holder_font, v_number_color, v_actor, now())
    on conflict (category_id) do update
      set kind = 'custom', builtin_theme = null, single_font_title = false,
          image_path = excluded.image_path, image_width = excluded.image_width,
          image_height = excluded.image_height, qr_x = excluded.qr_x, qr_y = excluded.qr_y,
          qr_size = excluded.qr_size, ref_x = excluded.ref_x, ref_y = excluded.ref_y,
          holder_x = excluded.holder_x, holder_y = excluded.holder_y,
          cover_x = null, cover_y = null, cover_zoom = null,
          invitation_design = null, format = excluded.format,
          holder_color = excluded.holder_color, holder_font = excluded.holder_font,
          number_color = excluded.number_color,
          updated_by = v_actor, updated_at = now();
    -- Journal : le format seulement pour une carte (inchangé pour les tickets).
    if v_format = 'band' then
      v_format := null;
    end if;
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
