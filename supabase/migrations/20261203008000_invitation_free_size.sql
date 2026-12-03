-- =============================================================================
-- Tikéo — Design d'invitation importé : proportions libres, taille à
-- l'impression (ADR 0075)
-- =============================================================================
-- Demande de Toussaint (3/12, 18 h 24) : ne plus imposer la taille du design
-- d'invitation importé, mais bien le gérer. Une carte importée a maintenant
-- des proportions libres (1:4 à 4:1, 400 px au moins sur le grand côté) et
-- une taille à l'impression (`card_size`) : A6 (4 par feuille A4), A5 (2) ou
-- A4 (1). Pour un design importé, `format` dit l'orientation de la carte
-- (`a6_landscape` = à l'horizontale, `a6_portrait` = en hauteur) et
-- `card_size` la taille du cadre où l'image est posée sans être déformée. Le
-- QR mesure toujours au moins 2,5 cm à l'impression. Rien ne change pour les
-- modèles d'invitation, les designs de tickets, les jetons, la validation,
-- les quotas ni la facturation.

-- Une carte A4 garde un QR de 2,5 cm avec moins de 10 % de sa hauteur.
alter table public.ticket_category_templates
  drop constraint ticket_category_templates_qr_size_check,
  add constraint ticket_category_templates_qr_size_check
    check (qr_size between 0.05 and 1 and (format <> 'band' or qr_size >= 0.35)),
  add column card_size text not null default 'a6'
    check (card_size in ('a6', 'a5', 'a4')),
  add constraint ticket_category_templates_card_size_kind_check
    check (card_size = 'a6' or (kind = 'custom' and format <> 'band'));

-- Modèle en JSON : taille à l'impression d'une carte importée (corps de 7900).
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
           'number_color', m.number_color,
           'card_size', case when m.card_size <> 'a6' then m.card_size end))
    from public.ticket_category_templates m
   where m.category_id = p_category_id
$$;

-- Enregistrement : proportions libres et taille à l'impression (corps de 7900).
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
  v_card_size text;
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
          holder_color = null, holder_font = null, number_color = null, card_size = 'a6',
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
          holder_color = null, holder_font = null, number_color = null, card_size = 'a6',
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
    -- Taille à l'impression d'une carte (ADR 0075) : A6, A5 ou A4.
    v_card_size := coalesce(p_template->>'card_size', 'a6');
    if v_card_size not in ('a6', 'a5', 'a4')
       or (v_card_size <> 'a6' and v_format = 'band')
       or v_format not in ('band', 'a6_landscape', 'a6_portrait')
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
      -- Carte (ADR 0075) : proportions libres de 1:4 à 4:1, 400 px au moins
      -- sur le grand côté. L'image est posée sans être déformée dans le cadre
      -- de sa taille (A6 148 × 105 mm, A5 210 × 148, A4 297 × 210 ; en
      -- hauteur pour une carte portrait). Le QR mesure au moins 2,5 cm.
      v_card_w := case v_card_size when 'a4' then 297 when 'a5' then 210 else 148 end;
      v_card_h := case v_card_size when 'a4' then 210 when 'a5' then 148 else 105 end;
      if v_format = 'a6_portrait' then
        v_ratio := v_card_w;
        v_card_w := v_card_h;
        v_card_h := v_ratio;
      end if;
      v_ratio := v_w::real / v_h;
      if v_ratio not between 0.25 and 4 or greatest(v_w, v_h) < 400 then
        raise exception 'template_format_invalid'
          using errcode = '22023',
                detail = 'Image de 400 px au moins sur le grand côté, proportions de 1:4 à 4:1.';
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
       holder_color, holder_font, number_color, card_size, updated_by, updated_at)
    values (p_category_id, 'custom', false, v_path, v_w, v_h,
            v_qr_x, v_qr_y, v_qr_size, v_ref_x, v_ref_y, v_holder_x, v_holder_y, v_format,
            v_holder_color, v_holder_font, v_number_color, v_card_size, v_actor, now())
    on conflict (category_id) do update
      set kind = 'custom', builtin_theme = null, single_font_title = false,
          image_path = excluded.image_path, image_width = excluded.image_width,
          image_height = excluded.image_height, qr_x = excluded.qr_x, qr_y = excluded.qr_y,
          qr_size = excluded.qr_size, ref_x = excluded.ref_x, ref_y = excluded.ref_y,
          holder_x = excluded.holder_x, holder_y = excluded.holder_y,
          cover_x = null, cover_y = null, cover_zoom = null,
          invitation_design = null, format = excluded.format,
          holder_color = excluded.holder_color, holder_font = excluded.holder_font,
          number_color = excluded.number_color, card_size = excluded.card_size,
          updated_by = v_actor, updated_at = now();
    -- Journal : le format et la taille seulement pour une carte (inchangé
    -- pour les tickets ; taille A6 non écrite).
    if v_format = 'band' then
      v_format := null;
    end if;
    if v_card_size = 'a6' then
      v_card_size := null;
    end if;
  else
    raise exception 'template_invalid'
      using errcode = '22023', detail = 'Modèle inconnu.';
  end if;

  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, v_actor, 'ticket_template.updated', 'event', v_event.id,
          jsonb_strip_nulls(jsonb_build_object('kind', v_kind, 'design', v_design,
                                               'format', v_format, 'size', v_card_size)));
end;
$$;
