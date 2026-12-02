#!/usr/bin/env bash
# =============================================================================
# Tikéo — Badges d'accès sous appels concurrents (ADR 0062)
#   BDG-01 : 30 contrôleurs scannent le même badge au même instant
#            → 30 passages acceptés, numéros du jour 1 à 30 sans doublon
#   BDG-02 : révocation pendant un contrôle (transaction ouverte) : le scan
#            simultané attend la révocation puis répond « révoqué »
#   BDG-03 : 5 réémissions simultanées du même badge → 1 seul remplaçant
#   BDG-04 : 8 créations simultanées sur le même événement → numéros 1 à 8
# Chaque appel est une connexion PostgreSQL distincte, sous le rôle authenticated.
# Les jetons restent en base (table de test) : jamais dans le journal.
# Usage : run_badge_concurrency.sh <nom_base>   (variables PGHOST/PGPORT/PGUSER lues)
# =============================================================================
set -euo pipefail

DB="${1:?nom de base requis}"
EV_A1="aaaaaaaa-0000-0000-0000-0000000000e1"
CP_MAIN="aaaaaaaa-0000-0000-0000-0000000000c1"
OWNER_A="11111111-1111-1111-1111-111111111111"
CTRL_A1="11111111-0000-0000-0000-000000000001"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

q() { psql -X -q -At -v ON_ERROR_STOP=1 -d "$DB" -c "$1"; }
fail() { echo "ÉCHEC  $*" >&2; exit 1; }

# Badges de test sur l'événement en cours A1 ; jetons gardés en base.
q "create table if not exists test.badge_tokens (label text primary key, badge_id uuid not null, token text not null);
   grant select on test.badge_tokens to authenticated;"
psql -X -q -At -v ON_ERROR_STOP=1 -d "$DB" >/dev/null 2>"$WORK/setup.err" <<SQL || { grep -v "TB1" "$WORK/setup.err" >&2; fail "préparation des badges"; }
set role authenticated;
select test.login('$OWNER_A');
select (public.create_badge_category('$EV_A1', 'Concurrence', '#006B5B')).id as cat \gset
create temporary table made as
  select * from public.create_access_badges('$EV_A1', jsonb_build_array(
    jsonb_build_object('category_id', :'cat', 'holder_name', 'Badge Charge'),
    jsonb_build_object('category_id', :'cat', 'holder_name', 'Badge Révoqué'),
    jsonb_build_object('category_id', :'cat', 'holder_name', 'Badge Réémis')));
create temporary table tokens as
  select * from public.export_access_badges((select array_agg(badge_id) from made));
reset role;
insert into test.badge_tokens
  select case m.badge_number - (select min(badge_number) from made)
           when 0 then 'charge' when 1 then 'revoque' else 'reemis' end, m.badge_id, t.qr_token
    from made m join tokens t on t.badge_id = m.badge_id;
SQL
[ "$(q "select count(*) from test.badge_tokens")" = 3 ] || fail "préparation : 3 badges attendus"
badge_of() { q "select badge_id from test.badge_tokens where label = '$1'"; }

# Lance N commandes SQL bloquées derrière une barrière, puis les libère.
#   $1 étiquette, $2 fichier : une ligne « acteur|requête SQL » par connexion
storm() {
  local label="$1" spec="$2" lock_key=$((RANDOM + 2000)) i=0
  local holder_fifo="$WORK/holder.$lock_key"
  mkfifo "$holder_fifo"
  ( psql -X -q -At -d "$DB" <<SQL
select pg_advisory_lock($lock_key);
\! cat "$holder_fifo" >/dev/null
select pg_advisory_unlock($lock_key);
SQL
  ) >/dev/null &
  sleep 0.5

  while IFS='|' read -r actor sql; do
    i=$((i + 1))
    ( psql -X -q -At -v ON_ERROR_STOP=1 -d "$DB" >"$WORK/$label.$i.out" 2>"$WORK/$label.$i.err" <<SQL
select pg_advisory_lock_shared($lock_key);
set role authenticated;
select test.login('$actor');
$sql
SQL
    ) &
  done <"$spec"

  local waiting=0
  for _ in $(seq 1 100); do
    waiting=$(q "select count(*) from pg_locks where locktype = 'advisory' and objid = $lock_key and not granted")
    [ "$waiting" -ge "$i" ] && break
    sleep 0.1
  done
  [ "$waiting" -ge "$i" ] || fail "$label : seulement $waiting/$i connexions à la barrière"
  echo go >"$holder_fifo"
  wait
}

# --- BDG-01 : 30 contrôleurs, même badge -----------------------------------------------
: >"$WORK/spec_scan"
for n in $(seq 1 30); do
  printf '33333333-0000-0000-0000-%012d|select public.validate_scan(gen_random_uuid(), %s, %s, (select token from test.badge_tokens where label = %s));\n' \
    "$n" "'$EV_A1'" "'$CP_MAIN'" "'charge'" >>"$WORK/spec_scan"
