-- =============================================================================
-- Tikéo — Badges d'accès, PR 1 : base (ADR 0062)
-- =============================================================================
-- Un badge est nominatif et rattaché à un seul événement. Il ouvre toutes les
-- portes de l'événement, autant de fois que nécessaire pendant sa période de
-- validité (dates, fuseau de l'événement). Chaque passage est journalisé.
--
-- * Catégories de badges par événement (nom, couleur, photo obligatoire,
--   validité par défaut), design et informations affichées par événement,
--   modifiables par catégorie ; design importé (image + éléments placés en
--   proportions).
-- * QR propre aux badges : « TB1. » + 43 caractères (le format des tickets
--   « TS1. » ne change pas). Même schéma que les tickets : jeton aléatoire,
--   empreinte HMAC pour la recherche, copie chiffrée pour la réimpression,
--   clés du Vault ; jamais de jeton en clair dans une table ni un journal.
-- * Validation par public.validate_scan (même idempotence, mêmes contrôles
--   d'affectation et de contrôle en cours) ; journal à part
--   (public.badge_passages) : les passages ne comptent ni dans les entrées
--   réelles de la facturation à l'usage, ni dans le tableau de bord du public.
-- * Révocation immédiate, réémission (nouveau badge, nouveau QR), copie vers
--   un autre événement de la même structure.
-- * Options de pack : « access_badges » (badges par événement) et
--   « badge_custom_design » (design importé).
-- * Données personnelles (nom, téléphone, photo) : lisibles par le
--   propriétaire et les gestionnaires ; au scan, le contrôleur reçoit photo,
--   nom, fonction et catégorie. Jamais dans audit_logs (compteurs seulement).
-- =============================================================================

-- -----------------------------------------------------------------------------
-- Tables
-- -----------------------------------------------------------------------------
create table public.badge_categories (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 40),
  color text not null check (color ~ '^#[0-9A-F]{6}$'),
  photo_required boolean not null default false,
  -- Validité par défaut des badges de la catégorie (null : dates de
  -- l'événement).
  valid_from date,
  valid_until date,
  -- Design et informations affichées propres à la catégorie (null : ceux de
  -- l'événement).
  design jsonb check (design is null or jsonb_typeof(design) = 'object'),
  fields jsonb check (fields is null or jsonb_typeof(fields) = 'object'),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (valid_from is null or valid_until is null or valid_from <= valid_until)
);
create unique index badge_categories_event_name_idx
  on public.badge_categories (event_id, lower(name));
alter table public.badge_categories enable row level security;
revoke all on public.badge_categories from anon, authenticated;

-- Design et informations affichées de l'événement (absent : design 01 et
-- informations par défaut).
create table public.badge_event_settings (
  event_id uuid primary key references public.events (id) on delete cascade,
  design jsonb not null check (jsonb_typeof(design) = 'object'),
  fields jsonb not null check (jsonb_typeof(fields) = 'object'),
  updated_by uuid references public.profiles (id) on delete set null,
  updated_at timestamptz not null default now()
);
alter table public.badge_event_settings enable row level security;
revoke all on public.badge_event_settings from anon, authenticated;

create table public.access_badges (
  id uuid primary key default gen_random_uuid(),
  event_id uuid not null references public.events (id) on delete cascade,
  category_id uuid not null references public.badge_categories (id),
  -- Numéro du badge dans l'événement (1, 2, 3…), attribué à l'insertion.
  badge_number integer not null,
  public_reference text not null unique
    check (public_reference ~ '^TB-[2-9A-HJ-NP-Z]{4}-[2-9A-HJ-NP-Z]{4}$'),
  holder_name text not null check (char_length(holder_name) between 1 and 120),
  job_title text check (char_length(job_title) <= 80),
  company text check (char_length(company) <= 80),
  holder_phone text,
  photo_path text,
  -- Période de validité en dates (fuseau de l'événement) ; null : dates de
  -- l'événement.
  valid_from date,
  valid_until date,
  status text not null default 'active' check (status in ('active', 'revoked')),
  revoked_at timestamptz,
  revoked_by uuid references public.profiles (id) on delete set null,
  revoked_reason text check (char_length(revoked_reason) <= 200),
  -- Réémission : badge remplacé (un seul remplaçant par badge).
  replaces_badge_id uuid references public.access_badges (id) on delete set null,
  -- Copie depuis un autre événement.
  copied_from_badge_id uuid references public.access_badges (id) on delete set null,
  passages_count integer not null default 0 check (passages_count >= 0),
  passage_day date,
  passages_on_day integer not null default 0 check (passages_on_day >= 0),
  last_passage_at timestamptz,
  last_checkpoint_id uuid references public.checkpoints (id) on delete set null,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (event_id, badge_number),
  check (valid_from is null or valid_until is null or valid_from <= valid_until),
  check ((status = 'revoked') = (revoked_at is not null))
);
create index access_badges_event_idx on public.access_badges (event_id, category_id);
create index access_badges_photo_idx on public.access_badges (photo_path)
  where photo_path is not null;
create index access_badges_copied_idx on public.access_badges (copied_from_badge_id)
  where copied_from_badge_id is not null;
create unique index access_badges_reissue_idx on public.access_badges (replaces_badge_id)
  where replaces_badge_id is not null;
alter table public.access_badges enable row level security;
revoke all on public.access_badges from anon, authenticated;

-- Secrets des badges : jamais lisibles par les clients.
create table private.badge_secrets (
  badge_id uuid primary key references public.access_badges (id) on delete cascade,
  -- HMAC-SHA256(jeton, poivre Vault) : sert à la recherche au scan.
  token_hmac bytea not null unique,
  -- Copie chiffrée (clé Vault distincte) pour la réimpression autorisée.
  token_ciphertext bytea not null
);

-- Journal des passages (toutes les tentatives sur un badge, acceptées ou
-- refusées). Séparé de scan_attempts : hors entrées réelles et hors tableau
-- de bord du public.
create table public.badge_passages (
  id uuid primary key default gen_random_uuid(),
  scan_request_id uuid references public.scan_requests (id),
  badge_id uuid references public.access_badges (id) on delete cascade,
  actor_id uuid not null references public.profiles (id),
  event_id uuid not null references public.events (id) on delete cascade,
  checkpoint_id uuid references public.checkpoints (id) on delete set null,
  outcome public.scan_result not null,
  server_time timestamptz not null default now(),
  -- Passage accepté : jour (fuseau de l'événement) et numéro dans ce jour.
  passage_day date,
  passage_number integer check (passage_number is null or passage_number >= 1),
  check ((outcome = 'accepted') = (passage_number is not null and passage_day is not null))
);
-- Invariant : jamais deux passages acceptés avec le même numéro le même jour.
create unique index badge_passages_day_number_idx
  on public.badge_passages (badge_id, passage_day, passage_number) where outcome = 'accepted';
create index badge_passages_actor_time_idx on public.badge_passages (actor_id, server_time desc);
create index badge_passages_event_time_idx on public.badge_passages (event_id, server_time desc);
create index badge_passages_badge_time_idx on public.badge_passages (badge_id, server_time desc);
alter table public.badge_passages enable row level security;
revoke all on public.badge_passages from anon, authenticated;

-- -----------------------------------------------------------------------------
-- Numéro, jeton, maintenance
-- -----------------------------------------------------------------------------
-- Numéro attribué à l'insertion, sous le verrou de l'événement (émissions
-- concurrentes sérialisées).
create function private.assign_badge_number()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  perform 1 from public.events e where e.id = new.event_id for update;
  select coalesce(max(b.badge_number), 0) + 1 into new.badge_number
    from public.access_badges b where b.event_id = new.event_id;
  return new;
end;
$$;
revoke all on function private.assign_badge_number() from public, anon, authenticated;
create trigger access_badges_number
  before insert on public.access_badges
  for each row execute function private.assign_badge_number();

-- Jeton de badge : « TB1. » + 32 octets aléatoires en base64url (43 caractères).
create function private.new_badge_token()
returns text
language sql
volatile
set search_path = ''
as $$
  select 'TB1.' || rtrim(translate(encode(extensions.gen_random_bytes(32), 'base64'), '+/', '-_'), '=')
$$;
revoke all on function private.new_badge_token() from public, anon, authenticated;

do $$
declare
  t text;
begin
  foreach t in array array['badge_categories', 'badge_event_settings']
  loop
    execute format(
      'create trigger maintenance_guard before insert or update or delete on public.%I
         for each row execute function private.maintenance_guard()', t);
  end loop;
end;
$$;
-- Badges : création, suppression, modification, révocation ; jamais un
-- passage à l'entrée.
create trigger maintenance_guard before insert or delete on public.access_badges
  for each row execute function private.maintenance_guard();
create trigger maintenance_guard_update before update on public.access_badges
  for each row when (old.passages_count is not distinct from new.passages_count)
  execute function private.maintenance_guard();

-- -----------------------------------------------------------------------------
-- Options de pack
-- -----------------------------------------------------------------------------
create or replace function private.billing_numeric_options()
returns text[]
language sql
immutable
set search_path = ''
as $$
  select array['structures', 'active_events', 'tickets_per_event', 'tickets_per_period',
               'members_per_structure', 'controllers_per_event', 'access_badges']
$$;

create or replace function private.billing_feature_options()
returns text[]
language sql
immutable
set search_path = ''
as $$
  select array['assisted_send', 'bulk_send', 'import', 'export', 'print_sheet',
               'custom_design', 'named_tickets', 'live_dashboard', 'public_catalog',
               'priority_support', 'badge_custom_design']
$$;

create or replace function private.billing_label(p_key text)
returns text
language sql
immutable
set search_path = ''
as $$
  select case p_key
    when 'structures' then 'structures'
    when 'active_events' then 'événements actifs en même temps'
    when 'tickets_per_event' then 'tickets par événement'
    when 'tickets_per_period' then 'tickets sur la période'
    when 'members_per_structure' then 'membres par structure'
    when 'controllers_per_event' then 'contrôleurs par événement'
    when 'access_badges' then 'badges d''accès par événement'
    else p_key
  end
$$;

-- Badges actifs (non révoqués) d'un événement dans la limite du pack. Option
-- absente du pack : illimité (aucune fonctionnalité retirée par oubli).
create function private.billing_on_badges()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_event uuid;
  v_plan jsonb;
begin
  for v_event in select distinct n.event_id from new_rows n loop
    v_plan := private.billing_event_plan(v_event);
    if private.billing_limit(v_plan, 'access_badges') is not null then
      perform private.billing_check_limit(v_plan, 'access_badges',
        (select count(*) from public.access_badges b
          where b.event_id = v_event and b.status <> 'revoked'));
    end if;
  end loop;
  return null;
end;
$$;
revoke all on function private.billing_on_badges() from public, anon, authenticated;
create trigger access_badges_billing
  after insert on public.access_badges
  referencing new table as new_rows
  for each statement execute function private.billing_on_badges();

-- -----------------------------------------------------------------------------
-- Contrôles communs
-- -----------------------------------------------------------------------------
create function private.badge_event_writable(p_event public.events)
returns void
language plpgsql
immutable
set search_path = ''
as $$
begin
  if p_event.status in ('closed', 'archived', 'cancelled') then
    raise exception 'event_locked'
      using errcode = '55000', detail = 'Événement clôturé, annulé ou archivé.';
  end if;
end;
$$;
revoke all on function private.badge_event_writable(public.events) from public, anon, authenticated;

-- Période (dates) incluse dans celle de l'événement (fuseau de l'événement).
create function private.badge_check_period(p_event public.events, p_from date, p_until date)
returns void
language plpgsql
stable
set search_path = ''
as $$
declare
  v_from date := (p_event.starts_at at time zone p_event.timezone)::date;
  v_until date := (p_event.ends_at at time zone p_event.timezone)::date;
begin
  if (p_from is not null and (p_from < v_from or p_from > v_until))
     or (p_until is not null and (p_until < v_from or p_until > v_until))
     or coalesce(p_from, v_from) > coalesce(p_until, v_until) then
    raise exception 'badge_period_invalid'
      using errcode = '22023',
            detail = 'La validité doit être comprise dans les dates de l''événement.';
  end if;
end;
$$;
revoke all on function private.badge_check_period(public.events, date, date) from public, anon, authenticated;

-- Date facultative d'un objet JSON.
create function private.badge_json_date(p_data jsonb, p_key text)
returns date
language plpgsql
immutable
set search_path = ''
as $$
begin
  if p_data->p_key is null or jsonb_typeof(p_data->p_key) = 'null' then
    return null;
  end if;
  return (p_data->>p_key)::date;
exception when others then
  raise exception 'badge_period_invalid' using errcode = '22023', detail = 'Date invalide.';
end;
$$;
revoke all on function private.badge_json_date(jsonb, text) from public, anon, authenticated;

-- Photo déposée dans le dossier <structure>/<événement>/ de l'espace privé.
create function private.badge_check_photo(p_event public.events, p_path text)
returns void
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if p_path is null then
    return;
  end if;
  if p_path !~ ('^' || p_event.organization_id::text || '/' || p_event.id::text
                || '/[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp)$')
     or not exists (select 1 from storage.objects o
                     where o.bucket_id = 'badge-photos' and o.name = p_path) then
    raise exception 'badge_photo_invalid'
      using errcode = '22023', detail = 'Photo introuvable ou mal placée.';
  end if;
end;
$$;
revoke all on function private.badge_check_photo(public.events, text) from public, anon, authenticated;

-- Textes du badge : nom (obligatoire), téléphone (format international),
-- fonction et société (80 caractères au plus).
create function private.badge_check_texts(
  p_name text,
  p_phone text,
  p_job_title text,
  p_company text,
  p_line integer,
  out name text,
  out phone text,
  out job_title text,
  out company text
)
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_where text := case when coalesce(p_line, 0) > 0 then format('Ligne %s : ', p_line) else '' end;
begin
  select h.name, h.phone into name, phone
    from private.check_holder(p_name, p_phone, null, p_line) h;
  if name is null then
    raise exception 'badge_holder_required'
      using errcode = '22023', detail = v_where || 'nom obligatoire.';
  end if;
  job_title := private.normalize_text(p_job_title);
  company := private.normalize_text(p_company);
  if char_length(job_title) > 80 or char_length(company) > 80 then
    raise exception 'badge_text_too_long'
      using errcode = '22023', detail = v_where || 'fonction et société : 80 caractères au plus.';
  end if;
end;
$$;
revoke all on function private.badge_check_texts(text, text, text, text, integer)
  from public, anon, authenticated;

-- Catégorie d'un badge : nom, couleur.
create function private.badge_check_category(p_name text, p_color text, out name text, out color text)
language plpgsql
immutable
set search_path = ''
as $$
begin
  name := private.normalize_text(p_name);
  color := upper(trim(coalesce(p_color, '')));
  if name is null or char_length(name) > 40 then
    raise exception 'badge_category_name_invalid'
      using errcode = '22023', detail = 'Nom de catégorie : 1 à 40 caractères.';
  end if;
  if color !~ '^#[0-9A-F]{6}$' then
    raise exception 'badge_category_color_invalid'
      using errcode = '22023', detail = 'Couleur invalide.';
  end if;
end;
$$;
revoke all on function private.badge_check_category(text, text) from public, anon, authenticated;

-- Catégorie d'un événement géré par l'appelant (événement verrouillé).
create function private.lock_badge_category(
  p_category_id uuid,
  out category public.badge_categories,
  out event public.events
)
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_event_id uuid;
begin
  select c.event_id into v_event_id from public.badge_categories c where c.id = p_category_id;
  if v_event_id is null then
    raise exception 'badge_category_not_found'
      using errcode = '42501', detail = 'Catégorie introuvable ou droits insuffisants.';
  end if;
  event := private.lock_managed_event(v_event_id);
  select c.* into category from public.badge_categories c where c.id = p_category_id for update;
end;
$$;
revoke all on function private.lock_badge_category(uuid) from public, anon, authenticated;

-- Badge d'un événement géré par l'appelant (événement puis badge verrouillés).
create function private.lock_access_badge(
  p_badge_id uuid,
  out badge public.access_badges,
  out event public.events
)
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_event_id uuid;
begin
  select b.event_id into v_event_id from public.access_badges b where b.id = p_badge_id;
  if v_event_id is null then
    raise exception 'badge_not_found'
      using errcode = '42501', detail = 'Badge introuvable ou droits insuffisants.';
  end if;
  event := private.lock_managed_event(v_event_id);
  select b.* into badge from public.access_badges b where b.id = p_badge_id for update;
end;
$$;
revoke all on function private.lock_access_badge(uuid) from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- Design et informations affichées
-- -----------------------------------------------------------------------------
-- Informations affichées par défaut (nom et QR : toujours, non réglables).
create function private.badge_default_fields()
returns jsonb
language sql
immutable
set search_path = ''
as $$
  select '{"photo": true, "job_title": true, "company": true, "category_name": true,
           "category_color": true, "validity": true, "number": true, "event": true,
           "logo": true, "personal_notice": false, "seal": true}'::jsonb
$$;
revoke all on function private.badge_default_fields() from public, anon, authenticated;

create function private.badge_fields(p_fields jsonb)
returns jsonb
language plpgsql
immutable
set search_path = ''
as $$
declare
  v_defaults jsonb := private.badge_default_fields();
  v_key text;
  v_value jsonb;
begin
  if p_fields is null or jsonb_typeof(p_fields) = 'null' then
    return v_defaults;
  end if;
  if jsonb_typeof(p_fields) <> 'object' then
    raise exception 'badge_fields_invalid' using errcode = '22023', detail = 'Informations invalides.';
  end if;
  for v_key, v_value in select f.key, f.value from jsonb_each(p_fields) f loop
    if not v_defaults ? v_key or jsonb_typeof(v_value) <> 'boolean' then
      raise exception 'badge_fields_invalid'
        using errcode = '22023', detail = format('Information non réglable : %s.', v_key);
    end if;
  end loop;
  return v_defaults || p_fields;
end;
$$;
revoke all on function private.badge_fields(jsonb) from public, anon, authenticated;

-- Mise en page d'un design importé : image de l'espace « badge-designs »
-- (dossier de la structure) et éléments placés en proportions (0 à 1) de
-- l'image. QR : largeur en proportion de la largeur, carré, 3 cm au moins.
create function private.badge_layout(p_layout jsonb, p_org uuid, p_format text)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  -- Formats verticaux : A6 105 × 148 mm, carte CR80 54 × 85,6 mm.
  c_width_mm constant numeric := case p_format when 'cr80' then 54 else 105 end;
  c_ratio constant numeric := case p_format when 'cr80' then 85.6 / 54 else 148.0 / 105 end;
  -- 150 ppp au moins.
  c_min_px constant integer := case p_format when 'cr80' then 320 else 600 end;
  c_texts constant text[] := array['name', 'job_title', 'company', 'category', 'validity',
                                   'number', 'event'];
  v_path text;
  v_w integer;
  v_h integer;
  v_key text;
  v_el jsonb;
  v_x numeric;
  v_y numeric;
  v_ew numeric;
  v_eh numeric;
  v_size numeric;
  v_clean jsonb;
  v_out jsonb := '{}'::jsonb;
begin
  if p_layout is null or jsonb_typeof(p_layout) <> 'object' then
    raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Design invalide.';
  end if;
  v_path := p_layout->>'image_path';
  if v_path is null
     or v_path !~ ('^' || p_org::text || '/[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png)$')
     or not exists (select 1 from storage.objects o
                     where o.bucket_id = 'badge-designs' and o.name = v_path) then
    raise exception 'badge_design_image_invalid'
      using errcode = '22023', detail = 'Image du design introuvable ou mal placée.';
  end if;
  begin
    v_w := (p_layout->>'image_width')::integer;
    v_h := (p_layout->>'image_height')::integer;
  exception when others then
    raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Dimensions invalides.';
  end;
  if v_w is null or v_h is null or v_w > 6000 or v_h > 6000 then
    raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Dimensions invalides.';
  end if;
  if v_w < c_min_px then
    raise exception 'badge_design_resolution'
      using errcode = '22023',
            detail = format('Image trop petite : %s pixels de large au moins.', c_min_px);
  end if;
  if abs(v_h::numeric / v_w - c_ratio) > c_ratio * 0.06 then
    raise exception 'badge_design_format'
      using errcode = '22023',
            detail = case p_format when 'cr80'
                       then 'Format attendu : carte verticale (54 × 85,6 mm).'
                       else 'Format attendu : A6 vertical (105 × 148 mm).' end;
  end if;

  if jsonb_typeof(p_layout->'elements') is distinct from 'object'
     or not (p_layout->'elements') ? 'qr' or not (p_layout->'elements') ? 'name' then
    raise exception 'badge_design_invalid'
      using errcode = '22023', detail = 'Le nom et le QR doivent figurer sur le badge.';
  end if;
  for v_key, v_el in select e.key, e.value from jsonb_each(p_layout->'elements') e loop
    if v_key <> all (c_texts || array['photo', 'logo', 'qr']) or jsonb_typeof(v_el) <> 'object' then
      raise exception 'badge_design_invalid'
        using errcode = '22023', detail = format('Élément inconnu : %s.', v_key);
    end if;
    begin
      v_x := (v_el->>'x')::numeric;
      v_y := (v_el->>'y')::numeric;
      v_ew := (v_el->>'w')::numeric;
      v_eh := case when v_key = 'qr' then v_ew * v_w / v_h else (v_el->>'h')::numeric end;
      v_size := (v_el->>'size')::numeric;
    exception when others then
      raise exception 'badge_design_invalid'
        using errcode = '22023', detail = format('Élément mal placé : %s.', v_key);
    end;
    if v_x is null or v_y is null or v_ew is null or v_eh is null
       or v_x < 0 or v_y < 0 or v_ew <= 0 or v_eh <= 0
       or v_x + v_ew > 1.0001 or v_y + v_eh > 1.0001 then
      raise exception 'badge_design_invalid'
        using errcode = '22023', detail = format('Élément mal placé : %s.', v_key);
    end if;
    if v_key = 'qr' and v_ew * c_width_mm < 29.99 then
      raise exception 'badge_design_qr_too_small'
        using errcode = '22023', detail = 'Le QR doit mesurer au moins 3 cm.';
    end if;
    v_clean := jsonb_build_object('x', v_x, 'y', v_y, 'w', v_ew);
    if v_key <> 'qr' then
      v_clean := v_clean || jsonb_build_object('h', v_eh);
    end if;
    if v_key = 'photo' then
      if coalesce(v_el->>'shape', 'rounded') not in ('round', 'rounded') then
        raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Cadre de photo inconnu.';
      end if;
      v_clean := v_clean || jsonb_build_object('shape', coalesce(v_el->>'shape', 'rounded'));
    elsif v_key = any (c_texts) then
      if coalesce(v_el->>'color', 'auto') not in ('auto', 'night', 'white', 'category')
         or coalesce(v_el->>'align', 'center') not in ('start', 'center', 'end')
         or (v_size is not null and (v_size < 0.01 or v_size > 0.2)) then
        raise exception 'badge_design_invalid'
          using errcode = '22023', detail = format('Réglage invalide : %s.', v_key);
      end if;
      v_clean := v_clean || jsonb_strip_nulls(jsonb_build_object(
        'color', coalesce(v_el->>'color', 'auto'),
        'align', coalesce(v_el->>'align', 'center'),
        'size', v_size));
    end if;
    v_out := v_out || jsonb_build_object(v_key, v_clean);
  end loop;
  return jsonb_build_object('image_path', v_path, 'image_width', v_w, 'image_height', v_h,
                            'elements', v_out);
end;
$$;
revoke all on function private.badge_layout(jsonb, uuid, text) from public, anon, authenticated;

-- Design : un des 13 designs Tikéo, ou design importé (A6, carte CR80
-- facultative, bandeau automatique de la couleur de catégorie).
create function private.badge_design(p_design jsonb, p_org uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_design integer;
  v_band boolean;
begin
  if p_design is null or jsonb_typeof(p_design) <> 'object' then
    raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Design inconnu.';
  end if;
  if p_design->>'kind' = 'builtin' then
    begin
      v_design := (p_design->>'design')::integer;
    exception when others then
      v_design := null;
    end;
    if v_design is null or v_design not between 1 and 13 then
      raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Design inconnu.';
    end if;
    return jsonb_build_object('kind', 'builtin', 'design', v_design);
  elsif p_design->>'kind' = 'custom' then
    begin
      v_band := coalesce((p_design->>'auto_band')::boolean, true);
    exception when others then
      raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Design invalide.';
    end;
    return jsonb_strip_nulls(jsonb_build_object(
      'kind', 'custom',
      'a6', private.badge_layout(p_design->'a6', p_org, 'a6'),
      'cr80', case when jsonb_typeof(p_design->'cr80') = 'object'
                   then private.badge_layout(p_design->'cr80', p_org, 'cr80') end,
      'auto_band', v_band));
  end if;
  raise exception 'badge_design_invalid' using errcode = '22023', detail = 'Design inconnu.';
end;
$$;
revoke all on function private.badge_design(jsonb, uuid) from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- Espaces de stockage : photos (privé), designs importés (public)
-- -----------------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('badge-photos', 'badge-photos', false, 2097152,
        array['image/jpeg', 'image/png', 'image/webp']),
       ('badge-designs', 'badge-designs', true, 5242880,
        array['image/jpeg', 'image/png'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Dossier <structure>/<événement>/ de photos que l'appelant gère.
create function private.can_manage_badge_photos(p_name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_parts text[] := string_to_array(coalesce(p_name, ''), '/');
  v_uuid_re constant text := '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$';
begin
  if array_length(v_parts, 1) is distinct from 3
     or v_parts[1] !~ v_uuid_re or v_parts[2] !~ v_uuid_re
     or v_parts[3] !~ '^[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png|webp)$' then
    return false;
  end if;
  return exists (
    select 1 from public.events e
    where e.id = v_parts[2]::uuid
      and e.organization_id = v_parts[1]::uuid
      and private.has_org_role(e.organization_id, array['owner','manager']::public.member_role[])
  );
end;
$$;
revoke all on function private.can_manage_badge_photos(text) from public, anon;
grant execute on function private.can_manage_badge_photos(text) to authenticated;

-- Photo d'un badge : gestionnaires de l'événement ; contrôleurs affectés
-- pendant le contrôle (comparaison au scan).
create function private.can_view_badge_photo(p_name text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
      from public.access_badges b
      join public.events e on e.id = b.event_id
     where b.photo_path = p_name
       and (private.has_org_role(e.organization_id, array['owner','manager']::public.member_role[])
            or (e.status = 'in_progress'
                and private.has_org_role(e.organization_id,
                                         array['owner','manager','controller']::public.member_role[])
                and exists (select 1 from public.event_assignments a
                             where a.event_id = e.id and a.user_id = auth.uid() and a.active)))
  )
$$;
revoke all on function private.can_view_badge_photo(text) from public, anon;
grant execute on function private.can_view_badge_photo(text) to authenticated;

-- Dossier <structure>/ des designs importés.
create function private.can_manage_badge_designs(p_name text)
returns boolean
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_parts text[] := string_to_array(coalesce(p_name, ''), '/');
begin
  if array_length(v_parts, 1) is distinct from 2
     or v_parts[1] !~ '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
     or v_parts[2] !~ '^[A-Za-z0-9_-]{8,64}\.(jpg|jpeg|png)$' then
    return false;
  end if;
  return private.has_org_role(v_parts[1]::uuid, array['owner','manager']::public.member_role[]);
end;
$$;
revoke all on function private.can_manage_badge_designs(text) from public, anon;
grant execute on function private.can_manage_badge_designs(text) to authenticated;

create policy badge_photos_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'badge-photos' and private.can_manage_badge_photos(name));
create policy badge_photos_select on storage.objects for select to authenticated
  using (bucket_id = 'badge-photos'
         and (private.can_manage_badge_photos(name) or private.can_view_badge_photo(name)));
create policy badge_photos_delete on storage.objects for delete to authenticated
  using (bucket_id = 'badge-photos' and private.can_manage_badge_photos(name));
create policy badge_designs_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'badge-designs' and private.can_manage_badge_designs(name));
create policy badge_designs_select on storage.objects for select to authenticated
  using (bucket_id = 'badge-designs' and private.can_manage_badge_designs(name));
create policy badge_designs_delete on storage.objects for delete to authenticated
  using (bucket_id = 'badge-designs' and private.can_manage_badge_designs(name));

-- -----------------------------------------------------------------------------
-- Catégories
-- -----------------------------------------------------------------------------
create function public.create_badge_category(
  p_event_id uuid,
  p_name text,
  p_color text,
  p_photo_required boolean default false,
  p_valid_from date default null,
  p_valid_until date default null
)
returns public.badge_categories
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype := private.lock_managed_event(p_event_id);
  v_name text;
  v_color text;
  v_category public.badge_categories%rowtype;
begin
  perform private.badge_event_writable(v_event);
  select c.name, c.color into v_name, v_color from private.badge_check_category(p_name, p_color) c;
  perform private.badge_check_period(v_event, p_valid_from, p_valid_until);
  if (select count(*) from public.badge_categories c where c.event_id = p_event_id) >= 30 then
    raise exception 'badge_categories_limit'
      using errcode = '54000', detail = '30 catégories de badges par événement au plus.';
  end if;
  begin
    insert into public.badge_categories (event_id, name, color, photo_required, valid_from, valid_until)
    values (p_event_id, v_name, v_color, coalesce(p_photo_required, false), p_valid_from, p_valid_until)
    returning * into v_category;
  exception when unique_violation then
    raise exception 'badge_category_exists'
      using errcode = '23505', detail = 'Une catégorie de badges porte déjà ce nom.';
  end;
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badge_category.created', 'badge_category',
          v_category.id, jsonb_build_object('event_id', p_event_id));
  return v_category;
end;
$$;
revoke all on function public.create_badge_category(uuid, text, text, boolean, date, date) from public, anon;
grant execute on function public.create_badge_category(uuid, text, text, boolean, date, date) to authenticated;

create function public.update_badge_category(
  p_category_id uuid,
  p_name text,
  p_color text,
  p_photo_required boolean,
  p_valid_from date default null,
  p_valid_until date default null
)
returns public.badge_categories
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_lock record := private.lock_badge_category(p_category_id);
  v_event public.events%rowtype := v_lock.event;
  v_name text;
  v_color text;
  v_category public.badge_categories%rowtype;
begin
  perform private.badge_event_writable(v_event);
  select c.name, c.color into v_name, v_color from private.badge_check_category(p_name, p_color) c;
  perform private.badge_check_period(v_event, p_valid_from, p_valid_until);
  begin
    update public.badge_categories c
       set name = v_name, color = v_color, photo_required = coalesce(p_photo_required, false),
           valid_from = p_valid_from, valid_until = p_valid_until, updated_at = now()
     where c.id = p_category_id
    returning * into v_category;
  exception when unique_violation then
    raise exception 'badge_category_exists'
      using errcode = '23505', detail = 'Une catégorie de badges porte déjà ce nom.';
  end;
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badge_category.updated', 'badge_category',
          p_category_id, jsonb_build_object('event_id', v_event.id));
  return v_category;
end;
$$;
revoke all on function public.update_badge_category(uuid, text, text, boolean, date, date) from public, anon;
grant execute on function public.update_badge_category(uuid, text, text, boolean, date, date) to authenticated;

-- Suppression d'une catégorie sans badge (badges révoqués compris).
create function public.delete_badge_category(p_category_id uuid)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_lock record := private.lock_badge_category(p_category_id);
  v_event public.events%rowtype := v_lock.event;
begin
  perform private.badge_event_writable(v_event);
  if exists (select 1 from public.access_badges b where b.category_id = p_category_id) then
    raise exception 'badge_category_in_use'
      using errcode = '55000', detail = 'Des badges utilisent cette catégorie.';
  end if;
  delete from public.badge_categories c where c.id = p_category_id;
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badge_category.deleted', 'badge_category',
          p_category_id, jsonb_build_object('event_id', v_event.id));
end;
$$;
revoke all on function public.delete_badge_category(uuid) from public, anon;
grant execute on function public.delete_badge_category(uuid) to authenticated;

-- Design et informations affichées : de l'événement (p_category_id null ;
-- null = design 01, informations par défaut) ou d'une catégorie (null = ceux
-- de l'événement).
create function public.set_badge_design(
  p_event_id uuid,
  p_category_id uuid,
  p_design jsonb,
  p_fields jsonb
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype := private.lock_managed_event(p_event_id);
  v_design jsonb;
  v_fields jsonb;
begin
  perform private.badge_event_writable(v_event);
  if p_category_id is not null
     and not exists (select 1 from public.badge_categories c
                      where c.id = p_category_id and c.event_id = p_event_id) then
    raise exception 'badge_category_not_found'
      using errcode = '42501', detail = 'Catégorie introuvable ou droits insuffisants.';
  end if;
  if p_design is not null and jsonb_typeof(p_design) <> 'null' then
    v_design := private.badge_design(p_design, v_event.organization_id);
  end if;
  if p_fields is not null and jsonb_typeof(p_fields) <> 'null' then
    v_fields := private.badge_fields(p_fields);
  end if;
  if v_design->>'kind' = 'custom' then
    perform private.billing_require_event(p_event_id, 'badge_custom_design');
  end if;

  if p_category_id is null then
    insert into public.badge_event_settings (event_id, design, fields, updated_by, updated_at)
    values (p_event_id, coalesce(v_design, '{"kind": "builtin", "design": 1}'::jsonb),
            coalesce(v_fields, private.badge_default_fields()), auth.uid(), now())
    on conflict (event_id) do update
      set design = excluded.design, fields = excluded.fields,
          updated_by = excluded.updated_by, updated_at = excluded.updated_at;
  else
    update public.badge_categories c
       set design = v_design, fields = v_fields, updated_at = now()
     where c.id = p_category_id;
  end if;

  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badge_design.updated', 'event', p_event_id,
          jsonb_build_object('scope', case when p_category_id is null then 'event' else 'category' end,
                             'kind', coalesce(v_design->>'kind', 'default')));
  return public.event_badge_setup(p_event_id);
end;
$$;

-- Réglages des badges d'un événement : design, informations affichées,
-- catégories (avec compteurs), quota du pack.
create function public.event_badge_setup(p_event_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype;
  v_settings public.badge_event_settings%rowtype;
  v_plan jsonb;
begin
  select e.* into v_event from public.events e where e.id = p_event_id;
  if not found
     or not private.has_org_role(v_event.organization_id, array['owner','manager']::public.member_role[]) then
    raise exception 'event_not_found'
      using errcode = '42501', detail = 'Événement introuvable ou droits insuffisants.';
  end if;
  select s.* into v_settings from public.badge_event_settings s where s.event_id = p_event_id;
  v_plan := private.billing_event_plan(p_event_id);
  return jsonb_build_object(
    'version', 1,
    'event_from', (v_event.starts_at at time zone v_event.timezone)::date,
    'event_until', (v_event.ends_at at time zone v_event.timezone)::date,
    'design', coalesce(v_settings.design, '{"kind": "builtin", "design": 1}'::jsonb),
    'fields', coalesce(v_settings.fields, private.badge_default_fields()),
    'categories', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'name', c.name, 'color', c.color, 'photo_required', c.photo_required,
               'valid_from', c.valid_from, 'valid_until', c.valid_until,
               'design', c.design, 'fields', c.fields,
               'badges', (select count(*) from public.access_badges b
                           where b.category_id = c.id and b.status = 'active'),
               'revoked', (select count(*) from public.access_badges b
                            where b.category_id = c.id and b.status = 'revoked'))
             order by lower(c.name))
        from public.badge_categories c where c.event_id = p_event_id), '[]'::jsonb),
    'quota', jsonb_build_object(
      'limit', private.billing_limit(v_plan, 'access_badges'),
      'used', (select count(*) from public.access_badges b
                where b.event_id = p_event_id and b.status <> 'revoked')),
    'custom_design', private.billing_enabled(v_plan, 'badge_custom_design'));
