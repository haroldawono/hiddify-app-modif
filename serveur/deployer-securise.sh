#!/usr/bin/env bash
set -Eeuo pipefail
APPLY=0; [[ "${1:-}" == "--apply" ]] && APPLY=1
ROOT="$(cd "$(dirname "$0")/.." && pwd)"; APP=/opt/zephyr-api; ENV_FILE=/etc/zephyr-api.env; SERVICE=zephyr-api.service
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"; BACKUP="/var/backups/zephyr-api/zephyr-release-$STAMP"
[[ $EUID -eq 0 ]] || { echo 'Exécuter avec sudo.' >&2; exit 1; }
[[ -f "$ENV_FILE" ]] || { echo "Configuration absente: $ENV_FILE" >&2; exit 2; }
systemctl cat "$SERVICE" >/dev/null; EXEC="$(systemctl show -p ExecStart --value "$SERVICE")"
[[ "$EXEC" == *"/opt/zephyr-api/zephyr_api.py"* ]] || { echo "ExecStart inattendu: $EXEC" >&2; exit 3; }
[[ -f "$APP/zephyr_api.py" && -f "$APP/panel.html" ]] || { echo 'Installation existante incomplète.' >&2; exit 4; }
mkdir -p "$BACKUP"; chmod 700 "$BACKUP"; cp -a "$ENV_FILE" "$BACKUP/zephyr-api.env"; cp -a "$APP" "$BACKUP/opt-zephyr-api"; systemctl cat "$SERVICE" > "$BACKUP/service-unit.txt"
DB_PATH="$(python3 - "$ENV_FILE" <<'PY'
import sys
v='/var/lib/zephyr-api/zephyr.db'
for line in open(sys.argv[1],encoding='utf-8'):
 if line.startswith('DB_PATH='): v=line.split('=',1)[1].strip().strip('"').strip("'")
print(v)
PY
)"
[[ -f "$DB_PATH" ]] || { echo "Base introuvable: $DB_PATH" >&2; exit 5; }
python3 - "$DB_PATH" "$BACKUP/zephyr.db" <<'PY'
import sqlite3,sys
src=sqlite3.connect(sys.argv[1],timeout=30); dst=sqlite3.connect(sys.argv[2])
with dst: src.backup(dst)
dst.close(); src.close()
PY
chmod 600 "$BACKUP/zephyr.db"
python3 -m py_compile "$ROOT/serveur/zephyr_api.py" "$ROOT/serveur/test_zephyr_api.py"; (cd "$ROOT" && python3 -m unittest -v serveur.test_zephyr_api)
if [[ $APPLY -ne 1 ]]; then echo 'Contrôle terminé, aucune installation.'; echo "Sauvegarde: $BACKUP"; echo 'Pour appliquer explicitement: sudo bash serveur/deployer-securise.sh --apply'; exit 0; fi
install -o root -g root -m 0750 "$ROOT/serveur/zephyr_api.py" "$APP/zephyr_api.py.new"; install -o root -g root -m 0640 "$ROOT/serveur/panel.html" "$APP/panel.html.new"; install -o root -g root -m 0640 "$ROOT/serveur/iphone.html" "$APP/iphone.html.new"
for f in provision_admin.py check_xnet.py; do install -o root -g root -m 0750 "$ROOT/serveur/$f" "$APP/$f.new"; done
for f in zephyr_api.py panel.html iphone.html provision_admin.py check_xnet.py; do mv -f "$APP/$f.new" "$APP/$f"; done
PORT="$(python3 - "$ENV_FILE" <<'PY'
import sys
v='8190'
for line in open(sys.argv[1],encoding='utf-8'):
 if line.startswith('LISTEN_PORT='): v=line.split('=',1)[1].strip().strip('"').strip("'")
print(v)
PY
)"
rollback_code(){ cp -a "$BACKUP/opt-zephyr-api/." "$APP/"; systemctl restart "$SERVICE" || true; echo "Code restauré; sauvegarde $BACKUP" >&2; }
if ! systemctl restart "$SERVICE"; then rollback_code; exit 1; fi
if ! curl --fail --silent --show-error --max-time 10 "http://127.0.0.1:$PORT/health" > "$BACKUP/health-after.json"; then rollback_code; exit 1; fi
systemctl is-active --quiet "$SERVICE" || { rollback_code; exit 1; }
echo "API mise à jour; base/configuration conservées. Sauvegarde: $BACKUP"; echo 'X-Net, sing-box, Caddy et unité systemd non modifiés.'
