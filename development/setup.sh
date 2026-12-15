#!/usr/bin/env bash
set -euo pipefail
cd /home/frappe/frappe-bench

# apps.txt : frappe et erpnext, puis toute app presente dans apps/ (nexus_theme, kam_lab, ...)
{
  printf 'frappe\nerpnext\n'
  for d in apps/*/; do
    n=$(basename "$d")
    case "$n" in frappe|erpnext) continue ;; esac
    if [ -f "$d/pyproject.toml" ]; then
      printf '%s\n' "$n"
    fi
  done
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
