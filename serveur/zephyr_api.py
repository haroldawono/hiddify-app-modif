#!/usr/bin/env python3
"""API Zéphyr lot 2. Pas de configuration VPN synthétique : X-Net est la source d'accès.

Le service n'est exploitable en production qu'avec PANEL_URL, PANEL_ADMIN_USER,
PANEL_ADMIN_PASSWORD, INBOUND_ID et PUBLIC_HOST configurés. Toutes les erreurs
X-Net échouent en fermeture et les secrets ne sont jamais consignés.
"""
from __future__ import annotations

import hashlib
import hmac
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
PUBLIC_PORT = int(ENV("PUBLIC_PORT", "443"))
WS_PATH = ENV("WS_PATH", "/vless")
LOCK = threading.RLock()
MAX_BODY = 64 * 1024
KEY_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
GIB = 1024**3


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
          role TEXT NOT NULL CHECK(role IN ('admin','reseller')), stock_bytes INTEGER NOT NULL DEFAULT 0 CHECK(stock_bytes>=0),
          received_bytes INTEGER NOT NULL DEFAULT 0 CHECK(received_bytes>=0), active INTEGER NOT NULL DEFAULT 1,
          panel_until TEXT, created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS devices(
          id INTEGER PRIMARY KEY, code TEXT UNIQUE NOT NULL, customer_name TEXT NOT NULL DEFAULT '',
          created_at TEXT NOT NULL, last_seen TEXT);
        CREATE TABLE IF NOT EXISTS plans(
          id INTEGER PRIMARY KEY, owner_account INTEGER NOT NULL REFERENCES accounts(id),
          device_id INTEGER NOT NULL REFERENCES devices(id), customer_name TEXT NOT NULL,
          plan_name TEXT NOT NULL, network TEXT NOT NULL DEFAULT '', quota_bytes INTEGER NOT NULL CHECK(quota_bytes>0),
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
        CREATE TABLE IF NOT EXISTS user_events(
          id INTEGER PRIMARY KEY, device_id INTEGER NOT NULL REFERENCES devices(id), level TEXT NOT NULL,
          title TEXT NOT NULL, message TEXT NOT NULL, metadata TEXT NOT NULL DEFAULT '{}', created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS activation_attempts(
          device_code TEXT PRIMARY KEY,
          attempts INTEGER NOT NULL DEFAULT 0,
          locked_until TEXT,
          updated_at TEXT NOT NULL);
        CREATE INDEX IF NOT EXISTS plans_device_idx ON plans(device_id, id);
        CREATE INDEX IF NOT EXISTS plans_owner_idx ON plans(owner_account, id);
        CREATE INDEX IF NOT EXISTS tickets_device_idx ON tickets(device_id);
        CREATE INDEX IF NOT EXISTS events_device_idx ON user_events(device_id, id DESC);
        """)
        # Ajouts non destructifs pour les bases Lot 2 plus anciennes, sans réinitialiser les données.
        for table, additions in {
            "accounts": {"stock_bytes": "INTEGER NOT NULL DEFAULT 0", "received_bytes": "INTEGER NOT NULL DEFAULT 0", "active": "INTEGER NOT NULL DEFAULT 1", "panel_until": "TEXT"},
            "devices": {"customer_name": "TEXT NOT NULL DEFAULT ''", "last_seen": "TEXT"},
            "plans": {"used_bytes": "INTEGER NOT NULL DEFAULT 0", "duration_days": "INTEGER NOT NULL DEFAULT 30", "starts_at": "TEXT", "expires_at": "TEXT", "status": "TEXT NOT NULL DEFAULT 'legacy_unverified'", "paid": "INTEGER NOT NULL DEFAULT 1", "activation_key_hash": "TEXT", "activation_key_tail": "TEXT NOT NULL DEFAULT ''", "xnet_client_id": "TEXT", "inbound_id": "TEXT", "bound_device_id": "INTEGER", "deleted_at": "TEXT", "migration_note": "TEXT"},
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
                               (values["id"], values["username"], saved_hash, values.get("role") if values.get("role") in ("admin", "reseller") else "reseller", stock, 0, 1, values.get("panel_until"), values.get("created_at") or iso(now())))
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
        DB.execute("INSERT OR IGNORE INTO schema_migrations(version,applied_at) VALUES(3,?)", (iso(now()),))
        # PANEL_ADMIN_* sont exclusivement les identifiants de l'API du panel VPN.
        # Ils ne doivent jamais créer implicitement un compte de connexion Zéphyr.
        DB.commit()


migrate()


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

    def _request(self, method: str, path: str, data: dict | None = None, retry: bool = True) -> Any:
        if not self.configured:
            raise XnetUnavailable("La liaison au panneau VPN n’est pas configurée.")
        token = self._login() if path != "/auth/login" else None
        headers = {"Accept": "application/json", "Content-Type": "application/json"}
        if token:
            headers["Authorization"] = "Bearer " + token
        body = json.dumps(data, separators=(",", ":")).encode() if data is not None else None
        request = urllib.request.Request(self.base_url + path, data=body, headers=headers, method=method)
        try:
            with urllib.request.urlopen(request, timeout=15) as response:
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
        return verified

    def delete_client(self, client_id: str) -> None:
        self._request("DELETE", f"/inbounds/{urllib.parse.quote(self.inbound_id, safe='')}/clients/{urllib.parse.quote(client_id, safe='')}")

    def config_link(self, client_id: str, remark: str) -> str:
        query = urllib.parse.urlencode({"host": PUBLIC_HOST, "remark": remark})
        result = self._request("GET", f"/inbounds/{urllib.parse.quote(self.inbound_id, safe='')}/clients/{urllib.parse.quote(client_id, safe='')}/link?{query}")
        link = result.get("conf") or result.get("link") if isinstance(result, dict) else None
        if not isinstance(link, str) or not link.lower().startswith(("vless://", "vmess://", "trojan://", "hysteria2://", "tuic://")):
            raise XnetUnavailable("X-Net n’a pas fourni une configuration client reconnue.")
        return link

    def usage(self, client_id: str) -> dict:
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

    def kick(self, client_id: str) -> None:
        result = self._request("POST", f"/traffic/singbox/clients/{urllib.parse.quote(client_id, safe='')}/kick")
        if isinstance(result, dict) and result.get("success") is False:
            raise XnetUnavailable("X-Net n’a pas confirmé la fermeture des sessions.")


XNET: XnetAdapter = XnetAdapter()


def _account_from_token(headers: Any, role: str | None = None) -> sqlite3.Row:
    raw = str(headers.get("Authorization", ""))
    token = raw[7:] if raw.startswith("Bearer ") else ""
    digest = hashlib.sha256(token.encode()).hexdigest() if token else ""
    row = DB.execute("SELECT a.* FROM accounts a JOIN panel_sessions s ON s.account_id=a.id WHERE s.token_hash=? AND s.expires_at>? AND a.active=1",
                     (digest, iso(now()))).fetchone() if token else None
    if row is None:
        raise ApiError(401, "auth", "Connexion requise ou expirée.")
    if role and row["role"] != role and row["role"] != "admin":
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
    if used >= int(row["quota_bytes"]):
        return "quotaExhausted"
    return "active" if selected else ("available" if status == "available" else "selected")


def _public_plan(row: sqlite3.Row, selected: bool = False, used: int | None = None) -> dict:
    state = _plan_state(row, selected, used)
    quota = int(row["quota_bytes"])
    actual_used = int(used if used is not None else row["used_bytes"])
    return {"id": row["id"], "subscriptionKey": str(row["id"]), "keyTail": "••••-" + row["activation_key_tail"],
            "status": state, "customerName": row["customer_name"], "planName": row["plan_name"],
            "deviceCode": row["device_code"], "quotaBytes": quota, "usedBytes": min(actual_used, quota),
            "remainingBytes": max(0, quota - actual_used), "expiresAt": row["expires_at"],
            "network": row["network"], "createdAt": row["created_at"], "startsAt": row["starts_at"]}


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


_ACTIVATION_MAX_ATTEMPTS = 5
_ACTIVATION_LOCK_SECONDS = 10 * 60


def _assert_activation_lock(device_code: str) -> None:
    row = DB.execute("SELECT locked_until FROM activation_attempts WHERE device_code=?", (device_code,)).fetchone()
    if row is None or not row["locked_until"]:
        return
    locked_until = parse_time(row["locked_until"])
    if locked_until is not None and locked_until > now():
        raise ApiError(429, "too_many_attempts", "Trop d'essais. Attends 10 minutes.")


def _register_activation_failure(device_code: str) -> None:
    row = DB.execute("SELECT attempts FROM activation_attempts WHERE device_code=?", (device_code,)).fetchone()
    attempts = int(row["attempts"]) + 1 if row else 1
    locked_until = iso(now() + timedelta(seconds=_ACTIVATION_LOCK_SECONDS)) if attempts >= _ACTIVATION_MAX_ATTEMPTS else None
    DB.execute(
        "INSERT INTO activation_attempts(device_code,attempts,locked_until,updated_at) VALUES(?,?,?,?) "
        "ON CONFLICT(device_code) DO UPDATE SET attempts=excluded.attempts, locked_until=excluded.locked_until, updated_at=excluded.updated_at",
        (device_code, attempts, locked_until, iso(now())),
    )
    DB.commit()


def _clear_activation_failures(device_code: str) -> None:
    DB.execute("DELETE FROM activation_attempts WHERE device_code=?", (device_code,))
    DB.commit()


def _create_plan(account: sqlite3.Row, body: dict) -> dict:
    device_code = valid_device(body.get("deviceCode"))
    customer_name = str(body.get("customerName", "")).strip()[:120]
    plan_name = str(body.get("planName", "")).strip()[:120]
    network = str(body.get("network", "")).strip()[:60]
    try:
        gigabytes = float(body.get("gigabytes"))
        days = int(body.get("days"))
    except (ValueError, TypeError):
        raise ApiError(400, "bad_request", "Go et durée sont invalides.") from None
    if not device_code or not customer_name or not 0 < gigabytes <= 1000 or not 1 <= days <= 3650:
        raise ApiError(400, "bad_request", "Code appareil, nom, quota positif et durée valide obligatoires.")
    quota = int(gigabytes * GIB)
    if account["role"] != "admin" and int(account["stock_bytes"]) < quota:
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
                plan_name = f"Pack {gigabytes:g} Go · {days} jours"
            cur = DB.execute("""INSERT INTO plans(owner_account,device_id,customer_name,plan_name,network,quota_bytes,duration_days,
              status,activation_key_hash,activation_key_tail,xnet_client_id,inbound_id,created_at)
              VALUES(?,?,?,?,?,?,?,'available',?,?,?,?,?)""",
              (account["id"], device_id, customer_name, plan_name, network, quota, days,
               key_hash(key), key.replace("-", "")[-4:], client_id, INBOUND_ID, iso(now())))
            plan_id = int(cur.lastrowid)
            if account["role"] != "admin":
                changed = DB.execute("UPDATE accounts SET stock_bytes=stock_bytes-? WHERE id=? AND stock_bytes>=?", (quota, account["id"], quota)).rowcount
                if changed != 1:
                    raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
            audit(account["username"], "create_plan", f"plan:{plan_id}", detail=f"{gigabytes:g} Go; {days} jours; appareil {device_code}")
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
            raise ApiError(500, "server_error", "Création du forfait impossible; aucune vente confirmée.") from None
    row = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=?", (plan_id,)).fetchone()
    return {"ok": True, "plan": _public_plan(row), "activationKey": key}


def _find_client_plans(account: sqlite3.Row | None, admin: bool = False, query: str = "") -> list[dict]:
    base = "SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.deleted_at IS NULL"
    params: list[Any] = []
    if not admin:
        base += " AND p.owner_account=?"; params.append(account["id"])
    if query:
        base += " AND (lower(p.customer_name) LIKE ? OR lower(d.code) LIKE ? OR lower(p.plan_name) LIKE ? OR p.activation_key_tail LIKE ?)"
        q = "%" + query.lower()[:100] + "%"; params.extend([q, q, q, query[-4:]])
    base += " ORDER BY p.id DESC LIMIT 500"
    rows = DB.execute(base, params).fetchall()
    current = {int(row["device_id"]): int(row["selected_plan_id"]) for row in DB.execute(
        "SELECT device_id,selected_plan_id FROM tickets WHERE expires_at>?", (iso(now()),)).fetchall()}
    return [_public_plan(row, current.get(int(row["device_id"])) == int(row["id"])) for row in rows]


def handle(path: str, method: str, body: dict | None = None, headers: Any = None) -> Any:
    body = body if isinstance(body, dict) else {}
    headers = headers or {}
    route = urllib.parse.urlparse(path).path
    if route == "/health" and method == "GET":
        return {"ok": True, "service": "zephyr-api", "vpnConfigured": bool(XNET.configured), "time": iso(now())}
    if route in ("/", "/espace") and method == "GET":
        try: return ("html", Path(__file__).with_name("panel.html").read_bytes())
        except OSError: raise ApiError(503, "panel_unavailable", "Panneau web indisponible.") from None
    if route == "/iphone" and method == "GET":
        try: return ("html", Path(__file__).with_name("iphone.html").read_bytes())
        except OSError: raise ApiError(503, "iphone_portal_unavailable", "Portail iPhone indisponible.") from None

    if route == "/v1/reseller/login" and method == "POST":
        username = str(body.get("username", "")).strip()
        password = str(body.get("password", ""))
        account = DB.execute("SELECT * FROM accounts WHERE username=? AND active=1", (username,)).fetchone()
        if not account or not password_matches(password, account["password_hash"]):
            raise ApiError(401, "auth", "Identifiant ou mot de passe incorrect.")
        token = secrets.token_urlsafe(36)
        DB.execute("INSERT INTO panel_sessions(token_hash,account_id,expires_at,created_at) VALUES(?,?,?,?)",
                   (hashlib.sha256(token.encode()).hexdigest(), account["id"], iso(now()+timedelta(hours=12)), iso(now())))
        audit(username, "login", f"account:{account['id']}")
        DB.commit()
        return {"token": token, "admin": account["role"] == "admin", "role": account["role"]}

    if route == "/v1/me" and method == "GET":
        account = _account_from_token(headers)
        return {"id": account["id"], "username": account["username"], "role": account["role"],
                "stockBytes": account["stock_bytes"], "receivedBytes": account["received_bytes"],
                "active": bool(account["active"])}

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
        # Le code ZP est un identifiant de rapprochement, pas un secret ni une preuve
        # d'identité. Cette route publique ne doit donc jamais exposer le nom du client,
        # les forfaits, leurs statuts détaillés ou une clé active à partir du seul code.
        device_code = valid_device(body.get("deviceCode"))
        if not device_code:
            raise ApiError(400, "bad_request", "Code appareil invalide.")
        device = DB.execute("SELECT id FROM devices WHERE code=?", (device_code,)).fetchone()
        return {
            "status": "associated" if device is not None else "pending",
            "deviceCode": device_code,
            "canActivate": False,
            "message": "Code enregistré. La clé d’activation reste nécessaire." if device is not None
                       else "Code en attente d’association par le revendeur.",
        }

    if route == "/v1/iphone" and method == "POST":
        # Le portail iPhone ne crée pas un nouvel identifiant d'appareil : il
        # réutilise le code déjà associé à la clé par le revendeur.
        license_key = normalize_key(body.get("key") or body.get("licenseKey"))
        if len(license_key) != 12:
            raise ApiError(400, "invalid_key", "Format de clé invalide.")
        raw_device = body.get("deviceCode") or headers.get("X-Device")
        device_code = valid_device(raw_device) if raw_device else None
        if raw_device and not device_code:
            raise ApiError(400, "bad_device", "Code appareil invalide.")
        if device_code is None:
            assigned = DB.execute(
                "SELECT d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.activation_key_hash=? AND p.deleted_at IS NULL",
                (key_hash(license_key),),
            ).fetchone()
            if assigned is None:
                raise ApiError(404, "invalid_key", "Clé d’activation inconnue.")
            device_code = assigned["device_code"]
        iphone_body = dict(body)
        iphone_body["key"] = license_key
        iphone_body["deviceCode"] = device_code
        activated = handle("/v1/activate", "POST", iphone_body, headers)
        return {"status": "active", "deviceCode": device_code,
                "customerName": activated["customerName"], "planName": next(
                    (plan["planName"] for plan in activated["plans"] if plan["subscriptionKey"] == activated["activeKey"]), "Forfait Zéphyr"),
                "expiresAt": next((plan["expiresAt"] for plan in activated["plans"] if plan["subscriptionKey"] == activated["activeKey"]), None),
                "connectionProfile": activated["connectionProfile"]}

    if route == "/v1/activate" and method == "POST":
        license_key = normalize_key(body.get("key") or body.get("licenseKey"))
        device_code = valid_device(body.get("deviceCode") or headers.get("X-Device"))
        key = key_hash(license_key)
        if not device_code:
            raise ApiError(400, "device_required", "Code appareil ZP-XXXXXX requis.")
        _assert_activation_lock(device_code)
        try:
            if len(license_key) != 12:
                raise ApiError(400, "invalid_key", "Format de clé invalide.")
            with LOCK:
                row = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.activation_key_hash=? AND p.deleted_at IS NULL", (key,)).fetchone()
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
                    if used >= int(row["quota_bytes"]):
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
                    _clear_activation_failures(device_code)
                    return _session_payload(ticket, ticket_expiry, int(row["device_id"]), int(row["id"]), config, live_usage=True)
                except ApiError:
                    raise
                except XnetUnavailable as error:
                    DB.rollback()
                    raise ApiError(503, "vpn_unavailable", str(error)) from None
        except ApiError:
            DB.rollback()
            _register_activation_failure(device_code)
            raise
        except XnetUnavailable as error:
            DB.rollback()
            _register_activation_failure(device_code)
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
            raise ApiError(503, "vpn_unavailable", str(error)) from None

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
            if usage["usedBytes"] >= int(chosen["quota_bytes"]): raise ApiError(409, "quota_exhausted", "Le quota est épuisé.")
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
        account = _account_from_token(headers, "reseller")
        count = DB.execute("SELECT COUNT(DISTINCT device_id) n FROM plans WHERE owner_account=? AND deleted_at IS NULL", (account["id"],)).fetchone()["n"]
        active = DB.execute("SELECT COUNT(*) n FROM plans WHERE owner_account=? AND status='selected' AND deleted_at IS NULL", (account["id"],)).fetchone()["n"]
        return {"stockBytes": account["stock_bytes"], "receivedBytes": account["received_bytes"], "customers": count,
                "activePlans": active, "vpnConfigured": bool(XNET.configured)}

    if route == "/v1/reseller/customers" and method == "GET":
        account = _account_from_token(headers, "reseller")
        q = urllib.parse.parse_qs(urllib.parse.urlparse(path).query).get("q", [""])[0]
        return _find_client_plans(account, query=q)

    if route == "/v1/reseller/customers" and method == "POST":
        account = _account_from_token(headers, "reseller")
        return _create_plan(account, body)

    if route == "/v1/reseller/action" and method == "POST":
        account = _account_from_token(headers, "reseller")
        try: plan_id = int(body.get("id"))
        except (ValueError, TypeError): raise ApiError(400, "bad_request", "Forfait invalide.") from None
        plan = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=? AND p.deleted_at IS NULL", (plan_id,)).fetchone()
        if not plan or (account["role"] != "admin" and plan["owner_account"] != account["id"]):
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
        else: raise ApiError(400, "bad_request", "Action inconnue.")
        audit(account["username"], action, f"plan:{plan_id}")
        DB.commit()
        return {"ok": True}

    if route == "/v1/admin/overview" and method == "GET":
        account = _account_from_token(headers, "admin")
        return {"customers": DB.execute("SELECT COUNT(DISTINCT device_id) n FROM plans WHERE deleted_at IS NULL").fetchone()["n"],
                "activePlans": DB.execute("SELECT COUNT(*) n FROM plans WHERE status='selected' AND deleted_at IS NULL").fetchone()["n"],
                "resellers": DB.execute("SELECT COUNT(*) n FROM accounts WHERE role='reseller' AND active=1").fetchone()["n"],
                "vpnConfigured": bool(XNET.configured)}

    if route == "/v1/admin/resellers" and method == "GET":
        _account_from_token(headers, "admin")
        return [dict(row) for row in DB.execute("SELECT id,username,role,stock_bytes stockBytes,received_bytes receivedBytes,active,created_at createdAt FROM accounts WHERE role='reseller' ORDER BY username").fetchall()]

    if route == "/v1/admin/resellers" and method == "POST":
        admin = _account_from_token(headers, "admin")
        username, password = str(body.get("username", "")).strip(), str(body.get("password", ""))
        try: stock_gb = float(body.get("gigabytes", 0))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Stock invalide.") from None
        if not re.fullmatch(r"[A-Za-z0-9_.-]{3,64}", username) or len(password) < 12 or not 0 <= stock_gb <= 100000:
            raise ApiError(400, "bad_request", "Identifiant invalide, mot de passe de 12 caractères minimum et stock valide requis.")
        try:
            DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,created_at) VALUES(?,?,'reseller',?,?,?)",
                       (username, password_hash(password), int(stock_gb*GIB), int(stock_gb*GIB), iso(now())))
        except sqlite3.IntegrityError: raise ApiError(409, "exists", "Cet identifiant existe déjà.") from None
        audit(admin["username"], "create_reseller", username)
        DB.commit(); return {"ok": True}

    if route == "/v1/admin/resellers/action" and method == "POST":
        admin = _account_from_token(headers, "admin")
        try: reseller_id = int(body.get("id"))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Revendeur invalide.") from None
        action = str(body.get("action", ""))
        if action not in ("suspend", "activate"):
            raise ApiError(400, "bad_request", "Action de compte inconnue.")
        reseller = DB.execute("SELECT * FROM accounts WHERE id=? AND role='reseller'", (reseller_id,)).fetchone()
        if not reseller: raise ApiError(404, "not_found", "Revendeur introuvable.")
        active = 0 if action == "suspend" else 1
        DB.execute("UPDATE accounts SET active=? WHERE id=?", (active, reseller_id))
        if not active:
            DB.execute("DELETE FROM panel_sessions WHERE account_id=?", (reseller_id,))
        audit(admin["username"], action + "_reseller", reseller["username"])
        DB.commit()
        return {"ok": True, "active": bool(active)}

    if route == "/v1/admin/stock" and method == "POST":
        admin = _account_from_token(headers, "admin")
        username = str(body.get("username", ""))
        try: gb = float(body.get("gigabytes"))
        except (ValueError, TypeError): raise ApiError(400, "bad_request", "Quantité de stock invalide.") from None
        reseller = DB.execute("SELECT * FROM accounts WHERE username=? AND role='reseller' AND active=1", (username,)).fetchone()
        if not reseller or not 0 < gb <= 100000: raise ApiError(400, "bad_request", "Revendeur ou quantité invalide.")
        amount = int(gb*GIB)
        DB.execute("UPDATE accounts SET stock_bytes=stock_bytes+?,received_bytes=received_bytes+? WHERE id=?", (amount, amount, reseller["id"]))
        audit(admin["username"], "allocate_stock", username, detail=f"{gb:g} Go")
        DB.commit(); return {"ok": True}

    if route == "/v1/admin/customers" and method == "GET":
        _account_from_token(headers, "admin")
        return _find_client_plans(None, admin=True, query=urllib.parse.parse_qs(urllib.parse.urlparse(path).query).get("q", [""])[0])

    if route == "/v1/admin/servers" and method == "GET":
        _account_from_token(headers, "admin")
        return [{"id": INBOUND_ID, "name": "Serveur VPN configuré", "published": bool(XNET.configured), "status": "unknown" if not XNET.configured else "configured"}]

    if route == "/v1/admin/sessions" and method == "GET":
        _account_from_token(headers, "admin")
        rows = DB.execute("SELECT p.id,p.plan_name,p.customer_name,d.code device_code,p.xnet_client_id FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.status='selected' AND p.deleted_at IS NULL ORDER BY p.id DESC LIMIT 200").fetchall()
        result = []
        for row in rows:
            try: usage = XNET.usage(row["xnet_client_id"])
            except XnetUnavailable: raise ApiError(503, "vpn_unavailable", "Sessions VPN réelles indisponibles.") from None
            result.append({"planId": row["id"], "planName": row["plan_name"], "customerName": row["customer_name"], "deviceCode": row["device_code"], "activeSessions": usage["activeSessions"], "devices": usage["devices"]})
        return result

    if route == "/v1/admin/audit" and method == "GET":
        _account_from_token(headers, "admin")
        return [dict(row) for row in DB.execute("SELECT * FROM audit ORDER BY id DESC LIMIT 500").fetchall()]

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
                self.send_header("Cache-Control", "no-store"); self.send_header("Referrer-Policy", "no-referrer")
                self.send_header("X-Frame-Options", "DENY")
                self.end_headers(); self.wfile.write(result[1]); return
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
