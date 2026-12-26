#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""API Zephyr lot 2. Pas de configuration VPN synthetique : X-Net est la source d'acces.

Le service n'est exploitable en production qu'avec PANEL_URL, PANEL_ADMIN_USER,
PANEL_ADMIN_PASSWORD, INBOUND_ID et PUBLIC_HOST configurés. Toutes les erreurs
X-Net échouent en fermeture et les secrets ne sont jamais consignés.
"""
from __future__ import annotations

# -*- coding: utf-8 -*-
import hashlib
import hmac
import base64
import json
import os
import re
import secrets
import sqlite3
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
from datetime import datetime, timedelta, timezone
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any

ENV = os.environ.get
DB_PATH = ENV("DB_PATH", "/var/lib/zephyr-api/zephyr.db")
LISTEN_HOST = ENV("LISTEN_HOST", "127.0.0.1")
LISTEN_PORT = int(ENV("LISTEN_PORT", "8190"))
PANEL_URL = ENV("PANEL_URL", "").rstrip("/")
PANEL_ADMIN_USER = ENV("PANEL_ADMIN_USER", "")
PANEL_ADMIN_PASSWORD = ENV("PANEL_ADMIN_PASSWORD", "")
INBOUND_ID = ENV("INBOUND_ID", "")
PUBLIC_HOST = ENV("PUBLIC_HOST", "")
PANEL_AUTH_PATH = ENV("PANEL_AUTH_PATH", "/auth/login").rstrip("/")
PUBLIC_PORT = int(ENV("PUBLIC_PORT", "443"))
WS_PATH = ENV("WS_PATH", "/vless")
# Super-administrateur principal Zéphyr : seul compte pouvant voir tous les
# comptes et les statistiques globales. Les autres administrateurs restent
# limités à leurs propres clients, comme les revendeurs.
OWNER_USERNAME = ENV("ZEPHYR_OWNER", "spectre")
LOCK = threading.RLock()
MAX_BODY = 64 * 1024
KEY_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
GIB = 1024**3
NPV_CREATOR_API_KEY = ENV("NPV_CREATOR_API_KEY", "").strip()
NPV_CREATOR_API_URL = "https://api.npvtunnel.com/v1/seal"
NPV_CREATOR_TIMEOUT = int(ENV("NPV_CREATOR_TIMEOUT", "20"))
XNET_REQUEST_TIMEOUT = int(ENV("XNET_REQUEST_TIMEOUT", "5"))
_XNET_CACHE: dict[str, tuple[float, Any]] = {}
_XNET_CACHE_LOCK = threading.Lock()


def _xnet_cached(key: str, ttl: float, fetch):
    """Retourne une valeur en cache si elle n'est pas expirée, sinon appelle fetch."""
    with _XNET_CACHE_LOCK:
        entry = _XNET_CACHE.get(key)
        if entry is not None and entry[0] > now().timestamp():
            return entry[1]
    value = fetch()
    with _XNET_CACHE_LOCK:
        _XNET_CACHE[key] = (now().timestamp() + ttl, value)
    return value


def _xnet_invalidate(key: str) -> None:
    with _XNET_CACHE_LOCK:
        _XNET_CACHE.pop(key, None)


def _xnet_invalidate_prefix(prefix: str) -> None:
    with _XNET_CACHE_LOCK:
        for k in list(_XNET_CACHE.keys()):
            if k.startswith(prefix):
                _XNET_CACHE.pop(k, None)




class ApiError(Exception):
    def __init__(self, status: int, code: str, message: str):
        super().__init__(message)
        self.status, self.code, self.message = status, code, message


def now() -> datetime:
    return datetime.now(timezone.utc)


def iso(value: datetime | None) -> str | None:
    return value.astimezone(timezone.utc).replace(microsecond=0).isoformat().replace("+00:00", "Z") if value else None


def parse_time(value: str | None) -> datetime | None:
    if not value:
        return None
    try:
        result = datetime.fromisoformat(value.replace("Z", "+00:00"))
        return result.replace(tzinfo=timezone.utc) if result.tzinfo is None else result.astimezone(timezone.utc)
    except (TypeError, ValueError):
        return None


def normalize_key(value: Any) -> str:
    return "".join(c for c in str(value or "").upper() if c.isalnum())


def valid_device(value: Any) -> str:
    value = str(value or "").upper().strip()
    return value if re.fullmatch(r"ZP-[A-Z2-9]{6}", value) else ""


def key_hash(value: str) -> str:
    return hashlib.sha256(normalize_key(value).encode("ascii", "ignore")).hexdigest()


def password_hash(password: str, salt: bytes | None = None) -> str:
    salt = salt or secrets.token_bytes(16)
    digest = hashlib.pbkdf2_hmac("sha256", password.encode(), salt, 310_000)
    return f"pbkdf2_sha256${salt.hex()}${digest.hex()}"


def password_matches(password: str, encoded: str) -> bool:
    try:
        if encoded.startswith("legacy_sha256$"):
            expected = encoded.split("$", 1)[1]
            pepper = ENV("PASSWORD_PEPPER", "change-me-in-production")
            return hmac.compare_digest(hashlib.sha256((pepper + password).encode()).hexdigest(), expected)
        kind, salt, expected = encoded.split("$", 2)
        if kind != "pbkdf2_sha256":
            return False
        actual = password_hash(password, bytes.fromhex(salt)).split("$", 2)[2]
        return hmac.compare_digest(actual, expected)
    except (ValueError, TypeError):
        return False


def db_connect() -> sqlite3.Connection:
    parent = os.path.dirname(DB_PATH)
    if parent:
        os.makedirs(parent, mode=0o750, exist_ok=True)
    conn = sqlite3.connect(DB_PATH, timeout=20, check_same_thread=False)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys=ON")
    conn.execute("PRAGMA busy_timeout=20000")
    return conn


DB = db_connect()


def _table_columns(table: str) -> set[str]:
    return {str(row["name"]) for row in DB.execute(f"PRAGMA table_info({table})").fetchall()}


def _repair_broken_account_refs() -> None:
    """Reconstruit les tables enfants dont la clé étrangère pointe vers une
    table accounts disparue (accounts_old_roles) après la migration des rôles.
    Idempotent : ne fait rien quand toutes les références sont saines."""
    tables = {str(row["name"]) for row in DB.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()}
    broken: list[str] = []
    for table in sorted(tables):
        try:
            fks = DB.execute(f"PRAGMA foreign_key_list({table})").fetchall()
        except sqlite3.Error:
            continue
        if any(str(fk["table"]) == "accounts_old_roles" for fk in fks):
            broken.append(table)
    # Ancien schéma plans : quota_bytes>0 interdit l'illimité (quota 0).
    plans_row = DB.execute("SELECT sql FROM sqlite_master WHERE type='table' AND name='plans'").fetchone()
    plans_sql = str(plans_row["sql"]) if plans_row and plans_row["sql"] else ""
    if "quota_bytes>0" in plans_sql.replace(" ", "") and "plans" not in broken:
        broken.append("plans")
    if not broken or "accounts_old_roles" in tables:
        return
    DB.execute("PRAGMA foreign_keys=OFF")
    DB.execute("PRAGMA legacy_alter_table=ON")
    try:
        for table in broken:
            row = DB.execute("SELECT sql FROM sqlite_master WHERE type='table' AND name=?", (table,)).fetchone()
            if not row or not row["sql"]:
                continue
            create_sql = str(row["sql"]).replace('"accounts_old_roles"', "accounts").replace("accounts_old_roles", "accounts")
            # L'ancien schéma interdisait quota_bytes=0 (illimité) : on
            # aligne la contrainte sur le schéma courant lors de la reconstruction.
            create_sql = create_sql.replace("CHECK(quota_bytes>0)", "CHECK(quota_bytes>=0)")
            tmp = f"_repair_{table}"
            DB.execute(f"DROP TABLE IF EXISTS {tmp}")
            DB.execute(create_sql.replace(f'"{table}"', f'"{tmp}"', 1).replace(f" {table}(", f' "{tmp}"(', 1))
            cols = [str(r["name"]) for r in DB.execute(f"PRAGMA table_info({table})").fetchall()]
            new_cols = [str(r["name"]) for r in DB.execute(f"PRAGMA table_info({tmp})").fetchall()]
            common = [c for c in cols if c in new_cols]
            if common:
                DB.execute(f"INSERT INTO {tmp}({','.join(common)}) SELECT {','.join(common)} FROM {table}")
            DB.execute(f"DROP TABLE {table}")
            DB.execute(f"ALTER TABLE {tmp} RENAME TO {table}")
    finally:
        DB.execute("PRAGMA legacy_alter_table=OFF")
        DB.execute("PRAGMA foreign_keys=ON")


