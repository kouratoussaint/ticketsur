-- =============================================================================
-- Tikéo — Badges d'accès sans nom (ADR 0065)
-- =============================================================================
-- Demande de Toussaint (2/12, 22 h 12) : générer des badges par lot sans
-- saisir d'information (nom, prénoms…). Le nom du titulaire devient
-- facultatif partout : création (un ou plusieurs), modification (on peut
-- l'ajouter plus tard, ou le retirer), copie, réémission. Un badge sans nom
-- s'affiche par son numéro ; le scan reste identique (réponse sans
-- `holder_name`). Le reste ne change pas : catégorie obligatoire, période,
-- quota du pack, photo exigée à l'export si la catégorie l'impose.
-- =============================================================================

alter table public.access_badges alter column holder_name drop not null;

-- Textes du badge : nom facultatif, téléphone au format international,
-- fonction et société (80 caractères au plus).
create or replace function private.badge_check_texts(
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
