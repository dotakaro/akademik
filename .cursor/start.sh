#!/usr/bin/env bash
# Per-boot runtime initialization: bring up PostgreSQL and make sure the
# database roles Odoo needs exist. Safe to run repeatedly.
set -euo pipefail

PG_VERSION="16"
PG_CLUSTER="main"

log() { printf '\n=== %s ===\n' "$*"; }

log "Ensuring PostgreSQL runtime socket directory exists"
sudo mkdir -p /var/run/postgresql
sudo chown postgres:postgres /var/run/postgresql

log "Starting PostgreSQL cluster ${PG_VERSION}/${PG_CLUSTER} (if not already running)"
if ! pg_lsclusters -h 2>/dev/null | awk '{print $4}' | grep -q online; then
  sudo pg_ctlcluster "$PG_VERSION" "$PG_CLUSTER" start || sudo service postgresql start
fi

log "Waiting for PostgreSQL to accept connections"
for _ in $(seq 1 30); do
  if sudo -u postgres pg_isready -q; then break; fi
  sleep 1
done
sudo -u postgres pg_isready

log "Ensuring database roles exist"
# 'ubuntu' matches the OS user so local peer auth works without a password.
sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='ubuntu'" | grep -q 1 \
  || sudo -u postgres psql -c "CREATE ROLE ubuntu LOGIN SUPERUSER CREATEDB;"
# 'odoo' is a conventional application role (password 'odoo') for --db_user=odoo.
sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='odoo'" | grep -q 1 \
  || sudo -u postgres psql -c "CREATE ROLE odoo LOGIN CREATEDB PASSWORD 'odoo';"

log "PostgreSQL is ready. Environment start complete."
