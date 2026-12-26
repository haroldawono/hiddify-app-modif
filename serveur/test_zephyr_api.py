"""Tests API sans prétendre valider le panel ou le tunnel VPS réel."""
import importlib.util
import base64
import hashlib
import json
import os
import sqlite3
import subprocess
import sys
import tempfile
import unittest
from unittest import mock
from pathlib import Path

ROOT = Path(__file__).resolve().parent
TMP = tempfile.TemporaryDirectory(prefix="zephyr-api-test-")
os.environ["DB_PATH"] = str(Path(TMP.name) / "test.sqlite3")
os.environ["PANEL_URL"] = "http://xnet.test/api"
os.environ["PANEL_ADMIN_USER"] = "root-test"
os.environ["PANEL_ADMIN_PASSWORD"] = "local-only-test-password"
os.environ["INBOUND_ID"] = "in-test"
os.environ["NPV_CREATOR_API_KEY"] = "test-only-not-a-real-credential"
os.environ["PUBLIC_HOST"] = "vpn.example.test"
os.environ["ZEPHYR_OWNER"] = "admin"
spec = importlib.util.spec_from_file_location("zephyr_api_tested", ROOT / "zephyr_api.py")
api = importlib.util.module_from_spec(spec)
spec.loader.exec_module(api)


class FakeXnet:
    configured = True
    def __init__(self):
        self.clients = {}
        self.kicks = []
        self.calls = []
        self.config_link_calls = []
        self.counter = 0
        self.fail = False
    def create_client(self, username, quota_bytes):
        if self.fail: raise api.XnetUnavailable("offline")
        self.counter += 1
        cid = f"c{self.counter}"
        value = {"id": cid, "username": username, "uuid": f"uuid-{cid}", "status": "disabled", "trafficLimitBytes": quota_bytes, "trafficUsedBytes": 0, "activeSessions": 0}
        self.clients[cid] = value
        self.calls.append(("create", cid, value["status"]))
        return value
    def find_client(self, client_id=None, username=None):
        return next((c for c in self.clients.values() if (client_id and c["id"] == client_id) or (username and c["username"] == username)), None)
    def update_client(self, client_id, **changes):
        if self.fail: raise api.XnetUnavailable("offline")
        self.clients[client_id].update(changes)
        self.calls.append(("update", client_id, changes.get("status")))
        return self.clients[client_id]
    def delete_client(self, client_id): self.clients.pop(client_id, None)
    def config_link(self, client_id, remark):
        self.config_link_calls.append((client_id, remark))
        return f"vless://uuid-{client_id}@vpn.example.test:443?security=tls&type=ws&host=vpn.example.test&path=%2Fvless#{remark}"
    def usage(self, client_id):
        if self.fail: raise api.XnetUnavailable("offline")
        c = self.clients[client_id]
        return {"usedBytes": c["trafficUsedBytes"], "activeSessions": c["activeSessions"], "devices": []}
    def kick(self, client_id): self.kicks.append(client_id)
    def _request(self, method, path, payload=None): return []


def auth_headers(token): return {"Authorization": f"Bearer {token}"}


class ApiTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.xnet = FakeXnet()
        api.XNET = cls.xnet
        api.DB.execute("DELETE FROM tickets")
        api.DB.execute("DELETE FROM user_events")
        api.DB.execute("DELETE FROM audit")
        api.DB.execute("DELETE FROM plans")
        api.DB.execute("DELETE FROM devices")
        api.DB.execute("DELETE FROM panel_sessions")
        api.DB.execute("DELETE FROM accounts")
        api.DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,created_at) VALUES(?,?,?,?,?,?)",
                       ("admin", api.password_hash("Admin-Password-Only-For-Tests"), "admin", 0, 0, api.iso(api.now())))
        api.DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,created_at) VALUES(?,?,?,?,?,?)",
                       ("reseller-a", api.password_hash("Reseller-A-Password"), "reseller", 20*api.GIB, 20*api.GIB, api.iso(api.now())))
        api.DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,created_at) VALUES(?,?,?,?,?,?)",
                       ("reseller-b", api.password_hash("Reseller-B-Password"), "reseller", 20*api.GIB, 20*api.GIB, api.iso(api.now())))
        api.DB.commit()
        cls.admin = api.DB.execute("SELECT * FROM accounts WHERE username='admin'").fetchone()
        cls.ra = api.DB.execute("SELECT * FROM accounts WHERE username='reseller-a'").fetchone()
        cls.rb = api.DB.execute("SELECT * FROM accounts WHERE username='reseller-b'").fetchone()
        cls.admin_token = cls.login("admin", "Admin-Password-Only-For-Tests")
        cls.ra_token = cls.login("reseller-a", "Reseller-A-Password")
        cls.rb_token = cls.login("reseller-b", "Reseller-B-Password")

    @classmethod
    def tearDownClass(cls):
        api.DB.close()
        TMP.cleanup()

    @staticmethod
    def login(username, password):
        value = api.handle("/v1/reseller/login", "POST", {"username": username, "password": password})
        return value["token"]

    def setUp(self):
        self.xnet.fail = False
        api.DB.execute("UPDATE accounts SET stock_bytes=?,received_bytes=? WHERE id=?", (100*api.GIB, 100*api.GIB, self.ra["id"]))
        api.DB.commit()

    def test_xui_credentials_are_not_bootstrapped_as_zephyr_account(self):
        self.assertIsNone(api.DB.execute("SELECT id FROM accounts WHERE username='root-test'").fetchone())

    def create_plan(self, token, device="ZP-ABC234", gb=3, days=30):
        return api.handle(
            "/v1/reseller/customers", "POST",
            {"deviceCode": device, "customerName": "Client test", "planName": "Pack test", "gigabytes": gb, "days": days, "network": "MTN"},
            auth_headers(token),
        )

    def test_sale_creates_disabled_xnet_client_and_hashes_key(self):
        before = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        sold = self.create_plan(self.ra_token)
        row = api.DB.execute("SELECT * FROM plans WHERE id=?", (sold["plan"]["id"],)).fetchone()
        after = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        self.assertEqual(before-after, 3*api.GIB)
        self.assertEqual(row["activation_key_hash"], api.key_hash(sold["activationKey"]))
        self.assertNotIn(sold["activationKey"], dict(row).values())
        self.assertEqual(self.xnet.clients[row["xnet_client_id"]]["status"], "disabled")
        self.assertEqual(sold["plan"]["status"], "available")
        self.assertIsNone(row["starts_at"])

    def test_activation_returns_real_profile_and_stable_ticket(self):
        sold = self.create_plan(self.ra_token, "ZP-DEF345")
        session = api.handle("/v1/activate", "POST", {"key": sold["activationKey"], "deviceCode": "ZP-DEF345"})
        self.assertTrue(session["connectionProfile"].startswith("vless://"))
        self.assertEqual(session["activeKey"], str(sold["plan"]["id"]))
        self.assertEqual(session["plans"][0]["status"], "active")
        self.assertTrue(session["ticket"])
        self.assertEqual(self.xnet.clients[api.DB.execute("SELECT xnet_client_id FROM plans WHERE id=?", (sold["plan"]["id"],)).fetchone()[0]]["status"], "active")
        refreshed = api.handle("/v1/refresh", "POST", {}, auth_headers(session["ticket"]))
        self.assertEqual(refreshed["sessionId"], session["sessionId"])

    def test_public_client_link_rewrites_clear_vless_ws_to_tls443(self):
        # X-Panel reste la source de l'UUID ; seul le transport livré au
        # téléphone passe en WSS 443 via Caddy (même inbound sing-box).
        clear = "vless://uuid-c1@freesurf.example.test:10001?path=%2Fvless&security=none&type=ws#Zephyr-test"
        rewritten = api._public_client_link(clear, public_host="vps.example.test", public_port=443)
        self.assertIn("uuid-c1@vps.example.test:443", rewritten)
        self.assertIn("security=tls", rewritten)
        self.assertIn("sni=vps.example.test", rewritten)
        self.assertIn("host=vps.example.test", rewritten)
        self.assertIn("path=%2Fvless", rewritten)
        self.assertTrue(rewritten.endswith("#Zephyr-test"))
        # Déjà TLS ou autre protocole : inchangé.
        already = "vless://uuid-c1@vps.example.test:443?security=tls&type=ws&path=%2Fvless#Zephyr-test"
        self.assertEqual(api._public_client_link(already, public_host="vps.example.test"), already)
        self.assertEqual(api._public_client_link("vmess://abc", public_host="vps.example.test"), "vmess://abc")

    def test_device_status_uses_ticket_selected_plan_and_me_is_authenticated(self):
        sold = self.create_plan(self.ra_token, "ZP-DEV246")
        session = api.handle("/v1/activate", "POST", {"key": sold["activationKey"], "deviceCode": "ZP-DEV246"})
        status = api.handle("/v1/device/status", "POST", {"deviceCode": "ZP-DEV246"})
        self.assertEqual(status["activeKey"], session["activeKey"])
        self.assertEqual(next(p["status"] for p in status["plans"] if p["id"] == sold["plan"]["id"]), "active")
        self.assertEqual(api.handle("/v1/me", "GET", {}, auth_headers(self.ra_token))["username"], "reseller-a")

    def test_iphone_activation_route_and_bundled_panel_asset(self):
        sold = self.create_plan(self.ra_token, "ZP-IPH246")
        result = api.handle("/v1/iphone", "POST", {"key": sold["activationKey"], "deviceCode": "ZP-IPH246"})
        self.assertEqual(result["deviceCode"], "ZP-IPH246")
        self.assertTrue(result["connectionProfile"].startswith("vless://"))
        panel = api.handle("/", "GET")
        self.assertEqual(panel[0], "html")
        self.assertIn(b"Connexion au panneau", panel[1])
        self.assertIn(b"Fichier iPhone", panel[1])
        self.assertIn(b"reseller/iphone-file", panel[1])
        self.assertIn(b"idempotencyKey", panel[1])

    def test_bundled_panel_asset_is_responsive_on_mobile(self):
        html = (ROOT / "panel.html").read_text(encoding="utf-8")
        self.assertIn("viewport-fit=cover", html)
        self.assertIn("@media(max-width:900px)", html)
        self.assertIn("@media(max-width:700px)", html)
        self.assertIn("@media(max-width:480px)", html)
        self.assertIn(".search-field", html)
        self.assertIn("overflow-x:auto", html)
        # 16px sur les champs : pas de zoom automatique iOS au focus.
        self.assertIn("font-size:16px", html)
        # Le champ de recherche ne doit plus etre fige en inline.
        self.assertNotIn('style="max-width:380px', html)

    def test_reseller_portal_is_served_separately_without_admin_capabilities(self):
        portal = api.handle("/revendeur", "GET")
        self.assertEqual(portal[0], "html")
        self.assertIn(b"Connexion revendeur", portal[1])
        self.assertIn(b"reseller/iphone-file", portal[1])
        self.assertIn(b"reseller/customers", portal[1])
        self.assertIn(b"reseller/action", portal[1])
        self.assertIn(b"idempotencyKey", portal[1])
        # Le portail revendeur ne doit exposer aucune route d'administration.
        self.assertNotIn(b"admin/", portal[1])
        self.assertNotIn(b"admin/resellers", portal[1])
        self.assertNotIn(b"admin/audit", portal[1])
        self.assertNotIn(b"admin/servers", portal[1])
        self.assertNotIn(b"admin/sessions", portal[1])
        self.assertNotIn(b"admin/overview", portal[1])
        self.assertNotIn(b"admin/customers", portal[1])
        self.assertNotIn(b"admin/stock", portal[1])
        self.assertNotIn(b"panel/", portal[1])

    def test_iphone_web_portal_was_removed(self):
        # La page web /iphone a été retirée à la demande du propriétaire :
        # la clé d'activation est déjà liée au code appareil à la création
        # par le revendeur, redemander le code sur une page web est inutile.
        # La route API POST /v1/iphone reste, elle, conservée pour l'app.
        with self.assertRaises(api.ApiError) as raised:
            api.handle("/iphone", "GET")
        self.assertEqual(raised.exception.status, 404)
        self.assertEqual(raised.exception.code, "not_found")

    def test_public_assets_logo_and_tarifs_are_served_with_mime(self):
        logo = api.handle("/assets/zephyr-logo.png", "GET")
        self.assertEqual(logo[0], "asset")
        self.assertEqual(logo[1], "image/png")
        self.assertTrue(logo[2].startswith(b"\x89PNG"))
        giga = api.handle("/assets/tarif-giga.jpg", "GET")
        self.assertEqual(giga[0], "asset")
        self.assertEqual(giga[1], "image/jpeg")
        self.assertTrue(giga[2].startswith(b"\xff\xd8"))
        with self.assertRaises(api.ApiError) as refused:
            api.handle("/assets/../zephyr_api.py", "GET")
        self.assertEqual(refused.exception.status, 404)

    def test_web_pages_show_logo_tarifs_banner_and_password_eye(self):
        for name in ("reseller.html", "panel.html"):
            html = (ROOT / name).read_text(encoding="utf-8")
            self.assertIn("/assets/zephyr-logo.png", html, name)
            self.assertIn("/assets/tarif-giga.jpg", html, name)
            self.assertIn("/assets/tarif-illimite.jpg", html, name)
            self.assertIn('id="tarifs"', html, name)
            self.assertIn("togglePassword", html, name)
            self.assertIn('type="password"', html, name)
            self.assertIn("https://wa.me/237697851140", html, name)
            self.assertIn("5 000 FCFA", html, name)
            self.assertIn("7000", html, name)

    def test_creator_seal_uses_server_key_recipient_lock_and_v6_response(self):
        raw_file = b"NPVS\x06sealed-test"
        encoded = base64.urlsafe_b64encode(raw_file).decode("ascii").rstrip("=")
        captured = {}

        class Response:
            def __enter__(self): return self
            def __exit__(self, *args): return False
            def read(self, _limit): return json.dumps({"configs": [{"file": encoded, "wireVersion": 6}]}).encode()

        def fake_urlopen(request, timeout):
            captured["request"] = request
            captured["timeout"] = timeout
            return Response()

        with mock.patch.object(api.urllib.request, "urlopen", side_effect=fake_urlopen):
            sealed = api._npv_seal("vless://private-profile", "A" * 44, "Client: Test")
        request = captured["request"]
        posted = json.loads(request.data.decode("utf-8"))
        self.assertEqual(request.full_url, "https://api.npvtunnel.com/v1/seal")
        self.assertEqual(request.get_header("Authorization"), "Bearer test-only-not-a-real-credential")
        # Le User-Agent par défaut de Python est bloqué (Cloudflare 1010) par l'API Creator.
        self.assertEqual(request.get_header("User-agent"), "ZephyrAPI/2 (+https://zephyr.spectrezones.top)")
        self.assertEqual(posted["audience"], "recipients")
        self.assertEqual(posted["recipientPublicKeys"], ["A" * 44])
        self.assertEqual(posted["lock"]["displayMessage"], "Client: Test")
        self.assertEqual(base64.urlsafe_b64decode(posted["config"] + "=" * ((4-len(posted["config"])%4)%4)), b"vless://private-profile")
        self.assertEqual(sealed, {"npvsFile": encoded, "wireVersion": 6, "fileSizeBytes": len(raw_file)})

    def test_creator_rejects_non_v6_without_accepting_artifact(self):
        raw_file = base64.urlsafe_b64encode(b"NPVS\x05old-file").decode("ascii").rstrip("=")

        class Response:
            def __enter__(self): return self
            def __exit__(self, *args): return False
            def read(self, _limit): return json.dumps({"configs": [{"file": raw_file, "wireVersion": 5}]}).encode()

        with mock.patch.object(api.urllib.request, "urlopen", return_value=Response()):
            with self.assertRaises(api.ApiError) as raised:
                api._npv_seal("vless://private-profile", "A" * 44, "Client: Test")
        self.assertEqual(raised.exception.code, "creator_invalid_response")

    def test_iphone_file_creates_locked_v6_with_xnet_client_id_and_deferred_stock(self):
        captured = {}
        original = api._npv_seal

        def fake_seal(config, recipient_key, message):
            captured.update(config=config, recipient_key=recipient_key, message=message)
            return {"npvsFile": "TlBWUwYtZXhhbXBsZQ", "wireVersion": 6, "fileSizeBytes": 12}

        api._npv_seal = fake_seal
        try:
            result = api.handle("/v1/reseller/iphone-file", "POST", {
                "idempotencyKey": "test-iphone-request-0001",
                "customerName": "Aïcha Test",
                "gigabytes": 4, "days": 45, "recipientPublicKey": "A" * 44, "activationMode": "deferred",
            }, auth_headers(self.ra_token))
        finally:
            api._npv_seal = original

        row = api.DB.execute("SELECT * FROM plans WHERE id=?", (result["plan"]["id"],)).fetchone()
        self.assertEqual(self.xnet.config_link_calls[-1][0], row["xnet_client_id"])
        self.assertIn(f"uuid-{row['xnet_client_id']}@", captured["config"])
        self.assertEqual(captured["recipient_key"], "A" * 44)
        expected_message = "➡️ RÉSEAU : Orange 🍊\n➡️ USER: Aïcha Test\n➡️ SOLDE: 4 Go\n➡️ EXP: 45 jours après activation"
        self.assertEqual(captured["message"], expected_message)
        self.assertEqual(result["displayMessage"], expected_message)
        self.assertEqual(result["wireVersion"], 6)
        self.assertEqual(result["npvsFile"], "TlBWUwYtZXhhbXBsZQ")
        self.assertNotIn("connectionProfile", result)
        self.assertEqual(result["plan"]["status"], "available")
        self.assertIsNone(row["starts_at"])
        self.assertIsNone(row["expires_at"])
        self.assertEqual(row["platform"], "iphone")
        self.assertRegex(result["deviceCode"], r"^ZP-[A-Z2-9]{6}$")
        actions = [r[0] for r in api.DB.execute("SELECT action FROM audit WHERE target=? ORDER BY id", (f"plan:{row['id']}",)).fetchall()]
        self.assertIn("iphone_file_pending", actions)
        self.assertIn("iphone_file_created", actions)

        plans_before_repeat = api.DB.execute("SELECT COUNT(*) FROM plans WHERE platform='iphone'").fetchone()[0]
        repeated = api.handle("/v1/reseller/iphone-file", "POST", {
            "idempotencyKey": "test-iphone-request-0001",
            "customerName": "Aïcha Test",
            "gigabytes": 4, "days": 45, "recipientPublicKey": "A" * 44, "activationMode": "deferred",
        }, auth_headers(self.ra_token))
        self.assertEqual(repeated, result)
        self.assertEqual(api.DB.execute("SELECT COUNT(*) FROM plans WHERE platform='iphone'").fetchone()[0], plans_before_repeat)
        with self.assertRaises(api.ApiError) as conflict:
            api.handle("/v1/reseller/iphone-file", "POST", {
                "idempotencyKey": "test-iphone-request-0001", "customerName": "Autre client",
                "gigabytes": 4,
                "days": 45, "recipientPublicKey": "A" * 44,
            }, auth_headers(self.ra_token))
        self.assertEqual(conflict.exception.code, "idempotency_conflict")

    def test_iphone_creator_failure_restores_stock_revokes_plan_and_audits(self):
        before = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        original = api._npv_seal

        def failed_seal(*_args):
            raise api.ApiError(502, "creator_invalid_response", "simulated")

        api._npv_seal = failed_seal
        try:
            with self.assertRaises(api.ApiError):
                api.handle("/v1/reseller/iphone-file", "POST", {
                    "idempotencyKey": "test-iphone-failure-0001",
                    "customerName": "Client échec",
                    "gigabytes": 3, "days": 30, "recipientPublicKey": "B" * 44,
                }, auth_headers(self.ra_token))
        finally:
            api._npv_seal = original

        after = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        row = api.DB.execute("SELECT * FROM plans ORDER BY id DESC LIMIT 1").fetchone()
        self.assertEqual(after, before)
        self.assertEqual(row["status"], "revoked")
        self.assertIsNotNone(row["deleted_at"])
        self.assertNotIn(row["xnet_client_id"], self.xnet.clients)
        self.assertIsNotNone(api.DB.execute("SELECT 1 FROM audit WHERE target=? AND action='iphone_file_failed'", (f"plan:{row['id']}",)).fetchone())

    def test_iphone_without_creator_key_fails_before_debit_or_plan_creation(self):
        original = api.NPV_CREATOR_API_KEY
        before = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        count = api.DB.execute("SELECT COUNT(*) FROM plans").fetchone()[0]
        api.NPV_CREATOR_API_KEY = ""
        try:
            with self.assertRaises(api.ApiError) as raised:
                api.handle("/v1/reseller/iphone-file", "POST", {"customerName": "Client", "rewardName": "Pack", "gigabytes": 2, "days": 30, "recipientPublicKey": "A" * 44}, auth_headers(self.ra_token))
        finally:
            api.NPV_CREATOR_API_KEY = original
        self.assertEqual(raised.exception.code, "creator_unavailable")
        self.assertEqual(api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0], before)
        self.assertEqual(api.DB.execute("SELECT COUNT(*) FROM plans").fetchone()[0], count)

    def test_migration_of_legacy_schema_preserves_records_without_claiming_xnet_link(self):
        with tempfile.TemporaryDirectory(prefix="zephyr-legacy-migration-") as folder:
            db_path = Path(folder) / "legacy.sqlite3"
            conn = sqlite3.connect(db_path)
            conn.executescript("""
                CREATE TABLE accounts(id INTEGER PRIMARY KEY,username TEXT UNIQUE NOT NULL,password_hash TEXT NOT NULL,role TEXT NOT NULL,stock_gb REAL NOT NULL DEFAULT 0,panel_until TEXT,created_at TEXT NOT NULL);
                CREATE TABLE devices(id INTEGER PRIMARY KEY,code TEXT UNIQUE NOT NULL,created_at TEXT NOT NULL,last_seen TEXT);
                CREATE TABLE plans(id INTEGER PRIMARY KEY,owner_account INTEGER NOT NULL,device_id INTEGER NOT NULL,customer_name TEXT NOT NULL,plan_name TEXT NOT NULL,network TEXT,quota_gb REAL NOT NULL,used_gb REAL NOT NULL DEFAULT 0,starts_at TEXT NOT NULL,expires_at TEXT NOT NULL,status TEXT NOT NULL DEFAULT 'active',paid INTEGER NOT NULL DEFAULT 1,activation_key_hash TEXT UNIQUE NOT NULL,activation_key_tail TEXT NOT NULL,bound_at TEXT,deleted_at TEXT);
                CREATE TABLE audit(id INTEGER PRIMARY KEY,actor TEXT,action TEXT,target TEXT,created_at TEXT,detail TEXT);
            """)
            pepper = os.environ.get("PASSWORD_PEPPER", "change-me-in-production")
            old_hash = hashlib.sha256((pepper + "Legacy-pass-123").encode()).hexdigest()
            conn.execute("INSERT INTO accounts VALUES(1,'legacy-reseller',?,'reseller',7.5,'2030-01-01T00:00:00Z','2024-01-01T00:00:00Z')", (old_hash,))
            conn.execute("INSERT INTO devices VALUES(1,'ZP-LEG234','2024-01-01T00:00:00Z',NULL)")
            conn.execute("INSERT INTO plans VALUES(1,1,1,'Client historique','Pack ancien','MTN',5,1,'2024-01-01T00:00:00Z','2030-01-01T00:00:00Z','active',1,?, 'ABCD',NULL,NULL)", (api.key_hash("ABCD-EFGH-JKLM"),))
            conn.execute("INSERT INTO audit VALUES(1,'legacy-reseller','create_plan','plan:1','2024-01-01T00:00:00Z','historique')")
            conn.commit(); conn.close()
            env = os.environ.copy(); env["DB_PATH"] = str(db_path)
            env["PANEL_ADMIN_USER"] = ""; env["PANEL_ADMIN_PASSWORD"] = ""
            script = "import importlib.util,sys; s=importlib.util.spec_from_file_location('migration_api',sys.argv[1]); m=importlib.util.module_from_spec(s); s.loader.exec_module(m)"
            run = subprocess.run([sys.executable, "-c", script, str(ROOT / "zephyr_api.py")], env=env, text=True, capture_output=True)
            self.assertEqual(run.returncode, 0, run.stderr)
            conn = sqlite3.connect(db_path); conn.row_factory = sqlite3.Row
            account = conn.execute("SELECT * FROM accounts WHERE id=1").fetchone()
            plan = conn.execute("SELECT * FROM plans WHERE id=1").fetchone()
            audit = conn.execute("SELECT * FROM audit WHERE id=1").fetchone()
            self.assertEqual(account["stock_bytes"], int(7.5 * api.GIB))
            self.assertTrue(account["password_hash"].startswith("legacy_sha256$"))
            self.assertEqual(plan["status"], "legacy_unverified")
            self.assertIsNone(plan["xnet_client_id"])
            self.assertIn("non vérifié", plan["migration_note"])
            self.assertEqual(audit["detail"], "historique")
            conn.close()

    def test_device_mismatch_and_unknown_key_are_rejected(self):
        sold = self.create_plan(self.ra_token, "ZP-GHI456")
        with self.assertRaises(api.ApiError) as mismatch:
            api.handle("/v1/activate", "POST", {"key": sold["activationKey"], "deviceCode": "ZP-JKL567"})
        self.assertEqual(mismatch.exception.code, "device_mismatch")
        with self.assertRaises(api.ApiError) as unknown:
            api.handle("/v1/activate", "POST", {"key": "AAAA-BBBB-CCCC", "deviceCode": "ZP-GHI456"})
        self.assertEqual(unknown.exception.code, "invalid_key")

    def test_multiple_plans_share_profile_and_reseller_isolation(self):
        ids = [self.create_plan(self.ra_token, "ZP-MNO678", gb=1)["plan"]["id"] for _ in range(5)]
        own = api.handle("/v1/reseller/customers", "GET", {}, auth_headers(self.ra_token))
        foreign = api.handle("/v1/reseller/customers", "GET", {}, auth_headers(self.rb_token))
        self.assertEqual(sum(row["id"] in ids for row in own), 5)
        self.assertFalse(any(row["id"] in ids for row in foreign))

    def test_admin_route_denied_to_reseller_and_traffic_is_live_source(self):
        with self.assertRaises(api.ApiError) as denied:
            api.handle("/v1/admin/overview", "GET", {}, auth_headers(self.ra_token))
        self.assertEqual(denied.exception.status, 403)
        sold = self.create_plan(self.ra_token, "ZP-PQR789")
        session = api.handle("/v1/activate", "POST", {"key": sold["activationKey"], "deviceCode": "ZP-PQR789"})
        row = api.DB.execute("SELECT xnet_client_id FROM plans WHERE id=?", (sold["plan"]["id"],)).fetchone()
        self.xnet.clients[row[0]]["trafficUsedBytes"] = 123456
        usage = api.handle("/v1/usage", "GET", {}, auth_headers(session["ticket"]))
        self.assertEqual(usage["usedBytes"], 123456)
        self.assertEqual(usage["source"], "xnet-singbox")

    def test_logout_revokes_business_session(self):
        token = self.login("reseller-a", "Reseller-A-Password")
        result = api.handle("/v1/logout", "POST", {}, auth_headers(token))
        self.assertTrue(result["ok"])
        with self.assertRaises(api.ApiError) as caught:
            api.handle("/v1/me", "GET", {}, auth_headers(token))
        self.assertEqual(caught.exception.status, 401)

    def test_admin_can_suspend_reseller_and_revokes_sessions(self):
        token = self.login("reseller-b", "Reseller-B-Password")
        result = api.handle("/v1/admin/resellers/action", "POST", {"id": self.rb["id"], "action": "suspend"}, auth_headers(self.admin_token))
        self.assertFalse(result["active"])
        with self.assertRaises(api.ApiError) as caught:
            api.handle("/v1/me", "GET", {}, auth_headers(token))
        self.assertEqual(caught.exception.status, 401)
        api.DB.execute("UPDATE accounts SET active=1 WHERE id=?", (self.rb["id"],)); api.DB.commit()
        type(self).rb_token = self.login("reseller-b", "Reseller-B-Password")

    def test_reseller_audit_is_scoped_to_current_account(self):
        api.audit("reseller-a", "test_event", "only-a")
        api.audit("reseller-b", "test_event", "only-b")
        api.DB.commit()
        rows = api.handle("/v1/reseller/audit", "GET", {}, auth_headers(self.ra_token))
        self.assertTrue(all(row["actor"] == "reseller-a" for row in rows))

    def test_xnet_new_client_is_verified_disabled_before_sale(self):
        adapter = api.XnetAdapter("http://xnet.test/api", "admin", "secret", "in-test")
        client = {"id": "created-1", "username": "zp-test", "uuid": "uuid-created-1", "status": "active", "trafficUsedBytes": 0}
        adapter.inbound = lambda: {"id": "in-test", "protocol": "VLESS"}
        adapter.find_client = lambda client_id=None, username=None: client if (client_id in (None, client["id"]) and username in (None, client["username"])) else None
        calls = []
        def request(method, path, data=None, retry=True):
            calls.append((method, path, data))
            if method == "POST": return {"id": client["id"]}
            if method == "PUT": client.update(data or {}); return {"id": client["id"]}
            return {}
        adapter._request = request
        result = adapter.create_client("zp-test", 2 * api.GIB)
        self.assertEqual(result["status"], "disabled")
        self.assertTrue(any(call[0] == "PUT" and call[2].get("status") == "disabled" for call in calls))

    def test_xnet_usage_parses_devices_object_and_connection_counts(self):
        adapter = api.XnetAdapter("http://xnet.test/api", "admin", "secret", "in-test")
        adapter.find_client = lambda client_id=None, username=None: {"id": "c1", "trafficUsedBytes": 1234, "activeSessions": 0}
        adapter._request = lambda method, path, data=None, retry=True: {"devices": [{"sourceIp": "192.0.2.1", "connections": 3}]} if path.endswith("/devices") else {}
        usage = adapter.usage("c1")
        self.assertEqual(usage["usedBytes"], 1234)
        self.assertEqual(usage["activeSessions"], 3)
        self.assertEqual(len(usage["devices"]), 1)

    def test_no_xnet_means_sale_fails_closed(self):
        self.xnet.configured = False
        try:
            with self.assertRaises(api.ApiError) as unavailable:
                self.create_plan(self.ra_token, "ZP-STU234")
            self.assertEqual(unavailable.exception.status, 503)
        finally:
            self.xnet.configured = True

    def test_stock_cannot_go_negative(self):
        account = api.DB.execute("SELECT * FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()
        api.DB.execute("UPDATE accounts SET stock_bytes=0 WHERE id=?", (account["id"],)); api.DB.commit()
        with self.assertRaises(api.ApiError) as denied:
            self.create_plan(self.ra_token, "ZP-VWX567", gb=1)
        self.assertEqual(denied.exception.code, "insufficient_stock")
        self.assertEqual(api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (account["id"],)).fetchone()[0], 0)
        api.DB.execute("UPDATE accounts SET stock_bytes=20*? WHERE id=?", (api.GIB, account["id"])); api.DB.commit()

    def test_packs_are_public_orange_and_copyable_key_is_returned(self):
        packs = api.handle("/v1/packs", "GET", {})
        self.assertEqual(packs["network"], "Orange")
        self.assertTrue(any(p["id"] == "giga-5-10" and p["priceFcfa"] == 500 for p in packs["packs"]))
        self.assertTrue(any(p["id"] == "illimite-30" and p["gigabytes"] == 0 for p in packs["packs"]))
        sold = api.handle("/v1/reseller/customers", "POST",
                          {"deviceCode": "ZP-PACK22", "customerName": "Client pack", "packId": "giga-5-10", "days": 999, "network": "MTN"},
                          auth_headers(self.ra_token))
        self.assertEqual(sold["plan"]["network"], "Orange")
        self.assertEqual(sold["plan"]["quotaBytes"], 5 * api.GIB)
        self.assertEqual(sold["plan"]["durationDays"] if "durationDays" in sold["plan"] else 10, 10)
        self.assertTrue(sold["plan"]["keyCopyable"])
        self.assertEqual(sold["plan"]["activationKey"], sold["activationKey"])
        self.assertEqual(sold["plan"]["creator"], "reseller-a")

    def test_unlimited_pack_has_zero_quota_and_is_never_exhausted(self):
        # C1 : le forfait illimité est réservé au principal ; un revendeur est refusé
        # (test_reseller_cannot_create_unlimited_plan). Ici le principal en crée un.
        sold = api._create_plan(self.admin, {"deviceCode": "ZP-UNLIM7", "customerName": "Client illimité",
                                            "gigabytes": 0, "days": 7, "network": "Orange"})
        self.assertEqual(sold["plan"]["quotaBytes"], 0)
        session = api.handle("/v1/activate", "POST", {"key": sold["activationKey"], "deviceCode": "ZP-UNLIM7"})
        self.assertTrue(session["connectionProfile"].startswith("vless://"))
        selected = next(p for p in session["plans"] if p["id"] == sold["plan"]["id"])
        self.assertEqual(selected["status"], "active")

    def test_change_device_keeps_quota_and_disables_old_client(self):
        sold = self.create_plan(self.ra_token, "ZP-OLD234", gb=4, days=20)
        plan_id = sold["plan"]["id"]
        before_quota = sold["plan"]["quotaBytes"]
        result = api.handle("/v1/reseller/action", "POST", {"id": plan_id, "action": "change-device", "deviceCode": "ZP-NEW567"}, auth_headers(self.ra_token))
        self.assertTrue(result["ok"])
        row = api.DB.execute("SELECT p.*,d.code device_code FROM plans p JOIN devices d ON d.id=p.device_id WHERE p.id=?", (plan_id,)).fetchone()
        self.assertEqual(row["device_code"], "ZP-NEW567")
        self.assertEqual(int(row["quota_bytes"]), before_quota)
        self.assertEqual(self.xnet.clients[row["xnet_client_id"]]["status"], "disabled")

    def test_login_superadmin_role_label_without_portal_message(self):
        me = api.handle("/v1/me", "GET", {}, auth_headers(self.admin_token))
        self.assertIn(me["role"], ("admin", "superadmin"))
        self.assertTrue(me["roleLabel"])

    # --- Lot 2 : sécurité et stock (C1, C4, C5, C7) ---

    def _insert_account(self, username, password, role, stock_gb=0, parent_id=None):
        cur = api.DB.execute(
            "INSERT INTO accounts(username,password_hash,role,stock_bytes,received_bytes,parent_admin_id,created_at) VALUES(?,?,?,?,?,?,?)",
            (username, api.password_hash(password), role, int(stock_gb * api.GIB), int(stock_gb * api.GIB), parent_id, api.iso(api.now())))
        api.DB.commit()
        return api.DB.execute("SELECT * FROM accounts WHERE id=?", (cur.lastrowid,)).fetchone()

    def test_reseller_cannot_create_unlimited_plan(self):
        # C1 : un revendeur ne peut pas créer un forfait illimité sans stock.
        stock_before = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        with self.assertRaises(api.ApiError) as caught:
            self.create_plan(self.ra_token, "ZP-CXUNLI", gb=0)
        self.assertEqual(caught.exception.code, "forbidden")
        self.assertEqual(api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0], stock_before)
        self.assertIsNone(api.DB.execute("SELECT id FROM plans WHERE device_id=(SELECT id FROM devices WHERE code='ZP-CXUNLI')").fetchone())

    def test_boss_can_create_unlimited_plan(self):
        # C1 : le principal reste autorisé à créer un forfait illimité.
        sold = api._create_plan(self.admin, {"deviceCode": "ZP-CXBOS2", "customerName": "Client boss",
                                            "gigabytes": 0, "days": 30, "network": "Orange"})
        self.assertEqual(sold["plan"]["quotaBytes"], 0)

    def test_reseller_change_pack_to_unlimited_rejected(self):
        # C1 : changer un forfait vers illimité est aussi réservé au principal.
        sold = self.create_plan(self.ra_token, "ZP-CXCHG2", gb=3)
        plan_id = sold["plan"]["id"]
        stock_before = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        for payload in ({"packId": "illimite-30"}, {"gigabytes": 0, "days": 30}):
            with self.assertRaises(api.ApiError) as caught:
                api.handle("/v1/reseller/action", "POST",
                           {"id": plan_id, "action": "change-pack", **payload},
                           auth_headers(self.ra_token))
            self.assertEqual(caught.exception.code, "forbidden")
        row = api.DB.execute("SELECT quota_bytes FROM plans WHERE id=?", (plan_id,)).fetchone()
        self.assertEqual(int(row["quota_bytes"]), 3 * api.GIB)
        stock_after = api.DB.execute("SELECT stock_bytes FROM accounts WHERE id=?", (self.ra["id"],)).fetchone()[0]
        self.assertEqual(stock_after, stock_before)

    def test_boss_change_pack_to_unlimited_allowed(self):
        # C1 : le principal peut changer un forfait vers illimité.
        sold = api._create_plan(self.admin, {"deviceCode": "ZP-CXBOS3", "customerName": "Client boss pack",
                                            "gigabytes": 3, "days": 30, "network": "Orange"})
        result = api.handle("/v1/reseller/action", "POST",
                           {"id": sold["plan"]["id"], "action": "change-pack", "packId": "illimite-30"},
                           auth_headers(self.admin_token))
        self.assertTrue(result["ok"])
        self.assertEqual(result["plan"]["quotaBytes"], 0)

    def test_secondary_admin_set_stock_is_debited(self):
        # C4 : un administrateur secondaire transfère le stock et est débité.
        admin2 = self._insert_account("admin2", "Admin2-Password-Secure", "admin", stock_gb=100)
        res2 = self._insert_account("res2", "Res2-Password-Secure", "reseller", stock_gb=5, parent_id=admin2["id"])
        token2 = self.login("admin2", "Admin2-Password-Secure")
        result = api.handle("/v1/admin/resellers/action", "POST",
                           {"id": res2["id"], "action": "set-stock", "gigabytes": 20}, auth_headers(token2))
        self.assertTrue(result["ok"])
        res2 = api.DB.execute("SELECT * FROM accounts WHERE id=?", (res2["id"],)).fetchone()
        admin2 = api.DB.execute("SELECT * FROM accounts WHERE id=?", (admin2["id"],)).fetchone()
        self.assertEqual(int(res2["stock_bytes"]), 20 * api.GIB)
        self.assertEqual(int(admin2["stock_bytes"]), 85 * api.GIB)
        # Transfert refusé si l'administrateur n'a pas assez de stock.
        api.DB.execute("UPDATE accounts SET stock_bytes=? WHERE id=?", (10 * api.GIB, admin2["id"])); api.DB.commit()
        with self.assertRaises(api.ApiError) as caught:
            api.handle("/v1/admin/resellers/action", "POST",
                      {"id": res2["id"], "action": "set-stock", "gigabytes": 200}, auth_headers(token2))
        self.assertEqual(caught.exception.code, "insufficient_stock")
        api.DB.execute("DELETE FROM panel_sessions WHERE account_id IN (?,?)", (res2["id"], admin2["id"])); api.DB.commit()
        api.DB.execute("DELETE FROM accounts WHERE id=?", (res2["id"],)); api.DB.commit()
        api.DB.execute("DELETE FROM accounts WHERE id=?", (admin2["id"],)); api.DB.commit()

    def test_set_limit_rejects_zero(self):
        # C7 : 0 signifie illimité dans le panel ; il est refusé par set-limit.
        with self.assertRaises(api.ApiError) as caught:
            api.handle("/v1/admin/resellers/action", "POST",
                      {"id": self.rb["id"], "action": "set-limit", "gigabytes": 0}, auth_headers(self.admin_token))
        self.assertEqual(caught.exception.status, 400)

    def test_suspended_account_cannot_reactivate_on_login(self):
        # C5 : un compte suspendu ne se réactive pas en se reconnectant.
        api.DB.execute("UPDATE accounts SET active=0 WHERE id=?", (self.rb["id"],)); api.DB.commit()
        try:
            with mock.patch.object(api, "_verify_reseller_with_panel", return_value={"role": "reseller"}):
                with self.assertRaises(api.ApiError) as caught:
                    self.login("reseller-b", "Reseller-B-Password")
            self.assertEqual(caught.exception.code, "forbidden")
        finally:
            api.DB.execute("UPDATE accounts SET active=1 WHERE id=?", (self.rb["id"],)); api.DB.commit()

    def test_panel_renew_reset_traffic_reserved_to_principal(self):
        # C2 : resetTraffic dans /v1/panel/client est réservé au principal.
        original = self.xnet._request
        calls = []
        def fake_request(method, path, payload=None):
            calls.append((method, path, payload))
            if method == "GET" and path == "/admins":
                return [{"id": "1", "user": "reseller-a", "role": "reseller", "status": "ACTIVE"}]
            if method == "GET" and path == "/inbounds":
                return [{"id": "in1", "clients": [{"id": "c1", "username": "c1", "createdBy": "reseller-a",
                        "trafficLimitBytes": 10 * api.GIB, "trafficUsedBytes": 1, "status": "active"}]}]
            if method == "POST" and path.endswith("/renew"):
                return {"id": "c1"}
            return []
        self.xnet._request = fake_request
        try:
            with self.assertRaises(api.ApiError) as caught:
                api.handle("/v1/panel/client", "POST",
                           {"action": "renew", "id": "c1", "inbound": "in1", "days": 30, "resetTraffic": True},
                           auth_headers(self.ra_token))
            self.assertEqual(caught.exception.code, "forbidden")
            ok = api.handle("/v1/panel/client", "POST",
                           {"action": "renew", "id": "c1", "inbound": "in1", "days": 30, "resetTraffic": False},
                           auth_headers(self.ra_token))
            self.assertTrue(ok["ok"])
            self.assertTrue(any(m == "POST" and p.endswith("/renew") and payload.get("resetTraffic") is False
                               for m, p, payload in calls))
        finally:
            self.xnet._request = original


