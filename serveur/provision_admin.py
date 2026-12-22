#!/usr/bin/env python3
"""Création initiale explicite d'un compte administrateur Zéphyr.
N'utilise jamais PANEL_ADMIN_USER/PANEL_ADMIN_PASSWORD.
"""
import argparse
import getpass
import os
import re
import sys

# Lit uniquement les variables nécessaires sans exécuter le fichier comme shell.
ENV_FILE = os.environ.get("ZEPHYR_ENV_FILE", "/etc/zephyr-api.env")
try:
    with open(ENV_FILE, encoding="utf-8") as stream:
        for line in stream:
            if line.startswith("DB_PATH="):
                os.environ["DB_PATH"] = line.split("=", 1)[1].strip().strip('"').strip("'")
except FileNotFoundError:
    pass

import zephyr_api as api


def main():
    parser = argparse.ArgumentParser(description="Créer le premier administrateur Zéphyr")
    parser.add_argument("--username", required=True, help="Identifiant du compte Zéphyr")
    args = parser.parse_args()
    username = args.username.strip()
    if not re.fullmatch(r"[A-Za-z0-9_.-]{3,64}", username):
        parser.error("Identifiant invalide (3 à 64 caractères : lettres, chiffres, _, . ou -).")
    existing = api.DB.execute("SELECT id FROM accounts WHERE role='admin' LIMIT 1").fetchone()
    if existing:
        print("Un administrateur Zéphyr existe déjà. Aucun changement effectué.", file=sys.stderr)
        return 2
    password = getpass.getpass("Mot de passe administrateur Zéphyr (12 caractères minimum) : ")
    confirm = getpass.getpass("Confirmer le mot de passe : ")
    if password != confirm or len(password) < 12:
        print("Mot de passe invalide ou confirmation différente.", file=sys.stderr)
        return 2
    try:
        api.DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,created_at) VALUES(?,?, 'admin',0,0,?)",
                       (username, api.password_hash(password), api.iso(api.now())))
        api.audit(username, "bootstrap_admin", f"account:{username}")
        api.DB.commit()
    except Exception:
        api.DB.rollback()
        print("Création impossible. Aucun mot de passe n'a été affiché.", file=sys.stderr)
        return 1
    print(f"Administrateur Zéphyr créé : {username}")
    print("Les identifiants du panel X-Net n'ont pas été utilisés.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
