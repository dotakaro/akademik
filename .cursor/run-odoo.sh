#!/usr/bin/env bash
# Convenience launcher for manual, interactive Odoo runs.
#
# NOTE: This script is intentionally NOT wired into environment.json
# ("terminals"/"start"). It exists only for a developer to start the server
# by hand when they want to. It is provided for convenience and documentation.
#
# Examples:
#   # Start the web server (http://localhost:8069):
#   bash .cursor/run-odoo.sh
#
#   # Install/upgrade the module into a database and stop:
#   bash .cursor/run-odoo.sh -d akademik -i akademik --stop-after-init
#
set -euo pipefail

ODOO_SRC="/opt/odoo"
ODOO_VENV="/opt/odoo-venv"
CUSTOM_ADDONS="/opt/custom-addons"

exec "$ODOO_VENV/bin/python" "$ODOO_SRC/odoo-bin" \
  --addons-path="${CUSTOM_ADDONS},${ODOO_SRC}/addons" \
  --db_host=/var/run/postgresql \
  "$@"
