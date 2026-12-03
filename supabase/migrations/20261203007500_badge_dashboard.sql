-- =============================================================================
-- Tikéo — Migration 7500 : passages des badges au tableau de bord (ADR 0068)
-- =============================================================================
-- * event_badge_stats(événement) : passages des badges d'accès, séparés des
--   entrées du public (spécification des badges, section 4) : aujourd'hui
--   (jour du fuseau de l'événement) et depuis le début, par catégorie et
--   par porte. Propriétaire et gestionnaires, comme le tableau de bord.
--   Jamais de nom, de téléphone, de photo ni de QR : des compteurs.
-- * Pas de contrôle du pack ici : la lecture des badges ne l'exige pas (la
--   création, oui) ; event_dashboard reste inchangé.
-- =============================================================================

create function public.event_badge_stats(p_event_id uuid)
returns jsonb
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

  return jsonb_build_object(
    'version', 1,
    'badges', (select count(*) from public.access_badges b
                where b.event_id = p_event_id and b.status = 'active'),
    'revoked', (select count(*) from public.access_badges b
                 where b.event_id = p_event_id and b.status = 'revoked'),
    'today', (select jsonb_build_object(
                'passages', count(*) filter (where p.outcome = 'accepted'),
                'people', count(distinct p.badge_id) filter (where p.outcome = 'accepted'),
                'refused', count(*) filter (where p.outcome <> 'accepted'))
                from public.badge_passages p
               where p.event_id = p_event_id
                 and (p.server_time at time zone v_event.timezone)::date = v_today),
    'total', (select jsonb_build_object(
                'passages', count(*) filter (where p.outcome = 'accepted'),
                'people', count(distinct p.badge_id) filter (where p.outcome = 'accepted'),
                'refused', count(*) filter (where p.outcome <> 'accepted'))
                from public.badge_passages p
               where p.event_id = p_event_id),
    'last_passage_at', (select max(p.server_time) from public.badge_passages p
                         where p.event_id = p_event_id and p.outcome = 'accepted'),
    'categories', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', c.id, 'name', c.name, 'color', c.color,
               'badges', (select count(*) from public.access_badges b
                           where b.category_id = c.id and b.status = 'active'),
               'passages_today', coalesce(s.today, 0),
               'people_today', coalesce(s.people, 0),
               'passages', coalesce(s.total, 0))
             order by c.name collate "C")
        from public.badge_categories c
        left join lateral (
          select count(*) filter (where p.passage_day = v_today) as today,
                 count(distinct p.badge_id) filter (where p.passage_day = v_today) as people,
                 count(*) as total
            from public.badge_passages p
            join public.access_badges b on b.id = p.badge_id
           where b.category_id = c.id and p.outcome = 'accepted'
        ) s on true
       where c.event_id = p_event_id), '[]'::jsonb),
    'doors', coalesce((
      select jsonb_agg(jsonb_build_object(
               'id', d.checkpoint_id, 'name', cp.name,
               'passages_today', d.today, 'passages', d.total)
             order by d.total desc, cp.name collate "C")
        from (select p.checkpoint_id,
                     count(*) filter (where p.passage_day = v_today) as today,
                     count(*) as total
                from public.badge_passages p
               where p.event_id = p_event_id and p.outcome = 'accepted'
                 and p.checkpoint_id is not null
               group by p.checkpoint_id) d
        join public.checkpoints cp on cp.id = d.checkpoint_id), '[]'::jsonb)
  );
end;
$$;

revoke all on function public.event_badge_stats(uuid) from public, anon;
grant execute on function public.event_badge_stats(uuid) to authenticated;