end;
$$;
revoke all on function public.event_badge_setup(uuid) from public, anon;
grant execute on function public.event_badge_setup(uuid) to authenticated;
revoke all on function public.set_badge_design(uuid, uuid, jsonb, jsonb) from public, anon;
grant execute on function public.set_badge_design(uuid, uuid, jsonb, jsonb) to authenticated;

-- -----------------------------------------------------------------------------
-- Badges
-- -----------------------------------------------------------------------------
-- Insère un badge et ses secrets (jeton jamais renvoyé ici).
create function private.insert_access_badge(
  p_event_id uuid,
  p_category_id uuid,
  p_holder_name text,
  p_job_title text,
  p_company text,
  p_phone text,
  p_photo_path text,
  p_valid_from date,
  p_valid_until date,
  p_replaces uuid,
  p_copied_from uuid
)
returns public.access_badges
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_badge public.access_badges%rowtype;
  v_token text := private.new_badge_token();
  v_constraint text;
begin
  loop
    begin
      insert into public.access_badges
        (event_id, category_id, public_reference, holder_name, job_title, company,
         holder_phone, photo_path, valid_from, valid_until, replaces_badge_id,
         copied_from_badge_id, created_by)
      values (p_event_id, p_category_id, 'TB-' || substr(private.new_public_reference(), 4),
              p_holder_name, p_job_title, p_company, p_phone, p_photo_path, p_valid_from,
              p_valid_until, p_replaces, p_copied_from, auth.uid())
      returning * into v_badge;
      exit;
    exception when unique_violation then
      -- Collision de référence publique : on retire. Toute autre unicité
      -- (réémission déjà faite…) remonte.
      get stacked diagnostics v_constraint = constraint_name;
      if v_constraint is distinct from 'access_badges_public_reference_key' then
        raise;
      end if;
    end;
  end loop;

  insert into private.badge_secrets (badge_id, token_hmac, token_ciphertext)
  values (v_badge.id, private.token_hmac(v_token),
          extensions.pgp_sym_encrypt(v_token, private.vault_secret('ticketsur_qr_encryption_key'),
                                     'cipher-algo=aes256'));
  return v_badge;