def migrate() -> None:
    with LOCK:
        DB.execute("PRAGMA journal_mode=WAL")
        tables = {str(row["name"]) for row in DB.execute("SELECT name FROM sqlite_master WHERE type='table'").fetchall()}
        legacy = ("accounts" in tables and "stock_gb" in _table_columns("accounts") and "stock_bytes" not in _table_columns("accounts")) or \
                 ("plans" in tables and "quota_gb" in _table_columns("plans") and "xnet_client_id" not in _table_columns("plans"))
        renamed: dict[str, str] = {}
        if legacy:
            DB.execute("PRAGMA foreign_keys=OFF")
            for table in ("accounts", "devices", "plans", "audit"):
                if table in tables:
                    old_name = "legacy_lot1_" + table
                    if old_name not in tables:
                        DB.execute(f"ALTER TABLE {table} RENAME TO {old_name}")
                        renamed[table] = old_name
        DB.executescript("""
        CREATE TABLE IF NOT EXISTS schema_migrations(version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS accounts(
          id INTEGER PRIMARY KEY, username TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL,
          role TEXT NOT NULL CHECK(role IN ('superadmin','admin','reseller')), stock_bytes INTEGER NOT NULL DEFAULT 0 CHECK(stock_bytes>=0),
          received_bytes INTEGER NOT NULL DEFAULT 0 CHECK(received_bytes>=0), active INTEGER NOT NULL DEFAULT 1,
          panel_until TEXT, created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS devices(
          id INTEGER PRIMARY KEY, code TEXT UNIQUE NOT NULL, customer_name TEXT NOT NULL DEFAULT '',
          created_at TEXT NOT NULL, last_seen TEXT);
        CREATE TABLE IF NOT EXISTS plans(
          id INTEGER PRIMARY KEY, owner_account INTEGER NOT NULL REFERENCES accounts(id),
          device_id INTEGER NOT NULL REFERENCES devices(id), customer_name TEXT NOT NULL,
          plan_name TEXT NOT NULL, network TEXT NOT NULL DEFAULT '', quota_bytes INTEGER NOT NULL CHECK(quota_bytes>=0),
          used_bytes INTEGER NOT NULL DEFAULT 0 CHECK(used_bytes>=0), duration_days INTEGER NOT NULL DEFAULT 30 CHECK(duration_days>0),
          starts_at TEXT, expires_at TEXT, status TEXT NOT NULL DEFAULT 'available', paid INTEGER NOT NULL DEFAULT 1,
          activation_key_hash TEXT UNIQUE NOT NULL, activation_key_tail TEXT NOT NULL,
          xnet_client_id TEXT UNIQUE, inbound_id TEXT, bound_device_id INTEGER REFERENCES devices(id),
          deleted_at TEXT, migration_note TEXT, created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS tickets(
          token_hash TEXT PRIMARY KEY, device_id INTEGER NOT NULL REFERENCES devices(id),
          selected_plan_id INTEGER NOT NULL REFERENCES plans(id), expires_at TEXT NOT NULL, created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS audit(
          id INTEGER PRIMARY KEY, actor TEXT NOT NULL, action TEXT NOT NULL, target TEXT NOT NULL,
          result TEXT NOT NULL, detail TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS iphone_requests(
          account_id INTEGER NOT NULL REFERENCES accounts(id), idempotency_key TEXT NOT NULL,
          request_hash TEXT NOT NULL, status TEXT NOT NULL CHECK(status IN ('pending','completed','failed')),
          response_json TEXT, error_status INTEGER, error_code TEXT, error_message TEXT,
          created_at TEXT NOT NULL, updated_at TEXT NOT NULL,
          PRIMARY KEY(account_id,idempotency_key));
        CREATE TABLE IF NOT EXISTS user_events(
          id INTEGER PRIMARY KEY, device_id INTEGER NOT NULL REFERENCES devices(id), level TEXT NOT NULL,
          title TEXT NOT NULL, message TEXT NOT NULL, metadata TEXT NOT NULL DEFAULT '{}', created_at TEXT NOT NULL);
        CREATE INDEX IF NOT EXISTS plans_device_idx ON plans(device_id, id);
        CREATE INDEX IF NOT EXISTS plans_owner_idx ON plans(owner_account, id);
        CREATE INDEX IF NOT EXISTS tickets_device_idx ON tickets(device_id);
        CREATE INDEX IF NOT EXISTS events_device_idx ON user_events(device_id, id DESC);
        """)
        # Rôles Zéphyr : superadmin (principal), admin (ses revendeurs et leurs
        # clients), reseller. L'ancien schéma ne connaissait que admin/reseller :
        # on convertit l'admin principal en superadmin sans perdre les comptes.
        accounts_sql = ""
        sql_row = DB.execute("SELECT sql FROM sqlite_master WHERE type='table' AND name='accounts'").fetchone()
        if sql_row and sql_row["sql"]:
            accounts_sql = str(sql_row["sql"])
        needs_role_migration = bool(accounts_sql) and "'superadmin'" not in accounts_sql
        if needs_role_migration:
            DB.execute("PRAGMA foreign_keys=OFF")
            DB.execute("PRAGMA legacy_alter_table=ON")
            try:
                DB.execute("ALTER TABLE accounts RENAME TO accounts_old_roles")
                DB.execute("""CREATE TABLE accounts(
                  id INTEGER PRIMARY KEY, username TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL,
                  role TEXT NOT NULL CHECK(role IN ('superadmin','admin','reseller')), stock_bytes INTEGER NOT NULL DEFAULT 0 CHECK(stock_bytes>=0),
                  received_bytes INTEGER NOT NULL DEFAULT 0 CHECK(received_bytes>=0), active INTEGER NOT NULL DEFAULT 1,
                  panel_until TEXT, created_at TEXT NOT NULL)""")
                cols = _table_columns("accounts_old_roles")
                common = [c for c in ("id", "username", "password_hash", "stock_bytes", "received_bytes", "active", "panel_until", "created_at") if c in cols]
                DB.execute(f"INSERT INTO accounts({','.join(common)},role) SELECT {','.join(common)}, CASE WHEN username=? AND role='admin' THEN 'superadmin' ELSE role END FROM accounts_old_roles", (OWNER_USERNAME,))
                DB.execute("DROP TABLE accounts_old_roles")
                # Colonnes ajoutées plus bas (au cas où l'ancien tableau les avait déjà).
                for column, declaration in {"stock_bytes": "INTEGER NOT NULL DEFAULT 0", "received_bytes": "INTEGER NOT NULL DEFAULT 0", "active": "INTEGER NOT NULL DEFAULT 1", "panel_until": "TEXT"}.items():
                    if column not in _table_columns("accounts"):
                        DB.execute(f"ALTER TABLE accounts ADD COLUMN {column} {declaration}")
            finally:
                DB.execute("PRAGMA legacy_alter_table=OFF")
                DB.execute("PRAGMA foreign_keys=ON")
        # Réparation des bases déjà migrées : le renommage historique a pu
        # laisser des clés étrangères pointant vers l'ancienne table
        # accounts_old_roles (supprimée). On reconstruit les tables enfants
        # concernées avec leurs références actuelles, sans perdre les lignes.
        _repair_broken_account_refs()
        DB.execute("INSERT OR IGNORE INTO schema_migrations(version,applied_at) VALUES(5,?)", (iso(now()),))
        # Ajouts non destructifs pour les bases Lot 2 plus anciennes, sans réinitialiser les données.
        for table, additions in {
            "accounts": {"stock_bytes": "INTEGER NOT NULL DEFAULT 0", "received_bytes": "INTEGER NOT NULL DEFAULT 0", "active": "INTEGER NOT NULL DEFAULT 1", "panel_until": "TEXT", "parent_admin_id": "INTEGER REFERENCES accounts(id)", "panel_id": "TEXT", "panel_status": "TEXT NOT NULL DEFAULT ''", "display_name": "TEXT NOT NULL DEFAULT ''", "whatsapp": "TEXT NOT NULL DEFAULT ''"},
            "devices": {"customer_name": "TEXT NOT NULL DEFAULT ''", "last_seen": "TEXT"},
            "plans": {"used_bytes": "INTEGER NOT NULL DEFAULT 0", "duration_days": "INTEGER NOT NULL DEFAULT 30", "starts_at": "TEXT", "expires_at": "TEXT", "status": "TEXT NOT NULL DEFAULT 'legacy_unverified'", "paid": "INTEGER NOT NULL DEFAULT 1", "activation_key_hash": "TEXT", "activation_key_tail": "TEXT NOT NULL DEFAULT ''", "activation_key_enc": "TEXT", "xnet_client_id": "TEXT", "inbound_id": "TEXT", "bound_device_id": "INTEGER", "deleted_at": "TEXT", "migration_note": "TEXT", "platform": "TEXT NOT NULL DEFAULT 'android'", "panel_username": "TEXT NOT NULL DEFAULT ''", "created_by": "TEXT NOT NULL DEFAULT ''", "is_trial": "INTEGER NOT NULL DEFAULT 0"},
        }.items():
            columns = _table_columns(table)
            for column, declaration in additions.items():
                if column not in columns:
                    DB.execute(f"ALTER TABLE {table} ADD COLUMN {column} {declaration}")
        if legacy:
            legacy_accounts = renamed.get("accounts")
            if legacy_accounts:
                for row in DB.execute(f"SELECT * FROM {legacy_accounts}").fetchall():
                    values = dict(row)
                    stock = max(0, int(round(float(values.get("stock_gb") or 0) * GIB)))
                    raw_hash = str(values.get("password_hash") or "")
                    saved_hash = "legacy_sha256$" + raw_hash if re.fullmatch(r"[0-9a-fA-F]{64}", raw_hash) else raw_hash
                    DB.execute("INSERT INTO accounts(id,username,password_hash,role,stock_bytes,received_bytes,active,panel_until,created_at) VALUES(?,?,?,?,?,?,?,?,?)",
                               (values["id"], values["username"], saved_hash, values.get("role") if values.get("role") in ("superadmin", "admin", "reseller") else "reseller", stock, 0, 1, values.get("panel_until"), values.get("created_at") or iso(now())))
            legacy_devices = renamed.get("devices")
            if legacy_devices:
                for row in DB.execute(f"SELECT * FROM {legacy_devices}").fetchall():
                    values = dict(row)
                    DB.execute("INSERT INTO devices(id,code,customer_name,created_at,last_seen) VALUES(?,?,?,?,?)",
                               (values["id"], values["code"], values.get("customer_name") or "", values.get("created_at") or iso(now()), values.get("last_seen")))
            legacy_plans = renamed.get("plans")
            if legacy_plans:
                for row in DB.execute(f"SELECT * FROM {legacy_plans}").fetchall():
                    values = dict(row)
                    quota = max(1, int(round(float(values.get("quota_gb") or 0) * GIB)))
                    used = max(0, int(round(float(values.get("used_gb") or 0) * GIB)))
                    starts = values.get("starts_at")
                    expires = values.get("expires_at")
                    start_dt, expiry_dt = parse_time(starts), parse_time(expires)
                    duration = max(1, (expiry_dt - start_dt).days) if start_dt and expiry_dt else 30
                    old_status = str(values.get("status") or "active")
                    if values.get("deleted_at") or old_status in ("deleted", "revoked"):
                        status = "revoked"
                    elif old_status == "suspended":
                        status = "suspended"
                    elif expires and expiry_dt and expiry_dt <= now():
                        status = "expired"
                    elif used >= quota:
                        status = "quotaExhausted"
                    else:
                        status = "legacy_unverified"
                    DB.execute("INSERT INTO plans(id,owner_account,device_id,customer_name,plan_name,network,quota_bytes,used_bytes,duration_days,starts_at,expires_at,status,paid,activation_key_hash,activation_key_tail,xnet_client_id,inbound_id,bound_device_id,deleted_at,migration_note,created_at) VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
                               (values["id"], values["owner_account"], values["device_id"], values.get("customer_name") or "", values.get("plan_name") or "Forfait historique", values.get("network") or "", quota, used, duration, starts, expires, status, int(values.get("paid", 1)), values.get("activation_key_hash") or ("legacy-missing-" + str(values["id"])), values.get("activation_key_tail") or "", None, None, None, values.get("deleted_at"), "Client X-Net non vérifié; aucune activation autorisée", values.get("created_at") or iso(now())))
                    DB.execute("UPDATE devices SET customer_name=CASE WHEN customer_name='' THEN ? ELSE customer_name END WHERE id=?", (values.get("customer_name") or "", values["device_id"]))
            legacy_audit = renamed.get("audit")
            if legacy_audit:
                for row in DB.execute(f"SELECT * FROM {legacy_audit}").fetchall():
                    values = dict(row)
                    DB.execute("INSERT INTO audit(id,actor,action,target,result,detail,created_at) VALUES(?,?,?,?,?,?,?)",
                               (values.get("id"), values.get("actor") or "legacy", values.get("action") or "legacy", values.get("target") or "", "migrated", values.get("detail") or "", values.get("created_at") or iso(now())))
            DB.execute("PRAGMA foreign_keys=ON")
        DB.execute("INSERT OR IGNORE INTO schema_migrations(version,applied_at) VALUES(1,?)", (iso(now()),))
        DB.execute("INSERT OR IGNORE INTO schema_migrations(version,applied_at) VALUES(2,?)", (iso(now()),))
                # Tables complémentaires Lot 2 (activation attempts uniquement).
        DB.execute("CREATE TABLE IF NOT EXISTS activation_attempts(id INTEGER PRIMARY KEY, device_code TEXT NOT NULL, failed_at TEXT NOT NULL, UNIQUE(device_code))")
        DB.execute("INSERT OR IGNORE INTO schema_migrations(version,applied_at) VALUES(3,?)", (iso(now()),))
        DB.execute("INSERT OR IGNORE INTO schema_migrations(version,applied_at) VALUES(4,?)", (iso(now()),))
# PANEL_ADMIN_* sont exclusivement les identifiants de l'API du panel VPN.
        # Ils ne doivent jamais créer implicitement un compte de connexion Zéphyr.
        DB.commit()


migrate()


def _is_boss(account: sqlite3.Row) -> bool:
    """Vrai uniquement pour le super-administrateur principal Zéphyr."""
    return account["role"] == "superadmin" or (account["role"] == "admin" and account["username"] == OWNER_USERNAME)


def _role_label(role: str) -> str:
    return {"superadmin": "Super administrateur", "admin": "Administrateur", "reseller": "Revendeur"}.get(role, role)


def _public_account_row(account_id: int) -> dict | None:
    row = DB.execute(
        "SELECT id,username,role,stock_bytes stockBytes,received_bytes receivedBytes,active,parent_admin_id parentAdminId,panel_id panelId,panel_status panelStatus,created_at createdAt FROM accounts WHERE id=?",
        (account_id,),
    ).fetchone()
    if row is None:
        return None
    item = dict(row)
    item["roleLabel"] = _role_label(item["role"])
    item["usedBytes"] = max(0, int(item["receivedBytes"] or 0) - int(item["stockBytes"] or 0)) if item["role"] == "reseller" else 0
    item["clientsCreated"] = DB.execute("SELECT COUNT(*) n FROM plans WHERE owner_account=? AND deleted_at IS NULL", (item["id"],)).fetchone()["n"]
    item["active"] = bool(item["active"])
    return item


def _panel_role(role_text: str) -> str:
    """Traduit le rôle renvoyé par le panel en rôle Zéphyr."""
    role = str(role_text or "").strip().lower()
    if "reseller" in role or "agent" in role:
        return "reseller"
    if "super" in role:
        return "admin"
    if "admin" in role:
        return "admin"
    return ""


def _panel_role_for_user(role_text: str, username: str) -> str:
    role = _panel_role(role_text)
    if role == "admin" and str(username).strip() == OWNER_USERNAME and "super" in str(role_text or "").lower():
        return "superadmin"
    return role


# Packs Orange Cameroun repris des affiches officielles (nom, Go, jours, prix FCFA).
# Go = 0 signifie illimité sur la durée indiquée.
PACKS = [
    {"id": "giga-5-10", "name": "5 Go · 10 jours", "gigabytes": 5, "days": 10, "priceFcfa": 500, "kind": "giga"},
    {"id": "giga-10-20", "name": "10 Go · 20 jours", "gigabytes": 10, "days": 20, "priceFcfa": 1000, "kind": "giga"},
    {"id": "giga-20-30", "name": "20 Go · 30 jours", "gigabytes": 20, "days": 30, "priceFcfa": 1500, "kind": "giga"},
    {"id": "giga-25-30", "name": "25 Go · 30 jours", "gigabytes": 25, "days": 30, "priceFcfa": 2000, "kind": "giga"},
    {"id": "giga-35-30", "name": "35 Go · 30 jours", "gigabytes": 35, "days": 30, "priceFcfa": 2500, "kind": "giga"},
    {"id": "giga-50-30", "name": "50 Go · 30 jours", "gigabytes": 50, "days": 30, "priceFcfa": 3500, "kind": "giga"},
    {"id": "giga-55-30", "name": "55 Go · 30 jours", "gigabytes": 55, "days": 30, "priceFcfa": 4000, "kind": "giga"},
    {"id": "giga-75-30", "name": "75 Go · 30 jours", "gigabytes": 75, "days": 30, "priceFcfa": 5000, "kind": "giga"},
    {"id": "giga-90-30", "name": "90 Go · 30 jours", "gigabytes": 90, "days": 30, "priceFcfa": 6500, "kind": "giga"},
    {"id": "illimite-7", "name": "Illimité · 1 semaine", "gigabytes": 0, "days": 7, "priceFcfa": 2000, "kind": "illimite"},
    {"id": "illimite-14", "name": "Illimité · 2 semaines", "gigabytes": 0, "days": 14, "priceFcfa": 4000, "kind": "illimite"},
    {"id": "illimite-30", "name": "Illimité · 1 mois", "gigabytes": 0, "days": 30, "priceFcfa": 7000, "kind": "illimite"},
]
RESELLER_PACKS = [
    {"id": "panel-150", "name": "Panel 150 Go", "gigabytes": 150, "priceFcfa": 5000},
    {"id": "panel-250", "name": "Panel 250 Go", "gigabytes": 250, "priceFcfa": 8000},
    {"id": "panel-350", "name": "Panel 350 Go", "gigabytes": 350, "priceFcfa": 11000},
    {"id": "panel-500", "name": "Panel 500 Go", "gigabytes": 500, "priceFcfa": 15000},
    {"id": "panel-750", "name": "Panel 750 Go", "gigabytes": 750, "priceFcfa": 21000},
    {"id": "panel-1024", "name": "Panel 1 To", "gigabytes": 1024, "priceFcfa": 28000},
]


def _owned_reseller_ids(account: sqlite3.Row) -> set[int] | None:
    """Revendeurs gérés par cet admin (None = tous, pour le superadmin)."""
    if _is_boss(account):
        return None
    if account["role"] == "admin":
        rows = DB.execute("SELECT id FROM accounts WHERE role='reseller' AND parent_admin_id=?", (account["id"],)).fetchall()
        return {int(r["id"]) for r in rows}
    return set()


def _can_manage_plan(account: sqlite3.Row, plan: sqlite3.Row) -> bool:
    if _is_boss(account):
        return True
    if int(plan["owner_account"]) == int(account["id"]):
        return True
    if account["role"] == "admin":
        ids = _owned_reseller_ids(account)
        return ids is not None and int(plan["owner_account"]) in ids
    return False


def _require_boss(headers: Any) -> sqlite3.Row:
    account = _account_from_token(headers, "admin")
    if not _is_boss(account):
        raise ApiError(403, "forbidden", "Réservé au super-administrateur principal.")
    return account


def audit(actor: str, action: str, target: str, result: str = "ok", detail: str = "") -> None:
    DB.execute("INSERT INTO audit(actor,action,target,result,detail,created_at) VALUES(?,?,?,?,?,?)",
               (actor[:120], action[:80], target[:180], result[:32], detail[:500], iso(now())))


def record_event(device_id: int, level: str, title: str, message: str, metadata: dict | None = None) -> None:
    DB.execute("INSERT INTO user_events(device_id,level,title,message,metadata,created_at) VALUES(?,?,?,?,?,?)",
               (device_id, level, title[:120], message[:500], json.dumps(metadata or {}, ensure_ascii=False)[:2000], iso(now())))


class XnetUnavailable(Exception):
    pass


