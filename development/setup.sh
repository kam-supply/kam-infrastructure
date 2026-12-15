#!/usr/bin/env bash
set -euo pipefail
cd /home/frappe/frappe-bench

apps_allowlist=/opt/development/approved-apps.txt
if [ ! -f "$apps_allowlist" ]; then
  echo "Liste des applications autorisees absente : $apps_allowlist" >&2
  exit 1
fi

# apps.txt contains the core apps and only explicitly approved optional apps.
{
  printf 'frappe\nerpnext\n'
  while IFS= read -r app || [ -n "$app" ]; do
    app=${app%$'\r'}
    case "$app" in ''|\#*) continue ;; esac
    case "$app" in
      *[!a-zA-Z0-9_]*)
        echo "Nom d'application invalide dans $apps_allowlist : $app" >&2
        exit 1
        ;;
    esac
    case "$app" in frappe|erpnext) continue ;; esac
    if [ -d "apps/$app" ]; then
      if [ ! -f "apps/$app/pyproject.toml" ]; then
        echo "Application autorisee sans pyproject.toml : apps/$app" >&2
        exit 1
      fi
      printf '%s\n' "$app"
    fi
  done < "$apps_allowlist"
} > sites/apps.txt

ln -sfn /home/frappe/frappe-bench/assets sites/assets
bench set-config -g db_host db
bench set-config -gp db_port 3306
bench set-config -g redis_cache redis://redis-cache:6379
bench set-config -g redis_queue redis://redis-queue:6379
bench set-config -g redis_socketio redis://redis-queue:6379
bench set-config -gp developer_mode 1
bench set-config -g webserver_host backend
bench set-config -gp webserver_port 8000
bench set-config -gp socketio_port 9001
bench set-config -g default_site development.localhost

if [ ! -f sites/development.localhost/site_config.json ]; then
  bench new-site development.localhost \
    --mariadb-user-host-login-scope='%' \
    --db-root-username=root \
    --db-root-password="${DB_ROOT_PASSWORD:-dev-admin}" \
    --admin-password="${ADMIN_PASSWORD:-admin}" \
    --install-app erpnext
fi

bench use development.localhost
bench --site development.localhost set-config developer_mode 1
bench --site development.localhost set-config host_name http://localhost:8081

# Le marqueur n'est ecrit qu'apres compilation reussie.
if [ ! -f sites/.local-development-ready ]; then
  bench build --force
  touch sites/.local-development-ready
fi
bench --site development.localhost clear-cache
echo 'Developpement pret : http://localhost:8081 (Administrator / admin)'