done
storm scan "$WORK/spec_scan"
cat "$WORK"/scan.*.err | grep -v '^$' && fail "BDG-01 erreurs SQL ci-dessus" || true
acc=$(grep -h -o '"result": "accepted"' "$WORK"/scan.*.out | wc -l | tr -d ' ')
[ "$acc" = 30 ] || fail "BDG-01 attendu 30 passages acceptés, obtenu $acc"
nums=$(grep -h -o '"passage": [0-9]*' "$WORK"/scan.*.out | sort -u | wc -l | tr -d ' ')
[ "$nums" = 30 ] || fail "BDG-01 $nums numéros de passage différents au lieu de 30"
db=$(q "select b.passages_count || '/' || count(p.id) || '/' || max(p.passage_number)
          from public.access_badges b
          join public.badge_passages p on p.badge_id = b.id and p.outcome = 'accepted'
         where b.id = '$(badge_of charge)' group by b.passages_count")
[ "$db" = "30/30/30" ] || fail "BDG-01 base : compteur/passages/numéro max = $db"
echo "OK    BDG-01 30 contrôleurs simultanés sur un badge → 30 passages, numéros 1 à 30"

# --- BDG-02 : révocation pendant le contrôle -------------------------------------------
REVOKED="$(badge_of revoque)"
( psql -X -q -At -v ON_ERROR_STOP=1 -d "$DB" >"$WORK/revoke.out" 2>"$WORK/revoke.err" <<SQL
begin;
set local role authenticated;
select test.login('$OWNER_A');
select public.revoke_access_badges(array['$REVOKED']::uuid[], 'Perdu');
select pg_sleep(1.5);
commit;
SQL
) &
REVOKER=$!
for _ in $(seq 1 50); do
  [ "$(q "select count(*) from pg_stat_activity where datname = current_database() and query like '%pg_sleep(1.5)%' and pid <> pg_backend_pid()")" -ge 1 ] && break
  sleep 0.1
done
start=$(date +%s%N)
scan=$(psql -X -q -At -v ON_ERROR_STOP=1 -d "$DB" 2>"$WORK/scan_revoked.err" <<SQL
set role authenticated;
select test.login('$CTRL_A1');
select public.validate_scan(gen_random_uuid(), '$EV_A1', '$CP_MAIN',
                            (select token from test.badge_tokens where label = 'revoque'))->>'result';
SQL
)
end=$(date +%s%N)
wait "$REVOKER" || fail "BDG-02 révocation en erreur"
scan=$(echo "$scan" | tail -1)
[ "$scan" = "revoked" ] || fail "BDG-02 scan pendant la révocation : « $scan » au lieu de « revoked »"
waited=$(( (end - start) / 1000000 ))
[ "$waited" -ge 500 ] || fail "BDG-02 le scan n'a pas attendu la révocation ($waited ms)"
[ "$(q "select count(*) from public.badge_passages where badge_id = '$REVOKED' and outcome = 'accepted'")" = 0 ] \
  || fail "BDG-02 passage accepté sur un badge révoqué"
echo "OK    BDG-02 scan pendant une révocation en cours → attend ($waited ms) puis « révoqué »"

# --- BDG-03 : réémissions simultanées ----------------------------------------------------
: >"$WORK/spec_reissue"
for _ in $(seq 1 5); do
  printf '%s|select public.reissue_access_badge(%s);\n' "$OWNER_A" "'$(badge_of reemis)'" >>"$WORK/spec_reissue"
done
storm reissue "$WORK/spec_reissue"
ok=$(grep -l . "$WORK"/reissue.*.out | wc -l | tr -d ' ')
refused=$(grep -h -o 'badge_already_reissued' "$WORK"/reissue.*.err | wc -l | tr -d ' ')
[ "$ok" = 1 ] && [ "$refused" = 4 ] || fail "BDG-03 attendu 1 réémission + 4 refus, obtenu $ok + $refused"
[ "$(q "select count(*) from public.access_badges where replaces_badge_id = '$(badge_of reemis)'")" = 1 ] \
  || fail "BDG-03 plusieurs remplaçants en base"
echo "OK    BDG-03 5 réémissions simultanées → 1 nouveau badge, 4 refus"

# --- BDG-04 : créations simultanées, numérotation ---------------------------------------
CAT="$(q "select id from public.badge_categories where event_id = '$EV_A1' and name = 'Concurrence'")"
before=$(q "select coalesce(max(badge_number), 0) from public.access_badges where event_id = '$EV_A1'")
: >"$WORK/spec_create"
for n in $(seq 1 8); do
  printf '%s|select badge_number from public.create_access_badges(%s, %s);\n' "$OWNER_A" "'$EV_A1'" \
    "'[{\"category_id\": \"$CAT\", \"holder_name\": \"Parallèle $n\"}]'" >>"$WORK/spec_create"
done
storm create "$WORK/spec_create"
cat "$WORK"/create.*.err | grep -v '^$' && fail "BDG-04 erreurs SQL ci-dessus" || true
nums=$(q "select count(distinct badge_number) || '/' || min(badge_number) || '/' || max(badge_number)
            from public.access_badges where event_id = '$EV_A1' and badge_number > $before")
[ "$nums" = "8/$((before + 1))/$((before + 8))" ] || fail "BDG-04 numéros obtenus : $nums"
echo "OK    BDG-04 8 créations simultanées → numéros consécutifs sans doublon"
