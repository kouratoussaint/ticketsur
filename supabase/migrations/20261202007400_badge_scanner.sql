-- =============================================================================
-- Tikéo — Migration 7400 : badges d'accès au contrôle (PR 3a, ADR 0066)
-- =============================================================================
-- * my_recent_scans : l'historique personnel du contrôleur montre aussi les
--   passages de badges (table badge_passages), avec la colonne « kind »
--   (« ticket » ou « badge »). Référence publique et catégorie seulement :
--   jamais de jeton, ni de nom, ni de photo. Le type de retour change :
--   la fonction est supprimée puis recréée (corps de la migration 1000 pour
--   les tickets). Les APK installées lisent les colonnes par leur nom : la
--   colonne ajoutée ne les gêne pas.
-- Le scan lui-même (validate_scan, private.scan_badge) est inchangé.
-- =============================================================================

drop function if exists public.my_recent_scans(integer);

create function public.my_recent_scans(p_limit integer default 50)
returns table (
  id uuid,
  server_time timestamptz,
  outcome public.scan_result,
  event_id uuid,
  event_title text,
  checkpoint_name text,
  public_reference text,
  category_name text,
  kind text
)
language sql
stable
security definer
set search_path = ''
as $$
  select s.id, s.server_time, s.outcome, s.event_id, e.title, cp.name,
         s.public_reference, s.category_name, s.kind
  from (
    select sa.id, sa.server_time, sa.outcome, sa.event_id, sa.checkpoint_id,
           t.public_reference, c.name as category_name, 'ticket'::text as kind
      from public.scan_attempts sa
      left join public.tickets t on t.id = sa.ticket_id
      left join public.ticket_categories c on c.id = t.category_id
     where sa.actor_id = auth.uid()
       and sa.server_time > now() - interval '7 days'
    union all
    -- Badge inconnu ou d'un autre événement : badge_id vide, rien n'est
    -- révélé du badge.
    select bp.id, bp.server_time, bp.outcome, bp.event_id, bp.checkpoint_id,
           b.public_reference, bc.name, 'badge'::text
      from public.badge_passages bp
      left join public.access_badges b on b.id = bp.badge_id
      left join public.badge_categories bc on bc.id = b.category_id
     where bp.actor_id = auth.uid()
       and bp.server_time > now() - interval '7 days'
  ) s
  left join public.events e on e.id = s.event_id
  left join public.checkpoints cp on cp.id = s.checkpoint_id
  order by s.server_time desc, s.id
  limit least(greatest(coalesce(p_limit, 50), 1), 100)
$$;

revoke all on function public.my_recent_scans(integer) from public, anon;
grant execute on function public.my_recent_scans(integer) to authenticated;