end;
$$;
revoke all on function private.insert_access_badge(uuid, uuid, text, text, text, text, text, date,
  date, uuid, uuid) from public, anon, authenticated;

-- Création (1 à 500 badges) : [{category_id, holder_name, job_title, company,
-- phone, photo_path, valid_from, valid_until}]. Validité absente : celle de
-- la catégorie, sinon les dates de l'événement. Les QR s'obtiennent avec
-- export_access_badges (journalisé).
create function public.create_access_badges(p_event_id uuid, p_badges jsonb)
returns table (badge_id uuid, badge_number integer, public_reference text)
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype := private.lock_managed_event(p_event_id);
  v_count integer;
  v_item jsonb;
  v_line integer;
  v_category public.badge_categories%rowtype;
  v_category_id uuid;
  v_name text;
  v_phone text;
  v_job text;
  v_company text;
  v_from date;
  v_until date;
  v_badge public.access_badges%rowtype;
begin
  perform private.badge_event_writable(v_event);
  if p_badges is null or jsonb_typeof(p_badges) <> 'array'
     or jsonb_array_length(p_badges) not between 1 and 500 then
    raise exception 'badges_params_invalid'
      using errcode = '22023', detail = 'De 1 à 500 badges par envoi.';
  end if;
  v_count := jsonb_array_length(p_badges);

  for v_item, v_line in select x.value, x.ordinality from jsonb_array_elements(p_badges) with ordinality x loop
    if jsonb_typeof(v_item) <> 'object' then
      raise exception 'badges_params_invalid' using errcode = '22023', detail = 'Badge invalide.';
    end if;
    begin
      v_category_id := (v_item->>'category_id')::uuid;
    exception when others then
      v_category_id := null;
    end;
    select c.* into v_category from public.badge_categories c
     where c.id = v_category_id and c.event_id = p_event_id;
    if not found then
      raise exception 'badge_category_not_found'
        using errcode = '22023',
              detail = case when v_count > 1 then format('Ligne %s : ', v_line) else '' end
                       || 'catégorie inconnue pour cet événement.';
    end if;
    select t.name, t.phone, t.job_title, t.company into v_name, v_phone, v_job, v_company
      from private.badge_check_texts(v_item->>'holder_name', v_item->>'phone',
                                     v_item->>'job_title', v_item->>'company',
                                     case when v_count > 1 then v_line end) t;
    v_from := coalesce(private.badge_json_date(v_item, 'valid_from'), v_category.valid_from);
    v_until := coalesce(private.badge_json_date(v_item, 'valid_until'), v_category.valid_until);
    perform private.badge_check_period(v_event, v_from, v_until);
    perform private.badge_check_photo(v_event, v_item->>'photo_path');

    v_badge := private.insert_access_badge(p_event_id, v_category.id, v_name, v_job, v_company,
                                           v_phone, v_item->>'photo_path', v_from, v_until,
                                           null, null);
    badge_id := v_badge.id;
    badge_number := v_badge.badge_number;
    public_reference := v_badge.public_reference;
    return next;
  end loop;

  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badges.created', 'event', p_event_id,
          jsonb_build_object('count', v_count));
