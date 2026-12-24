CREATE INDEX events_device_idx ON user_events(device_id, id DESC);
CREATE INDEX plans_device_idx ON "legacy_lot1_plans"(device_id);
CREATE INDEX plans_owner_idx ON plans(owner_account, id);
CREATE INDEX tickets_device_idx ON tickets(device_id);
CREATE TABLE accounts(id INTEGER PRIMARY KEY, username TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL, role TEXT NOT NULL, stock_gb REAL NOT NULL DEFAULT 0, panel_until TEXT, created_at TEXT NOT NULL, stock_bytes INTEGER NOT NULL DEFAULT 0, received_bytes INTEGER NOT NULL DEFAULT 0, active INTEGER NOT NULL DEFAULT 1);
-- lignes : 1
CREATE TABLE audit(id INTEGER PRIMARY KEY, actor TEXT, action TEXT, target TEXT, created_at TEXT, detail TEXT);
-- lignes : 0
CREATE TABLE devices(id INTEGER PRIMARY KEY, code TEXT UNIQUE NOT NULL, created_at TEXT NOT NULL, last_seen TEXT, customer_name TEXT NOT NULL DEFAULT '');
-- lignes : 0
CREATE TABLE "legacy_lot1_accounts"(id INTEGER PRIMARY KEY, username TEXT UNIQUE NOT NULL, password_hash TEXT NOT NULL, role TEXT NOT NULL, stock_gb REAL NOT NULL DEFAULT 0, panel_until TEXT, created_at TEXT NOT NULL);
-- lignes : 1
CREATE TABLE "legacy_lot1_audit"(id INTEGER PRIMARY KEY, actor TEXT, action TEXT, target TEXT, created_at TEXT, detail TEXT);
-- lignes : 0
CREATE TABLE "legacy_lot1_devices"(id INTEGER PRIMARY KEY, code TEXT UNIQUE NOT NULL, created_at TEXT NOT NULL, last_seen TEXT);
-- lignes : 0
CREATE TABLE "legacy_lot1_plans"(id INTEGER PRIMARY KEY, owner_account INTEGER NOT NULL, device_id INTEGER NOT NULL, customer_name TEXT NOT NULL, plan_name TEXT NOT NULL, network TEXT, quota_gb REAL NOT NULL, used_gb REAL NOT NULL DEFAULT 0, starts_at TEXT NOT NULL, expires_at TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'active', paid INTEGER NOT NULL DEFAULT 1, activation_key_hash TEXT UNIQUE NOT NULL, activation_key_tail TEXT NOT NULL, bound_at TEXT, deleted_at TEXT, FOREIGN KEY(owner_account) REFERENCES "legacy_lot1_accounts"(id), FOREIGN KEY(device_id) REFERENCES "legacy_lot1_devices"(id));
-- lignes : 0
CREATE TABLE panel_sessions(token_hash TEXT PRIMARY KEY, account_id INTEGER NOT NULL REFERENCES accounts(id), expires_at TEXT NOT NULL, created_at TEXT NOT NULL);
-- lignes : 0
CREATE TABLE plans(id INTEGER PRIMARY KEY, owner_account INTEGER NOT NULL, device_id INTEGER NOT NULL, customer_name TEXT NOT NULL, plan_name TEXT NOT NULL, network TEXT, quota_gb REAL NOT NULL, used_gb REAL NOT NULL DEFAULT 0, starts_at TEXT NOT NULL, expires_at TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'active', paid INTEGER NOT NULL DEFAULT 1, activation_key_hash TEXT UNIQUE NOT NULL, activation_key_tail TEXT NOT NULL, bound_at TEXT, deleted_at TEXT, used_bytes INTEGER NOT NULL DEFAULT 0, duration_days INTEGER NOT NULL DEFAULT 30, xnet_client_id TEXT, inbound_id TEXT, bound_device_id INTEGER, migration_note TEXT, FOREIGN KEY(owner_account) REFERENCES accounts(id), FOREIGN KEY(device_id) REFERENCES devices(id));
-- lignes : 0
CREATE TABLE schema_migrations(version INTEGER PRIMARY KEY, applied_at TEXT NOT NULL);
-- lignes : 2
CREATE TABLE servers(id INTEGER PRIMARY KEY, name TEXT, host TEXT, published INTEGER DEFAULT 1, created_at TEXT);
-- lignes : 1
CREATE TABLE tickets(
          token_hash TEXT PRIMARY KEY, device_id INTEGER NOT NULL REFERENCES devices(id),
          selected_plan_id INTEGER NOT NULL REFERENCES plans(id), expires_at TEXT NOT NULL, created_at TEXT NOT NULL);
-- lignes : 0
CREATE TABLE user_events(
          id INTEGER PRIMARY KEY, device_id INTEGER NOT NULL REFERENCES devices(id), level TEXT NOT NULL,
          title TEXT NOT NULL, message TEXT NOT NULL, metadata TEXT NOT NULL DEFAULT '{}', created_at TEXT NOT NULL);
-- lignes : 0
