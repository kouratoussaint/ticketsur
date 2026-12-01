-- =============================================================================
-- 7100 — Centre de notifications (ADR 0061)
--
-- `my_notifications(sujets, limite)` : notifications des 30 derniers jours
-- (durée de conservation de la file) reçues par ce compte ou cet appareil :
--   - messages personnels du compte connecté ;
--   - messages par sujet : publics du compte calculés par le serveur
--     (`private.my_audiences`), plus les sujets d'événements et de villes
--     auxquels l'appareil est abonné (passés par l'app ; publics).
-- Un même `tag` (message remplacé dans la barre du téléphone) n'apparaît
-- qu'une fois, le plus récent. Lu / effacé : gardé sur l'appareil.
-- =============================================================================

create index push_outbox_user_time_idx on public.push_outbox (user_id, created_at desc)
  where user_id is not null;
create index push_outbox_topic_time_idx on public.push_outbox (created_at desc)
  where topic_condition is not null;

create function public.my_notifications(
  p_topics text[] default '{}',
  p_limit integer default 50
)
returns table (
  id bigint,
  title text,
  body text,
  route text,
  created_at timestamptz,
  personal boolean
)
language sql
stable
security definer
set search_path = ''
as $$
  with topics as (
    -- Sujets publics de l'appareil (villes, événements) ; jamais un public
    -- d'annonces choisi par l'app.
    select t from unnest(coalesce(p_topics, '{}'::text[])) t
     where t ~ '^tikeo_(city|event)_[a-z0-9_-]{1,80}$'
    union
    select 'tikeo_' || a from unnest(private.my_audiences()) a
  ), found as (
    select o.id, o.title, o.body, o.route, o.created_at, o.tag,
           o.user_id is not null as personal
      from public.push_outbox o
     where o.user_id = auth.uid()
       and o.created_at > now() - interval '30 days'
    union all
    select o.id, o.title, o.body, o.route, o.created_at, o.tag, false
      from public.push_outbox o
     where o.topic_condition is not null
       and o.created_at > now() - interval '30 days'
       and exists (select 1 from topics x
                    where position(quote_literal(x.t) || ' in topics' in o.topic_condition) > 0)
  ), latest as (
    select distinct on (coalesce(f.tag, 'id:' || f.id)) f.*
      from found f
     order by coalesce(f.tag, 'id:' || f.id), f.created_at desc, f.id desc
  )
  select l.id, l.title, l.body, l.route, l.created_at, l.personal
    from latest l
   order by l.created_at desc, l.id desc
   limit least(greatest(coalesce(p_limit, 50), 1), 100)
$$;
revoke all on function public.my_notifications(text[], integer) from public;
grant execute on function public.my_notifications(text[], integer) to anon, authenticated;