end;
$$;
revoke all on function public.create_access_badges(uuid, jsonb) from public, anon;
grant execute on function public.create_access_badges(uuid, jsonb) to authenticated;

-- Modification d'un badge actif ; seules les clés présentes changent :
-- holder_name, job_title, company, phone, category_id, valid_from, valid_until.
create function public.update_access_badge(p_badge_id uuid, p_data jsonb)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_lock record := private.lock_access_badge(p_badge_id);
  v_badge public.access_badges%rowtype := v_lock.badge;
  v_event public.events%rowtype := v_lock.event;
  v_category_id uuid := v_badge.category_id;
  v_name text;
  v_phone text;
  v_job text;
  v_company text;
  v_from date := v_badge.valid_from;
  v_until date := v_badge.valid_until;
  v_fields text[];
begin
  perform private.badge_event_writable(v_event);
  if v_badge.status <> 'active' then
    raise exception 'badge_revoked'
      using errcode = '55000', detail = 'Badge révoqué : réémettez-le pour le modifier.';
  end if;
  if p_data is null or jsonb_typeof(p_data) <> 'object'
     or exists (select 1 from jsonb_object_keys(p_data) k
                 where k not in ('holder_name', 'job_title', 'company', 'phone', 'category_id',
                                 'valid_from', 'valid_until')) then
    raise exception 'badges_params_invalid' using errcode = '22023', detail = 'Modification invalide.';
  end if;
  select array_agg(k order by k) into v_fields from jsonb_object_keys(p_data) k;

  if p_data ? 'category_id' then
    begin
      v_category_id := (p_data->>'category_id')::uuid;
    exception when others then
      v_category_id := null;
    end;
    if not exists (select 1 from public.badge_categories c
                    where c.id = v_category_id and c.event_id = v_event.id) then
      raise exception 'badge_category_not_found'
        using errcode = '22023', detail = 'Catégorie inconnue pour cet événement.';
    end if;
  end if;
  select t.name, t.phone, t.job_title, t.company into v_name, v_phone, v_job, v_company
    from private.badge_check_texts(
      case when p_data ? 'holder_name' then p_data->>'holder_name' else v_badge.holder_name end,
      case when p_data ? 'phone' then p_data->>'phone' else v_badge.holder_phone end,
      case when p_data ? 'job_title' then p_data->>'job_title' else v_badge.job_title end,
      case when p_data ? 'company' then p_data->>'company' else v_badge.company end,
      null) t;
  if p_data ? 'valid_from' then
    v_from := private.badge_json_date(p_data, 'valid_from');
  end if;
  if p_data ? 'valid_until' then
    v_until := private.badge_json_date(p_data, 'valid_until');
  end if;
  perform private.badge_check_period(v_event, v_from, v_until);

  update public.access_badges b
     set category_id = v_category_id, holder_name = v_name, holder_phone = v_phone,
         job_title = v_job, company = v_company, valid_from = v_from, valid_until = v_until,
         updated_at = now()
   where b.id = p_badge_id;
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badge.updated', 'access_badge', p_badge_id,
          jsonb_build_object('fields', to_jsonb(v_fields)));
