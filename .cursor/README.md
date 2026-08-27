# Cloud Agent development environment

This directory configures the Cursor Cloud Agent environment for the
`akademik` Odoo module.

## What gets set up

- **Odoo `saas-18.4`** source cloned to `/opt/odoo`.
- A Python **virtualenv** at `/opt/odoo-venv` with Odoo's `requirements.txt`
  installed. Odoo is exposed via an `odoo.pth` file (an editable `pip install`
  is not possible because Odoo's `saas~18.4` version string is not PEP 440
  compliant).
- **PostgreSQL 16** with two roles: `ubuntu` (superuser, for local peer auth)
  and `odoo` (password `odoo`).
- **wkhtmltopdf** for PDF report rendering.
- This repository is symlinked into `/opt/custom-addons/akademik` so Odoo sees
  it as the `akademik` addon.

## Lifecycle

| Phase | Script | Responsibility |
| --- | --- | --- |
| `install` | `.cursor/install.sh` | System packages, Odoo source, venv + requirements, addons symlink (idempotent). |
| `start` | `.cursor/start.sh` | Start PostgreSQL and ensure roles exist (per boot, idempotent). |

## Running Odoo manually

Odoo is **not** started automatically. Launch it by hand with the helper:

```bash
# Web server on http://localhost:8069
bash .cursor/run-odoo.sh

# Install the module into a DB, then exit
bash .cursor/run-odoo.sh -d akademik -i akademik --stop-after-init
```

## Note on module compatibility

The module source targets a very old Odoo API (Odoo 10 era). Before it can be
installed on Odoo 18.4 it needs migration, e.g.:

- `__manifest__.py` `version` must be numeric (e.g. `18.0.1.0.0`), not
  `0.1-alpha`.
- `odoo.exceptions.except_orm` was removed — use `ValidationError`.
- The legacy `_constraints = [...]` API was removed — use `@api.constrains`.
- `<tree>` view type is now `<list>`; `view_mode` `tree,form` becomes
  `list,form`.

These are module-code changes and are out of scope for environment setup.