class XnetAdapter:
    """Adaptateur strict vers les routes du bundle X-Net fourni."""
    def __init__(self, base_url: str = PANEL_URL, username: str = PANEL_ADMIN_USER,
                 password: str = PANEL_ADMIN_PASSWORD, inbound_id: str = INBOUND_ID):
        self.base_url, self.username, self.password, self.inbound_id = base_url.rstrip("/"), username, password, inbound_id
        self._token: str | None = None
        self._token_lock = threading.Lock()

    @property
    def configured(self) -> bool:
        return bool(self.base_url and self.username and self.password and self.inbound_id and PUBLIC_HOST)

    @property
    def configured_for_auth(self) -> bool:
        return bool(self.base_url and self.username and self.password)
    def _request(self, method: str, path: str, data: dict | None = None, retry: bool = True, external_token: str | None = None) -> Any:
        if not self.configured and path not in ("/auth/login", "/me"):
            raise XnetUnavailable("La liaison au panneau VPN n’est pas configurée.")
        if external_token is not None:
            token = external_token
        elif path == "/auth/login":
            token = None
        else:
            token = self._login()
        headers = {"Accept": "application/json", "Content-Type": "application/json"}
        if token:
            headers["Authorization"] = "Bearer " + token
        body = json.dumps(data, separators=(",", ":")).encode() if data is not None else None
        request = urllib.request.Request(self.base_url + path, data=body, headers=headers, method=method)
        try:
            with urllib.request.urlopen(request, timeout=XNET_REQUEST_TIMEOUT) as response:
                raw = response.read(2 * 1024 * 1024)
                return json.loads(raw) if raw else None
        except urllib.error.HTTPError as error:
            if error.code == 401 and retry and path != "/auth/login":
                with self._token_lock:
                    self._token = None
                return self._request(method, path, data, retry=False)
            raise XnetUnavailable(f"Le panneau VPN a refusé l’opération (HTTP {error.code}).") from None
        except (urllib.error.URLError, TimeoutError, OSError, json.JSONDecodeError):
            raise XnetUnavailable("Le panneau VPN est injoignable ou sa réponse est invalide.") from None

    def _login(self) -> str:
        with self._token_lock:
            if self._token:
                return self._token
            response = self._request("POST", "/auth/login", {"username": self.username, "password": self.password}, retry=False)
            token = response.get("token") if isinstance(response, dict) else None
            if not token:
                raise XnetUnavailable("Le panneau VPN n’a pas fourni de session valide.")
            self._token = str(token)
            return self._token

    def _inbounds(self) -> list[dict]:
        result = self._request("GET", "/inbounds")
        if not isinstance(result, list):
            raise XnetUnavailable("Le panneau VPN a retourné une liste de serveurs invalide.")
        return result

    def inbound(self) -> dict:
        for item in self._inbounds():
            if str(item.get("id")) == self.inbound_id:
                return item
        raise XnetUnavailable("Le serveur VPN configuré est introuvable dans le panneau.")

    def find_client(self, client_id: str | None = None, username: str | None = None) -> dict | None:
        inbound = self.inbound()
        for client in inbound.get("clients") or []:
            if (client_id and str(client.get("id")) == client_id) or (username and client.get("username") == username):
                return client
        return None

    @staticmethod
    def _client_is_disabled(client: dict) -> bool:
        status = str(client.get("status") or "").strip().lower()
        return status in {"disabled", "inactive", "off", "stopped"} or client.get("enabled") is False

    def create_client(self, username: str, quota_bytes: int) -> dict:
        inbound = self.inbound()
        protocol = str(inbound.get("protocol") or "VLESS").upper()
        if protocol not in {"VLESS", "VMESS", "TROJAN", "HYSTERIA2", "TUIC"}:
            raise XnetUnavailable("Le protocole du serveur configuré n’est pas pris en charge.")
        inbound_id = urllib.parse.quote(self.inbound_id, safe="")
        result = self._request("POST", f"/inbounds/{inbound_id}/clients", {
            "username": username, "status": "disabled", "trafficLimitBytes": quota_bytes,
            "autoDisableOnTrafficExhaust": True, "autoDisableOnExpiration": True,
            "deviceLimit": 1, "maxConnections": 1,
        })
        client_id = result.get("id") if isinstance(result, dict) else None
        client = self.find_client(str(client_id) if client_id else None, username)
        if not client or (not client.get("uuid") and protocol in {"VLESS", "VMESS"}):
            raise XnetUnavailable("X-Net n’a pas confirmé la création du client VPN.")

        # Le contrat X-Net indique qu'un client POST est actif par défaut.
        # Le champ status envoyé au POST n'est donc pas considéré comme une preuve.
        # Forcer la désactivation via PUT puis relire l'inbound avant de rendre le forfait disponible.
        if not self._client_is_disabled(client):
            try:
                client = self.update_client(str(client["id"]), status="disabled")
            except XnetUnavailable:
                try:
                    self.kick(str(client["id"]))
                    client = self.update_client(str(client["id"]), status="disabled")
                except XnetUnavailable:
                    try:
                        self.delete_client(str(client["id"]))
                    except XnetUnavailable:
                        pass
                    raise XnetUnavailable("X-Net n’a pas confirmé la désactivation du nouveau client; vente refusée.") from None
        if not self._client_is_disabled(client):
            try:
                self.delete_client(str(client["id"]))
            except XnetUnavailable:
                pass
            raise XnetUnavailable("Le nouveau client VPN est resté actif; vente refusée.")
        return client

    def update_client(self, client_id: str, **changes: Any) -> dict:
        client = self.find_client(client_id=client_id)
        if not client:
            raise XnetUnavailable("Le client VPN lié au forfait est introuvable.")
        payload = dict(client)
        payload.update(changes)
        self._request("PUT", f"/inbounds/{urllib.parse.quote(self.inbound_id, safe='')}/clients/{urllib.parse.quote(client_id, safe='')}", payload)
        verified = self.find_client(client_id=client_id)
        if not verified:
            raise XnetUnavailable("X-Net n’a pas confirmé la modification du client VPN.")
        if "status" in changes and str(verified.get("status") or "").lower() != str(changes["status"]).lower():
            raise XnetUnavailable("X-Net n’a pas confirmé le nouvel état du client VPN.")
        _xnet_invalidate(f"usage:{client_id}")
        _xnet_invalidate_prefix(f"config_link:{client_id}:")
        return verified

    def delete_client(self, client_id: str) -> None:
        self._request("DELETE", f"/inbounds/{urllib.parse.quote(self.inbound_id, safe='')}/clients/{urllib.parse.quote(client_id, safe='')}")

    def config_link(self, client_id: str, remark: str) -> str:
        def fetch():
            query = urllib.parse.urlencode({"host": PUBLIC_HOST, "remark": remark})
            result = self._request("GET", f"/inbounds/{urllib.parse.quote(self.inbound_id, safe='')}/clients/{urllib.parse.quote(client_id, safe='')}/link?{query}")
            link = result.get("conf") or result.get("link") if isinstance(result, dict) else None
            if not isinstance(link, str) or not link.lower().startswith(("vless://", "vmess://", "trojan://", "hysteria2://", "tuic://")):
                raise XnetUnavailable("X-Net n’a pas fourni une configuration client reconnue.")
            return _public_client_link(link)
        return _xnet_cached(f"config_link:{client_id}:{remark}", 300, fetch)


    def usage(self, client_id: str) -> dict:
        def fetch():
            client = self.find_client(client_id=client_id)
            if not client:
                raise XnetUnavailable("Le client VPN lié au forfait est introuvable.")
            used = client.get("trafficUsedBytes")
            if not isinstance(used, (int, float)):
                detail = self._request("GET", f"/traffic/singbox/clients/{urllib.parse.quote(client_id, safe='')}")
                record = detail.get("record") if isinstance(detail, dict) else None
                if isinstance(record, dict):
                    used = record.get("totalBytes")
                    if not isinstance(used, (int, float)):
                        up, down = record.get("uploadBytes", 0), record.get("downloadBytes", 0)
                        if isinstance(up, (int, float)) and isinstance(down, (int, float)):
                            used = up + down
            if not isinstance(used, (int, float)):
                raise XnetUnavailable("X-Net ne fournit pas de compteur de trafic vérifiable pour ce client.")
            response = self._request("GET", f"/traffic/singbox/clients/{urllib.parse.quote(client_id, safe='')}/devices")
            devices = response.get("devices", []) if isinstance(response, dict) else response
            if not isinstance(devices, list):
                raise XnetUnavailable("X-Net a retourné une liste d’appareils invalide.")
            sessions = sum(max(0, int(item.get("connections") or 0)) for item in devices if isinstance(item, dict))
            if sessions == 0:
                sessions = int(client.get("activeSessions") or client.get("onlineSessions") or 0)
            return {"usedBytes": max(0, int(used)), "activeSessions": sessions, "devices": devices}
        return _xnet_cached(f"usage:{client_id}", 30, fetch)

    def kick(self, client_id: str) -> None:
        result = self._request("POST", f"/traffic/singbox/clients/{urllib.parse.quote(client_id, safe='')}/kick")
        if isinstance(result, dict) and result.get("success") is False:
            raise XnetUnavailable("X-Net n’a pas confirmé la fermeture des sessions.")
        _xnet_invalidate(f"usage:{client_id}")
        _xnet_invalidate_prefix(f"config_link:{client_id}:")


def _public_client_link(link: str, public_host: str | None = None, public_port: int | None = None) -> str:
    """Présente le lien X-Panel au téléphone via TLS 443 (Caddy -> même inbound).

    X-Panel reste la source des clients, UUID et quotas : seul le transport
    livré au client change. X-Panel génère du WebSocket en clair sur le port
    interne de l'inbound ; sur les réseaux opérateurs, ce trafic clair vers
    un port inhabituel est ralenti ou coupé de façon aléatoire (WhatsApp,
    YouTube...). Caddy termine déjà le TLS 443 sur l'hôte public TLS (PUBLIC_TLS_HOST) et relaie
    /vless vers le même inbound sing-box : le téléphone se connecte donc en
    WSS classique sur 443, sans toucher à X-Panel ni à sing-box.
    Retour arrière : poser PUBLIC_LINK_TLS=0 dans l'environnement du serveur.
    """
    host = (public_host if public_host is not None else ENV("PUBLIC_TLS_HOST", PUBLIC_HOST) or PUBLIC_HOST).strip()
    port = public_port if public_port is not None else PUBLIC_PORT
    if ENV("PUBLIC_LINK_TLS", "1") == "0" or not host or not link.lower().startswith("vless://"):
        return link
    try:
        parsed = urllib.parse.urlparse(link)
        params = urllib.parse.parse_qsl(parsed.query, keep_blank_values=True)
        values = dict(params)
        if (values.get("type") or "tcp").lower() != "ws":
            return link
        if (values.get("security") or "").lower() == "tls":
            return link
        netloc = f"{parsed.username}@{host}:{port}" if parsed.username else f"{host}:{port}"
        if parsed.password:
            netloc = f"{parsed.username}:{parsed.password}@{host}:{port}"
        path = values.get("path") or WS_PATH
        query = urllib.parse.urlencode([
            ("encryption", "none"),
            ("security", "tls"),
            ("sni", host),
            ("type", "ws"),
            ("host", host),
            ("path", path),
        ])
        return urllib.parse.urlunparse((parsed.scheme, netloc, parsed.path, "", query, parsed.fragment))
    except Exception:
        return link


XNET: XnetAdapter = XnetAdapter()


def _verify_reseller_with_panel(username: str, password: str) -> dict | None:
    """Verifie les identifiants auprès du panel X-NET. Retourne les infos du compte si succès, sinon None."""
    if not XNET.configured_for_auth:
        return None
    auth_paths = [PANEL_AUTH_PATH] if PANEL_AUTH_PATH else []
    for extra in ("/auth/login", "/api/auth/login", "/login", "/api/login"):
        if extra not in auth_paths:
            auth_paths.append(extra)
    token = None
    role = None
    username_panel = None
    for path in auth_paths:
        try:
            response = XNET._request("POST", path, {"username": username, "password": password}, retry=False)
        except XnetUnavailable:
            continue
        if isinstance(response, dict) and response.get("token"):
            token = str(response["token"])
            role = str(response.get("role", "")).strip().lower()
            username_panel = str(response.get("username", username)).strip()
            break
    if not token:
        return None
    if "reseller" in role or "agent" in role:
        zrole = "reseller"
    elif "super" in role:
        zrole = "superadmin" if username_panel == OWNER_USERNAME else "admin"
    elif "admin" in role or "operator" in role or "support" in role:
        zrole = "admin"
    else:
        return None
    return {"id": None, "username": username_panel, "role": zrole}


def _key_encrypt(key: str) -> str:
    secret = ENV("KEY_ENCRYPTION_SECRET", "") or ENV("PASSWORD_PEPPER", "zephyr-local-key-v1")
    digest = hashlib.sha256(("zephyr-key:" + secret).encode()).digest()
    raw = key.encode("ascii")
    stream = bytearray()
    counter = 0
    while len(stream) < len(raw):
        stream.extend(hashlib.sha256(digest + counter.to_bytes(4, "big")).digest())
        counter += 1
    return base64.urlsafe_b64encode(bytes(a ^ b for a, b in zip(raw, stream))).decode("ascii").rstrip("=")


def _key_decrypt(encoded: str) -> str:
    if not encoded:
        return ""
    try:
        cipher = base64.urlsafe_b64decode(encoded + "=" * ((4 - len(encoded) % 4) % 4))
        secret = ENV("KEY_ENCRYPTION_SECRET", "") or ENV("PASSWORD_PEPPER", "zephyr-local-key-v1")
        digest = hashlib.sha256(("zephyr-key:" + secret).encode()).digest()
        stream = bytearray()
        counter = 0
        while len(stream) < len(cipher):
            stream.extend(hashlib.sha256(digest + counter.to_bytes(4, "big")).digest())
            counter += 1
        return bytes(a ^ b for a, b in zip(cipher, stream)).decode("ascii", "ignore")
    except Exception:
        return ""


def _account_from_token(headers: Any, role: str | None = None) -> sqlite3.Row:
    raw = str(headers.get("Authorization", ""))
    token = raw[7:] if raw.startswith("Bearer ") else ""
    digest = hashlib.sha256(token.encode()).hexdigest() if token else ""
    row = DB.execute("SELECT a.* FROM accounts a JOIN panel_sessions s ON s.account_id=a.id WHERE s.token_hash=? AND s.expires_at>? AND a.active=1",
                     (digest, iso(now()))).fetchone() if token else None
    if row is None:
        raise ApiError(401, "auth", "Connexion requise ou expirée.")
    if role and row["role"] != role and row["role"] not in ("admin", "superadmin"):
        raise ApiError(403, "forbidden", "Accès refusé pour ce rôle.")
    return row


def _ensure_panel_sessions() -> None:
    DB.execute("CREATE TABLE IF NOT EXISTS panel_sessions(token_hash TEXT PRIMARY KEY, account_id INTEGER NOT NULL REFERENCES accounts(id), expires_at TEXT NOT NULL, created_at TEXT NOT NULL)")
    DB.commit()


_ensure_panel_sessions()


def _new_ticket(device_id: int, plan_id: int) -> tuple[str, str]:
    token = secrets.token_urlsafe(40)
    expiry = now() + timedelta(days=30)
    DB.execute("INSERT INTO tickets(token_hash,device_id,selected_plan_id,expires_at,created_at) VALUES(?,?,?,?,?)",
               (hashlib.sha256(token.encode()).hexdigest(), device_id, plan_id, iso(expiry), iso(now())))
    return token, iso(expiry) or ""


def _ticket(headers: Any) -> sqlite3.Row:
    raw = str(headers.get("Authorization", ""))
    token = raw[7:] if raw.startswith("Bearer ") else ""
    if not token:
        raise ApiError(401, "session_required", "Session requise.")
    digest = hashlib.sha256(token.encode()).hexdigest()
    row = DB.execute("SELECT t.*,p.xnet_client_id,p.device_id plan_device,p.status plan_status,p.expires_at plan_expires,p.quota_bytes,p.used_bytes,p.activation_key_tail,p.plan_name,p.network,p.customer_name,d.code device_code FROM tickets t JOIN plans p ON p.id=t.selected_plan_id JOIN devices d ON d.id=t.device_id WHERE t.token_hash=? AND t.expires_at>? AND p.deleted_at IS NULL",
                     (digest, iso(now()))).fetchone()
    if row is None:
        raise ApiError(401, "session_revoked", "Session invalide ou révoquée.")
    if row["device_id"] != row["plan_device"]:
        raise ApiError(403, "deviceMismatch", "Cette session n’est pas liée à cet appareil.")
    return row


def _plan_state(row: sqlite3.Row, selected: bool = False, used_override: int | None = None) -> str:
    status = row["status"]
    used = int(used_override if used_override is not None else row["used_bytes"])
    expiry = parse_time(row["expires_at"])
    if status == "legacy_unverified":
        return "legacy_unverified"
    if status == "revoked" or row["deleted_at"]:
        return "revoked"
    if status == "suspended":
        return "suspended"
    if expiry and expiry <= now():
        return "expired"
    if int(row["quota_bytes"]) > 0 and used >= int(row["quota_bytes"]):
        return "quotaExhausted"
    return "active" if selected else ("available" if status == "available" else "selected")


