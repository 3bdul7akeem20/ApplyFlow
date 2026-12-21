#!/usr/bin/env bash
# Linux CI only. Two disposable Compose projects, synthetic data and no published ports.
set -euo pipefail
scratch="$(mktemp -d)"
old="applyflow-pg17-$(openssl rand -hex 12)"
new="applyflow-pg19-$(openssl rand -hex 12)"
export APPLYFLOW_ENV_FILE="$scratch/empty.env"
: > "$APPLYFLOW_ENV_FILE"
POSTGRES_PASSWORD="$(openssl rand -hex 20)"
export POSTGRES_PASSWORD
unset POSTGRES_PASSWORD_FILE

# Recreate the previous installation layout without pulling any other services.
cat > "$scratch/legacy.yml" <<'YAML'
services:
  postgres:
    image: postgres:17-alpine
    environment:
      POSTGRES_DB: applyflow
      POSTGRES_USER: applyflow
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:?}
    volumes:
      - pg_data:/var/lib/postgresql/data
    healthcheck:
      test: ["CMD", "pg_isready", "-h", "127.0.0.1", "-U", "applyflow", "-d", "applyflow"]
      interval: 2s
      timeout: 3s
      retries: 30
volumes:
  pg_data:
YAML
legacy() { docker compose -p "$old" --env-file "$APPLYFLOW_ENV_FILE" -f "$scratch/legacy.yml" "$@"; }
candidate() { docker compose -p "$1" --env-file "$APPLYFLOW_ENV_FILE" -f deploy/docker-compose.yml "${@:2}"; }
cleanup() {
    legacy down --volumes
    candidate "$new" down --volumes
    rm -f "$scratch/legacy.yml" "$scratch/empty.env" "$scratch/probe.sql" "$scratch/start.log"
    rmdir "$scratch"
}
trap cleanup EXIT
psql=(psql -X -v ON_ERROR_STOP=1 -U applyflow -d applyflow -At)
query='SELECT value FROM migration_probe'
legacy up -d --wait --wait-timeout 90 postgres
legacy exec -T postgres "${psql[@]}" -c 'CREATE TABLE migration_probe(value int); INSERT INTO migration_probe VALUES (17019)'
legacy exec -T postgres pg_dump -U applyflow -d applyflow -t migration_probe --no-owner --no-acl > "$scratch/probe.sql"
legacy down

# A database from 17 must block initialization, even with the same named volume.
rc=0
timeout 45s docker compose -p "$old" --env-file "$APPLYFLOW_ENV_FILE" -f deploy/docker-compose.yml \
    run --rm -T --no-deps postgres > "$scratch/start.log" 2>&1 || rc=$?
test "$rc" = 1
grep -Fq 'pg_upgrade' "$scratch/start.log"
candidate "$old" run --rm -T --no-deps --entrypoint sh postgres -ec \
    'test "$(cat /var/lib/postgresql/PG_VERSION)" = 17 && test ! -e "$PGDATA/PG_VERSION"'
legacy up -d --wait --wait-timeout 90 postgres
test "$(legacy exec -T postgres "${psql[@]}" -c "$query")" = 17019

# Rehearse the logical migration on a separate cluster and verify persistence.
candidate "$new" up -d --wait --wait-timeout 90 postgres
candidate "$new" exec -T postgres "${psql[@]}" < "$scratch/probe.sql"
candidate "$new" up -d --wait --wait-timeout 90 --force-recreate postgres
test "$(candidate "$new" exec -T postgres "${psql[@]}" -c 'SHOW server_version_num')" -ge 190000
test "$(candidate "$new" exec -T postgres "${psql[@]}" -c "$query")" = 17019
