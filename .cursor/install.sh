#!/usr/bin/env bash
# Idempotent repository bootstrap for the "akademik" Odoo 18.4 module.
# Installs system dependencies, the Odoo 18.4 source, a Python virtualenv with
# Odoo's requirements, and wires this repository into a custom addons path.
# Per-boot work (starting PostgreSQL) lives in start.sh, not here.
set -euo pipefail

ODOO_BRANCH="saas-18.4"
ODOO_SRC="/opt/odoo"
ODOO_VENV="/opt/odoo-venv"
CUSTOM_ADDONS="/opt/custom-addons"

# Repository root = parent of this script's directory (.cursor/..).
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log() { printf '\n=== %s ===\n' "$*"; }

log "Installing system dependencies (apt)"
sudo apt-get update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq \
  build-essential python3-dev python3-venv python3-pip git \
  libxml2-dev libxslt1-dev libldap2-dev libsasl2-dev libpq-dev \
  libjpeg-dev zlib1g-dev libfreetype6-dev liblcms2-dev libwebp-dev \
  libharfbuzz-dev libfribidi-dev libtiff5-dev libopenjp2-7-dev \
  postgresql postgresql-client node-less wkhtmltopdf

log "Ensuring writable /opt subdirectories"
sudo mkdir -p "$ODOO_SRC" "$ODOO_VENV" "$CUSTOM_ADDONS"
sudo chown "$(id -un):$(id -gn)" "$ODOO_SRC" "$ODOO_VENV" "$CUSTOM_ADDONS"

log "Fetching Odoo ${ODOO_BRANCH} source"
if [ ! -e "$ODOO_SRC/odoo-bin" ]; then
  git clone --branch "$ODOO_BRANCH" --depth 1 https://github.com/odoo/odoo.git "$ODOO_SRC"
else
  git -C "$ODOO_SRC" fetch --depth 1 origin "$ODOO_BRANCH"
  git -C "$ODOO_SRC" reset --hard FETCH_HEAD
fi

log "Creating Python virtualenv and installing Odoo requirements"
if [ ! -x "$ODOO_VENV/bin/python" ]; then
  python3 -m venv "$ODOO_VENV"
fi
"$ODOO_VENV/bin/python" -m pip install --upgrade pip wheel setuptools
"$ODOO_VENV/bin/pip" install -r "$ODOO_SRC/requirements.txt"

# Odoo's version string ("saas~18.4") is not PEP 440 compliant, so an editable
# install fails. Instead expose the source tree via a .pth file so that
# `import odoo` works from any directory / any tool using this venv.
SITE_PACKAGES="$("$ODOO_VENV/bin/python" -c 'import site; print(site.getsitepackages()[0])')"
echo "$ODOO_SRC" > "$SITE_PACKAGES/odoo.pth"

log "Wiring '${REPO_ROOT}' into the custom addons path as 'akademik'"
ln -sfn "$REPO_ROOT" "$CUSTOM_ADDONS/akademik"

log "install.sh completed successfully"