def _public_plan(row: sqlite3.Row, selected: bool = False, used: int | None = None) -> dict:
    state = _plan_state(row, selected, used)
    quota = int(row["quota_bytes"])
    actual_used = int(used if used is not None else row["used_bytes"])
    full_key = _key_decrypt(row["activation_key_enc"]) if "activation_key_enc" in row.keys() else ""
    owner = DB.execute("SELECT username FROM accounts WHERE id=?", (row["owner_account"],)).fetchone()
    return {"id": row["id"], "subscriptionKey": str(row["id"]), "keyTail": "••••-" + row["activation_key_tail"],
            "activationKey": full_key or None, "keyCopyable": bool(full_key),
            "owner": owner["username"] if owner else "", "creator": (row["created_by"] if "created_by" in row.keys() and row["created_by"] else (owner["username"] if owner else "")),
            "panelUsername": row["panel_username"] if "panel_username" in row.keys() else "",
            "status": state, "customerName": row["customer_name"], "planName": row["plan_name"],
            "deviceCode": row["device_code"], "quotaBytes": quota, "usedBytes": min(actual_used, quota),
            "remainingBytes": max(0, quota - actual_used), "expiresAt": row["expires_at"],
            "network": row["network"], "createdAt": row["created_at"], "startsAt": row["starts_at"],
            "platform": row["platform"] if "platform" in row.keys() else "android",
            "isTrial": bool(row["is_trial"]) if "is_trial" in row.keys() else False}


def _plans_for_device(device_id: int, selected_id: int, live_usage: bool = False) -> list[dict]:
    rows = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.device_id=? AND p.deleted_at IS NULL ORDER BY p.id DESC", (device_id,)).fetchall()
    output = []
    for row in rows:
        used = None
        if live_usage and row["xnet_client_id"]:
            try:
                usage = XNET.usage(row["xnet_client_id"])
                used = usage["usedBytes"]
                DB.execute("UPDATE plans SET used_bytes=? WHERE id=?", (used, row["id"]))
            except XnetUnavailable:
                # Do not fabricate telemetry; API signals it as unavailable below.
                used = None
        output.append(_public_plan(row, int(row["id"]) == selected_id, used))
    DB.commit()
    return output


def _session_payload(ticket: str, ticket_expiry: str, device_id: int, selected_plan_id: int,
                     config: str | None = None, live_usage: bool = False) -> dict:
    device = DB.execute("SELECT * FROM devices WHERE id=?", (device_id,)).fetchone()
    plans = _plans_for_device(device_id, selected_plan_id, live_usage=live_usage)
    selected = next((p for p in plans if p["id"] == selected_plan_id), None)
    if selected is None:
        raise ApiError(404, "plan_not_found", "Forfait introuvable.")
    result = {"userId": device["code"], "sessionId": hashlib.sha256(ticket.encode()).hexdigest()[:24],
              "ticket": ticket, "ticketExpiresAt": ticket_expiry, "activeKey": str(selected_plan_id),
              "plans": plans, "customerName": device["customer_name"]}
    if config is not None:
        result["connectionProfile"] = config
    return result


def _current_usage(plan_id: int) -> dict:
    row = DB.execute("SELECT * FROM plans WHERE id=? AND deleted_at IS NULL", (plan_id,)).fetchone()
    if not row:
        raise ApiError(404, "not_found", "Forfait introuvable.")
    if not row["xnet_client_id"]:
        raise ApiError(409, "legacy_unverified", "Ce forfait historique n’a pas de client X-Net vérifié.")
    try:
        value = XNET.usage(row["xnet_client_id"])
        used = value["usedBytes"]
        DB.execute("UPDATE plans SET used_bytes=? WHERE id=?", (used, plan_id)); DB.commit()
    except XnetUnavailable:
        raise ApiError(503, "vpn_unavailable", "La consommation réelle est temporairement indisponible.") from None
    return {"usedBytes": used, "quotaBytes": int(row["quota_bytes"]),
            "remainingBytes": max(0, int(row["quota_bytes"]) - used),
            "activeSessions": value["activeSessions"], "devices": value["devices"],
            "sampledAt": iso(now()), "source": "xnet-singbox"}


def _new_key() -> str:
    raw = "".join(secrets.choice(KEY_ALPHABET) for _ in range(12))
    return "-".join(raw[i:i+4] for i in (0, 4, 8))


def _create_plan(account: sqlite3.Row, body: dict, *, audit_action: str = "create_plan") -> dict:
    device_code = valid_device(body.get("deviceCode"))
    customer_name = str(body.get("customerName", "")).strip()[:120]
    plan_name = str(body.get("planName", "")).strip()[:120]
    network = "Orange"
    platform = str(body.get("platform", "android")).strip().lower()
    if platform not in ("android", "iphone"):
        raise ApiError(400, "bad_request", "Plateforme invalide.")
    # Test gratuit : 250 ou 500 Mo pendant 24 h, une seule fois par téléphone.
    trial = body.get("trialMb") not in (None, "", 0)
    if trial:
        if str(body.get("trialMb")) not in ("250", "500"):
            raise ApiError(400, "bad_request", "Un test gratuit est de 250 ou 500 Mo.")
        mb = int(body["trialMb"])
        body = {**body, "packId": "", "gigabytes": mb / 1024, "days": 1}
        plan_name = f"Test {mb} Mo · 24 h"
    pack = next((p for p in PACKS if p["id"] == str(body.get("packId", ""))), None)
    if pack and not plan_name:
        plan_name = pack["name"]
    try:
        gigabytes = float(pack["gigabytes"]) if pack else float(body.get("gigabytes"))
        days = int(pack["days"]) if pack else int(body.get("days"))
    except (ValueError, TypeError):
        raise ApiError(400, "bad_request", "Go et durée sont invalides.") from None
    unlimited = gigabytes == 0
    if not device_code or not customer_name or gigabytes < 0 or gigabytes > 1000 or not 1 <= days <= 3650:
        raise ApiError(400, "bad_request", "Code appareil, nom, quota positif et durée valide obligatoires.")
    # C1 : le forfait illimité est interdit aux revendeurs et aux administrateurs
    # secondaires (ils consomment leur stock). Seul le principal peut en créer.
    if unlimited and not _is_boss(account):
        raise ApiError(403, "forbidden", "Les forfaits illimités sont réservés au principal.")
    quota = 0 if unlimited else int(gigabytes * GIB)
    # Seul le principal est hors quota. Les administrateurs secondaires
    # consomment leur propre stock, exactement comme les revendeurs.
    if not unlimited and not _is_boss(account) and int(account["stock_bytes"]) < quota:
        raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
    if not XNET.configured:
        raise ApiError(503, "vpn_unavailable", "Création refusée : la liaison au panneau VPN n’est pas configurée.")

    key = _new_key()
    xnet_username = "zp-" + secrets.token_hex(12)
    client: dict | None = None
    with LOCK:
        try:
            DB.execute("BEGIN IMMEDIATE")
            existing = DB.execute("SELECT * FROM devices WHERE code=?", (device_code,)).fetchone()
            # Les forfaits supprimés comptent aussi : supprimer ne redonne pas droit au test.
            if trial and existing and DB.execute("SELECT 1 FROM plans WHERE device_id=? AND is_trial=1", (existing["id"],)).fetchone():
                raise ApiError(409, "trial_used", "Ce téléphone a déjà eu son test gratuit.")
            if existing:
                device_id = int(existing["id"])
                DB.execute("UPDATE devices SET customer_name=? WHERE id=?", (customer_name, device_id))
            else:
                cur = DB.execute("INSERT INTO devices(code,customer_name,created_at) VALUES(?,?,?)", (device_code, customer_name, iso(now())))
                device_id = int(cur.lastrowid)
            # Le credential X-Net est créé désactivé : il ne peut être utilisé avant l’activation.
            client = XNET.create_client(xnet_username, quota)
            client_id = str(client["id"])
            if not plan_name:
                plan_name = f"Illimité · {days} jours" if unlimited else f"Pack {gigabytes:g} Go · {days} jours"
            cur = DB.execute("""INSERT INTO plans(owner_account,device_id,customer_name,plan_name,network,quota_bytes,duration_days,
              status,activation_key_hash,activation_key_tail,activation_key_enc,xnet_client_id,inbound_id,platform,panel_username,created_by,created_at)
              VALUES(?,?,?,?,?,?,?,'available',?,?,?,?,?,?,?,?,?)""",
              (account["id"], device_id, customer_name, plan_name, network, quota, days,
               key_hash(key), key.replace("-", "")[-4:], _key_encrypt(key), client_id, INBOUND_ID, platform, xnet_username, account["username"], iso(now())))
            plan_id = int(cur.lastrowid)
            if trial:
                DB.execute("UPDATE plans SET is_trial=1 WHERE id=?", (plan_id,))
            if not unlimited and not _is_boss(account):
                changed = DB.execute("UPDATE accounts SET stock_bytes=stock_bytes-? WHERE id=? AND stock_bytes>=?", (quota, account["id"], quota)).rowcount
                if changed != 1:
                    raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
            audit(account["username"], audit_action, f"plan:{plan_id}",
                  result="pending" if audit_action == "iphone_file_pending" else "ok",
                  detail=f"{'illimité' if unlimited else f'{gigabytes:g} Go'}; {days} jours; appareil {device_code}; plateforme {platform}")
            DB.commit()
        except ApiError:
            DB.rollback()
            if client:
                try: XNET.delete_client(str(client["id"]))
                except XnetUnavailable: pass
            raise
        except (sqlite3.Error, XnetUnavailable) as error:
            DB.rollback()
            if client:
                try: XNET.delete_client(str(client["id"]))
                except XnetUnavailable: pass
            if isinstance(error, XnetUnavailable):
                raise ApiError(503, "vpn_unavailable", str(error)) from None
            print(f"create_plan sqlite error: {type(error).__name__}: {error}", flush=True)
            raise ApiError(500, "server_error", "Création du forfait impossible; aucune vente confirmée.") from None
    row = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=?", (plan_id,)).fetchone()
    return {"ok": True, "plan": _public_plan(row), "activationKey": key}


def _new_device_code() -> str:
    for _ in range(32):
        code = "ZP-" + "".join(secrets.choice(KEY_ALPHABET) for _ in range(6))
        if DB.execute("SELECT 1 FROM devices WHERE code=?", (code,)).fetchone() is None:
            return code
    raise ApiError(503, "device_code_unavailable", "Impossible de créer un code appareil pour le moment.")


def _npv_seal(config_text: str, recipient_public_key: str, display_message: str) -> dict:
    if not NPV_CREATOR_API_KEY:
        raise ApiError(503, "creator_unavailable", "La création de fichier iPhone n’est pas configurée sur le serveur.")
    request_body = {
        "config": base64.urlsafe_b64encode(config_text.encode("utf-8")).decode("ascii").rstrip("="),
        "audience": "recipients",
        "recipientPublicKeys": [recipient_public_key],
        "lock": {"displayMessage": display_message},
    }
    request = urllib.request.Request(
        NPV_CREATOR_API_URL,
        data=json.dumps(request_body, ensure_ascii=False, separators=(",", ":")).encode("utf-8"),
        # User-Agent explicite obligatoire : le défaut Python (Python-urllib/x)
        # est bloqué par Cloudflare devant l'API Creator (erreur 1010, HTTP 403),
        # vérifié en réel sur le VPS le 2026-12-25.
        headers={"Authorization": "Bearer " + NPV_CREATOR_API_KEY, "Content-Type": "application/json", "Accept": "application/json", "User-Agent": "ZephyrAPI/2 (+https://zephyr.spectrezones.top)"},
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=NPV_CREATOR_TIMEOUT) as response:
            payload = json.loads(response.read(6 * 1024 * 1024))
    except urllib.error.HTTPError as error:
        if error.code == 429:
            raise ApiError(503, "creator_quota", "Le service de création iPhone a atteint sa limite. Réessayez plus tard.") from None
        if error.code in (401, 403):
            raise ApiError(503, "creator_auth", "La clé de création iPhone doit être vérifiée par l’administrateur.") from None
        raise ApiError(502, "creator_rejected", "Le service de création iPhone a refusé la demande.") from None
    except (urllib.error.URLError, TimeoutError, OSError, json.JSONDecodeError):
        raise ApiError(503, "creator_unavailable", "Le service de création iPhone est temporairement indisponible.") from None

    configs = payload.get("configs") if isinstance(payload, dict) else None
    if not isinstance(configs, list) or len(configs) != 1 or not isinstance(configs[0], dict):
        raise ApiError(502, "creator_invalid_response", "Le service de création iPhone a renvoyé une réponse invalide.")
    item = configs[0]
    encoded = item.get("file")
    version = item.get("wireVersion", payload.get("wireVersion"))
    if not isinstance(encoded, str) or not encoded or version != 6:
        raise ApiError(502, "creator_invalid_response", "Le service n’a pas renvoyé un fichier NPVS v6.")
    try:
        raw = base64.urlsafe_b64decode(encoded + "=" * ((4 - len(encoded) % 4) % 4))
    except (ValueError, TypeError):
        raise ApiError(502, "creator_invalid_response", "Le fichier NPVS renvoyé par le service est illisible.") from None
    if len(raw) < 5 or raw[:4] != b"NPVS" or raw[4] != 6 or len(raw) > 4 * 1024 * 1024:
        raise ApiError(502, "creator_invalid_response", "Le service n’a pas renvoyé un fichier NPVS v6 valide.")
    return {"npvsFile": encoded.rstrip("="), "wireVersion": 6, "fileSizeBytes": len(raw)}


def _compensate_iphone_plan(account: sqlite3.Row, plan_id: int, reason: str) -> None:
    row = DB.execute("SELECT * FROM plans WHERE id=?", (plan_id,)).fetchone()
    if row is None or row["deleted_at"]:
        return
    client_id = str(row["xnet_client_id"] or "")
    if client_id:
        try:
            XNET.kick(client_id)
            XNET.delete_client(client_id)
        except XnetUnavailable:
            try:
                XNET.update_client(client_id, status="disabled")
            except XnetUnavailable:
                # La création initiale vérifie déjà que ce client est désactivé.
                pass
    with LOCK:
        try:
            DB.execute("BEGIN IMMEDIATE")
            current = DB.execute("SELECT * FROM plans WHERE id=?", (plan_id,)).fetchone()
            if current is not None and not current["deleted_at"]:
                refund = max(0, int(current["quota_bytes"]) - int(current["used_bytes"]))
                if not _is_boss(account):
                    DB.execute("UPDATE accounts SET stock_bytes=stock_bytes+? WHERE id=?", (refund, account["id"]))
                DB.execute("UPDATE plans SET deleted_at=?,status='revoked' WHERE id=?", (iso(now()), plan_id))
                audit(account["username"], "iphone_file_failed", f"plan:{plan_id}", result="failed", detail=reason)
            DB.commit()
        except sqlite3.Error:
            DB.rollback()
            raise ApiError(500, "compensation_failed", "Échec du scellement; la vente nécessite une vérification administrative.") from None


