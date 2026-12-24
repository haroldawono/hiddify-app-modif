#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Provisionne le premier compte administrateur Zéphyr.

Vérifie d'abord s'il existe déjà un compte admin dans la base.
Les identifiants X-NET ne créent jamais de compte Zéphyr.
"""
from __future__ import annotations
import hashlib
import os
import sqlite3
import sys
from datetime import datetime, timezone

DB_PATH = os.environ.get("DB_PATH", "/var/lib/zephyr-api/zephyr.db")

def iso(value=None):
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z")

def password_hash(password: str, salt: bytes | None = None) -> str:
    salt = salt or os.urandom(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, 310_000)
    return f"pbkdf2_sha256${salt.hex()}${digest.hex()}"

def main() -> int:
    if not os.path.exists(DB_PATH):
        print(f"Base introuvable: {DB_PATH}", file=sys.stderr)
        return 1
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    admin = conn.execute("SELECT id, username FROM accounts WHERE role='admin' LIMIT 1").fetchone()
    if admin:
        print(f"Compte administrateur deja présent: {admin['username']} (id={admin['id']})")
        conn.close()
        return 0
    username = input("Identifiant du premier administrateur Zéphyr: ").strip()
    if not username:
        print("Identifiant requis.", file=sys.stderr)
        return 1
    password = input("Mot de passe (12 caractères minimum): ").strip()
    if len(password) < 12:
        print("Mot de passe trop court (12 caractères minimum).", file=sys.stderr)
        return 1
    conn.execute(
        "INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,active,panel_until,created_at) VALUES(?,?,'admin',0,0,1,NULL,?)",
        (username, password_hash(password), iso()))
    conn.commit()
    row = conn.execute("SELECT id, username FROM accounts WHERE username=?", (username,)).fetchone()
    print(f"Compte administrateur créé: {row['username']} (id={row['id']})")
    conn.close()
    return 0

if __name__ == "__main__":
    sys.exit(main())
