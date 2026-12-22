#!/usr/bin/env python3
"""Contrôle X-Net en lecture seule : authentifie puis liste les inbounds."""
from __future__ import annotations
import getpass
import json
import os
import sys
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

ENV_FILE = Path(os.environ.get("ZEPHYR_ENV_FILE", "/etc/zephyr-api.env"))

def read_env(path: Path) -> dict[str, str]:
    values: dict[str, str] = {}
    for raw in path.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line or line.startswith("#") or "=" not in line:
            continue
        key, value = line.split("=", 1)
        values[key.strip()] = value.strip().strip('"').strip("'")
    return values

def request(url: str, method: str = "GET", body: dict | None = None, token: str | None = None):
    headers = {"Accept": "application/json"}
    data = None
    if body is not None:
        headers["Content-Type"] = "application/json"
        data = json.dumps(body).encode("utf-8")
    if token:
        headers["Authorization"] = "Bearer " + token
    req = urllib.request.Request(url, data=data, headers=headers, method=method)
    with urllib.request.urlopen(req, timeout=12) as response:
        raw = response.read(2 * 1024 * 1024)
        return json.loads(raw) if raw else None

def main() -> int:
    if not ENV_FILE.is_file():
        print(f"Configuration absente : {ENV_FILE}", file=sys.stderr)
        return 2
    env = read_env(ENV_FILE)
    base = env.get("PANEL_URL", "").rstrip("/")
    username = env.get("PANEL_ADMIN_USER", "")
    password = env.get("PANEL_ADMIN_PASSWORD", "")
    if not base or not username or not password:
        print("PANEL_URL ou identifiants API manquants dans la configuration.", file=sys.stderr)
        return 2
    if not base.endswith("/api"):
        print("Attention : PANEL_URL ne se termine pas par /api. Vérifie l'URL API exacte avant de continuer.", file=sys.stderr)
    try:
        login = request(base + "/auth/login", "POST", {"username": username, "password": password})
        token = login.get("token") if isinstance(login, dict) else None
        if not token and isinstance(login, dict) and login.get("requires2fa"):
            code = getpass.getpass("Code 2FA X-Net : ")
            verified = request(base + "/auth/verify-totp", "POST", {"username": username, "code": code})
            token = verified.get("token") if isinstance(verified, dict) else None
        if not token:
            print("Authentification X-Net refusée ou jeton absent.")
            return 3
        inbounds = request(base + "/inbounds", token=token)
        if not isinstance(inbounds, list):
            print("Réponse X-Net inattendue pour /inbounds.")
            return 4
        print("Authentification X-Net : réussie")
        print(f"Inbounds retournés : {len(inbounds)}")
        for item in inbounds:
            if not isinstance(item, dict):
                continue
            print("ID={id} | nom={name} | protocole={protocol} | port={port} | actif={enabled} | clients={count}".format(
                id=item.get("id", "?"), name=item.get("remark", ""), protocol=item.get("protocol", "?"),
                port=item.get("port", "?"), enabled=item.get("enabled", "inconnu"),
                count=len(item.get("clients") or []) if isinstance(item.get("clients"), list) else "?"))
        print("Contrôle en lecture seule terminé : aucun inbound ni client modifié.")
        return 0
    except urllib.error.HTTPError as error:
        print(f"Erreur HTTP X-Net : {error.code}")
        return 5
    except Exception as error:
        print(f"Connexion X-Net impossible : {type(error).__name__}")
        return 6

if __name__ == "__main__":
    raise SystemExit(main())