def _create_iphone_file(account: sqlite3.Row, body: dict) -> dict:
    if not NPV_CREATOR_API_KEY:
        raise ApiError(503, "creator_unavailable", "La création de fichier iPhone n’est pas configurée sur le serveur.")
    idempotency_key = str(body.get("idempotencyKey", "")).strip()
    if not re.fullmatch(r"[A-Za-z0-9._:-]{8,128}", idempotency_key):
        raise ApiError(400, "bad_idempotency_key", "Une clé d’idempotence valide est obligatoire.")
    try:
        gigabytes = float(body.get("gigabytes"))
        days = int(body.get("days"))
    except (ValueError, TypeError):
        raise ApiError(400, "bad_request", "Quota et durée invalides.") from None
    customer_name = str(body.get("customerName", "")).strip()
    # Le message affiché dans le fichier est automatique : le revendeur ne le
    # personnalise pas. rewardName/creatorMessage historiques sont ignorés.
    reward_name = str(body.get("planName") or "").strip()
    recipient_public_key = str(body.get("recipientPublicKey", "")).strip()
    if not customer_name:
        raise ApiError(400, "bad_request", "Nom du client obligatoire.")
    # gigabytes == 0 signifie illimité (même convention que _create_plan).
    if not 0 <= gigabytes <= 1000 or not 1 <= days <= 3650:
        raise ApiError(400, "bad_request", "Quota autorisé : 0 à 1000 Go; durée autorisée : 1 à 3650 jours.")
    if not re.fullmatch(r"[A-Za-z0-9_-]{44}", recipient_public_key):
        raise ApiError(400, "bad_recipient_key", "La clé publique du client doit être une clé P-256 compressée en base64url.")
    if str(body.get("activationMode", "deferred")) != "deferred":
        raise ApiError(400, "bad_request", "Seule l’activation différée est activée.")
    solde = "Illimité" if gigabytes == 0 else f"{gigabytes:g} Go"
    display_message = "\n".join((
        "➡️ RÉSEAU : Orange 🍊",
        f"➡️ USER: {customer_name}",
        f"➡️ SOLDE: {solde}",
        f"➡️ EXP: {days} jours après activation",
    ))
    if len(display_message.encode("utf-8")) > 512:
        raise ApiError(400, "bad_request", "Le message d’affichage dépasse la limite de 512 octets.")

    fingerprint_body = {
        "customerName": customer_name,
        "recipientPublicKey": recipient_public_key, "gigabytes": gigabytes, "days": days,
        "activationMode": "deferred", "planName": str(body.get("planName") or "").strip(),
    }
    request_hash = hashlib.sha256(json.dumps(fingerprint_body, ensure_ascii=False, sort_keys=True,
                                               separators=(",", ":")).encode("utf-8")).hexdigest()
    with LOCK:
        try:
            DB.execute("BEGIN IMMEDIATE")
            previous = DB.execute("SELECT * FROM iphone_requests WHERE account_id=? AND idempotency_key=?",
                                  (account["id"], idempotency_key)).fetchone()
            if previous:
                DB.commit()
                if previous["request_hash"] != request_hash:
                    raise ApiError(409, "idempotency_conflict", "Cette clé d’idempotence est déjà liée à une autre demande.")
                if previous["status"] == "completed" and previous["response_json"]:
                    return json.loads(previous["response_json"])
                if previous["status"] == "failed":
                    raise ApiError(int(previous["error_status"] or 502), str(previous["error_code"] or "request_failed"),
                                   str(previous["error_message"] or "La demande précédente a échoué; utilisez une nouvelle clé pour réessayer."))
                raise ApiError(409, "request_in_progress", "Cette demande est déjà en cours ou nécessite une vérification dans l’audit.")
            timestamp = iso(now())
            DB.execute("INSERT INTO iphone_requests(account_id,idempotency_key,request_hash,status,created_at,updated_at) VALUES(?,?,?,'pending',?,?)",
                       (account["id"], idempotency_key, request_hash, timestamp, timestamp))
            DB.commit()
        except sqlite3.Error:
            DB.rollback()
            raise ApiError(500, "server_error", "Impossible d’enregistrer la demande de génération.") from None

    sale = dict(body)
    sale.update({"platform": "iphone", "deviceCode": _new_device_code(), "planName": str(body.get("planName") or f"iPhone · {gigabytes:g} Go · {days} jours")})
    try:
        result = _create_plan(account, sale, audit_action="iphone_file_pending")
    except ApiError as error:
        with LOCK:
            DB.execute("UPDATE iphone_requests SET status='failed',error_status=?,error_code=?,error_message=?,updated_at=? WHERE account_id=? AND idempotency_key=?",
                       (error.status, error.code, error.message, iso(now()), account["id"], idempotency_key)); DB.commit()
        raise
    plan_id = int(result["plan"]["id"])
    try:
        row = DB.execute("SELECT xnet_client_id FROM plans WHERE id=?", (plan_id,)).fetchone()
        if row is None or not row["xnet_client_id"]:
            raise XnetUnavailable("Le client X-Net créé n’est pas lié au forfait.")
        # X-Net attend son propre identifiant de client, pas l’ID local de plans.
        config_text = XNET.config_link(str(row["xnet_client_id"]), str(result["plan"].get("planName") or "Forfait iPhone Zéphyr"))
        sealed = _npv_seal(config_text, recipient_public_key, display_message)
        with LOCK:
            audit(account["username"], "iphone_file_created", f"plan:{plan_id}",
                  detail=f"NPVS v6; {gigabytes:g} Go; {days} jours; client {customer_name}")
            DB.execute("UPDATE iphone_requests SET status='completed',response_json=?,updated_at=? WHERE account_id=? AND idempotency_key=?",
                       (json.dumps({**result, **sealed, "displayMessage": display_message, "platform": "iphone", "deviceCode": result["plan"]["deviceCode"],
                                    "stockBytes": DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (account["id"],)).fetchone()["stock_bytes"]},
                                   ensure_ascii=False, separators=(",", ":")), iso(now()), account["id"], idempotency_key))
            DB.commit()
        stock = DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (account["id"],)).fetchone()["stock_bytes"]
        return {**result, **sealed, "displayMessage": display_message, "platform": "iphone", "deviceCode": result["plan"]["deviceCode"], "stockBytes": stock}
    except ApiError as error:
        _compensate_iphone_plan(account, plan_id, error.code)
        with LOCK:
            DB.execute("UPDATE iphone_requests SET status='failed',error_status=?,error_code=?,error_message=?,updated_at=? WHERE account_id=? AND idempotency_key=?",
                       (error.status, error.code, error.message, iso(now()), account["id"], idempotency_key)); DB.commit()
        raise
    except XnetUnavailable as error:
        _compensate_iphone_plan(account, plan_id, "xnet_config_link_failed")
        failure = ApiError(503, "vpn_unavailable", str(error))
        with LOCK:
            DB.execute("UPDATE iphone_requests SET status='failed',error_status=?,error_code=?,error_message=?,updated_at=? WHERE account_id=? AND idempotency_key=?",
                       (failure.status, failure.code, failure.message, iso(now()), account["id"], idempotency_key)); DB.commit()
        raise failure from None


def _find_client_plans(account: sqlite3.Row | None, admin: bool = False, query: str = "") -> list[dict]:
    base = "SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.deleted_at IS NULL"
    params: list[Any] = []
    if not admin:
        base += " AND p.owner_account=?"; params.append(account["id"])
    elif account is not None and not _is_boss(account):
        ids = sorted((_owned_reseller_ids(account) or set()) | {int(account["id"])})
        base += " AND p.owner_account IN (%s)" % ",".join("?" for _ in ids)
        params.extend(ids)
    if query:
        base += " AND (lower(p.customer_name) LIKE ? OR lower(d.code) LIKE ? OR lower(p.plan_name) LIKE ? OR p.activation_key_tail LIKE ?)"
        q = "%" + query.lower()[:100] + "%"; params.extend([q, q, q, query[-4:]])
    base += " ORDER BY p.id DESC LIMIT 500"
    rows = DB.execute(base, params).fetchall()
    current = {int(row["device_id"]): int(row["selected_plan_id"]) for row in DB.execute(
        "SELECT device_id,selected_plan_id FROM tickets WHERE expires_at>?", (iso(now()),)).fetchall()}
    return [_public_plan(row, current.get(int(row["device_id"])) == int(row["id"])) for row in rows]


_PANEL_SYNC = [0.0]


def sync_panel_resellers() -> None:
    """Synchronise tous les comptes du panel : rôles, identifiant panel, statut et quotas revendeurs."""
    if datetime.now().timestamp() - _PANEL_SYNC[0] < 10:
        return
    try:
        admins = XNET._request("GET", "/admins")
    except XnetUnavailable:
        return
    with LOCK:
        for item in admins if isinstance(admins, list) else []:
            name = str(item.get("user", "")).strip()
            zrole = _panel_role_for_user(str(item.get("role", "")), name) if name else ""
            if not name or not zrole:
                continue
            limit = int(item.get("maxTrafficLimitBytes") or 0)
            used = int(item.get("consumedTrafficBytes") or 0)
            remaining = int(item.get("remainingTrafficBytes", max(0, limit - used)) or 0)
            active = 1 if str(item.get("status", "")).upper() == "ACTIVE" else 0
            panel_id = str(item.get("id", "") or "")
            panel_status = str(item.get("status", "") or "")
            row = DB.execute("SELECT id, role FROM accounts WHERE username=?", (name,)).fetchone()
            if row is None:
                DB.execute("INSERT INTO accounts(username,password_hash,role,active,panel_id,panel_status,created_at) VALUES(?,'',?,?,?,?,?)",
                           (name, zrole, active, panel_id, panel_status, str(item.get("createdAt") or iso(now()))))
                row = DB.execute("SELECT id, role FROM accounts WHERE username=?", (name,)).fetchone()
            if zrole == "reseller":
                sold = DB.execute("SELECT COALESCE(SUM(CASE WHEN deleted_at IS NULL THEN quota_bytes ELSE used_bytes END),0) "
                                  "FROM plans WHERE owner_account=?", (row["id"],)).fetchone()[0]
                DB.execute("UPDATE accounts SET role=?, stock_bytes=?, received_bytes=?, active=?, panel_id=?, panel_status=? WHERE id=?",
                           (zrole, max(0, remaining - int(sold)), limit, active, panel_id, panel_status, row["id"]))
            elif zrole == "admin":
                # Un admin secondaire consomme son propre stock comme un revendeur.
                sold = DB.execute("SELECT COALESCE(SUM(CASE WHEN deleted_at IS NULL THEN quota_bytes ELSE used_bytes END),0) "
                                  "FROM plans WHERE owner_account=?", (row["id"],)).fetchone()[0]
                DB.execute("UPDATE accounts SET role=?, stock_bytes=?, received_bytes=?, active=?, panel_id=?, panel_status=? WHERE id=?",
                           (zrole, max(0, remaining - int(sold)), limit, active, panel_id, panel_status, row["id"]))
            else:
                DB.execute("UPDATE accounts SET role=?, active=?, panel_id=?, panel_status=? WHERE id=?",
                           (zrole, active, panel_id, panel_status, row["id"]))
        DB.commit()
    _PANEL_SYNC[0] = datetime.now().timestamp()