end;
$$;
revoke all on function public.update_access_badge(uuid, jsonb) from public, anon;
grant execute on function public.update_access_badge(uuid, jsonb) to authenticated;

-- Photo d'un badge actif (null : retirée).
create function public.set_access_badge_photo(p_badge_id uuid, p_path text)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_lock record := private.lock_access_badge(p_badge_id);
  v_event public.events%rowtype := v_lock.event;
  v_path text := nullif(trim(coalesce(p_path, '')), '');
begin
  perform private.badge_event_writable(v_event);
  if (v_lock.badge).status <> 'active' then
    raise exception 'badge_revoked'
      using errcode = '55000', detail = 'Badge révoqué : réémettez-le pour le modifier.';
  end if;
  perform private.badge_check_photo(v_event, v_path);
  update public.access_badges b set photo_path = v_path, updated_at = now() where b.id = p_badge_id;
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badge.updated', 'access_badge', p_badge_id,
          jsonb_build_object('fields', jsonb_build_array('photo')));
end;
$$;
revoke all on function public.set_access_badge_photo(uuid, text) from public, anon;
grant execute on function public.set_access_badge_photo(uuid, text) to authenticated;

-- Révocation immédiate (1 à 500 badges), avec motif. Possible à tout moment,
-- même événement clôturé. Renvoie le nombre de badges révoqués.
create function public.revoke_access_badges(p_badge_ids uuid[], p_reason text default null)
returns integer
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_reason text := private.normalize_text(p_reason);
  v_count integer;
  v_orgs uuid[];
  v_revoked integer;
begin
  if p_badge_ids is null or cardinality(p_badge_ids) not between 1 and 500 then
    raise exception 'badges_params_invalid'
      using errcode = '22023', detail = 'De 1 à 500 badges par envoi.';
  end if;
  if char_length(v_reason) > 200 then
    raise exception 'badge_reason_invalid'
      using errcode = '22023', detail = 'Motif de 200 caractères au plus.';
  end if;
  select count(*), array_agg(distinct e.organization_id) into v_count, v_orgs
    from public.access_badges b
    join public.events e on e.id = b.event_id
   where b.id = any (p_badge_ids)
     and private.has_org_role(e.organization_id, array['owner','manager']::public.member_role[]);
  if v_actor is null or v_count <> (select count(distinct x) from unnest(p_badge_ids) x) then
    raise exception 'badge_not_found'
      using errcode = '42501', detail = 'Badge introuvable ou droits insuffisants.';
  end if;

  update public.access_badges b
     set status = 'revoked', revoked_at = now(), revoked_by = v_actor,
         revoked_reason = v_reason, updated_at = now()
   where b.id = any (p_badge_ids) and b.status = 'active';
  get diagnostics v_revoked = row_count;

  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  select o, v_actor, 'badges.revoked', 'organization', o, jsonb_build_object('count', v_revoked)
    from unnest(v_orgs) o;
  return v_revoked;
end;
$$;
revoke all on function public.revoke_access_badges(uuid[], text) from public, anon;
grant execute on function public.revoke_access_badges(uuid[], text) to authenticated;

-- Réémission (badge perdu ou volé) : l'ancien est révoqué (s'il ne l'est pas
-- déjà) ; un nouveau badge, avec un nouveau QR, le remplace. Une seule
-- réémission par badge.
create function public.reissue_access_badge(p_badge_id uuid, p_reason text default null)
returns table (badge_id uuid, badge_number integer, public_reference text)
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_lock record := private.lock_access_badge(p_badge_id);
  v_old public.access_badges%rowtype := v_lock.badge;
  v_event public.events%rowtype := v_lock.event;
  v_reason text := coalesce(private.normalize_text(p_reason), 'Badge réémis');
  v_new public.access_badges%rowtype;
