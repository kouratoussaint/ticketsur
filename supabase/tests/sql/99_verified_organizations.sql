-- =============================================================================
-- Tikéo — Tests : badge « Structure vérifiée » (migration 6900)
-- =============================================================================
\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on
\pset format unaligned

reset role;
insert into auth.users (id, email, created_at) values
  ('aaaaaaaa-6900-0000-0000-000000000001', 'proprio-verif@test.local', now()),
  ('aaaaaaaa-6900-0000-0000-000000000002', 'super-verif@test.local', now()),
  ('aaaaaaaa-6900-0000-0000-000000000003', 'finance-verif@test.local', now());
update public.profiles set is_platform_admin = true
 where id in ('aaaaaaaa-6900-0000-0000-000000000002', 'aaaaaaaa-6900-0000-0000-000000000003');
insert into private.platform_admin_roles (user_id, role)
values ('aaaaaaaa-6900-0000-0000-000000000003', 'finance');

set role authenticated;
select test.login('aaaaaaaa-6900-0000-0000-000000000001');
select (public.create_organization('Badge Prod Qv')::jsonb)->>'id' as org \gset
select (public.create_event(:'org', 'Concert Qv', now() + interval '3 days',
                            now() + interval '3 days 4 hours')).id as ev \gset
select test.complete_event(:'ev') \gset ignored_
select public.set_event_status(:'ev', 'published') \gset ignored_
select public.set_event_public(:'ev', true) \gset ignored_

select test.check('Nouvelle structure : pas de badge',
  public.public_event(:'ev')->'organization'->>'verified', 'false');

-- Droits -------------------------------------------------------------------------
select test.expect_error('Propriétaire : badge refusé',
  format('select public.admin_set_organization_verified(%L, true)', :'org'), 'forbidden');
select test.login('aaaaaaaa-6900-0000-0000-000000000003');
select test.expect_error('Administrateur finance : badge refusé',
  format('select public.admin_set_organization_verified(%L, true)', :'org'),
  'admin_role_forbidden');

-- Badge donné (sans motif), propriétaire prévenu ---------------------------------
select test.login('aaaaaaaa-6900-0000-0000-000000000002');
select test.check('Super administrateur : badge donné',
  public.admin_set_organization_verified(:'org', true, null, true)->>'verified', 'true');
select test.check('Badge redonné : sans effet',
  public.admin_set_organization_verified(:'org', true, null, true)->>'verified', 'true');
select test.check('Console : liste et fiche',
  (select (verified_at is not null)::text from public.admin_organizations('Badge Prod Qv'))
  || '|' || ((public.admin_organization_detail(:'org')->>'verified_at') is not null)::text,
  'true|true');

reset role;
select test.check('Propriétaire prévenu une fois, vers le Profil',
  (select count(*)::text || '|' || min(route) from public.push_outbox
    where user_id = 'aaaaaaaa-6900-0000-0000-000000000001' and title = 'Structure vérifiée'),
  '1|/profil');
select test.check('Journal : badge donné, sans détail personnel',
  (select count(*)::text from public.audit_logs
    where action = 'admin.organization_verified' and organization_id = :'org'
      and details = '{}'::jsonb),
  '1');

-- Fiche et page publiques ---------------------------------------------------------
set role anon;
select public.public_event(:'ev')->'organization'->>'verified' as v_event,
       public.public_organization(:'org')->>'verified' as v_page
\gset
reset role;
select test.check('Visiteur : badge sur la fiche et la page de la structure',
  :'v_event' || '|' || :'v_page', 'true|true');

set role authenticated;
select test.login('aaaaaaaa-6900-0000-0000-000000000001');
select test.check('Propriétaire : badge dans Mes structures',
  (select (verified_at is not null)::text from public.my_organizations() where id = :'org'),
  'true');

-- Changer le nom retire le badge -------------------------------------------------
select public.update_organization(:'org', 'Badge Prod Qv Bis') \gset ignored_
select test.check('Nom changé : badge retiré',
  public.public_organization(:'org')->>'verified', 'false');
reset role;
select test.check('Journal : badge tombé au changement de nom',
  (select count(*)::text from public.audit_logs
    where action = 'organization.verification_lapsed' and organization_id = :'org'),
  '1');

-- Retrait par l'équipe : motif obligatoire ---------------------------------------
set role authenticated;
select test.login('aaaaaaaa-6900-0000-0000-000000000002');
select public.admin_set_organization_verified(:'org', true) \gset ignored_
select test.expect_error('Retrait sans motif refusé',
  format('select public.admin_set_organization_verified(%L, false)', :'org'), 'reason_required');
select test.check('Retrait avec motif',
  public.admin_set_organization_verified(:'org', false, 'Documents expirés', false)->>'verified',
  'false');
reset role;
select test.check('Journal : retrait, motif hors du journal de la structure',
  (select count(*)::text || '|' || min(details::text) from public.audit_logs
    where action = 'admin.organization_unverified' and organization_id = :'org'),
  '1|{}');