def handle(path: str, method: str, body: dict | None = None, headers: Any = None) -> Any:
    body = body if isinstance(body, dict) else {}
    headers = headers or {}
    route = urllib.parse.urlparse(path).path
    if route.startswith("/v1/panel/"):
        import panel_ext
        return panel_ext.handle(globals(), route, method, body, headers)
    if route in ("/v1/admin/resellers", "/v1/admin/overview", "/v1/reseller/dashboard", "/v1/reseller/customers"):
        sync_panel_resellers()
    if route == "/health" and method == "GET":
        missing = []
        if not PANEL_URL: missing.append("PANEL_URL")
        if not PANEL_ADMIN_USER: missing.append("PANEL_ADMIN_USER")
        if not PANEL_ADMIN_PASSWORD: missing.append("PANEL_ADMIN_PASSWORD")
        if not INBOUND_ID: missing.append("INBOUND_ID")
        if not PUBLIC_HOST: missing.append("PUBLIC_HOST")
        return {"ok": True, "service": "zephyr-api", "vpnConfigured": bool(XNET.configured), "missing": missing, "time": iso(now())}
    if route in ("/", "/espace") and method == "GET":
        try: return ("html", Path(__file__).with_name("panel.html").read_bytes())
        except OSError: raise ApiError(503, "panel_unavailable", "Panneau web indisponible.") from None
    if route == "/revendeur" and method == "GET":
        try: return ("html", Path(__file__).with_name("reseller.html").read_bytes())
        except OSError: raise ApiError(503, "panel_unavailable", "Portail revendeur indisponible.") from None
    if route.startswith("/assets/") and method == "GET":
        # Assets publics des sites web (logo Zéphyr, visuels tarifs) :
        # liste blanche stricte, aucun accès au reste du dossier serveur.
        _ASSETS_PUBLICS = {
            "/assets/zephyr-logo.png": ("image/png", "zephyr-logo.png"),
            "/assets/tarif-giga.jpg": ("image/jpeg", "tarif-giga.jpg"),
            "/assets/tarif-illimite.jpg": ("image/jpeg", "tarif-illimite.jpg"),
            "/assets/tarif-panel.jpg": ("image/jpeg", "tarif-panel.jpg"),
            "/assets/tarif-business.jpg": ("image/jpeg", "tarif-business.jpg"),
        }
        if route not in _ASSETS_PUBLICS:
            raise ApiError(404, "not_found", "Route inconnue.")
        _mime, _nom = _ASSETS_PUBLICS[route]
        try: return ("asset", _mime, Path(__file__).with_name("assets").joinpath(_nom).read_bytes())
        except OSError: raise ApiError(503, "panel_unavailable", "Visuel indisponible.") from None

    if route == "/v1/reseller/login" and method == "POST":
        username = str(body.get("username", "")).strip()
        password = str(body.get("password", ""))
        account = DB.execute("SELECT * FROM accounts WHERE username=? AND active=1", (username,)).fetchone()
        if account and password_matches(password, account["password_hash"]):
            role = account["role"]
            if role not in ("superadmin", "admin", "reseller"):
                raise ApiError(403, "forbidden", "Compte non autorisé.")
        else:
            # Vérifier auprès du panel X-NET
            panel_info = _verify_reseller_with_panel(username, password)
            if not panel_info:
                raise ApiError(401, "auth", "Identifiant ou mot de passe incorrect.")
            role = panel_info["role"]
            # Créer un compte local pour ce revendeur s'il n'existe pas
            existing = DB.execute("SELECT * FROM accounts WHERE username=?", (username,)).fetchone()
            if not existing:
                DB.execute("INSERT INTO accounts(username,password_hash,role,active,created_at) VALUES(?,?,?,?,?)",
                           (username, "", role, 1, iso(now())))
                DB.commit()
                account = DB.execute("SELECT * FROM accounts WHERE username=?", (username,)).fetchone()
            else:
                # C5 : un compte suspendu/désactivé dans Zéphyr ne se réactive pas
                # en se reconnectant. La réactivation passe par l'administrateur.
                if int(existing["active"]) == 0:
                    raise ApiError(403, "forbidden", "Compte suspendu ou désactivé. Contactez votre administrateur.")
                # Le panel fait foi pour le rôle ; l'état actif reste sous contrôle de Zéphyr.
                DB.execute("UPDATE accounts SET role=? WHERE id=?", (role, existing["id"]))
                DB.commit()
                account = DB.execute("SELECT * FROM accounts WHERE username=?", (username,)).fetchone()
        token = secrets.token_urlsafe(36)
        DB.execute("INSERT INTO panel_sessions(token_hash,account_id,expires_at,created_at) VALUES(?,?,?,?)",
                   (hashlib.sha256(token.encode()).hexdigest(), account["id"], iso(now()+timedelta(hours=12)), iso(now())))
        audit(username, "login", f"account:{account['id']}")
        DB.commit()
        boss = _is_boss(account)
        return {"token": token, "admin": account["role"] == "admin", "boss": boss,
                "role": account["role"], "roleLabel": _role_label(account["role"]), "username": account["username"]}

    if route == "/v1/me" and method == "GET":
        account = _account_from_token(headers)
        return {"id": account["id"], "username": account["username"], "role": account["role"],
                "roleLabel": _role_label(account["role"]), "parentAdminId": account["parent_admin_id"] if "parent_admin_id" in account.keys() else None,
                "boss": _is_boss(account),
                "stockBytes": account["stock_bytes"], "receivedBytes": account["received_bytes"],
                "active": bool(account["active"])}

    if route == "/v1/packs" and method == "GET":
        return {"network": "Orange", "packs": PACKS, "resellerPacks": RESELLER_PACKS}

    if route == "/v1/app-version" and method == "GET":
        try: min_code = int(ENV("APP_MIN_VERSION_CODE", "0") or 0)
        except ValueError: min_code = 0
        try: latest_code = int(ENV("APP_LATEST_VERSION_CODE", "0") or 0)
        except ValueError: latest_code = 0
        return {"minVersionCode": min_code, "latestVersionCode": latest_code,
                "forceUpdate": min_code > 0, "url": ENV("APP_UPDATE_URL", ""),
                "message": ENV("APP_UPDATE_MESSAGE", "")}

    if route == "/v1/admin/app-version" and method == "PUT":
        _require_boss(headers)
        # Décision du super-administrateur uniquement : la valeur est appliquée
        # via les variables d'environnement du service (APP_MIN_VERSION_CODE).
        return {"ok": True, "note": "Définir APP_MIN_VERSION_CODE, APP_LATEST_VERSION_CODE et APP_UPDATE_URL dans l'environnement du service."}

    if route == "/v1/logout" and method == "POST":
        raw = str(headers.get("Authorization", ""))
        token = raw[7:] if raw.startswith("Bearer ") else ""
        digest = hashlib.sha256(token.encode()).hexdigest() if token else ""
        account = _account_from_token(headers)
        DB.execute("DELETE FROM panel_sessions WHERE token_hash=?", (digest,))
        audit(account["username"], "logout", f"account:{account['id']}")
        DB.commit()
        return {"ok": True}

    if route == "/v1/device/status" and method == "POST":
        device_code = valid_device(body.get("deviceCode"))
        if not device_code:
            raise ApiError(400, "bad_request", "Code appareil invalide.")
        device = DB.execute("SELECT * FROM devices WHERE code=?", (device_code,)).fetchone()
        if device is None:
            return {"status": "pending", "deviceCode": device_code, "plans": []}
        DB.execute("UPDATE devices SET last_seen=? WHERE id=?", (iso(now()), device["id"]))
        DB.commit()
        ticket = DB.execute("SELECT selected_plan_id FROM tickets WHERE device_id=? AND expires_at>? ORDER BY created_at DESC LIMIT 1",
                            (device["id"], iso(now()))).fetchone()
        selected_id = int(ticket["selected_plan_id"]) if ticket else 0
        rows = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.device_id=? AND p.deleted_at IS NULL ORDER BY p.id DESC", (device["id"],)).fetchall()
        plans = [_public_plan(row, int(row["id"]) == selected_id) for row in rows]
        selected = next((plan for plan in plans if plan["status"] == "active"), None)
        return {"status": selected["status"] if selected else (plans[0]["status"] if plans else "pending"),
                "deviceCode": device_code, "customerName": device["customer_name"],
                "activeKey": selected["subscriptionKey"] if selected else None, "plans": plans}

    if route == "/v1/iphone" and method == "POST":
        activated = handle("/v1/activate", "POST", body, headers)
        return {"status": "active", "deviceCode": valid_device(body.get("deviceCode") or headers.get("X-Device")),
                "customerName": activated["customerName"], "planName": next(
                    (plan["planName"] for plan in activated["plans"] if plan["subscriptionKey"] == activated["activeKey"]), "Forfait Zéphyr"),
                "expiresAt": next((plan["expiresAt"] for plan in activated["plans"] if plan["subscriptionKey"] == activated["activeKey"]), None),
                "connectionProfile": activated["connectionProfile"]}

    if route == "/v1/activate" and method == "POST":
        license_key = normalize_key(body.get("key") or body.get("licenseKey"))
        device_code = valid_device(body.get("deviceCode") or headers.get("X-Device"))
        if len(license_key) != 12:
            raise ApiError(400, "invalid_key", "Format de clé invalide.")
        if not device_code:
            raise ApiError(400, "device_required", "Code appareil ZP-XXXXXX requis.")
        with LOCK:
            row = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.activation_key_hash=? AND p.deleted_at IS NULL", (key_hash(license_key),)).fetchone()
            if not row:
                raise ApiError(404, "invalid_key", "Clé d’activation inconnue.")
            if row["device_code"] != device_code:
                raise ApiError(409, "device_mismatch", "Cette clé est préparée pour un autre appareil.")
            if not row["xnet_client_id"]:
                raise ApiError(409, "legacy_unverified", "Ce forfait historique n’a pas de client X-Net vérifié et ne peut pas être activé.")
            if row["status"] == "suspended": raise ApiError(403, "suspended_key", "Ce forfait est suspendu.")
            if row["status"] == "revoked": raise ApiError(403, "revoked", "Ce forfait a été révoqué.")
            if row["status"] == "active" and parse_time(row["expires_at"]) and parse_time(row["expires_at"]) <= now():
                DB.execute("UPDATE plans SET status='expired' WHERE id=?", (row["id"],)); DB.commit()
                raise ApiError(403, "expired_key", "Ce forfait est expiré.")
            try:
                usage = XNET.usage(row["xnet_client_id"])
                used = usage["usedBytes"]
                if int(row["quota_bytes"]) > 0 and used >= int(row["quota_bytes"]):
                    XNET.update_client(row["xnet_client_id"], status="disabled")
                    DB.execute("UPDATE plans SET status='quotaExhausted',used_bytes=? WHERE id=?", (used, row["id"])); DB.commit()
                    raise ApiError(403, "quota_exhausted", "Le quota de ce forfait est épuisé.")
                # Le lien provient de X-Net, jamais d'une URI construite par Zéphyr.
                config = XNET.config_link(row["xnet_client_id"], row["plan_name"])
                expiry = parse_time(row["expires_at"]) if row["starts_at"] else now()+timedelta(days=int(row["duration_days"]))
                if not expiry or expiry <= now(): raise ApiError(403, "expired_key", "Ce forfait est expiré.")
                XNET.update_client(row["xnet_client_id"], status="active", expireDate=iso(expiry), autoDisableOnExpiration=True,
                                   trafficLimitBytes=int(row["quota_bytes"]), autoDisableOnTrafficExhaust=True)
                # Une seule formule est sélectionnée; l'ancienne est fermée avant émission du ticket.
                current = DB.execute("SELECT selected_plan_id FROM tickets WHERE device_id=? AND expires_at>? ORDER BY created_at DESC LIMIT 1", (row["device_id"], iso(now()))).fetchone()
                if current and int(current["selected_plan_id"]) != int(row["id"]):
                    previous = DB.execute("SELECT xnet_client_id FROM plans WHERE id=?", (current["selected_plan_id"],)).fetchone()
                    if previous:
                        XNET.kick(previous["xnet_client_id"])
                        XNET.update_client(previous["xnet_client_id"], status="disabled")
                DB.execute("UPDATE plans SET status='selected',starts_at=COALESCE(starts_at,?),expires_at=?,used_bytes=? WHERE id=?",
                           (iso(now()), iso(expiry), used, row["id"]))
                DB.execute("UPDATE devices SET last_seen=? WHERE id=?", (iso(now()), row["device_id"]))
                DB.execute("DELETE FROM tickets WHERE device_id=?", (row["device_id"],))
                ticket, ticket_expiry = _new_ticket(int(row["device_id"]), int(row["id"]))
                record_event(int(row["device_id"]), "success", "Activation réussie", f"{row['plan_name']} activé.", {"planId": row["id"]})
                audit(device_code, "activate_plan", f"plan:{row['id']}")
                DB.commit()
                return _session_payload(ticket, ticket_expiry, int(row["device_id"]), int(row["id"]), config, live_usage=True)
            except ApiError:
                raise
            except XnetUnavailable as error:
                DB.rollback()
                raise ApiError(503, "vpn_unavailable", str(error)) from None

    if route == "/v1/refresh" and method == "POST":
        ticket = _ticket(headers)
        try:
            usage = _current_usage(int(ticket["selected_plan_id"]))
            plan = DB.execute("SELECT * FROM plans WHERE id=?", (ticket["selected_plan_id"],)).fetchone()
            state = _plan_state(plan, True, usage["usedBytes"])
            if state != "active":
                XNET.kick(plan["xnet_client_id"])
                XNET.update_client(plan["xnet_client_id"], status="disabled")
                DB.execute("UPDATE plans SET status=? WHERE id=?", ("expired" if state == "expired" else state, plan["id"]))
                DB.execute("DELETE FROM tickets WHERE token_hash=?", (hashlib.sha256(str(headers.get("Authorization", ""))[7:].encode()).hexdigest(),))
                DB.commit()
                raise ApiError(403, state, "L’accès à ce forfait n’est plus disponible.")
            profile = XNET.config_link(plan["xnet_client_id"], plan["plan_name"])
            return _session_payload(str(headers.get("Authorization", ""))[7:], ticket["expires_at"], int(ticket["device_id"]), int(ticket["selected_plan_id"]), profile, live_usage=True)
        except XnetUnavailable as error:
            # Ne pas bloquer l'ouverture si X-Net est lent: on rend la session connue avec un avertissement.
            plan = DB.execute("SELECT * FROM plans WHERE id=?", (ticket["selected_plan_id"],)).fetchone()
            if not plan:
                raise ApiError(503, "vpn_unavailable", str(error)) from None
            device = DB.execute("SELECT * FROM devices WHERE id=?", (int(plan["device_id"]),)).fetchone()
            rows = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.device_id=? AND p.deleted_at IS NULL ORDER BY p.id DESC", (int(plan["device_id"]),)).fetchall()
            plans = [_public_plan(row, int(row["id"]) == int(ticket["selected_plan_id"])) for row in rows]
            selected = next((p for p in plans if p["id"] == int(ticket["selected_plan_id"])), None)
            result = {"userId": device["code"], "sessionId": hashlib.sha256(str(headers.get("Authorization", ""))[7:].encode()).hexdigest()[:24],
                      "ticket": str(headers.get("Authorization", ""))[7:], "ticketExpiresAt": ticket["expires_at"],
                      "activeKey": str(ticket["selected_plan_id"]), "plans": plans,
                      "customerName": device["customer_name"], "vpnUnavailable": True,
                      "vpnMessage": str(error)}
            return result

    if route == "/v1/usage" and method == "GET":
        ticket = _ticket(headers)
        return _current_usage(int(ticket["selected_plan_id"]))

    if route == "/v1/events" and method == "GET":
        ticket = _ticket(headers)
        return [dict(row) for row in DB.execute("SELECT level,title,message,metadata,created_at createdAt FROM user_events WHERE device_id=? ORDER BY id DESC LIMIT 200", (ticket["device_id"],)).fetchall()]

    if route == "/v1/signout" and method == "POST":
        ticket = _ticket(headers)
        plan = DB.execute("SELECT xnet_client_id FROM plans WHERE id=?", (ticket["selected_plan_id"],)).fetchone()
        try:
            XNET.kick(plan["xnet_client_id"])
            XNET.update_client(plan["xnet_client_id"], status="disabled")
        except XnetUnavailable as error:
            raise ApiError(503, "vpn_unavailable", "Déconnexion non confirmée par le VPN; session conservée.") from None
        raw = str(headers.get("Authorization", ""))[7:]
        DB.execute("DELETE FROM tickets WHERE token_hash=?", (hashlib.sha256(raw.encode()).hexdigest(),))
        audit(ticket["device_code"], "signout", f"plan:{ticket['selected_plan_id']}")
        DB.commit()
        return {"ok": True}

    if route == "/v1/plans/select" and method == "POST":
        ticket = _ticket(headers)
        try: plan_id = int(body.get("planId"))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Forfait invalide.") from None
        chosen = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=? AND p.device_id=? AND p.deleted_at IS NULL", (plan_id, ticket["device_id"])).fetchone()
        if not chosen: raise ApiError(404, "not_found", "Forfait introuvable pour cet appareil.")
        if chosen["status"] in ("suspended", "revoked", "quotaExhausted") or (chosen["expires_at"] and parse_time(chosen["expires_at"]) <= now()):
            raise ApiError(409, "plan_unavailable", "Ce forfait ne peut pas être sélectionné.")
        old = DB.execute("SELECT * FROM plans WHERE id=?", (ticket["selected_plan_id"],)).fetchone()
        try:
            XNET.kick(old["xnet_client_id"])
            XNET.update_client(old["xnet_client_id"], status="disabled")
            usage = XNET.usage(chosen["xnet_client_id"])
            expiry = parse_time(chosen["expires_at"]) if chosen["starts_at"] else now()+timedelta(days=int(chosen["duration_days"]))
            if int(chosen["quota_bytes"]) > 0 and usage["usedBytes"] >= int(chosen["quota_bytes"]): raise ApiError(409, "quota_exhausted", "Le quota est épuisé.")
            profile = XNET.config_link(chosen["xnet_client_id"], chosen["plan_name"])
            XNET.update_client(chosen["xnet_client_id"], status="active", expireDate=iso(expiry), autoDisableOnExpiration=True)
            raw = str(headers.get("Authorization", ""))[7:]
            DB.execute("DELETE FROM tickets WHERE device_id=?", (ticket["device_id"],))
            DB.execute("UPDATE plans SET status='available' WHERE id=? AND status='selected'", (old["id"],))
            DB.execute("UPDATE plans SET status='selected',starts_at=COALESCE(starts_at,?),expires_at=?,used_bytes=? WHERE id=?",
                       (iso(now()), iso(expiry), usage["usedBytes"], plan_id))
            token, token_expiry = _new_ticket(int(ticket["device_id"]), plan_id)
            record_event(int(ticket["device_id"]), "info", "Forfait changé", f"Forfait {chosen['plan_name']} sélectionné.", {"planId": plan_id})
            audit(ticket["device_code"], "select_plan", f"plan:{plan_id}")
            DB.commit()
            return _session_payload(token, token_expiry, int(ticket["device_id"]), plan_id, profile, live_usage=True)
        except ApiError: raise
        except XnetUnavailable as error:
            DB.rollback(); raise ApiError(503, "vpn_unavailable", str(error)) from None

    if route == "/v1/reseller/dashboard" and method == "GET":
        sync_panel_resellers()
        account = _account_from_token(headers, "reseller")
        count = DB.execute("SELECT COUNT(DISTINCT device_id) n FROM plans WHERE owner_account=? AND deleted_at IS NULL", (account["id"],)).fetchone()["n"]
        active = DB.execute("SELECT COUNT(*) n FROM plans WHERE owner_account=? AND status='selected' AND deleted_at IS NULL", (account["id"],)).fetchone()["n"]
        total = DB.execute("SELECT COUNT(*) n FROM plans WHERE owner_account=? AND deleted_at IS NULL", (account["id"],)).fetchone()["n"]
        expired = DB.execute("SELECT COUNT(*) n FROM plans WHERE owner_account=? AND deleted_at IS NULL AND ((expires_at IS NOT NULL AND expires_at<=?) OR status='expired')", (account["id"], iso(now()))).fetchone()["n"]
        return {"stockBytes": account["stock_bytes"], "receivedBytes": account["received_bytes"], "customers": count,
                "activePlans": active, "totalCreated": total, "active": active, "expired": expired,
                "role": account["role"], "roleLabel": _role_label(account["role"]), "username": account["username"],
                "boss": _is_boss(account), "vpnConfigured": bool(XNET.configured)}

    if route == "/v1/admin/dashboard" and method == "GET":
        sync_panel_resellers()
        account = _account_from_token(headers, "admin")
        if _is_boss(account):
            return handle("/v1/admin/overview", "GET", {}, headers)
        owned = _owned_reseller_ids(account) or set()
        ids = [account["id"], *sorted(owned)]
        placeholders = ",".join("?" for _ in ids)
        total = DB.execute(f"SELECT COUNT(*) n FROM plans WHERE owner_account IN ({placeholders}) AND deleted_at IS NULL", ids).fetchone()["n"]
        active = DB.execute(f"SELECT COUNT(*) n FROM plans WHERE owner_account IN ({placeholders}) AND status='selected' AND deleted_at IS NULL", ids).fetchone()["n"]
        expired = DB.execute(f"SELECT COUNT(*) n FROM plans WHERE owner_account IN ({placeholders}) AND deleted_at IS NULL AND ((expires_at IS NOT NULL AND expires_at<=?) OR status='expired')", (*ids, iso(now()))).fetchone()["n"]
        return {"stockBytes": account["stock_bytes"], "receivedBytes": account["received_bytes"],
                "totalCreated": total, "active": active, "expired": expired, "activePlans": active,
                "customers": DB.execute(f"SELECT COUNT(DISTINCT device_id) n FROM plans WHERE owner_account IN ({placeholders}) AND deleted_at IS NULL", ids).fetchone()["n"],
                "role": account["role"], "roleLabel": _role_label(account["role"]), "username": account["username"], "boss": False}

    if route == "/v1/reseller/profile" and method in ("GET", "POST"):
        account = _account_from_token(headers, "reseller")
        if method == "POST":
            name = str(body.get("displayName") or "").strip()[:60]
            phone = str(body.get("whatsapp") or "").strip()[:30]
            if phone and not re.fullmatch(r"\+?[0-9][0-9 \-]{6,}", phone):
                raise ApiError(400, "bad_request", "Numéro WhatsApp invalide.")
            with LOCK:
                DB.execute("UPDATE accounts SET display_name=?,whatsapp=? WHERE id=?", (name, phone, account["id"]))
                audit(account["username"], "profile", f"account:{account['id']}")
                DB.commit()
        row = DB.execute("SELECT username,display_name,whatsapp FROM accounts WHERE id=?", (account["id"],)).fetchone()
        return {"username": row["username"], "displayName": row["display_name"], "whatsapp": row["whatsapp"]}

    if route == "/v1/reseller/customers" and method == "GET":
        account = _account_from_token(headers, "reseller")
        q = urllib.parse.parse_qs(urllib.parse.urlparse(path).query).get("q", [""])[0]
        return _find_client_plans(account, query=q)

    if route == "/v1/reseller/customers" and method == "POST":
        account = _account_from_token(headers, "reseller")
        return _create_plan(account, body)

    if route == "/v1/reseller/iphone-file" and method == "POST":
        account = _account_from_token(headers, "reseller")
        return _create_iphone_file(account, body)

    if route == "/v1/reseller/action" and method == "POST":
        account = _account_from_token(headers, "reseller")
        try: plan_id = int(body.get("id"))
        except (ValueError, TypeError): raise ApiError(400, "bad_request", "Forfait invalide.") from None
        plan = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=? AND p.deleted_at IS NULL", (plan_id,)).fetchone()
        if not plan or not _can_manage_plan(account, plan):
            raise ApiError(404, "not_found", "Forfait introuvable.")
        action = str(body.get("action", ""))
        if action in ("suspend", "resume"):
            next_status = "suspended" if action == "suspend" else ("selected" if plan["starts_at"] else "available")
            try:
                if action == "suspend":
                    XNET.kick(plan["xnet_client_id"]); XNET.update_client(plan["xnet_client_id"], status="disabled")
                elif next_status == "selected":
                    XNET.update_client(plan["xnet_client_id"], status="active")
                DB.execute("UPDATE plans SET status=? WHERE id=?", (next_status, plan_id))
                record_event(plan["device_id"], "warning" if action == "suspend" else "success", "Accès suspendu" if action == "suspend" else "Accès rétabli", "Ton accès a été suspendu." if action == "suspend" else "Ton accès est de nouveau actif.")
            except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
        elif action == "unbind":
            if plan["starts_at"]:
                raise ApiError(409, "protected", "Un forfait déjà activé ne peut pas être délié par le revendeur.")
            raise ApiError(409, "unsupported", "La déliaison nécessite une validation administrative.")
        elif action == "delete":
            if plan["paid"] and plan["status"] == "selected":
                raise ApiError(409, "protected", "Un forfait payé et actif ne peut pas être supprimé.")
            try:
                XNET.kick(plan["xnet_client_id"]); XNET.delete_client(plan["xnet_client_id"])
            except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            DB.execute("UPDATE plans SET deleted_at=?,status='revoked' WHERE id=?", (iso(now()), plan_id))
            # Seuls les Go non consommés et vérifiés sont retournés au stock.
            refund = max(0, int(plan["quota_bytes"]) - int(plan["used_bytes"]))
            DB.execute("UPDATE accounts SET stock_bytes=stock_bytes+? WHERE id=?", (refund, plan["owner_account"]))
            audit(account["username"], action, f"plan:{plan_id}", detail=f"remboursement vérifié: {refund} octets")
        elif action == "renew":
            try: days = int(body.get("days") or plan["duration_days"])
            except (TypeError, ValueError): raise ApiError(400, "bad_request", "Durée invalide.") from None
            if not 1 <= days <= 3650: raise ApiError(400, "bad_request", "Durée invalide.")
            reset = bool(body.get("resetTraffic", False))
            base = parse_time(plan["expires_at"]) if plan["expires_at"] else None
            if not base or base <= now(): base = now()
            new_expiry = base + timedelta(days=days)
            try:
                XNET.update_client(plan["xnet_client_id"], status="active", expireDate=iso(new_expiry), autoDisableOnExpiration=True, trafficLimitBytes=int(plan["quota_bytes"]), resetTraffic=reset)
            except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            DB.execute("UPDATE plans SET expires_at=?,status=? WHERE id=?", (iso(new_expiry), "selected" if plan["starts_at"] else "available", plan_id))
            if reset: DB.execute("UPDATE plans SET used_bytes=0 WHERE id=?", (plan_id,))
            audit(account["username"], action, f"plan:{plan_id}", detail=f"+{days} jours; reset={reset}")
        elif action == "change-device":
            if plan["is_trial"]:
                raise ApiError(409, "trial", "Un test gratuit reste lié à son téléphone.")
            new_code = valid_device(body.get("deviceCode") or body.get("newDeviceCode"))
            if not new_code: raise ApiError(400, "bad_request", "Nouveau code appareil invalide.")
            try:
                if plan["xnet_client_id"]:
                    XNET.kick(plan["xnet_client_id"]); XNET.update_client(plan["xnet_client_id"], status="disabled")
            except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            DB.execute("DELETE FROM tickets WHERE selected_plan_id=?", (plan_id,))
            target = DB.execute("SELECT id FROM devices WHERE code=?", (new_code,)).fetchone()
            if target:
                target_id = int(target["id"])
                DB.execute("UPDATE devices SET customer_name=? WHERE id=?", (plan["customer_name"], target_id))
            else:
                cur = DB.execute("INSERT INTO devices(code,customer_name,created_at) VALUES(?,?,?)", (new_code, plan["customer_name"], iso(now())))
                target_id = int(cur.lastrowid)
            DB.execute("UPDATE plans SET device_id=?, bound_device_id=NULL, status='available' WHERE id=?", (target_id, plan_id))
            audit(account["username"], action, f"plan:{plan_id}", detail=f"ancien {plan['device_code']} -> nouveau {new_code}; quota conservé")
        elif action in ("change-plan", "change-pack"):
            pack = next((p for p in PACKS if p["id"] == str(body.get("packId", ""))), None)
            try:
                gigabytes = float(pack["gigabytes"]) if pack else float(body.get("gigabytes"))
                days = int(pack["days"]) if pack else int(body.get("days") or plan["duration_days"])
            except (TypeError, ValueError): raise ApiError(400, "bad_request", "Pack invalide.") from None
            if gigabytes < 0 or gigabytes > 1000 or not 1 <= days <= 3650: raise ApiError(400, "bad_request", "Pack invalide.")
            if gigabytes == 0 and not _is_boss(account):
                raise ApiError(403, "forbidden", "Les forfaits illimités sont réservés au principal.")
            new_quota = 0 if gigabytes == 0 else int(gigabytes * GIB)
            old_quota = int(plan["quota_bytes"])
            diff = new_quota - old_quota
            owner_id = int(plan["owner_account"])
            if diff > 0 and not _is_boss(account):
                owner = DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (owner_id,)).fetchone()
                if not owner or int(owner["stock_bytes"]) < diff: raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
            base = parse_time(plan["expires_at"]) if plan["starts_at"] and plan["expires_at"] else now()
            if base <= now(): base = now()
            new_expiry = base + timedelta(days=days)
            try:
                XNET.update_client(plan["xnet_client_id"], trafficLimitBytes=new_quota, expireDate=iso(new_expiry), autoDisableOnExpiration=True)
            except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            if diff and not _is_boss(account):
                DB.execute("UPDATE accounts SET stock_bytes=stock_bytes-? WHERE id=?", (diff, owner_id))
            DB.execute("UPDATE plans SET quota_bytes=?,duration_days=?,expires_at=?,plan_name=?,network='Orange' WHERE id=?",
                       (new_quota, days, iso(new_expiry), (pack["name"] if pack else plan["plan_name"]), plan_id))
            audit(account["username"], action, f"plan:{plan_id}", detail=f"quota {old_quota} -> {new_quota}; +{days} jours")
        elif action == "add-quota":
            # Ajoute des Go au forfait existant : même clé, même appareil, même échéance.
            try: added = float(body.get("gigabytes"))
            except (TypeError, ValueError): raise ApiError(400, "bad_request", "Nombre de Go invalide.") from None
            if not 0 < added <= 1000: raise ApiError(400, "bad_request", "Indique entre 0 et 1000 Go à ajouter.")
            if int(plan["quota_bytes"]) == 0: raise ApiError(409, "unlimited", "Ce forfait est déjà illimité.")
            if plan["is_trial"]: raise ApiError(409, "trial", "Un test gratuit ne se recharge pas : utilise « Changer de pack ».")
            expiry = parse_time(plan["expires_at"])
            if plan["status"] in ("expired", "revoked") or (expiry and expiry <= now()):
                raise ApiError(409, "plan_unavailable", "Forfait expiré : renouvelle-le d’abord.")
            extra = int(added * GIB)
            owner_id = int(plan["owner_account"])
            with LOCK:
                try:
                    DB.execute("BEGIN IMMEDIATE")
                    if not _is_boss(account):
                        if DB.execute("UPDATE accounts SET stock_bytes=stock_bytes-? WHERE id=? AND stock_bytes>=?", (extra, owner_id, extra)).rowcount != 1:
                            raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
                    current = DB.execute("SELECT quota_bytes,status,starts_at FROM plans WHERE id=?", (plan_id,)).fetchone()
                    new_quota = int(current["quota_bytes"]) + extra
                    status = current["status"]
                    changes = {"trafficLimitBytes": new_quota}
                    if status != "suspended":
                        if status == "quotaExhausted":
                            status = "selected" if current["starts_at"] else "available"
                        if current["starts_at"]:
                            changes["status"] = "active"
                    DB.execute("UPDATE plans SET quota_bytes=?,status=? WHERE id=?", (new_quota, status, plan_id))
                    XNET.update_client(plan["xnet_client_id"], **changes)
                    audit(account["username"], "add_quota_detail", f"plan:{plan_id}", detail=f"+{added:g} Go")
                    DB.commit()
                except ApiError:
                    DB.rollback(); raise
                except (sqlite3.Error, XnetUnavailable) as error:
                    DB.rollback()
                    if isinstance(error, XnetUnavailable): raise ApiError(503, "vpn_unavailable", str(error)) from None
                    raise ApiError(500, "server_error", "Ajout de Go impossible.") from None
        elif action == "rename":
            new_name = str(body.get("customerName", "")).strip()[:120]
            if not new_name: raise ApiError(400, "bad_request", "Nom invalide.")
            DB.execute("UPDATE plans SET customer_name=? WHERE id=?", (new_name, plan_id))
            DB.execute("UPDATE devices SET customer_name=? WHERE id=?", (new_name, plan["device_id"]))
            audit(account["username"], action, f"plan:{plan_id}", detail=new_name)
        else: raise ApiError(400, "bad_request", "Action inconnue.")
        audit(account["username"], action, f"plan:{plan_id}")
        DB.commit()
        if action == "delete":
            return {"ok": True, "deleted": True, "id": plan_id}
        updated = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=?", (plan_id,)).fetchone()
        return {"ok": True, "plan": _public_plan(updated) if updated else None}

    if route == "/v1/admin/overview" and method == "GET":
        account = _require_boss(headers)
        return {"customers": DB.execute("SELECT COUNT(DISTINCT device_id) n FROM plans WHERE deleted_at IS NULL").fetchone()["n"],
                "activePlans": DB.execute("SELECT COUNT(*) n FROM plans WHERE status='selected' AND deleted_at IS NULL").fetchone()["n"],
                "resellers": DB.execute("SELECT COUNT(*) n FROM accounts WHERE role='reseller' AND active=1").fetchone()["n"],
                "admins": DB.execute("SELECT COUNT(*) n FROM accounts WHERE role='admin' AND active=1").fetchone()["n"],
                "gigabytesDistributed": (DB.execute("SELECT COALESCE(SUM(quota_bytes),0) n FROM plans WHERE deleted_at IS NULL").fetchone()["n"] or 0) / GIB,
                "iphonePlans": DB.execute("SELECT COUNT(*) n FROM plans WHERE platform='iphone' AND deleted_at IS NULL").fetchone()["n"],
                "boss": True,
                "vpnConfigured": bool(XNET.configured)}

    if route == "/v1/admin/resellers" and method == "GET":
        sync_panel_resellers()
        account = _account_from_token(headers, "admin")
        if _is_boss(account):
            rows = DB.execute("SELECT id,username,role,stock_bytes stockBytes,received_bytes receivedBytes,active,parent_admin_id parentAdminId,panel_id panelId,panel_status panelStatus,created_at createdAt FROM accounts WHERE role IN ('admin','reseller') ORDER BY role,username").fetchall()
        elif account["role"] == "admin":
            rows = DB.execute("SELECT id,username,role,stock_bytes stockBytes,received_bytes receivedBytes,active,parent_admin_id parentAdminId,panel_id panelId,panel_status panelStatus,created_at createdAt FROM accounts WHERE role='reseller' AND parent_admin_id=? ORDER BY username", (account["id"],)).fetchall()
        else:
            raise ApiError(403, "forbidden", "Accès refusé.")
        out = []
        for row in rows:
            item = dict(row)
            item["roleLabel"] = _role_label(item["role"])
            item["usedBytes"] = max(0, int(item["receivedBytes"] or 0) - int(item["stockBytes"] or 0)) if item["role"] == "reseller" else 0
            item["clientsCreated"] = DB.execute("SELECT COUNT(*) n FROM plans WHERE owner_account=? AND deleted_at IS NULL", (item["id"],)).fetchone()["n"]
            out.append(item)
        return out

    if route == "/v1/admin/resellers" and method == "POST":
        admin = _account_from_token(headers, "admin")
        username, password = str(body.get("username", "")).strip(), str(body.get("password", ""))
        try: stock_gb = float(body.get("gigabytes", 0))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Stock invalide.") from None
        requested_role = str(body.get("role", "reseller")).strip().lower()
        if requested_role not in ("admin", "reseller"):
            raise ApiError(400, "bad_request", "Rôle invalide.")
        if requested_role == "admin" and not _is_boss(admin):
            raise ApiError(403, "forbidden", "Seul le super-administrateur crée un administrateur.")
        parent_admin_id = int(admin["id"]) if requested_role == "reseller" and not _is_boss(admin) else (int(body["parentAdminId"]) if body.get("parentAdminId") else None)
        if not re.fullmatch(r"[A-Za-z0-9_.-]{3,64}", username) or len(password) < 12 or not 0 <= stock_gb <= 100000:
            raise ApiError(400, "bad_request", "Identifiant invalide, mot de passe de 12 caractères minimum et stock valide requis.")
        panel_created = None
        if XNET.configured:
            try:
                panel_role = "Reseller / Agent" if requested_role == "reseller" else "Admin"
                panel_created = XNET._request("POST", "/admins", {"user": username, "pass": password, "role": panel_role, "maxTrafficLimitBytes": int(stock_gb * GIB)})
            except XnetUnavailable as error:
                raise ApiError(503, "vpn_unavailable", str(error)) from None
        try:
            panel_id = str(panel_created.get("id", "")) if isinstance(panel_created, dict) else ""
            DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,parent_admin_id,panel_id,panel_status,created_at) VALUES(?,?,?,?,?,?,?,?,?)",
                       (username, password_hash(password), requested_role, int(stock_gb*GIB), int(stock_gb*GIB), parent_admin_id, panel_id, "ACTIVE" if panel_created else "", iso(now())))
        except sqlite3.IntegrityError: raise ApiError(409, "exists", "Cet identifiant existe déjà.") from None
        audit(admin["username"], "create_account", username, detail=f"role={requested_role}; parent={parent_admin_id or ''}")
        DB.commit(); return {"ok": True}

    if route == "/v1/admin/resellers/action" and method == "POST":
        admin = _account_from_token(headers, "admin")
        try: reseller_id = int(body.get("id"))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Revendeur invalide.") from None
        action = str(body.get("action", ""))
        if action not in ("suspend", "activate", "delete", "set-stock", "set-limit", "set-password", "notify"):
            raise ApiError(400, "bad_request", "Action de compte inconnue.")
        reseller = DB.execute("SELECT * FROM accounts WHERE id=? AND role IN ('admin','reseller')", (reseller_id,)).fetchone()
        if not reseller: raise ApiError(404, "not_found", "Revendeur introuvable.")
        if not _is_boss(admin):
            if admin["role"] != "admin" or int(reseller["parent_admin_id"] or -1) != int(admin["id"]) or reseller["role"] != "reseller":
                raise ApiError(403, "forbidden", "Ce compte est hors de votre périmètre.")
        if _is_boss(reseller) and action != "notify":
            raise ApiError(409, "protected", "Le compte principal ne peut pas être modifié ainsi.")
        if action == "notify":
            message = str(body.get("message", "")).strip()[:500]
            if not message: raise ApiError(400, "bad_request", "Message requis.")
            audit(admin["username"], "notify_account", reseller["username"], detail=message)
            DB.commit(); return {"ok": True, "notified": True}
        if action == "set-password":
            new_password = str(body.get("password", ""))
            if len(new_password) < 12: raise ApiError(400, "bad_request", "Mot de passe de 12 caractères minimum.")
            DB.execute("UPDATE accounts SET password_hash=? WHERE id=?", (password_hash(new_password), reseller_id))
            DB.execute("DELETE FROM panel_sessions WHERE account_id=?", (reseller_id,))
            audit(admin["username"], "set_password", reseller["username"])
            DB.commit(); return {"ok": True, "account": _public_account_row(reseller_id)}
        if action in ("set-stock", "set-limit"):
            try: gb = float(body.get("gigabytes"))
            except (TypeError, ValueError): raise ApiError(400, "bad_request", "Quantité invalide.") from None
            if not 0 <= gb <= 100000: raise ApiError(400, "bad_request", "Quantité invalide.")
            # C7 : 0 signifie « illimité » dans le panel. C'est un choix distinct,
            # donc refusé ici ; il ne peut pas être passé silencieusement par set-limit.
            if action == "set-limit" and gb == 0:
                raise ApiError(400, "bad_request", "La valeur 0 signifie illimité dans le panel. Choisissez un nombre de Go > 0 ou utilisez l'option illimité explicite.")
            amount = int(gb * GIB)
            if action == "set-stock":
                if _is_boss(admin):
                    DB.execute("UPDATE accounts SET stock_bytes=? WHERE id=?", (amount, reseller_id))
                else:
                    # C4 : un administrateur secondaire transfère le stock et est débité.
                    current = int(reseller["stock_bytes"])
                    delta = amount - current
                    if delta > 0:
                        if int(admin["stock_bytes"]) < delta:
                            raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant chez l'administrateur.")
                        DB.execute("UPDATE accounts SET stock_bytes=stock_bytes-? WHERE id=?", (delta, admin["id"]))
                    DB.execute("UPDATE accounts SET stock_bytes=? WHERE id=?", (amount, reseller_id))
            else:
                DB.execute("UPDATE accounts SET received_bytes=? WHERE id=?", (amount, reseller_id))
                if reseller["panel_id"]:
                    try: XNET._request("PUT", f"/admins/{reseller['panel_id']}", {"maxTrafficLimitBytes": amount})
                    except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            audit(admin["username"], action, reseller["username"], detail=f"{gb:g} Go")
            DB.commit(); return {"ok": True, "account": _public_account_row(reseller_id)}
        if action == "delete":
            if reseller["panel_id"]:
                try: XNET._request("DELETE", f"/admins/{reseller['panel_id']}")
                except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            DB.execute("DELETE FROM panel_sessions WHERE account_id=?", (reseller_id,))
            DB.execute("UPDATE accounts SET active=0 WHERE id=?", (reseller_id,))
            audit(admin["username"], "delete_account", reseller["username"])
            DB.commit(); return {"ok": True, "active": False, "account": _public_account_row(reseller_id)}
        active = 0 if action == "suspend" else 1
        DB.execute("UPDATE accounts SET active=? WHERE id=?", (active, reseller_id))
        if not active:
            DB.execute("DELETE FROM panel_sessions WHERE account_id=?", (reseller_id,))
        audit(admin["username"], action + "_reseller", reseller["username"])
        DB.commit()
        return {"ok": True, "active": bool(active), "account": _public_account_row(reseller_id)}

    if route == "/v1/admin/stock" and method == "POST":
        admin = _account_from_token(headers, "admin")
        username = str(body.get("username", ""))
        try: gb = float(body.get("gigabytes"))
        except (ValueError, TypeError): raise ApiError(400, "bad_request", "Quantité de stock invalide.") from None
        reseller = DB.execute("SELECT * FROM accounts WHERE username=? AND role='reseller' AND active=1", (username,)).fetchone()
        if not reseller or not 0 < gb <= 100000: raise ApiError(400, "bad_request", "Revendeur ou quantité invalide.")
        if not _is_boss(admin) and int(reseller["parent_admin_id"] or -1) != int(admin["id"]):
            raise ApiError(403, "forbidden", "Revendeur hors de votre périmètre.")
        amount = int(gb*GIB)
        DB.execute("UPDATE accounts SET stock_bytes=stock_bytes+?,received_bytes=received_bytes+? WHERE id=?", (amount, amount, reseller["id"]))
        audit(admin["username"], "allocate_stock", username, detail=f"{gb:g} Go")
        DB.commit(); return {"ok": True}

    if route == "/v1/admin/customers" and method == "GET":
        _require_boss(headers)
        return _find_client_plans(None, admin=True, query=urllib.parse.parse_qs(urllib.parse.urlparse(path).query).get("q", [""])[0])

    if route == "/v1/admin/servers" and method == "GET":
        _require_boss(headers)
        return [{"id": INBOUND_ID, "name": "Serveur VPN configuré", "published": bool(XNET.configured), "status": "unknown" if not XNET.configured else "configured"}]

    if route == "/v1/admin/sessions" and method == "GET":
        _require_boss(headers)
        rows = DB.execute("SELECT p.id,p.plan_name,p.customer_name,d.code device_code,p.xnet_client_id FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.status='selected' AND p.deleted_at IS NULL ORDER BY p.id DESC LIMIT 200").fetchall()
        result = []
        for row in rows:
            try: usage = XNET.usage(row["xnet_client_id"])
            except XnetUnavailable: raise ApiError(503, "vpn_unavailable", "Sessions VPN réelles indisponibles.") from None
            result.append({"planId": row["id"], "planName": row["plan_name"], "customerName": row["customer_name"], "deviceCode": row["device_code"], "activeSessions": usage["activeSessions"], "devices": usage["devices"]})
        return result

    if route == "/v1/admin/audit" and method == "GET":
        _require_boss(headers)
        return [dict(row) for row in DB.execute("SELECT * FROM audit ORDER BY id DESC LIMIT 500").fetchall()]

    if route == "/v1/admin/activity" and method == "GET":
        _require_boss(headers)
        query = urllib.parse.parse_qs(urllib.parse.urlparse(path).query)
        start_raw = (query.get("from", [""])[0] or "").strip()
        end_raw = (query.get("to", [""])[0] or "").strip()
        start = parse_time(start_raw) if start_raw else now() - timedelta(days=30)
        end = parse_time(end_raw) if end_raw else now()
        if not start or not end or end < start:
            raise ApiError(400, "bad_request", "Période invalide.")
        start_iso, end_iso = iso(start), iso(end)
        accounts = [dict(row) for row in DB.execute(
            "SELECT id,username,role,stock_bytes stockBytes,received_bytes receivedBytes,active FROM accounts ORDER BY username").fetchall()]
        activity = []
        for account in accounts:
            created = DB.execute(
                "SELECT COUNT(*) n, COALESCE(SUM(quota_bytes),0) bytes, COUNT(DISTINCT device_id) devices "
                "FROM plans WHERE owner_account=? AND deleted_at IS NULL AND created_at>=? AND created_at<=?",
                (account["id"], start_iso, end_iso)).fetchone()
            iphone = DB.execute(
                "SELECT COUNT(*) n FROM plans WHERE owner_account=? AND deleted_at IS NULL AND platform='iphone' AND created_at>=? AND created_at<=?",
                (account["id"], start_iso, end_iso)).fetchone()["n"]
            used = DB.execute(
                "SELECT COALESCE(SUM(used_bytes),0) bytes FROM plans WHERE owner_account=? AND deleted_at IS NULL",
                (account["id"],)).fetchone()["bytes"]
            audit_rows = DB.execute(
                "SELECT action,COUNT(*) n FROM audit WHERE actor=? AND created_at>=? AND created_at<=? GROUP BY action",
                (account["username"], start_iso, end_iso)).fetchall()
            actions = {str(row["action"]): int(row["n"]) for row in audit_rows}
            activity.append({
                **account,
                "plansCreated": int(created["n"]),
                "gigabytesDistributed": int(created["bytes"] or 0) / GIB,
                "customersCreated": int(created["devices"] or 0),
                "iphonePlans": int(iphone),
                "usedBytes": int(used or 0),
                "usedGigabytes": int(used or 0) / GIB,
                "actions": actions,
                "renewals": actions.get("renew", 0) + actions.get("renew_client", 0),
            })
        recent = [dict(row) for row in DB.execute(
            "SELECT actor,action,target,result,detail,created_at createdAt FROM audit "
            "WHERE created_at>=? AND created_at<=? ORDER BY id DESC LIMIT 200",
            (start_iso, end_iso)).fetchall()]
        return {"from": start_iso, "to": end_iso, "accounts": activity, "recent": recent,
                "totals": {
                    "plansCreated": sum(item["plansCreated"] for item in activity),
                    "gigabytesDistributed": sum(item["gigabytesDistributed"] for item in activity),
                    "customersCreated": sum(item["customersCreated"] for item in activity),
                    "iphonePlans": sum(item["iphonePlans"] for item in activity),
                    "renewals": sum(item["renewals"] for item in activity),
                }}

    if route == "/v1/reseller/audit" and method == "GET":
        account = _account_from_token(headers, "reseller")
        return [dict(row) for row in DB.execute("SELECT * FROM audit WHERE actor=? ORDER BY id DESC LIMIT 200", (account["username"],)).fetchall()]

    raise ApiError(404, "not_found", "Route inconnue.")