begin
  perform private.badge_event_writable(v_event);
  if char_length(v_reason) > 200 then
    raise exception 'badge_reason_invalid'
      using errcode = '22023', detail = 'Motif de 200 caractères au plus.';
  end if;
  if exists (select 1 from public.access_badges b where b.replaces_badge_id = p_badge_id) then
    raise exception 'badge_already_reissued'
      using errcode = '55000', detail = 'Ce badge a déjà été réémis.';
  end if;
  if v_old.status = 'active' then
    update public.access_badges b
       set status = 'revoked', revoked_at = now(), revoked_by = auth.uid(),
           revoked_reason = v_reason, updated_at = now()
     where b.id = p_badge_id;
  end if;
  v_new := private.insert_access_badge(v_event.id, v_old.category_id, v_old.holder_name,
                                       v_old.job_title, v_old.company, v_old.holder_phone,
                                       v_old.photo_path, v_old.valid_from, v_old.valid_until,
                                       p_badge_id, v_old.copied_from_badge_id);
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_event.organization_id, auth.uid(), 'badge.reissued', 'access_badge', v_new.id,
          jsonb_build_object('replaces', p_badge_id));
  badge_id := v_new.id;
  badge_number := v_new.badge_number;
  public_reference := v_new.public_reference;
  return next;
end;
$$;
revoke all on function public.reissue_access_badge(uuid, text) from public, anon;
grant execute on function public.reissue_access_badge(uuid, text) to authenticated;