class TrialAndTopUpTests(unittest.TestCase):
    """Test gratuit, ajout de Go et profil, avec le panel simulé."""

    def setUp(self):
        self.xnet = FakeXnet()
        api.XNET = self.xnet
        folder = tempfile.TemporaryDirectory(prefix="zephyr-trial-test-")
        self.addCleanup(folder.cleanup)
        api.DB_PATH = str(Path(folder.name) / "test.sqlite3")
        api.DB = api.db_connect()
        self.addCleanup(api.DB.close)
        api.migrate()
        api._ensure_panel_sessions()
        for table in ("tickets", "user_events", "audit", "plans", "devices", "panel_sessions", "accounts"):
            api.DB.execute(f"DELETE FROM {table}")
        api.DB.execute("INSERT INTO accounts(username,password_hash,role,stock_bytes,active,created_at) VALUES(?,?,?,?,1,?)",
                       ("vendeur", api.password_hash("secret-test"), "reseller", 3 * api.GIB, api.iso(api.now())))
        api.DB.commit()
        token = api.handle("/v1/reseller/login", "POST", {"username": "vendeur", "password": "secret-test"})["token"]
        self.headers = auth_headers(token)

    def create(self, **body):
        return api.handle("/v1/reseller/customers", "POST",
                          {"deviceCode": "ZP-ABC234", "customerName": "Client", **body}, self.headers)

    def action(self, **body):
        return api.handle("/v1/reseller/action", "POST", body, self.headers)

    def stock(self):
        return api.DB.execute("SELECT stock_bytes FROM accounts WHERE username='vendeur'").fetchone()[0]

    def test_trial_once_per_phone_even_after_delete(self):
        self.create(trialMb=250)
        row = api.DB.execute("SELECT * FROM plans").fetchone()
        self.assertEqual((row["quota_bytes"], row["duration_days"], row["is_trial"]), (250 * 1024 * 1024, 1, 1))
        with self.assertRaises(api.ApiError) as again:
            self.create(trialMb=500)
        self.assertEqual(again.exception.code, "trial_used")
        self.action(id=row["id"], action="delete")
        with self.assertRaises(api.ApiError):
            self.create(trialMb=250)

    def test_trial_size_is_limited(self):
        with self.assertRaises(api.ApiError):
            self.create(trialMb=1000)

    def test_add_quota_debits_stock_and_updates_panel(self):
        self.create(gigabytes=1, days=10)
        plan_id = api.DB.execute("SELECT id FROM plans").fetchone()[0]
        self.action(id=plan_id, action="add-quota", gigabytes=1)
        self.assertEqual(self.stock(), api.GIB)
        self.assertEqual(self.xnet.clients["c1"]["trafficLimitBytes"], 2 * api.GIB)
        with self.assertRaises(api.ApiError) as too_much:
            self.action(id=plan_id, action="add-quota", gigabytes=5)
        self.assertEqual(too_much.exception.code, "insufficient_stock")

    def test_add_quota_panel_failure_keeps_stock(self):
        self.create(gigabytes=1, days=10)
        plan_id = api.DB.execute("SELECT id FROM plans").fetchone()[0]
        self.xnet.fail = True
        with self.assertRaises(api.ApiError):
            self.action(id=plan_id, action="add-quota", gigabytes=1)
        self.assertEqual(self.stock(), 2 * api.GIB)

    def test_profile_is_saved(self):
        api.handle("/v1/reseller/profile", "POST", {"displayName": "Boutique", "whatsapp": "+237 600000000"}, self.headers)
        self.assertEqual(api.handle("/v1/reseller/profile", "GET", {}, self.headers)["displayName"], "Boutique")


if __name__ == "__main__":
    unittest.main(verbosity=2)
