#!/usr/bin/env bash
set -Eeuo pipefail
B="${1:-}"; [[ $EUID -eq 0 ]] || { echo 'Exécuter avec sudo.' >&2; exit 1; }
[[ -n "$B" && -f "$B/opt-zephyr-api/zephyr_api.py" ]] || { echo 'Fournir le chemin de sauvegarde zephyr-release-…'; exit 2; }
systemctl stop zephyr-api.service; cp -a "$B/opt-zephyr-api/." /opt/zephyr-api/; systemctl start zephyr-api.service; systemctl is-active --quiet zephyr-api.service; curl --fail --silent --show-error http://127.0.0.1:8190/health