-- Copie vers un autre événement de la même structure : nouveaux badges
-- (même titulaire, photo, fonction, société), nouveau QR, validité de
-- l'événement cible. Catégorie : p_category_map {source: cible}, sinon même
-- nom (créée si absente). Un badge déjà copié (copie active) est ignoré.
create function public.copy_access_badges(
  p_badge_ids uuid[],
  p_target_event_id uuid,
  p_category_map jsonb default null
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_target public.events%rowtype := private.lock_managed_event(p_target_event_id);
  v_count integer;
  v_source public.access_badges%rowtype;
  v_source_category public.badge_categories%rowtype;
  v_category_id uuid;
  v_map jsonb := coalesce(p_category_map, '{}'::jsonb);
  v_key text;
  v_value text;
  v_new public.access_badges%rowtype;
  v_ids uuid[] := '{}';
  v_skipped integer := 0;
begin
  perform private.badge_event_writable(v_target);
  if p_badge_ids is null or cardinality(p_badge_ids) not between 1 and 500 then
    raise exception 'badges_params_invalid'
      using errcode = '22023', detail = 'De 1 à 500 badges par envoi.';
  end if;
  select count(*) into v_count
    from public.access_badges b
    join public.events e on e.id = b.event_id
   where b.id = any (p_badge_ids)
     and e.organization_id = v_target.organization_id;
  if v_count <> (select count(distinct x) from unnest(p_badge_ids) x) then
    raise exception 'badge_not_found'
      using errcode = '42501', detail = 'Badge introuvable ou d''une autre structure.';
  end if;
  if exists (select 1 from public.access_badges b
              where b.id = any (p_badge_ids) and b.event_id = p_target_event_id) then
    raise exception 'badge_copy_same_event'
      using errcode = '22023', detail = 'Choisissez un autre événement que celui des badges.';
  end if;
  if jsonb_typeof(v_map) <> 'object' then
    raise exception 'badges_params_invalid' using errcode = '22023', detail = 'Catégories invalides.';
  end if;
  for v_key, v_value in select m.key, m.value from jsonb_each_text(v_map) m loop
    if not exists (select 1 from public.badge_categories c
                    where c.id::text = v_value and c.event_id = p_target_event_id) then
      raise exception 'badge_category_not_found'
        using errcode = '22023', detail = 'Catégorie inconnue pour l''événement choisi.';
    end if;
  end loop;

  for v_source in
    select b.* from public.access_badges b
     where b.id = any (p_badge_ids)
     order by b.event_id, b.badge_number
  loop
    if exists (select 1 from public.access_badges t
                where t.event_id = p_target_event_id and t.copied_from_badge_id = v_source.id
                  and t.status = 'active') then
      v_skipped := v_skipped + 1;
      continue;
    end if;
    v_category_id := (v_map->>v_source.category_id::text)::uuid;
    if v_category_id is null then
      select c.* into v_source_category from public.badge_categories c
       where c.id = v_source.category_id;
      select c.id into v_category_id from public.badge_categories c
       where c.event_id = p_target_event_id and lower(c.name) = lower(v_source_category.name);
      if v_category_id is null then
        if (select count(*) from public.badge_categories c
             where c.event_id = p_target_event_id) >= 30 then
          raise exception 'badge_categories_limit'
            using errcode = '54000', detail = '30 catégories de badges par événement au plus.';
        end if;
        insert into public.badge_categories (event_id, name, color, photo_required, design, fields)
        values (p_target_event_id, v_source_category.name, v_source_category.color,
                v_source_category.photo_required, v_source_category.design, v_source_category.fields)
        returning id into v_category_id;
      end if;
      v_map := v_map || jsonb_build_object(v_source.category_id::text, v_category_id);
    end if;
    v_new := private.insert_access_badge(p_target_event_id, v_category_id, v_source.holder_name,
                                         v_source.job_title, v_source.company,
                                         v_source.holder_phone, v_source.photo_path, null, null,
                                         null, v_source.id);
    v_ids := v_ids || v_new.id;
  end loop;

  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  values (v_target.organization_id, auth.uid(), 'badges.copied', 'event', p_target_event_id,
          jsonb_build_object('count', cardinality(v_ids), 'skipped', v_skipped));
  return jsonb_build_object('copied', cardinality(v_ids), 'skipped', v_skipped,
                            'badge_ids', to_jsonb(v_ids));
end;
$$;
revoke all on function public.copy_access_badges(uuid[], uuid, jsonb) from public, anon;
grant execute on function public.copy_access_badges(uuid[], uuid, jsonb) to authenticated;

-- Badges d'un événement (propriétaires et gestionnaires), sans jeton.
create function public.event_access_badges(p_event_id uuid)
returns table (
  id uuid,
  badge_number integer,
  public_reference text,
  category_id uuid,
  holder_name text,
  job_title text,
  company text,
  holder_phone text,
  photo_path text,
  valid_from date,
  valid_until date,
  status text,
  revoked_at timestamptz,
  revoked_reason text,
  passages_count integer,
  passages_today integer,
  last_passage_at timestamptz,
  replaces_badge_id uuid,
  copied_from_badge_id uuid,
  created_at timestamptz
)
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_event public.events%rowtype;
  v_today date;
begin
  select e.* into v_event from public.events e where e.id = p_event_id;
  if not found
     or not private.has_org_role(v_event.organization_id, array['owner','manager']::public.member_role[]) then
    raise exception 'event_not_found'
      using errcode = '42501', detail = 'Événement introuvable ou droits insuffisants.';
  end if;
  v_today := (now() at time zone v_event.timezone)::date;
  return query
    select b.id, b.badge_number, b.public_reference, b.category_id, b.holder_name, b.job_title,
           b.company, b.holder_phone, b.photo_path, b.valid_from, b.valid_until, b.status,
           b.revoked_at, b.revoked_reason, b.passages_count,
           case when b.passage_day = v_today then b.passages_on_day else 0 end,
           b.last_passage_at, b.replaces_badge_id, b.copied_from_badge_id, b.created_at
      from public.access_badges b
     where b.event_id = p_event_id
     order by b.badge_number;
end;
$$;
revoke all on function public.event_access_badges(uuid) from public, anon;
grant execute on function public.event_access_badges(uuid) to authenticated;

-- Historique des passages d'un badge (200 derniers).
create function public.access_badge_passages(p_badge_id uuid)
returns table (
  passage_id uuid,
  server_time timestamptz,
  passage_day date,
  passage_number integer,
  checkpoint_name text
)
language plpgsql
stable
security definer
set search_path = ''
as $$
begin
  if not exists (select 1 from public.access_badges b
                   join public.events e on e.id = b.event_id
                  where b.id = p_badge_id
                    and private.has_org_role(e.organization_id,
                                             array['owner','manager']::public.member_role[])) then
    raise exception 'badge_not_found'
      using errcode = '42501', detail = 'Badge introuvable ou droits insuffisants.';
  end if;
  return query
    select p.id, p.server_time, p.passage_day, p.passage_number, cp.name
      from public.badge_passages p
      left join public.checkpoints cp on cp.id = p.checkpoint_id
     where p.badge_id = p_badge_id and p.outcome = 'accepted'
     order by p.passage_day desc, p.passage_number desc
     limit 200;
end;
$$;
revoke all on function public.access_badge_passages(uuid) from public, anon;
grant execute on function public.access_badge_passages(uuid) to authenticated;

-- QR des badges pour l'impression ou l'envoi (1 à 200, badges actifs),
-- journalisé (nombre seulement). Catégorie « photo obligatoire » : badge
-- sans photo refusé.
create function public.export_access_badges(p_badge_ids uuid[])
returns table (badge_id uuid, badge_number integer, public_reference text, qr_token text)
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_actor uuid := auth.uid();
  v_count integer;
  v_orgs uuid[];
  v_missing integer;
  v_enc_key text;
begin
  if p_badge_ids is null or cardinality(p_badge_ids) not between 1 and 200 then
    raise exception 'badges_params_invalid'
      using errcode = '22023', detail = 'De 1 à 200 badges par export.';
  end if;
  select count(*), array_agg(distinct e.organization_id) into v_count, v_orgs
    from public.access_badges b
    join public.events e on e.id = b.event_id
   where b.id = any (p_badge_ids)
     and private.has_org_role(e.organization_id, array['owner','manager']::public.member_role[]);
  if v_actor is null or v_count <> (select count(distinct x) from unnest(p_badge_ids) x) then
    raise exception 'badge_not_found'
      using errcode = '42501', detail = 'Badge introuvable ou droits insuffisants.';
  end if;
  select count(*) into v_missing
    from public.access_badges b
    join public.badge_categories c on c.id = b.category_id
   where b.id = any (p_badge_ids) and b.status = 'active'
     and c.photo_required and b.photo_path is null;
  if v_missing > 0 then
    raise exception 'badge_photo_missing'
      using errcode = '22023',
            detail = format('%s badge(s) sans photo dans une catégorie qui l''exige.', v_missing),
            hint = v_missing::text;
  end if;

  v_enc_key := private.vault_secret('ticketsur_qr_encryption_key');
  insert into public.audit_logs (organization_id, actor_id, action, resource_type, resource_id, details)
  select o, v_actor, 'badges.exported', 'organization', o,
         jsonb_build_object('count', (select count(*) from public.access_badges b
                                       where b.id = any (p_badge_ids) and b.status = 'active'))
    from unnest(v_orgs) o;

  return query
    select b.id, b.badge_number, b.public_reference,
           extensions.pgp_sym_decrypt(s.token_ciphertext, v_enc_key)
      from public.access_badges b
      join private.badge_secrets s on s.badge_id = b.id
     where b.id = any (p_badge_ids) and b.status = 'active'
     order by b.event_id, b.badge_number;
end;
$$;
revoke all on function public.export_access_badges(uuid[]) from public, anon;
grant execute on function public.export_access_badges(uuid[]) to authenticated;

-- -----------------------------------------------------------------------------
-- Scan d'un badge (appelé par public.validate_scan, contrôles d'accès faits)
-- -----------------------------------------------------------------------------
create function private.scan_badge(
  p_request_pk uuid,
  p_request_id uuid,
  p_actor uuid,
  p_event public.events,
  p_checkpoint_id uuid,
  p_checkpoint_label text,
  p_token text,
  p_now timestamptz
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  v_today date := (p_now at time zone p_event.timezone)::date;
  v_event_from date := (p_event.starts_at at time zone p_event.timezone)::date;
  v_event_until date := (p_event.ends_at at time zone p_event.timezone)::date;
  v_badge_id uuid;
  v_badge public.access_badges%rowtype;
  v_category public.badge_categories%rowtype;
  v_result public.scan_result;
  v_number integer;
  v_passage_id uuid;
  v_response jsonb;
begin
  <<decide>>
  begin
    select s.badge_id into v_badge_id
      from private.badge_secrets s
     where s.token_hmac = private.token_hmac(p_token);
    if v_badge_id is null then
      v_result := 'not_found';
      exit decide;
    end if;

    select b.* into v_badge from public.access_badges b where b.id = v_badge_id;
    if v_badge.event_id <> p_event.id then
      v_badge_id := null; -- ne rien révéler du badge d'un autre événement
      v_result := 'wrong_event';
      exit decide;
    end if;

    -- Passage : atomique (verrou de la ligne). Badge actif et jour compris
    -- dans la période de validité ; entrées illimitées, numérotées par jour.
    update public.access_badges b
       set passages_count = b.passages_count + 1,
           passages_on_day = case when b.passage_day = v_today then b.passages_on_day + 1 else 1 end,
           passage_day = v_today,
           last_passage_at = p_now,
           last_checkpoint_id = p_checkpoint_id
     where b.id = v_badge_id
       and b.status = 'active'
       and v_today between coalesce(b.valid_from, v_event_from)
                       and coalesce(b.valid_until, v_event_until)
    returning b.* into v_badge;
    if found then
      v_number := v_badge.passages_on_day;
      v_result := 'accepted';
      exit decide;
    end if;

    -- Refus : on relit l'état commité (révocation concurrente comprise).
    select b.* into v_badge from public.access_badges b where b.id = v_badge_id;
    v_result := case when v_badge.status = 'revoked' then 'revoked' else 'expired' end::public.scan_result;
  end decide;

  insert into public.badge_passages (scan_request_id, badge_id, actor_id, event_id, checkpoint_id,
                                     outcome, server_time, passage_day, passage_number)
  values (p_request_pk, v_badge_id, p_actor, p_event.id, p_checkpoint_id, v_result, p_now,
          case when v_result = 'accepted' then v_today end,
          case when v_result = 'accepted' then v_number end)
  returning id into v_passage_id;

  if v_badge_id is not null then
    select c.* into v_category from public.badge_categories c where c.id = v_badge.category_id;
  end if;

  -- « expired » : hors de la période de validité (avant ou après).
  v_response := jsonb_strip_nulls(jsonb_build_object(
    'version', 1,
    'request_id', p_request_id,
    'result', v_result,
    'kind', 'badge',
    'validation_id', case when v_result = 'accepted' then v_passage_id end,
    'badge', case when v_badge_id is not null then jsonb_strip_nulls(jsonb_build_object(
               'public_reference', v_badge.public_reference,
               'number', v_badge.badge_number,
               'holder_name', v_badge.holder_name,
               'job_title', v_badge.job_title,
               'company', v_badge.company,
               'category', v_category.name,
               'color', v_category.color,
               'photo_path', v_badge.photo_path,
               'valid_from', coalesce(v_badge.valid_from, v_event_from),
               'valid_until', coalesce(v_badge.valid_until, v_event_until),
               'passage', case when v_result = 'accepted' then v_number end,
               'revoked_at', case when v_result = 'revoked' then v_badge.revoked_at end,
               'revoked_reason', case when v_result = 'revoked' then v_badge.revoked_reason end)) end,
    'checkpoint_label', case when v_result = 'accepted' then p_checkpoint_label end,
    'server_time', p_now
  ));

  update public.scan_requests sr
     set result_code = v_result, response = v_response
   where sr.id = p_request_pk;
  return v_response;
end;
$$;
revoke all on function private.scan_badge(uuid, uuid, uuid, public.events, uuid, text, text, timestamptz)
  from public, anon, authenticated;

-- -----------------------------------------------------------------------------
-- Scan : badge reconnu à son préfixe ; débit commun tickets et badges
-- -----------------------------------------------------------------------------
create or replace function public.validate_scan(
  p_request_id uuid,
  p_event_id uuid,
  p_checkpoint_id uuid,
  p_qr_token text
)
returns jsonb
language plpgsql
volatile
security definer
set search_path = ''
as $$
declare
  c_rate_limit_per_minute constant integer := 120;
  v_actor uuid := auth.uid();
  v_now timestamptz := now();
  v_request_pk uuid;
  v_stored jsonb;
  v_event public.events%rowtype;
  v_ticket public.tickets%rowtype;
  v_ticket_id uuid;
  v_category text;
  v_checkpoint_label text;
  v_result public.scan_result;
  v_validation_id uuid;
  v_first_at timestamptz;
  v_response jsonb;
  v_policy text := 'single';
  v_max integer;
  v_used integer;
  v_today date;
begin
  -- 0. Session obligatoire et compte actif. Sans profil actif, rien n'est
  --    enregistré (le journal référence profiles).
  if v_actor is null or p_request_id is null
     or not exists (select 1 from public.profiles pr
                    where pr.id = v_actor and pr.status = 'active') then
    return jsonb_build_object('version', 1, 'request_id', p_request_id,
                              'result', 'unauthorized', 'server_time', v_now);
  end if;

  -- 1. Idempotence : la première requête (actor, request_id) gagne la ligne.
  --    Une reprise concurrente attend le commit de la première, puis relit.
  insert into public.scan_requests (actor_id, request_id, event_id, checkpoint_id, received_at)
  values (v_actor, p_request_id, p_event_id, p_checkpoint_id, v_now)
  on conflict (actor_id, request_id) do nothing
  returning id into v_request_pk;

  if v_request_pk is null then
    select sr.response into v_stored
    from public.scan_requests sr
    where sr.actor_id = v_actor and sr.request_id = p_request_id;
    return coalesce(v_stored, jsonb_build_object('request_id', p_request_id, 'result', 'pending',
                                                 'server_time', v_now));
  end if;

  <<decide>>
  begin
    -- 2. Limitation de débit par contrôleur.
    --    Tickets et badges comptent ensemble.
    if (select count(*) from public.scan_attempts sa
        where sa.actor_id = v_actor and sa.server_time > v_now - interval '1 minute')
       + (select count(*) from public.badge_passages bp
          where bp.actor_id = v_actor and bp.server_time > v_now - interval '1 minute')
       >= c_rate_limit_per_minute then
      v_result := 'rate_limited';
      exit decide;
    end if;

    -- 3. Compte actif, membre actif, affectation active à l'événement et à la porte.
    select e.* into v_event from public.events e where e.id = p_event_id;
    if not found
       or not exists (
         select 1
         from public.event_assignments a
         join public.checkpoints cp on cp.id = p_checkpoint_id and cp.event_id = p_event_id and cp.active
         where a.event_id = p_event_id
           and a.user_id = v_actor
           and a.active
           and (a.checkpoint_id is null or a.checkpoint_id = p_checkpoint_id)
       )
       or not private.has_org_role(v_event.organization_id,
                                   array['owner','manager','controller']::public.member_role[]) then
      v_result := 'unauthorized';
      exit decide;
    end if;

    select cp.name into v_checkpoint_label from public.checkpoints cp where cp.id = p_checkpoint_id;

    -- 4. Contrôle ouvert par l'organisateur (« Démarrer le contrôle ») et
    --    pas encore arrêté : seul le statut compte, plus aucune fenêtre horaire.
    if v_event.status <> 'in_progress' then
      v_result := 'event_inactive';
      exit decide;
    end if;

    -- 4 bis. Badge d'accès (« TB1. », ADR 0062) : traitement et journal à
    --    part (hors entrées réelles et hors tableau de bord du public).
    if p_qr_token ~ '^TB1\.[A-Za-z0-9_-]{43}$' then
      return private.scan_badge(v_request_pk, p_request_id, v_actor, v_event, p_checkpoint_id,
                                v_checkpoint_label, p_qr_token, v_now);
    end if;

    -- 5. Format du jeton puis recherche par HMAC (jamais en clair).
    if p_qr_token is null or p_qr_token !~ '^TS1\.[A-Za-z0-9_-]{43}$' then
      v_result := 'not_found';
      exit decide;
    end if;

    select s.ticket_id into v_ticket_id
    from private.ticket_secrets s
    where s.token_hmac = private.token_hmac(p_qr_token);
    if v_ticket_id is null then
      v_result := 'not_found';
      exit decide;
    end if;

    select t.* into v_ticket from public.tickets t where t.id = v_ticket_id;
    if v_ticket.event_id <> p_event_id then
      v_ticket_id := null; -- ne rien révéler du billet d'un autre événement
      v_result := 'wrong_event';
      exit decide;
    end if;

    -- 6. Consommation atomique : un seul UPDATE peut réussir pour une même
    --    entrée. Règle de la catégorie (ADR 0024) : une seule entrée (par
    --    défaut), une par jour (dans le fuseau de l'événement) ou N au total.
    select c.entry_policy, c.max_entries into v_policy, v_max
      from public.ticket_categories c where c.id = v_ticket.category_id;
    v_today := (v_now at time zone v_event.timezone)::date;

    if v_policy = 'per_day' then
      update public.tickets t
         set entries_used = t.entries_used + 1,
             first_entry_at = coalesce(t.first_entry_at, v_now),
             first_entry_checkpoint_id = coalesce(t.first_entry_checkpoint_id, p_checkpoint_id),
             last_entry_at = v_now,
             last_entry_checkpoint_id = p_checkpoint_id
       where t.id = v_ticket_id
         and t.status = 'issued'
         and (t.expires_at is null or t.expires_at > v_now)
         and (t.last_entry_at is null
              or (t.last_entry_at at time zone v_event.timezone)::date < v_today)
      returning t.entries_used into v_used;
    elsif v_policy = 'limited' then
      update public.tickets t
         set entries_used = t.entries_used + 1,
             first_entry_at = coalesce(t.first_entry_at, v_now),
             first_entry_checkpoint_id = coalesce(t.first_entry_checkpoint_id, p_checkpoint_id),
             last_entry_at = v_now,
             last_entry_checkpoint_id = p_checkpoint_id,
             -- Dernière entrée : le pass devient « utilisé » (première entrée
             -- gardée comme date d'utilisation).
             status = case when t.entries_used + 1 >= v_max
                           then 'redeemed'::public.ticket_status else t.status end,
             redeemed_at = case when t.entries_used + 1 >= v_max
                                then coalesce(t.first_entry_at, v_now) end,
             redeemed_by = case when t.entries_used + 1 >= v_max then v_actor end,
             redeemed_checkpoint_id = case when t.entries_used + 1 >= v_max
                                           then coalesce(t.first_entry_checkpoint_id, p_checkpoint_id) end
       where t.id = v_ticket_id
         and t.status = 'issued'
         and (t.expires_at is null or t.expires_at > v_now)
         and t.entries_used < v_max
      returning t.entries_used into v_used;
    else
      update public.tickets t
         set status = 'redeemed',
             redeemed_at = v_now,
             redeemed_by = v_actor,
             redeemed_checkpoint_id = p_checkpoint_id,
             entries_used = 1,
             first_entry_at = v_now,
             first_entry_checkpoint_id = p_checkpoint_id,
             last_entry_at = v_now,
             last_entry_checkpoint_id = p_checkpoint_id
       where t.id = v_ticket_id
         and t.status = 'issued'
         and (t.expires_at is null or t.expires_at > v_now)
      returning t.entries_used into v_used;
    end if;

    if found then
      v_first_at := v_now;
      v_result := 'accepted';
      exit decide;
    end if;

    -- 7. Échec de l'UPDATE : on relit l'état COMMITÉ pour qualifier le refus.
    select t.* into v_ticket from public.tickets t where t.id = v_ticket_id;
    v_used := v_ticket.entries_used;
    v_result := case
      when v_ticket.status = 'redeemed' then 'already_used'
      when v_ticket.status = 'revoked' then 'revoked'
      when v_policy = 'per_day' and v_ticket.last_entry_at is not null
           and (v_ticket.last_entry_at at time zone v_event.timezone)::date >= v_today
        then 'already_used'
      else 'expired'
    end::public.scan_result;
    if v_result = 'already_used' then
      -- Une seule entrée : la première ; pass : la dernière.
      v_first_at := case when v_policy = 'single' then v_ticket.redeemed_at
                         else v_ticket.last_entry_at end;
      select cp.name into v_checkpoint_label
      from public.checkpoints cp
      where cp.id = case when v_policy = 'single' then v_ticket.redeemed_checkpoint_id
                         else v_ticket.last_entry_checkpoint_id end;
    end if;
  end decide;

  -- 8. Journal de la tentative (append-only) et réponse versionnée.
  insert into public.scan_attempts (scan_request_id, ticket_id, actor_id, event_id, checkpoint_id,
                                    outcome, server_time, entry_number)
  values (v_request_pk, v_ticket_id, v_actor, p_event_id, p_checkpoint_id, v_result, v_now,
          case when v_result = 'accepted' then v_used end)
  returning id into v_validation_id;

  if v_ticket_id is not null then
    select tc.name into v_category from public.ticket_categories tc where tc.id = v_ticket.category_id;
  end if;

  v_response := jsonb_strip_nulls(jsonb_build_object(
    'version', 1,
    'request_id', p_request_id,
    'result', v_result,
    'validation_id', case when v_result = 'accepted' then v_validation_id end,
    'ticket', case when v_result in ('accepted', 'already_used', 'revoked', 'expired')
                   then jsonb_strip_nulls(jsonb_build_object(
                          'public_reference', v_ticket.public_reference,
                          'category', v_category,
                          'holder_name', v_ticket.holder_name)) end,
    'first_validated_at', case when v_result in ('accepted', 'already_used') then v_first_at end,
    'checkpoint_label', case when v_result in ('accepted', 'already_used') then v_checkpoint_label end,
    -- Pass à plusieurs entrées : règle et compteur (champ facultatif du v1).
    'entries', case when v_policy <> 'single' and v_result in ('accepted', 'already_used')
                    then jsonb_strip_nulls(jsonb_build_object(
                           'policy', v_policy, 'used', v_used, 'max', v_max)) end,
    'server_time', v_now
  ));

  update public.scan_requests sr
     set result_code = v_result, ticket_id = v_ticket_id, response = v_response
   where sr.id = v_request_pk;

  return v_response;
end;
$$;


-- -----------------------------------------------------------------------------
-- Duplication d'un événement : catégories et réglages des badges copiés
-- -----------------------------------------------------------------------------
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
                             latitude, longitude, description, kind, is_public, tagline)
  values (v_source.organization_id, v_title, v_source.venue, v_source.timezone, p_starts_at,
          p_ends_at, v_source.capacity, 'draft', v_actor, v_source.city, v_source.country_code,
          v_source.venue_address, v_source.latitude, v_source.longitude, v_source.description,
          v_source.kind, v_source.is_public and v_source.public_blocked_at is null,
          v_source.tagline)
  returning id into v_id;

  insert into public.ticket_categories (event_id, name, capacity, is_invitation, indicative_price,
                                       entry_policy, max_entries)
  select v_id, c.name, c.capacity, c.is_invitation, c.indicative_price, c.entry_policy, c.max_entries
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


-- -----------------------------------------------------------------------------
-- Effacement d'une structure : badges anonymisés
-- -----------------------------------------------------------------------------
create or replace function private.purge_trashed_organization(p_organization_id uuid, p_reason text)
returns void
language plpgsql
volatile
security definer
set search_path = ''
as $$
begin
  delete from public.organization_members m where m.organization_id = p_organization_id;
  delete from public.organization_invitations i where i.organization_id = p_organization_id;
  delete from public.organization_settings s where s.organization_id = p_organization_id;
  update public.organizations o
     set name = 'Structure supprimée',
         slug = 'supprimee-' || replace(o.id::text, '-', ''),
         logo_path = null, phone = null, contact_email = null, city = null,
         public_phone = null, disabled_reason = null, purged_at = now(), updated_at = now()
   where o.id = p_organization_id;
  -- Badges d'accès : données personnelles effacées (ADR 0062).
  update public.access_badges b
     set holder_name = 'Titulaire effacé', job_title = null, company = null,
         holder_phone = null, photo_path = null, updated_at = now()
   where b.event_id in (select e.id from public.events e
                         where e.organization_id = p_organization_id);
  update public.scan_requests sr
     set response = sr.response - 'badge'
   where sr.response->>'kind' = 'badge'
     and sr.event_id in (select e.id from public.events e
                          where e.organization_id = p_organization_id);
  perform private.log_admin_action('admin.organization_purged', 'organization',
    p_organization_id, p_reason, '{}'::jsonb, p_organization_id);
end;
$$;

