#!/bin/sh
set -eu

# Mise à jour contrôlée d'une installation Zéphyr existante.
# Ne crée pas de configuration, ne touche pas à X-Net, Caddy ou aux comptes.
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
BASE=$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)
APP=/opt/zephyr-api
ENV_FILE=/etc/zephyr-api.env
SERVICE=zephyr-api.service
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
BACKUP="/var/backups/zephyr-api/update-$STAMP"

[ "$(id -u)" -eq 0 ] || { echo "Exécuter avec sudo." >&2; exit 1; }
[ -f "$ENV_FILE" ] || { echo "Configuration existante absente : $ENV_FILE. Arrêt sans installation." >&2; exit 2; }
systemctl cat "$SERVICE" >/dev/null 2>&1 || { echo "Service $SERVICE absent : cette procédure met à jour une installation existante uniquement." >&2; exit 2; }
command -v python3 >/dev/null 2>&1 || { echo "Python 3 absent." >&2; exit 2; }

mkdir -p "$BACKUP"
chmod 700 "$BACKUP"
cp -a "$ENV_FILE" "$BACKUP/zephyr-api.env.before"
if [ -d "$APP" ]; then cp -a "$APP" "$BACKUP/opt-zephyr-api.before"; fi

DB_PATH=$(python3 - "$ENV_FILE" <<'PY'
import sys
p='/var/lib/zephyr-api/zephyr.db'
for line in open(sys.argv[1], encoding='utf-8'):
    if line.startswith('DB_PATH='):
        p=line.split('=',1)[1].strip().strip('"').strip("'")
print(p)
PY
)
if [ -f "$DB_PATH" ]; then
  mkdir -p "$BACKUP/database"
  python3 - "$DB_PATH" "$BACKUP/database/zephyr.db.before" <<'PY'
import sqlite3,sys
src=sqlite3.connect(sys.argv[1], timeout=20)
dst=sqlite3.connect(sys.argv[2])
with dst: src.backup(dst)
dst.close(); src.close()
PY
  chmod 600 "$BACKUP/database/zephyr.db.before"
fi

cd "$BASE"
python3 -m py_compile serveur/zephyr_api.py serveur/test_zephyr_api.py serveur/provision_admin.py serveur/check_xnet.py
python3 -m unittest -v serveur/test_zephyr_api.py
sh -n serveur/installer.sh

mkdir -p "$APP"
install -o root -g root -m 0750 "$BASE/serveur/zephyr_api.py" "$APP/zephyr_api.py.new"
install -o root -g root -m 0640 "$BASE/serveur/panel.html" "$APP/panel.html.new"
install -o root -g root -m 0640 "$BASE/serveur/iphone.html" "$APP/iphone.html.new"
install -o root -g root -m 0750 "$BASE/serveur/provision_admin.py" "$APP/provision_admin.py.new"
install -o root -g root -m 0750 "$BASE/serveur/check_xnet.py" "$APP/check_xnet.py.new"
install -o root -g root -m 0640 "$BASE/serveur/test_zephyr_api.py" "$APP/test_zephyr_api.py.new"
mv -f "$APP/zephyr_api.py.new" "$APP/zephyr_api.py"
mv -f "$APP/panel.html.new" "$APP/panel.html"
mv -f "$APP/iphone.html.new" "$APP/iphone.html"
mv -f "$APP/provision_admin.py.new" "$APP/provision_admin.py"
mv -f "$APP/check_xnet.py.new" "$APP/check_xnet.py"
mv -f "$APP/test_zephyr_api.py.new" "$APP/test_zephyr_api.py"
chmod 750 "$APP/zephyr_api.py" "$APP/provision_admin.py" "$APP/check_xnet.py"
chmod 640 "$APP/panel.html" "$APP/iphone.html" "$APP/test_zephyr_api.py"

PORT=$(python3 - "$ENV_FILE" <<'PY'
import sys
p='8190'
for line in open(sys.argv[1], encoding='utf-8'):
    if line.startswith('LISTEN_PORT='):
        p=line.split('=',1)[1].strip().strip('"').strip("'")
print(p)
PY
)

rollback() {
  echo "Échec du contrôle après mise à jour : restauration du code précédent." >&2
  if [ -d "$BACKUP/opt-zephyr-api.before" ]; then
    rm -rf "$APP.rollback"
    cp -a "$BACKUP/opt-zephyr-api.before" "$APP.rollback"
    rm -rf "$APP"
    mv "$APP.rollback" "$APP"
  fi
  systemctl restart "$SERVICE" || true
  echo "Sauvegarde conservée : $BACKUP" >&2
}

if ! systemctl restart "$SERVICE"; then
  rollback
  exit 1
fi
if ! python3 - "$PORT" <<'PY'
import sys,urllib.request
url=f'http://127.0.0.1:{sys.argv[1]}/health'
try:
    with urllib.request.urlopen(url, timeout=8) as r:
        body=r.read().decode('utf-8','replace').replace(' ','')
        if r.status != 200 or '"ok":true' not in body: raise SystemExit(1)
except Exception: raise SystemExit(1)
PY
then
  rollback
  exit 1
fi
systemctl is-active --quiet "$SERVICE"
echo "Mise à jour Zéphyr appliquée."
echo "Configuration conservée : $ENV_FILE"
echo "Base conservée : $DB_PATH"
echo "Sauvegarde : $BACKUP"
echo "X-Net, Caddy, les comptes et les routes n'ont pas été modifiés."
