#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""API Zephyr lot 2. Pas de configuration VPN synthetique : X-Net est la source d'acces.

Le service n'est exploitable en production qu'avec PANEL_URL, PANEL_ADMIN_USER,
PANEL_ADMIN_PASSWORD, INBOUND_ID et PUBLIC_HOST configurÃ©s. Toutes les erreurs
X-Net Ã©chouent en fermeture et les secrets ne sont jamais consignÃ©s.
"""
from __future__ import annotations

# -*- coding: utf-8 -*-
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
PANEL_AUTH_PATH = ENV("PANEL_AUTH_PATH", "/auth/login").rstrip("/")
PUBLIC_PORT = int(ENV("PUBLIC_PORT", "443"))
WS_PATH = ENV("WS_PATH", "/vless")
LOCK = threading.RLock()
MAX_BODY = 64 * 1024
KEY_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
GIB = 1024**3
XNET_REQUEST_TIMEOUT = int(ENV("XNET_REQUEST_TIMEOUT", "5"))
_XNET_CACHE: dict[str, tuple[float, Any]] = {}
_XNET_CACHE_LOCK = threading.Lock()


def _xnet_cached(key: str, ttl: float, fetch):
    """Retourne une valeur en cache si elle n'est pas expirÃ©e, sinon appelle fetch."""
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
          test_plan INTEGER NOT NULL DEFAULT 0, deleted_at TEXT, migration_note TEXT, created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS tickets(
          token_hash TEXT PRIMARY KEY, device_id INTEGER NOT NULL REFERENCES devices(id),
          selected_plan_id INTEGER NOT NULL REFERENCES plans(id), expires_at TEXT NOT NULL, created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS audit(
          id INTEGER PRIMARY KEY, actor TEXT NOT NULL, action TEXT NOT NULL, target TEXT NOT NULL,
          result TEXT NOT NULL, detail TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS user_events(
          id INTEGER PRIMARY KEY, device_id INTEGER NOT NULL REFERENCES devices(id), level TEXT NOT NULL,
          title TEXT NOT NULL, message TEXT NOT NULL, metadata TEXT NOT NULL DEFAULT '{}', created_at TEXT NOT NULL);
        CREATE INDEX IF NOT EXISTS plans_device_idx ON plans(device_id, id);
        CREATE INDEX IF NOT EXISTS plans_owner_idx ON plans(owner_account, id);
        CREATE INDEX IF NOT EXISTS tickets_device_idx ON tickets(device_id);
        CREATE INDEX IF NOT EXISTS events_device_idx ON user_events(device_id, id DESC);
        CREATE TABLE IF NOT EXISTS settings(
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL,
          updated_at TEXT NOT NULL
        );
        """)
        # Ajouts non destructifs pour les bases Lot 2 plus anciennes, sans rÃ©initialiser les donnÃ©es.
        for table, additions in {
            "accounts": {"stock_bytes": "INTEGER NOT NULL DEFAULT 0", "received_bytes": "INTEGER NOT NULL DEFAULT 0", "active": "INTEGER NOT NULL DEFAULT 1", "panel_until": "TEXT", "display_name": "TEXT", "whatsapp": "TEXT"},
            "devices": {"customer_name": "TEXT NOT NULL DEFAULT ''", "last_seen": "TEXT"},
            "plans": {"used_bytes": "INTEGER NOT NULL DEFAULT 0", "duration_days": "INTEGER NOT NULL DEFAULT 30", "starts_at": "TEXT", "expires_at": "TEXT", "status": "TEXT NOT NULL DEFAULT 'legacy_unverified'", "paid": "INTEGER NOT NULL DEFAULT 1", "activation_key_hash": "TEXT", "activation_key_tail": "TEXT NOT NULL DEFAULT ''", "xnet_client_id": "TEXT", "inbound_id": "TEXT", "bound_device_id": "INTEGER", "test_plan": "INTEGER NOT NULL DEFAULT 0", "deleted_at": "TEXT", "migration_note": "TEXT"},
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
                # Tables complémentaires Lot 2 (activation attempts uniquement).
        DB.execute("CREATE TABLE IF NOT EXISTS activation_attempts(id INTEGER PRIMARY KEY, device_code TEXT NOT NULL, failed_at TEXT NOT NULL, UNIQUE(device_code))")
        DB.execute("INSERT OR IGNORE INTO schema_migrations(version,applied_at) VALUES(3,?)", (iso(now()),))
# PANEL_ADMIN_* sont exclusivement les identifiants de l'API du panel VPN.
        # Ils ne doivent jamais crÃ©er implicitement un compte de connexion ZÃ©phyr.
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

    @property
    def configured_for_auth(self) -> bool:
        return bool(self.base_url and self.username and self.password)
    def _request(self, method: str, path: str, data: dict | None = None, retry: bool = True, external_token: str | None = None) -> Any:
        if not self.configured and path not in ("/auth/login", "/me"):
            raise XnetUnavailable("La liaison au panneau VPN nâest pas configurÃ©e.")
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
            raise XnetUnavailable(f"Le panneau VPN a refusÃ© lâopÃ©ration (HTTP {error.code}).") from None
        except (urllib.error.URLError, TimeoutError, OSError, json.JSONDecodeError):
            raise XnetUnavailable("Le panneau VPN est injoignable ou sa rÃ©ponse est invalide.") from None

    def _login(self) -> str:
        with self._token_lock:
            if self._token:
                return self._token
            response = self._request("POST", "/auth/login", {"username": self.username, "password": self.password}, retry=False)
            token = response.get("token") if isinstance(response, dict) else None
            if not token:
                raise XnetUnavailable("Le panneau VPN nâa pas fourni de session valide.")
            self._token = str(token)
            return self._token

    def _inbounds(self) -> list[dict]:
        result = self._request("GET", "/inbounds")
        if not isinstance(result, list):
            raise XnetUnavailable("Le panneau VPN a retournÃ© une liste de serveurs invalide.")
        return result

    def inbound(self) -> dict:
        for item in self._inbounds():
            if str(item.get("id")) == self.inbound_id:
                return item
        raise XnetUnavailable("Le serveur VPN configurÃ© est introuvable dans le panneau.")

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
            raise XnetUnavailable("Le protocole du serveur configurÃ© nâest pas pris en charge.")
        inbound_id = urllib.parse.quote(self.inbound_id, safe="")
        result = self._request("POST", f"/inbounds/{inbound_id}/clients", {
            "username": username, "status": "disabled", "trafficLimitBytes": quota_bytes,
            "autoDisableOnTrafficExhaust": True, "autoDisableOnExpiration": True,
            "deviceLimit": 1, "maxConnections": 1,
        })
        client_id = result.get("id") if isinstance(result, dict) else None
        client = self.find_client(str(client_id) if client_id else None, username)
        if not client or (not client.get("uuid") and protocol in {"VLESS", "VMESS"}):
            raise XnetUnavailable("X-Net nâa pas confirmÃ© la crÃ©ation du client VPN.")

        # Le contrat X-Net indique qu'un client POST est actif par dÃ©faut.
        # Le champ status envoyÃ© au POST n'est donc pas considÃ©rÃ© comme une preuve.
        # Forcer la dÃ©sactivation via PUT puis relire l'inbound avant de rendre le forfait disponible.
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
                    raise XnetUnavailable("X-Net nâa pas confirmÃ© la dÃ©sactivation du nouveau client; vente refusÃ©e.") from None
        if not self._client_is_disabled(client):
            try:
                self.delete_client(str(client["id"]))
            except XnetUnavailable:
                pass
            raise XnetUnavailable("Le nouveau client VPN est restÃ© actif; vente refusÃ©e.")
        return client

    def update_client(self, client_id: str, **changes: Any) -> dict:
        client = self.find_client(client_id=client_id)
        if not client:
            raise XnetUnavailable("Le client VPN liÃ© au forfait est introuvable.")
        payload = dict(client)
        payload.update(changes)
        self._request("PUT", f"/inbounds/{urllib.parse.quote(self.inbound_id, safe='')}/clients/{urllib.parse.quote(client_id, safe='')}", payload)
        verified = self.find_client(client_id=client_id)
        if not verified:
            raise XnetUnavailable("X-Net nâa pas confirmÃ© la modification du client VPN.")
        if "status" in changes and str(verified.get("status") or "").lower() != str(changes["status"]).lower():
            raise XnetUnavailable("X-Net nâa pas confirmÃ© le nouvel Ã©tat du client VPN.")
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
                raise XnetUnavailable("X-Net nâa pas fourni une configuration client reconnue.")
            return link
        return _xnet_cached(f"config_link:{client_id}:{remark}", 300, fetch)

    def usage(self, client_id: str) -> dict:
        def fetch():
            client = self.find_client(client_id=client_id)
            if not client:
                raise XnetUnavailable("Le client VPN liÃ© au forfait est introuvable.")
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
                raise XnetUnavailable("X-Net ne fournit pas de compteur de trafic vÃ©rifiable pour ce client.")
            response = self._request("GET", f"/traffic/singbox/clients/{urllib.parse.quote(client_id, safe='')}/devices")
            devices = response.get("devices", []) if isinstance(response, dict) else response
            if not isinstance(devices, list):
                raise XnetUnavailable("X-Net a retournÃ© une liste dâappareils invalide.")
            sessions = sum(max(0, int(item.get("connections") or 0)) for item in devices if isinstance(item, dict))
            if sessions == 0:
                sessions = int(client.get("activeSessions") or client.get("onlineSessions") or 0)
            return {"usedBytes": max(0, int(used)), "activeSessions": sessions, "devices": devices}
        return _xnet_cached(f"usage:{client_id}", 30, fetch)

    def kick(self, client_id: str) -> None:
        result = self._request("POST", f"/traffic/singbox/clients/{urllib.parse.quote(client_id, safe='')}/kick")
        if isinstance(result, dict) and result.get("success") is False:
            raise XnetUnavailable("X-Net nâa pas confirmÃ© la fermeture des sessions.")
        _xnet_invalidate(f"usage:{client_id}")
        _xnet_invalidate_prefix(f"config_link:{client_id}:")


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
    if role not in ("reseller", "agent", "admin", "reseller / agent", "super admin", "superadmin"):
        return None
    if "reseller" in role or "agent" in role:
        role = "reseller"
    elif "admin" in role:
        role = "admin"
    return {"id": None, "username": username_panel, "role": role}


def _account_from_token(headers: Any, role: str | None = None) -> sqlite3.Row:
    raw = str(headers.get("Authorization", ""))
    token = raw[7:] if raw.startswith("Bearer ") else ""
    digest = hashlib.sha256(token.encode()).hexdigest() if token else ""
    row = DB.execute("SELECT a.* FROM accounts a JOIN panel_sessions s ON s.account_id=a.id WHERE s.token_hash=? AND s.expires_at>? AND a.active=1",
                     (digest, iso(now()))).fetchone() if token else None
    if row is None:
        raise ApiError(401, "auth", "Connexion requise ou expirÃ©e.")
    if role and row["role"] != role and row["role"] != "admin":
        raise ApiError(403, "forbidden", "AccÃ¨s refusÃ© pour ce rÃ´le.")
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
        raise ApiError(401, "session_revoked", "Session invalide ou rÃ©voquÃ©e.")
    if row["device_id"] != row["plan_device"]:
        raise ApiError(403, "deviceMismatch", "Cette session nâest pas liÃ©e Ã  cet appareil.")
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
    return {"id": row["id"], "subscriptionKey": str(row["id"]), "keyTail": "â¢â¢â¢â¢-" + row["activation_key_tail"],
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
        raise ApiError(409, "legacy_unverified", "Ce forfait historique nâa pas de client X-Net vÃ©rifiÃ©.")
    try:
        value = XNET.usage(row["xnet_client_id"])
        used = value["usedBytes"]
        DB.execute("UPDATE plans SET used_bytes=? WHERE id=?", (used, plan_id)); DB.commit()
    except XnetUnavailable:
        raise ApiError(503, "vpn_unavailable", "La consommation rÃ©elle est temporairement indisponible.") from None
    return {"usedBytes": used, "quotaBytes": int(row["quota_bytes"]),
            "remainingBytes": max(0, int(row["quota_bytes"]) - used),
            "activeSessions": value["activeSessions"], "devices": value["devices"],
            "sampledAt": iso(now()), "source": "xnet-singbox"}


def _new_key() -> str:
    raw = "".join(secrets.choice(KEY_ALPHABET) for _ in range(12))
    return "-".join(raw[i:i+4] for i in (0, 4, 8))


def _create_plan(account: sqlite3.Row, body: dict) -> dict:
    device_code = valid_device(body.get("deviceCode"))
    customer_name = str(body.get("customerName", "")).strip()[:120]
    plan_name = str(body.get("planName", "")).strip()[:120]
    network = str(body.get("network", "")).strip()[:60]
    try:
        gigabytes = float(body.get("gigabytes"))
        days = int(body.get("days"))
    except (ValueError, TypeError):
        raise ApiError(400, "bad_request", "Go et durÃ©e sont invalides.") from None
    if not device_code or not customer_name or not 0 < gigabytes <= 1000 or not 1 <= days <= 3650:
        raise ApiError(400, "bad_request", "Code appareil, nom, quota positif et durÃ©e valide obligatoires.")
    problem = _space_expired(account)
    if problem: raise ApiError(409, "space_expired", problem)
    quota = int(gigabytes * GIB)
    if account["role"] != "admin" and int(account["stock_bytes"]) < quota:
        raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
    if not XNET.configured:
        raise ApiError(503, "vpn_unavailable", "CrÃ©ation refusÃ©e : la liaison au panneau VPN nâest pas configurÃ©e.")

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
            # Le credential X-Net est crÃ©Ã© dÃ©sactivÃ© : il ne peut Ãªtre utilisÃ© avant lâactivation.
            client = XNET.create_client(xnet_username, quota)
            client_id = str(client["id"])
            if not plan_name:
                plan_name = f"Pack {gigabytes:g} Go Â· {days} jours"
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
            raise ApiError(500, "server_error", "CrÃ©ation du forfait impossible; aucune vente confirmÃ©e.") from None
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


def _owned_plan(account: sqlite3.Row, plan_id: int) -> sqlite3.Row:
    plan = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=? AND p.deleted_at IS NULL", (plan_id,)).fetchone()
    if not plan:
        raise ApiError(404, "not_found", "Forfait introuvable.")
    if account["role"] != "admin" and int(plan["owner_account"]) != int(account["id"]):
        raise ApiError(403, "forbidden", "Ce forfait n'appartient pas a ce revendeur.")
    return plan


def _is_plan_active(row: sqlite3.Row) -> bool:
    status = str(row["status"] or "")
    if row["deleted_at"] or status in ("suspended", "revoked", "quotaExhausted", "legacy_unverified"):
        return False
    expiry = parse_time(row["expires_at"])
    if expiry and expiry <= now():
        return False
    return True


def _space_expired(account: sqlite3.Row) -> str | None:
    until = parse_time(account["panel_until"])
    if until and until <= now():
        return "Votre espace a expire ; l'administrateur doit le prolonger avant toute nouvelle vente."
    return None


def handle(path: str, method: str, body: dict | None = None, headers: Any = None) -> Any:
    body = body if isinstance(body, dict) else {}
    headers = headers or {}
    route = urllib.parse.urlparse(path).path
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

    if route == "/v1/reseller/login" and method == "POST":
        username = str(body.get("username", "")).strip()
        password = str(body.get("password", ""))
        account = DB.execute("SELECT * FROM accounts WHERE username=? AND active=1", (username,)).fetchone()
        if account and password_matches(password, account["password_hash"]):
            role = account["role"]
            if role not in ("admin", "reseller"):
                raise ApiError(403, "forbidden", "Ce compte n'a pas le droit d'accéder à l'espace revendeur.")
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
                account = existing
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
                "active": bool(account["active"]),
                "displayName": account["display_name"], "whatsapp": account["whatsapp"],
                "spaceUntil": account["panel_until"]}

    if route == "/v1/reseller/profile" and method == "GET":
        account = _account_from_token(headers, "reseller")
        return {"id": account["id"], "username": account["username"], "role": account["role"],
                "stockBytes": account["stock_bytes"], "receivedBytes": account["received_bytes"],
                "active": bool(account["active"]),
                "displayName": account["display_name"], "whatsapp": account["whatsapp"],
                "spaceUntil": account["panel_until"]}

    if route == "/v1/reseller/profile" and method == "PATCH":
        account = _account_from_token(headers, "reseller")
        display_name = str(body.get("displayName", "") or "").strip()[:120]
        whatsapp = str(body.get("whatsapp", "") or "").strip()[:40]
        if not display_name and not whatsapp:
            raise ApiError(400, "bad_request", "Au champ au moins à renseigner.")
        if whatsapp and not re.fullmatch(r"\+?[0-9][0-9\s\-]{6,}", whatsapp):
            raise ApiError(400, "bad_request", "Numéro WhatsApp invalide.")
        with LOCK:
            try:
                DB.execute("BEGIN IMMEDIATE")
                if display_name:
                    DB.execute("UPDATE accounts SET display_name=? WHERE id=?", (display_name, account["id"]))
                if whatsapp:
                    DB.execute("UPDATE accounts SET whatsapp=? WHERE id=?", (whatsapp, account["id"]))
                audit(account["username"], "update_profile", f"account:{account['id']}")
                DB.commit()
            except ApiError:
                DB.rollback(); raise
            except sqlite3.Error as error:
                DB.rollback(); raise ApiError(500, "server_error", "Mise à jour du profil impossible.") from None
        return {"ok": True}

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
                    (plan["planName"] for plan in activated["plans"] if plan["subscriptionKey"] == activated["activeKey"]), "Forfait ZÃ©phyr"),
                "expiresAt": next((plan["expiresAt"] for plan in activated["plans"] if plan["subscriptionKey"] == activated["activeKey"]), None),
                "connectionProfile": activated["connectionProfile"]}

    if route == "/v1/activate" and method == "POST":
        license_key = normalize_key(body.get("key") or body.get("licenseKey"))
        device_code = valid_device(body.get("deviceCode") or headers.get("X-Device"))
        if len(license_key) != 12:
            raise ApiError(400, "invalid_key", "Format de clÃ© invalide.")
        if not device_code:
            raise ApiError(400, "device_required", "Code appareil ZP-XXXXXX requis.")
        with LOCK:
            row = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.activation_key_hash=? AND p.deleted_at IS NULL", (key_hash(license_key),)).fetchone()
            if not row:
                raise ApiError(404, "invalid_key", "ClÃ© dâactivation inconnue.")
            if row["device_code"] != device_code:
                raise ApiError(409, "device_mismatch", "Cette clÃ© est prÃ©parÃ©e pour un autre appareil.")
            if not row["xnet_client_id"]:
                raise ApiError(409, "legacy_unverified", "Ce forfait historique nâa pas de client X-Net vÃ©rifiÃ© et ne peut pas Ãªtre activÃ©.")
            if row["status"] == "suspended": raise ApiError(403, "suspended_key", "Ce forfait est suspendu.")
            if row["status"] == "revoked": raise ApiError(403, "revoked", "Ce forfait a Ã©tÃ© rÃ©voquÃ©.")
            if row["status"] == "active" and parse_time(row["expires_at"]) and parse_time(row["expires_at"]) <= now():
                DB.execute("UPDATE plans SET status='expired' WHERE id=?", (row["id"],)); DB.commit()
                raise ApiError(403, "expired_key", "Ce forfait est expirÃ©.")
            try:
                usage = XNET.usage(row["xnet_client_id"])
                used = usage["usedBytes"]
                if used >= int(row["quota_bytes"]):
                    XNET.update_client(row["xnet_client_id"], status="disabled")
                    DB.execute("UPDATE plans SET status='quotaExhausted',used_bytes=? WHERE id=?", (used, row["id"])); DB.commit()
                    raise ApiError(403, "quota_exhausted", "Le quota de ce forfait est Ã©puisÃ©.")
                # Le lien provient de X-Net, jamais d'une URI construite par ZÃ©phyr.
                config = XNET.config_link(row["xnet_client_id"], row["plan_name"])
                expiry = parse_time(row["expires_at"]) if row["starts_at"] else now()+timedelta(days=int(row["duration_days"]))
                if not expiry or expiry <= now(): raise ApiError(403, "expired_key", "Ce forfait est expirÃ©.")
                XNET.update_client(row["xnet_client_id"], status="active", expireDate=iso(expiry), autoDisableOnExpiration=True,
                                   trafficLimitBytes=int(row["quota_bytes"]), autoDisableOnTrafficExhaust=True)
                # Une seule formule est sÃ©lectionnÃ©e; l'ancienne est fermÃ©e avant Ã©mission du ticket.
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
                record_event(int(row["device_id"]), "success", "Activation rÃ©ussie", f"{row['plan_name']} activÃ©.", {"planId": row["id"]})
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
                raise ApiError(403, state, "LâaccÃ¨s Ã  ce forfait nâest plus disponible.")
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
            raise ApiError(503, "vpn_unavailable", "DÃ©connexion non confirmÃ©e par le VPN; session conservÃ©e.") from None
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
            raise ApiError(409, "plan_unavailable", "Ce forfait ne peut pas Ãªtre sÃ©lectionnÃ©.")
        old = DB.execute("SELECT * FROM plans WHERE id=?", (ticket["selected_plan_id"],)).fetchone()
        try:
            XNET.kick(old["xnet_client_id"])
            XNET.update_client(old["xnet_client_id"], status="disabled")
            usage = XNET.usage(chosen["xnet_client_id"])
            expiry = parse_time(chosen["expires_at"]) if chosen["starts_at"] else now()+timedelta(days=int(chosen["duration_days"]))
            if usage["usedBytes"] >= int(chosen["quota_bytes"]): raise ApiError(409, "quota_exhausted", "Le quota est Ã©puisÃ©.")
            profile = XNET.config_link(chosen["xnet_client_id"], chosen["plan_name"])
            XNET.update_client(chosen["xnet_client_id"], status="active", expireDate=iso(expiry), autoDisableOnExpiration=True)
            raw = str(headers.get("Authorization", ""))[7:]
            DB.execute("DELETE FROM tickets WHERE device_id=?", (ticket["device_id"],))
            DB.execute("UPDATE plans SET status='available' WHERE id=? AND status='selected'", (old["id"],))
            DB.execute("UPDATE plans SET status='selected',starts_at=COALESCE(starts_at,?),expires_at=?,used_bytes=? WHERE id=?",
                       (iso(now()), iso(expiry), usage["usedBytes"], plan_id))
            token, token_expiry = _new_ticket(int(ticket["device_id"]), plan_id)
            record_event(int(ticket["device_id"]), "info", "Forfait changÃ©", f"Forfait {chosen['plan_name']} sÃ©lectionnÃ©.", {"planId": plan_id})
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
        until = parse_time(account["panel_until"])
        remaining = int((until - now()).total_seconds() // 86400) if until else None
        return {"stockBytes": account["stock_bytes"], "receivedBytes": account["received_bytes"], "customers": count,
                "activePlans": active, "spaceUntil": iso(until) if until else None, "spaceDaysRemaining": remaining,
                "spaceExpired": bool(remaining is not None and remaining <= 0), "vpnConfigured": bool(XNET.configured)}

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
                record_event(plan["device_id"], "warning" if action == "suspend" else "success", "AccÃ¨s suspendu" if action == "suspend" else "AccÃ¨s rÃ©tabli", "Ton accÃ¨s a Ã©tÃ© suspendu." if action == "suspend" else "Ton accÃ¨s est de nouveau actif.")
            except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
        elif action == "unbind":
            # Liberation de telephone : l'acces est coupe, la date et la consommation sont conservees.
            if plan["xnet_client_id"]:
                try:
                    XNET.kick(plan["xnet_client_id"])
                except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            DB.execute("UPDATE plans SET status='available' WHERE id=?", (plan_id,))
            audit(account["username"], "release_phone", f"plan:{plan_id}", detail="acces coupe, date et consommation conservees")
        elif action == "delete":
            if plan["paid"] and plan["status"] == "selected":
                raise ApiError(409, "protected", "Un forfait payÃ© et actif ne peut pas Ãªtre supprimÃ©.")
            try:
                XNET.kick(plan["xnet_client_id"]); XNET.delete_client(plan["xnet_client_id"])
            except XnetUnavailable as error: raise ApiError(503, "vpn_unavailable", str(error)) from None
            DB.execute("UPDATE plans SET deleted_at=?,status='revoked' WHERE id=?", (iso(now()), plan_id))
            # Seuls les Go non consommÃ©s et vÃ©rifiÃ©s sont retournÃ©s au stock.
            refund = max(0, int(plan["quota_bytes"]) - int(plan["used_bytes"]))
            DB.execute("UPDATE accounts SET stock_bytes=stock_bytes+? WHERE id=?", (refund, plan["owner_account"]))
            audit(account["username"], action, f"plan:{plan_id}", detail=f"remboursement vÃ©rifiÃ©: {refund} octets")
        else: raise ApiError(400, "bad_request", "Action inconnue.")
        audit(account["username"], action, f"plan:{plan_id}")
        DB.commit()
        return {"ok": True}

    if route == "/v1/reseller/recharge" and method == "POST":
        account = _account_from_token(headers, "reseller")
        problem = _space_expired(account)
        if problem: raise ApiError(409, "space_expired", problem)
        try: plan_id = int(body.get("planId")); gigabytes = float(body.get("gigabytes"))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Forfait ou quantite invalide.")
        if gigabytes <= 0: raise ApiError(400, "bad_request", "La quantite ajoutee doit etre positive.")
        plan = _owned_plan(account, plan_id)
        if not _is_plan_active(plan): raise ApiError(409, "plan_unavailable", "Seul un forfait active et en cours peut etre recharge.")
        quota_add = int(gigabytes * GIB)
        new_quota = int(plan["quota_bytes"]) + quota_add
        with LOCK:
            try:
                DB.execute("BEGIN IMMEDIATE")
                changed = DB.execute("UPDATE accounts SET stock_bytes=stock_bytes-? WHERE id=? AND stock_bytes>=?", (quota_add, account["id"], quota_add)).rowcount
                if changed != 1:
                    DB.rollback()
                    raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
                DB.execute("UPDATE plans SET quota_bytes=? WHERE id=?", (new_quota, plan_id))
                if plan["xnet_client_id"]:
                    XNET.update_client(plan["xnet_client_id"], trafficLimitBytes=new_quota)
                audit(account["username"], "recharge_plan", f"plan:{plan_id}", detail=f"+{gigabytes:g} Go")
                DB.commit()
            except ApiError:
                DB.rollback(); raise
            except (sqlite3.Error, XnetUnavailable) as error:
                DB.rollback()
                if isinstance(error, XnetUnavailable):
                    raise ApiError(503, "vpn_unavailable", str(error)) from None
                raise ApiError(500, "server_error", "Recharge impossible.") from None
        return {"ok": True, "quotaBytes": new_quota}

    if route == "/v1/reseller/extend" and method == "POST":
        account = _account_from_token(headers, "reseller")
        problem = _space_expired(account)
        if problem: raise ApiError(409, "space_expired", problem)
        try: plan_id = int(body.get("planId")); days = int(body.get("days"))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Forfait ou duree invalide.")
        if not 1 <= days <= 3650: raise ApiError(400, "bad_request", "Duree invalide (1 a 3650 jours).")
        plan = _owned_plan(account, plan_id)
        if not _is_plan_active(plan): raise ApiError(409, "plan_unavailable", "Seul un forfait active et en cours peut etre prolonge.")
        base = parse_time(plan["expires_at"]) or now()
        if base <= now(): base = now()
        expiry = base + timedelta(days=days)
        with LOCK:
            try:
                DB.execute("BEGIN IMMEDIATE")
                DB.execute("UPDATE plans SET expires_at=? WHERE id=?", (iso(expiry), plan_id))
                if plan["xnet_client_id"]:
                    XNET.update_client(plan["xnet_client_id"], expireDate=iso(expiry), autoDisableOnExpiration=True)
                audit(account["username"], "extend_plan", f"plan:{plan_id}", detail=f"+{days} jours")
                DB.commit()
            except ApiError:
                DB.rollback(); raise
            except (sqlite3.Error, XnetUnavailable) as error:
                DB.rollback()
                if isinstance(error, XnetUnavailable):
                    raise ApiError(503, "vpn_unavailable", str(error)) from None
                raise ApiError(500, "server_error", "Prolongation impossible.") from None
        return {"ok": True, "expiresAt": iso(expiry)}

    if route == "/v1/reseller/rename" and method == "POST":
        account = _account_from_token(headers, "reseller")
        problem = _space_expired(account)
        if problem: raise ApiError(409, "space_expired", problem)
        try: plan_id = int(body.get("planId"))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Forfait invalide.")
        customer_name = str(body.get("customerName", "")).strip()[:120]
        if not customer_name: raise ApiError(400, "bad_request", "Nom obligatoire.")
        plan = _owned_plan(account, plan_id)
        with LOCK:
            try:
                DB.execute("BEGIN IMMEDIATE")
                DB.execute("UPDATE plans SET customer_name=? WHERE id=?", (customer_name, plan_id))
                DB.execute("UPDATE devices SET customer_name=? WHERE id=?", (customer_name, plan["device_id"]))
                audit(account["username"], "rename_plan", f"plan:{plan_id}", detail=customer_name)
                DB.commit()
            except ApiError:
                DB.rollback(); raise
            except sqlite3.Error as error:
                DB.rollback()
                raise ApiError(500, "server_error", "Renommage impossible.") from None
        return {"ok": True}

    if route == "/v1/reseller/deliver" and method == "POST":
        account = _account_from_token(headers, "reseller")
        problem = _space_expired(account)
        if problem: raise ApiError(409, "space_expired", problem)
        device_code = valid_device(body.get("deviceCode"))
        customer_name = str(body.get("customerName", "")).strip()[:120]
        plan_name = str(body.get("planName", "")).strip()[:120]
        network = str(body.get("network", "")).strip()[:60]
        try:
            gigabytes = float(body.get("gigabytes")); days = int(body.get("days"))
        except (TypeError, ValueError):
            raise ApiError(400, "bad_request", "Go et duree invalides.")
        is_test = bool(body.get("isTest"))
        if is_test:
            if gigabytes not in (0.25, 0.5) or days != 1:
                raise ApiError(400, "bad_request", "Un test est de 250 ou 500 Mo pour 24 h.")
            already = DB.execute("SELECT id FROM plans WHERE device_id=(SELECT id FROM devices WHERE code=?) AND test_plan=1 AND deleted_at IS NULL", (device_code,)).fetchone()
            if already:
                raise ApiError(409, "test_once", "Un test a deja ete delivre a ce telephone.")
        else:
            if not 0 < gigabytes <= 1000 or not 1 <= days <= 3650:
                raise ApiError(400, "bad_request", "Quota et duree invalides.")
        if not device_code or not customer_name:
            raise ApiError(400, "bad_request", "Code appareil et nom obligatoires.")
        quota = int(gigabytes * GIB)
        if int(account["stock_bytes"]) < quota:
            raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
        if not XNET.configured:
            raise ApiError(503, "vpn_unavailable", "Livraison refusee : la liaison au panneau VPN n'est pas configuree.")
        key = _new_key()
        xnet_username = "zp-" + secrets.token_hex(12)
        client = None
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
                client = XNET.create_client(xnet_username, quota)
                client_id = str(client["id"])
                if not plan_name:
                    plan_name = f"Pack {gigabytes:g} Go · {days} jours"
                cur = DB.execute("""INSERT INTO plans(owner_account,device_id,customer_name,plan_name,network,quota_bytes,duration_days,
                  status,activation_key_hash,activation_key_tail,xnet_client_id,inbound_id,test_plan,created_at)
                  VALUES(?,?,?,?,?,?,?,'available',?,?,?,?,?,?)""",
                  (account["id"], device_id, customer_name, plan_name, network, quota, days,
                   key_hash(key), key.replace("-", "")[-4:], client_id, INBOUND_ID, 1 if is_test else 0, iso(now())))
                plan_id = int(cur.lastrowid)
                changed = DB.execute("UPDATE accounts SET stock_bytes=stock_bytes-? WHERE id=? AND stock_bytes>=?", (quota, account["id"], quota)).rowcount
                if changed != 1:
                    raise ApiError(409, "insufficient_stock", "Stock de Go insuffisant.")
                audit(account["username"], "deliver_plan", f"plan:{plan_id}", detail=f"{gigabytes:g} Go; {days} jours; test={1 if is_test else 0}; appareil {device_code}")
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
                raise ApiError(500, "server_error", "Livraison impossible; aucune vente confirmee.") from None
        row = DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=?", (plan_id,)).fetchone()
        return {"ok": True, "plan": _public_plan(row), "activationKey": key}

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
            raise ApiError(400, "bad_request", "Identifiant invalide, mot de passe de 12 caractÃ¨res minimum et stock valide requis.")
        try:
            DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,panel_until,created_at) VALUES(?,?,'reseller',?,?,?,?)",
                       (username, password_hash(password), int(stock_gb*GIB), int(stock_gb*GIB), iso(now()+timedelta(days=30)), iso(now())))
        except sqlite3.IntegrityError: raise ApiError(409, "exists", "Cet identifiant existe dÃ©jÃ .") from None
        audit(admin["username"], "create_reseller", username)
        DB.commit(); return {"ok": True}

    if route == "/v1/admin/administrators" and method == "POST":
        admin = _account_from_token(headers, "admin")
        username, password = str(body.get("username", "")).strip(), str(body.get("password", ""))
        if not re.fullmatch(r"[A-Za-z0-9_.-]{3,64}", username) or len(password) < 12:
            raise ApiError(400, "bad_request", "Identifiant invalide ou mot de passe de 12 caracteres minimum.")
        try:
            DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,active,created_at) VALUES(?,?,'admin',0,0,1,?)",
                       (username, password_hash(password), iso(now())))
        except sqlite3.IntegrityError: raise ApiError(409, "exists", "Cet identifiant existe deja.") from None
        audit(admin["username"], "create_administrator", username)
        DB.commit(); return {"ok": True}

    if route == "/v1/admin/administrators" and method == "GET":
        admin = _account_from_token(headers, "admin")
        return [dict(row) for row in DB.execute("SELECT id,username,role,stock_bytes stockBytes,received_bytes receivedBytes,active,created_at createdAt FROM accounts WHERE role='admin' ORDER BY username").fetchall()]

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
        except (ValueError, TypeError): raise ApiError(400, "bad_request", "QuantitÃ© de stock invalide.") from None
        reseller = DB.execute("SELECT * FROM accounts WHERE username=? AND role='reseller' AND active=1", (username,)).fetchone()
        if not reseller or not 0 < gb <= 100000: raise ApiError(400, "bad_request", "Revendeur ou quantitÃ© invalide.")
        amount = int(gb*GIB)
        DB.execute("UPDATE accounts SET stock_bytes=stock_bytes+?,received_bytes=received_bytes+? WHERE id=?", (amount, amount, reseller["id"]))
        audit(admin["username"], "allocate_stock", username, detail=f"{gb:g} Go")
        DB.commit(); return {"ok": True}

    if route == "/v1/admin/customers" and method == "GET":
        _account_from_token(headers, "admin")
        return _find_client_plans(None, admin=True, query=urllib.parse.parse_qs(urllib.parse.urlparse(path).query).get("q", [""])[0])

    if route == "/v1/admin/servers" and method == "GET":
        _account_from_token(headers, "admin")
        return [{"id": INBOUND_ID, "name": "Serveur VPN configurÃ©", "published": bool(XNET.configured), "status": "unknown" if not XNET.configured else "configured"}]

    if route == "/v1/admin/sessions" and method == "GET":
        _account_from_token(headers, "admin")
        rows = DB.execute("SELECT p.id,p.plan_name,p.customer_name,d.code device_code,p.xnet_client_id FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.status='selected' AND p.deleted_at IS NULL ORDER BY p.id DESC LIMIT 200").fetchall()
        result = []
        for row in rows:
            try: usage = XNET.usage(row["xnet_client_id"])
            except XnetUnavailable: raise ApiError(503, "vpn_unavailable", "Sessions VPN rÃ©elles indisponibles.") from None
            result.append({"planId": row["id"], "planName": row["plan_name"], "customerName": row["customer_name"], "deviceCode": row["device_code"], "activeSessions": usage["activeSessions"], "devices": usage["devices"]})
        return result

    if route == "/v1/admin/audit" and method == "GET":
        _account_from_token(headers, "admin")
        return [dict(row) for row in DB.execute("SELECT * FROM audit ORDER BY id DESC LIMIT 500").fetchall()]

    if route == "/v1/reseller/audit" and method == "GET":
        account = _account_from_token(headers, "reseller")
        return [dict(row) for row in DB.execute("SELECT * FROM audit WHERE actor=? ORDER BY id DESC LIMIT 200", (account["username"],)).fetchall()]

    if route == "/v1/admin/settings" and method == "GET":
        admin = _account_from_token(headers, "admin")
        return [dict(row) for row in DB.execute("SELECT * FROM settings ORDER BY key").fetchall()]

    if route == "/v1/admin/settings" and method == "POST":
        admin = _account_from_token(headers, "admin")
        key = str(body.get("key", "")).strip()
        value = str(body.get("value", ""))
        if not key:
            raise ApiError(400, "bad_request", "Clé de réglage obligatoire.")
        DB.execute("INSERT INTO settings(key,value,updated_at) VALUES(?,?,?) ON CONFLICT(key) DO UPDATE SET value=excluded.value, updated_at=excluded.updated_at",
                   (key, value, iso(now())))
        audit(admin["username"], "update_setting", key, detail=value[:200])
        DB.commit()
        return {"ok": True}

    if route == "/v1/admin/announce" and method == "GET":
        _account_from_token(headers, "admin")
        row = DB.execute("SELECT value FROM settings WHERE key='announce_message'").fetchone()
        return {"message": row["value"] if row else ""}

    if route == "/v1/admin/announce" and method == "POST":
        admin = _account_from_token(headers, "admin")
        message = str(body.get("message", "")).strip()[:1000]
        DB.execute("INSERT INTO settings(key,value,updated_at) VALUES('announce_message',?,?) ON CONFLICT(key) DO UPDATE SET value=excluded.value, updated_at=excluded.updated_at",
                   (message, iso(now())))
        audit(admin["username"], "set_announce", "announce_message", detail=message[:200])
        DB.commit()
        return {"ok": True}

    if route == "/v1/admin/maintenance" and method == "GET":
        _account_from_token(headers, "admin")
        row = DB.execute("SELECT value FROM settings WHERE key='maintenance_mode'").fetchone()
        return {"maintenance": row["value"] == "1" if row else False}

    if route == "/v1/admin/maintenance" and method == "POST":
        admin = _account_from_token(headers, "admin")
        maintenance = bool(body.get("maintenance", False))
        DB.execute("INSERT INTO settings(key,value,updated_at) VALUES('maintenance_mode',?,?) ON CONFLICT(key) DO UPDATE SET value=excluded.value, updated_at=excluded.updated_at",
                   ("1" if maintenance else "0", iso(now())))
        audit(admin["username"], "set_maintenance", "maintenance_mode", detail="1" if maintenance else "0")
        DB.commit()
        return {"ok": True}

    if route == "/v1/admin/resellers/reset-password" and method == "POST":
        admin = _account_from_token(headers, "admin")
        try: reseller_id = int(body.get("id"))
        except (TypeError, ValueError): raise ApiError(400, "bad_request", "Revendeur invalide.") from None
        new_password = str(body.get("newPassword", ""))
        if len(new_password) < 12:
            raise ApiError(400, "bad_request", "Le nouveau mot de passe doit contenir 12 caractères minimum.")
        reseller = DB.execute("SELECT * FROM accounts WHERE id=? AND role='reseller'", (reseller_id,)).fetchone()
        if not reseller:
            raise ApiError(404, "not_found", "Revendeur introuvable.")
        DB.execute("UPDATE accounts SET password_hash=? WHERE id=?", (password_hash(new_password), reseller_id))
        DB.execute("DELETE FROM panel_sessions WHERE account_id=?", (reseller_id,))
        audit(admin["username"], "reset_password", reseller["username"])
        DB.commit()
        return {"ok": True}

    if route.startswith("/v1/admin/administrators/") and method == "DELETE":
        admin = _account_from_token(headers, "admin")
        try: target_id = int(route.rsplit("/", 1)[1])
        except (ValueError, IndexError): raise ApiError(400, "bad_request", "Administrateur invalide.") from None
        if target_id == admin["id"]:
            raise ApiError(403, "forbidden", "Vous ne pouvez pas supprimer votre propre compte.")
        target = DB.execute("SELECT * FROM accounts WHERE id=? AND role='admin'", (target_id,)).fetchone()
        if not target:
            raise ApiError(404, "not_found", "Administrateur introuvable.")
        admin_count = DB.execute("SELECT COUNT(*) n FROM accounts WHERE role='admin' AND active=1").fetchone()["n"]
        if admin_count <= 1:
            raise ApiError(409, "protected", "Le dernier administrateur ne peut pas être supprimé.")
        DB.execute("UPDATE accounts SET active=0 WHERE id=?", (target_id,))
        DB.execute("DELETE FROM panel_sessions WHERE account_id=?", (target_id,))
        audit(admin["username"], "delete_administrator", target["username"])
        DB.commit()
        return {"ok": True, "active": False}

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
                raise ApiError(413, "too_large", "RequÃªte trop volumineuse.")
            raw = self.rfile.read(length) if length else b"{}"
            try: body = json.loads(raw)
            except (UnicodeDecodeError, json.JSONDecodeError): raise ApiError(400, "bad_request", "JSON invalide.") from None
            with LOCK:
                result = handle(self.path, self.command, body if isinstance(body, dict) else {}, self.headers)
            if isinstance(result, tuple) and result[0] == "html":
                self.send_response(200); self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Content-Length", str(len(result[1]))); self.send_header("X-Content-Type-Options", "nosniff")
                self.end_headers(); self.wfile.write(result[1]); return
            code = 200
        except ApiError as error:
            code, result = error.status, {"error": error.code, "message": error.message, "requestId": request_id}
        except Exception:
            # Pas d'exception brute dans les journaux: erreurs urllib/SQLite peuvent contenir des dÃ©tails internes.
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