class Handler(BaseHTTPRequestHandler):
    server_version = "ZephyrAPI/2"
    def log_message(self, *_: Any) -> None:
        return

    def dispatch(self) -> None:
        request_id = secrets.token_hex(8)
        try:
            length = int(self.headers.get("Content-Length", "0") or 0)
            if length < 0 or length > MAX_BODY:
                raise ApiError(413, "too_large", "Requête trop volumineuse.")
            raw = self.rfile.read(length) if length else b"{}"
            try: body = json.loads(raw)
            except (UnicodeDecodeError, json.JSONDecodeError): raise ApiError(400, "bad_request", "JSON invalide.") from None
            with LOCK:
                result = handle(self.path, self.command, body if isinstance(body, dict) else {}, self.headers)
            if isinstance(result, tuple) and result[0] == "html":
                self.send_response(200); self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(result[1]))); self.send_header("X-Content-Type-Options", "nosniff")
                self.end_headers(); self.wfile.write(result[1]); return
            if isinstance(result, tuple) and result[0] == "asset":
                self.send_response(200); self.send_header("Content-Type", result[1])
                self.send_header("Content-Length", str(len(result[2]))); self.send_header("X-Content-Type-Options", "nosniff")
                self.send_header("Cache-Control", "public, max-age=86400")
                self.end_headers(); self.wfile.write(result[2]); return
            code = 200
        except ApiError as error:
            code, result = error.status, {"error": error.code, "message": error.message, "requestId": request_id}
        except Exception:
            # Pas d'exception brute dans les journaux: erreurs urllib/SQLite peuvent contenir des détails internes.
            code, result = 500, {"error": "server_error", "message": "Erreur interne.", "requestId": request_id}
        data = json.dumps(result, ensure_ascii=False, separators=(",", ":")).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        self.end_headers()
        self.wfile.write(data)

    do_GET = dispatch
    do_POST = dispatch


if __name__ == "__main__":
    ThreadingHTTPServer((LISTEN_HOST, LISTEN_PORT), Handler).serve_forever()
