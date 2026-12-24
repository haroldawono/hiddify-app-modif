CREATE INDEX idx_cf_health_checks_entry ON cf_ip_health_checks(entry_id);
CREATE INDEX idx_cf_health_checks_policy ON cf_ip_health_checks(policy_id);
CREATE INDEX idx_cf_pool_entries_policy ON cf_ip_pool_entries(policy_id);
CREATE INDEX idx_cf_rotation_exec_policy ON cf_rotation_executions(policy_id);
CREATE INDEX idx_clients_inbound_id ON clients(inbound_id);
CREATE INDEX idx_clients_status ON clients(status);
CREATE INDEX idx_clients_uuid ON clients(uuid);
CREATE INDEX idx_int_inbound ON inbound_node_tls(inbound_id);
CREATE INDEX idx_int_node ON inbound_node_tls(node_id);
CREATE INDEX idx_node_domains_node ON node_domains(node_id);
CREATE INDEX idx_rev_events ON reverse_events(reverse_id, id DESC);
CREATE INDEX idx_rp_private ON reverse_proxies(private_node_id);
CREATE INDEX idx_rp_public ON reverse_proxies(public_node_id);
CREATE UNIQUE INDEX idx_rp_publication
		ON reverse_proxies(private_node_id, publish_service_type, publish_service_id)
		WHERE publish_service_id != '';
CREATE INDEX idx_singbox_sessions_client ON singbox_sessions(client_id);
CREATE UNIQUE INDEX idx_singbox_sessions_one_active ON singbox_sessions(uuid) WHERE status = 'active';
CREATE INDEX idx_singbox_sessions_status ON singbox_sessions(status);
CREATE INDEX idx_singbox_sessions_uuid ON singbox_sessions(uuid);
CREATE INDEX idx_singbox_snapshot_client ON singbox_traffic_snapshots(client_id);
CREATE INDEX idx_singbox_snapshot_hour ON singbox_traffic_snapshots(snapshot_hour);
CREATE INDEX idx_singbox_traffic_client ON singbox_traffic_records(client_id);
CREATE INDEX idx_singbox_traffic_inbound ON singbox_traffic_records(inbound_id);
CREATE INDEX idx_singbox_traffic_status ON singbox_traffic_records(status);
CREATE INDEX idx_singbox_traffic_uuid ON singbox_traffic_records(uuid);
CREATE INDEX idx_sna_node ON service_node_assignments(node_id);
CREATE INDEX idx_sna_service ON service_node_assignments(service_id, service_type);
CREATE INDEX idx_sna_status ON service_node_assignments(status);
CREATE INDEX idx_ssh_accounts_status ON ssh_accounts(status);
CREATE INDEX idx_ssh_accounts_username ON ssh_accounts(username);
CREATE TABLE admins (
			id TEXT PRIMARY KEY,
			username TEXT UNIQUE NOT NULL,
			password_hash TEXT NOT NULL,
			role TEXT NOT NULL DEFAULT 'Operator / Support',
			status TEXT NOT NULL DEFAULT 'ACTIVE',
			two_factor_enabled INTEGER NOT NULL DEFAULT 0,
			two_factor_secret TEXT DEFAULT '',
			max_subscriptions_limit INTEGER NOT NULL DEFAULT 100,
			allowed_nodes TEXT DEFAULT '[]',
			last_login TEXT DEFAULT '',
			last_ip TEXT DEFAULT '',
			created_at TEXT NOT NULL
		, max_traffic_limit_bytes INTEGER NOT NULL DEFAULT 0, deleted_accounts_traffic_bytes INTEGER NOT NULL DEFAULT 0, can_delete_own_accounts INTEGER NOT NULL DEFAULT 1, allowed_inbounds TEXT DEFAULT '[]', allowed_ssh_protocols TEXT DEFAULT '[]', renewed_accounts_count INTEGER NOT NULL DEFAULT 0);
-- lignes : 6
CREATE TABLE api_tokens (
			id INTEGER PRIMARY KEY CHECK (id = 1),
			token TEXT NOT NULL DEFAULT ''
		, node_secret TEXT NOT NULL DEFAULT '');
-- lignes : 1
CREATE TABLE app_settings (
			key   TEXT PRIMARY KEY,
			value TEXT NOT NULL DEFAULT ''
		);
-- lignes : 2
CREATE TABLE backups (
			id TEXT PRIMARY KEY,
			filename TEXT NOT NULL,
			size_bytes INTEGER DEFAULT 0,
			created_at TEXT NOT NULL,
			created_by TEXT DEFAULT ''
		);
-- lignes : 0
CREATE TABLE certificates (
			id TEXT PRIMARY KEY,
			domain TEXT NOT NULL,
			provider TEXT NOT NULL DEFAULT 'Let''s Encrypt',
			issued_at TEXT NOT NULL,
			expire_date TEXT NOT NULL,
			auto_renew INTEGER DEFAULT 1,
			status TEXT NOT NULL DEFAULT 'valid',
			cert_path TEXT DEFAULT '',
			key_path TEXT DEFAULT '',
			dns_provider TEXT DEFAULT ''
		);
-- lignes : 1
CREATE TABLE cf_dns_rotation_policies (
			id                       TEXT PRIMARY KEY,
			name                     TEXT NOT NULL,
			cf_zone_id               TEXT NOT NULL,
			cf_zone_name             TEXT NOT NULL DEFAULT '',
			cf_record_id             TEXT NOT NULL,
			cf_record_name           TEXT NOT NULL DEFAULT '',
			cf_record_type           TEXT NOT NULL DEFAULT 'A',
			cf_record_proxied        INTEGER NOT NULL DEFAULT 0,
			cf_record_ttl            INTEGER NOT NULL DEFAULT 1,
			applied_ip               TEXT NOT NULL DEFAULT '',
			rotation_cursor          INTEGER NOT NULL DEFAULT -1,
			last_used_entry_id       TEXT NOT NULL DEFAULT '',
			schedule_mode            TEXT NOT NULL DEFAULT 'interval',
			schedule_interval_sec    INTEGER NOT NULL DEFAULT 21600,
			schedule_daily_times     TEXT NOT NULL DEFAULT '[]',
			schedule_timezone        TEXT NOT NULL DEFAULT 'UTC',
			status                   TEXT NOT NULL DEFAULT 'enabled',
			status_reason            TEXT NOT NULL DEFAULT '',
			monitoring_enabled       INTEGER NOT NULL DEFAULT 0,
			check_before_rotation    INTEGER NOT NULL DEFAULT 1,
			check_timeout_ms         INTEGER NOT NULL DEFAULT 3000,
			check_retry_count        INTEGER NOT NULL DEFAULT 2,
			check_fail_threshold     INTEGER NOT NULL DEFAULT 3,
			check_recovery_count     INTEGER NOT NULL DEFAULT 2,
			check_retry_interval_sec INTEGER NOT NULL DEFAULT 300,
			check_tcp_port           INTEGER NOT NULL DEFAULT 0,
			last_rotation_at         TEXT NOT NULL DEFAULT '',
			last_rotation_status     TEXT NOT NULL DEFAULT '',
			next_scheduled_at        TEXT NOT NULL DEFAULT '',
			created_by               TEXT NOT NULL DEFAULT '',
			created_at               TEXT NOT NULL,
			updated_at               TEXT NOT NULL
		);
-- lignes : 0
CREATE TABLE cf_ip_health_checks (
			id           TEXT PRIMARY KEY,
			policy_id    TEXT NOT NULL,
			entry_id     TEXT NOT NULL,
			check_type   TEXT NOT NULL,
			target_port  INTEGER NOT NULL DEFAULT 0,
			result       TEXT NOT NULL,
			detail       TEXT NOT NULL DEFAULT '',
			duration_ms  INTEGER NOT NULL DEFAULT 0,
			started_at   TEXT NOT NULL,
			finished_at  TEXT NOT NULL
		);
-- lignes : 0
CREATE TABLE cf_ip_pool_entries (
			id                     TEXT PRIMARY KEY,
			policy_id              TEXT NOT NULL,
			ip                     TEXT NOT NULL,
			sort_order             INTEGER NOT NULL DEFAULT 0,
			status                 TEXT NOT NULL DEFAULT 'eligible',
			exclusion_reason       TEXT NOT NULL DEFAULT '',
			excluded_at            TEXT NOT NULL DEFAULT '',
			consecutive_failures   INTEGER NOT NULL DEFAULT 0,
			consecutive_successes  INTEGER NOT NULL DEFAULT 0,
			last_check_at          TEXT NOT NULL DEFAULT '',
			last_check_result      TEXT NOT NULL DEFAULT '',
			next_retry_at          TEXT NOT NULL DEFAULT '',
			last_used_at           TEXT NOT NULL DEFAULT '',
			recovered_at           TEXT NOT NULL DEFAULT '',
			created_at             TEXT NOT NULL,
			updated_at             TEXT NOT NULL
		);
-- lignes : 0
CREATE TABLE cf_rotation_executions (
			id                   TEXT PRIMARY KEY,
			policy_id            TEXT NOT NULL,
			trigger_type         TEXT NOT NULL,
			previous_ip          TEXT NOT NULL DEFAULT '',
			candidate_ip         TEXT NOT NULL DEFAULT '',
			applied_ip           TEXT NOT NULL DEFAULT '',
			status               TEXT NOT NULL,
			verification_status  TEXT NOT NULL DEFAULT '',
			error_message        TEXT NOT NULL DEFAULT '',
			attempts_json        TEXT NOT NULL DEFAULT '[]',
			started_at           TEXT NOT NULL,
			finished_at          TEXT NOT NULL DEFAULT ''
		);
-- lignes : 0
CREATE TABLE client_inbounds (
			client_id  TEXT NOT NULL,
			inbound_id TEXT NOT NULL,
			PRIMARY KEY (client_id, inbound_id)
		);
-- lignes : 2
CREATE TABLE clients (
			id TEXT PRIMARY KEY,
			inbound_id TEXT NOT NULL,
			username TEXT NOT NULL,
			email TEXT DEFAULT '',
			uuid TEXT NOT NULL,
			password TEXT DEFAULT '',
			protocol TEXT NOT NULL,
			remark TEXT DEFAULT '',
			status TEXT NOT NULL DEFAULT 'active',
			created_by TEXT DEFAULT '',
			traffic_limit_bytes INTEGER NOT NULL DEFAULT 0,
			traffic_used_bytes INTEGER NOT NULL DEFAULT 0,
			auto_disable_on_traffic_exhaust INTEGER DEFAULT 1,
			created_at TEXT NOT NULL,
			expire_date TEXT DEFAULT NULL,
			auto_disable_on_expiration INTEGER DEFAULT 1,
			last_connection_at TEXT DEFAULT NULL,
			max_connections INTEGER DEFAULT 0,
			active_sessions INTEGER DEFAULT 0,
			restrict_by_ip INTEGER DEFAULT 0,
			allowed_ip_whitelist TEXT DEFAULT '[]',
			device_limit INTEGER DEFAULT 0,
			devices TEXT DEFAULT '[]',
			ips TEXT DEFAULT '[]',
			tags TEXT DEFAULT '[]',
			custom_label TEXT DEFAULT '',
			route_group TEXT DEFAULT '',
			cipher TEXT DEFAULT '',
			flow TEXT DEFAULT '', wg_public_key TEXT DEFAULT '', wg_private_key TEXT DEFAULT '', wg_address TEXT DEFAULT '', wg_preshared_key TEXT DEFAULT '', active_node_id TEXT NOT NULL DEFAULT '',
			FOREIGN KEY (inbound_id) REFERENCES inbounds(id) ON DELETE CASCADE
		);
-- lignes : 6
CREATE TABLE dns_config (
			id INTEGER PRIMARY KEY CHECK (id = 1),
			servers TEXT DEFAULT '[]',
			rules TEXT DEFAULT '[]',
			strategy TEXT DEFAULT 'prefer_ipv4',
			local_detour TEXT DEFAULT ''
		);
-- lignes : 1
CREATE TABLE domains (
			id TEXT PRIMARY KEY,
			domain TEXT NOT NULL,
			dns_status TEXT NOT NULL DEFAULT 'checking',
			ssl_status TEXT NOT NULL DEFAULT 'inactive',
			cloudflare_status INTEGER DEFAULT 0,
			cdn_mode INTEGER DEFAULT 0,
			bound_inbound_ports TEXT DEFAULT '[]'
		, resolved_ips TEXT NOT NULL DEFAULT '[]', created_at TEXT NOT NULL DEFAULT '', role TEXT NOT NULL DEFAULT 'both', connection_type TEXT NOT NULL DEFAULT 'direct');
-- lignes : 0
CREATE TABLE inbound_multiplex (
			inbound_id TEXT PRIMARY KEY,
			enabled INTEGER NOT NULL DEFAULT 0,
			padding INTEGER NOT NULL DEFAULT 0
		);
-- lignes : 0
CREATE TABLE inbound_node_tls (
			inbound_id TEXT NOT NULL,
			node_id    TEXT NOT NULL,
			domain     TEXT NOT NULL DEFAULT '',
			cert_file  TEXT NOT NULL DEFAULT '',
			key_file   TEXT NOT NULL DEFAULT '',
			sni        TEXT NOT NULL DEFAULT '',
			alpn       TEXT NOT NULL DEFAULT '[]',
			PRIMARY KEY (inbound_id, node_id)
		);
-- lignes : 0
CREATE TABLE inbound_protocol_options (
			inbound_id TEXT PRIMARY KEY,
			hy_obfs TEXT NOT NULL DEFAULT '',
			hy2_ignore_client_bandwidth INTEGER NOT NULL DEFAULT 0,
			ss_network TEXT NOT NULL DEFAULT '',
			anytls_padding_scheme TEXT NOT NULL DEFAULT '',
			shadowtls_version INTEGER NOT NULL DEFAULT 3,
			shadowtls_strict_mode INTEGER NOT NULL DEFAULT 0,
			shadowtls_wildcard_sni TEXT NOT NULL DEFAULT '',
			tuic_auth_timeout TEXT NOT NULL DEFAULT '',
			tuic_zero_rtt INTEGER NOT NULL DEFAULT 0,
			tuic_heartbeat TEXT NOT NULL DEFAULT '',
			hy_recv_window_conn INTEGER NOT NULL DEFAULT 0,
			hy_recv_window_client INTEGER NOT NULL DEFAULT 0,
			hy_max_conn_client INTEGER NOT NULL DEFAULT 0,
			hy_disable_mtu_discovery INTEGER NOT NULL DEFAULT 0,
			naive_network TEXT NOT NULL DEFAULT '',
			naive_quic_congestion TEXT NOT NULL DEFAULT '',
			hy2_masq_type TEXT NOT NULL DEFAULT '',
			hy2_masq_directory TEXT NOT NULL DEFAULT '',
			hy2_masq_url TEXT NOT NULL DEFAULT '',
			hy2_masq_rewrite_host INTEGER NOT NULL DEFAULT 0,
			hy2_masq_status_code INTEGER NOT NULL DEFAULT 0,
			hy2_masq_headers TEXT NOT NULL DEFAULT '',
			hy2_masq_content TEXT NOT NULL DEFAULT '',
			hy2_obfs_gecko_min INTEGER NOT NULL DEFAULT 0,
			hy2_obfs_gecko_max INTEGER NOT NULL DEFAULT 0,
			socks_version TEXT NOT NULL DEFAULT '',
			wg_mtu INTEGER NOT NULL DEFAULT 0,
			wg_local_address TEXT NOT NULL DEFAULT '',
			shadowtls_inner_inbound_id TEXT NOT NULL DEFAULT ''
		, wg_reserved TEXT NOT NULL DEFAULT '', wg_keepalive INTEGER NOT NULL DEFAULT 0, wg_dns TEXT NOT NULL DEFAULT '');
-- lignes : 0
CREATE TABLE inbound_transport_options (
			inbound_id TEXT PRIMARY KEY,
			ws_max_early_data INTEGER NOT NULL DEFAULT 0,
			ws_early_data_header_name TEXT NOT NULL DEFAULT '',
			ws_headers TEXT NOT NULL DEFAULT '',
			grpc_idle_timeout TEXT NOT NULL DEFAULT '',
			grpc_ping_timeout TEXT NOT NULL DEFAULT '',
			grpc_permit_without_stream INTEGER NOT NULL DEFAULT 0,
			http_host TEXT NOT NULL DEFAULT '',
			http_method TEXT NOT NULL DEFAULT '',
			http_headers TEXT NOT NULL DEFAULT '',
			http_idle_timeout TEXT NOT NULL DEFAULT '',
			http_ping_timeout TEXT NOT NULL DEFAULT '',
			httpupgrade_headers TEXT NOT NULL DEFAULT '',
			tls_min_version TEXT NOT NULL DEFAULT '',
			tls_max_version TEXT NOT NULL DEFAULT '',
			tls_cipher_suites TEXT NOT NULL DEFAULT '',
			tls_client_auth TEXT NOT NULL DEFAULT '',
			tls_client_cert_path TEXT NOT NULL DEFAULT ''
		);
-- lignes : 0
CREATE TABLE inbound_tuic_options (
			inbound_id TEXT PRIMARY KEY,
			udp_relay_mode TEXT NOT NULL DEFAULT ''
		);
-- lignes : 0
CREATE TABLE inbounds (
			id TEXT PRIMARY KEY,
			remark TEXT NOT NULL,
			protocol TEXT NOT NULL,
			port INTEGER NOT NULL,
			listening_ip TEXT NOT NULL DEFAULT '0.0.0.0',
			enabled INTEGER NOT NULL DEFAULT 1,
			created_at TEXT NOT NULL,
			created_by TEXT DEFAULT '',
			node_id TEXT DEFAULT '',
			transport TEXT NOT NULL DEFAULT 'TCP',
			ws_path TEXT DEFAULT '',
			grpc_service_name TEXT DEFAULT '',
			http_upgrade_path TEXT DEFAULT '',
			quic_congestion TEXT DEFAULT '',
			security TEXT NOT NULL DEFAULT 'none',
			sni TEXT DEFAULT '',
			alpn TEXT DEFAULT '[]',
			cert_file TEXT DEFAULT '',
			key_file TEXT DEFAULT '',
			let_encrypt_enabled INTEGER DEFAULT 0,
			auto_tls_enabled INTEGER DEFAULT 0,
			reality_public_key TEXT DEFAULT '',
			reality_private_key TEXT DEFAULT '',
			reality_short_ids TEXT DEFAULT '[]',
			reality_dest_domain TEXT DEFAULT '',
			fingerprint TEXT DEFAULT '',
			sniffing_enabled INTEGER DEFAULT 1,
			sniff_dest_override TEXT DEFAULT '[]',
			fallback_ip TEXT DEFAULT '',
			fallback_port INTEGER DEFAULT 0,
			domain_binding TEXT DEFAULT ''
		, hy2_obfs_type TEXT DEFAULT '', hy2_obfs_password TEXT DEFAULT '', hy_up_mbps INTEGER DEFAULT 0, hy_down_mbps INTEGER DEFAULT 0, hy_unlimited INTEGER DEFAULT 0, wg_private_key TEXT DEFAULT '', wg_allowed_ips TEXT DEFAULT '[]', node_mode TEXT NOT NULL DEFAULT 'all');
-- lignes : 1
CREATE TABLE nft_traffic_baselines (
			uid        INTEGER PRIMARY KEY,
			rx_counter INTEGER NOT NULL DEFAULT 0,
			tx_counter INTEGER NOT NULL DEFAULT 0,
			updated_at TEXT    NOT NULL DEFAULT ''
		);
-- lignes : 0
CREATE TABLE node_capabilities (
			node_id    TEXT NOT NULL,
			capability TEXT NOT NULL,
			version    INTEGER NOT NULL DEFAULT 0,
			synced_at  TEXT NOT NULL DEFAULT '',
			PRIMARY KEY (node_id, capability)
		);
-- lignes : 0
CREATE TABLE node_domains (
			node_id TEXT NOT NULL,
			domain TEXT NOT NULL,
			role TEXT NOT NULL DEFAULT 'both',
			connection_type TEXT NOT NULL DEFAULT 'direct',
			created_at TEXT NOT NULL DEFAULT '',
			synced_at TEXT NOT NULL DEFAULT '',
			PRIMARY KEY (node_id, domain)
		);
-- lignes : 0
CREATE TABLE nodes (
			id TEXT PRIMARY KEY,
			name TEXT NOT NULL,
			ip TEXT NOT NULL,
			domain TEXT DEFAULT '',
			country_code TEXT NOT NULL DEFAULT 'US',
			port INTEGER NOT NULL DEFAULT 22,
			status TEXT NOT NULL DEFAULT 'online',
			api_port INTEGER NOT NULL DEFAULT 8091,
			secret_key TEXT NOT NULL,
			api_key TEXT DEFAULT '',
			api_scheme TEXT NOT NULL DEFAULT '',
			reality_domain TEXT NOT NULL DEFAULT '',
			ssh_sni TEXT NOT NULL DEFAULT '',
			load_factor INTEGER DEFAULT 0,
			ping_ms INTEGER DEFAULT 0,
			is_main INTEGER DEFAULT 0
		, sm_node_secret TEXT NOT NULL DEFAULT '', reverse_control_port INTEGER NOT NULL DEFAULT 0, reverse_resolvers TEXT NOT NULL DEFAULT '[]');
-- lignes : 1
CREATE TABLE outbounds (
			id TEXT PRIMARY KEY,
			tag TEXT NOT NULL UNIQUE,
			type TEXT NOT NULL DEFAULT 'direct',
			server TEXT DEFAULT '',
			server_port INTEGER DEFAULT 443,
			tls_enabled INTEGER DEFAULT 1,
			settings TEXT DEFAULT '{}',
			enabled INTEGER DEFAULT 1,
			sort_order INTEGER DEFAULT 0
		);
-- lignes : 0
CREATE TABLE port_forwards (
			id          TEXT PRIMARY KEY,
			listen_port INTEGER NOT NULL UNIQUE,
			target_port INTEGER NOT NULL,
			enabled     INTEGER NOT NULL DEFAULT 1,
			remark      TEXT DEFAULT '',
			created_by  TEXT DEFAULT '',
			created_at  TEXT NOT NULL
		);
-- lignes : 0
CREATE TABLE reboot_checkpoints (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			collector_name TEXT NOT NULL,
			uid INTEGER NOT NULL,
			last_rx_counter INTEGER NOT NULL DEFAULT 0,
			last_tx_counter INTEGER NOT NULL DEFAULT 0,
			saved_at TEXT NOT NULL,
			UNIQUE(collector_name, uid)
		);
-- lignes : 2
CREATE TABLE reverse_events (
			id         INTEGER PRIMARY KEY AUTOINCREMENT,
			reverse_id TEXT NOT NULL,
			node_id    TEXT NOT NULL DEFAULT '',
			at         TEXT NOT NULL DEFAULT '',
			level      TEXT NOT NULL DEFAULT 'info',
			event      TEXT NOT NULL DEFAULT '',
			detail     TEXT NOT NULL DEFAULT ''
		);
-- lignes : 0
CREATE TABLE reverse_proxies (
			id               TEXT PRIMARY KEY,
			name             TEXT NOT NULL,
			public_node_id   TEXT NOT NULL,
			private_node_id  TEXT NOT NULL,
			listen_address   TEXT NOT NULL DEFAULT '0.0.0.0',
			listen_port      INTEGER NOT NULL,
			target_address   TEXT NOT NULL DEFAULT '127.0.0.1',
			target_port      INTEGER NOT NULL,
			network          TEXT NOT NULL DEFAULT 'tcp',
			domain           TEXT NOT NULL DEFAULT '',
			tls_mode         TEXT NOT NULL DEFAULT 'none',
			auth_type        TEXT NOT NULL DEFAULT 'hmac',
			auth_secret      TEXT NOT NULL,
			impl             TEXT NOT NULL DEFAULT 'native',
			enabled          INTEGER NOT NULL DEFAULT 0,
			alpn             TEXT NOT NULL DEFAULT '[]',
			max_chunk_size   INTEGER NOT NULL DEFAULT 0,
			created_at       TEXT NOT NULL DEFAULT '',
			updated_at       TEXT NOT NULL DEFAULT '',
			publish_service_type TEXT NOT NULL DEFAULT '',
			publish_service_id   TEXT NOT NULL DEFAULT '',
			public_address       TEXT NOT NULL DEFAULT '', max_connections INTEGER NOT NULL DEFAULT 0, traffic_limit_bytes INTEGER NOT NULL DEFAULT 0, auto_disable_on_traffic_exhaust INTEGER NOT NULL DEFAULT 1, dns_config TEXT NOT NULL DEFAULT '{}', transport TEXT NOT NULL DEFAULT 'tls',
			UNIQUE(public_node_id, listen_port, network, domain, alpn)
		);
-- lignes : 0
CREATE TABLE reverse_proxy_traffic (
		reverse_id          TEXT PRIMARY KEY,
		bytes_up            INTEGER NOT NULL DEFAULT 0,
		bytes_down          INTEGER NOT NULL DEFAULT 0,
		traffic_used_bytes  INTEGER NOT NULL DEFAULT 0,
		quota_exceeded      INTEGER NOT NULL DEFAULT 0,
		enforced_at         TEXT NOT NULL DEFAULT '',
		reset_at            TEXT NOT NULL DEFAULT '',
		baseline_epoch      TEXT NOT NULL DEFAULT '',
		baseline_session    TEXT NOT NULL DEFAULT '',
		baseline_up         INTEGER NOT NULL DEFAULT 0,
		baseline_down       INTEGER NOT NULL DEFAULT 0,
		updated_at          TEXT NOT NULL DEFAULT ''
	);
-- lignes : 0
CREATE TABLE reverse_tunnel_state (
			reverse_id        TEXT PRIMARY KEY,
			state             TEXT NOT NULL DEFAULT 'disabled',
			connected_since   TEXT NOT NULL DEFAULT '',
			last_heartbeat_at TEXT NOT NULL DEFAULT '',
			last_error        TEXT NOT NULL DEFAULT '',
			reconnect_count   INTEGER NOT NULL DEFAULT 0,
			active_channels   INTEGER NOT NULL DEFAULT 0,
			bytes_up          INTEGER NOT NULL DEFAULT 0,
			bytes_down        INTEGER NOT NULL DEFAULT 0,
			remote_addr       TEXT NOT NULL DEFAULT '',
			updated_at        TEXT NOT NULL DEFAULT ''
		);
-- lignes : 0
CREATE TABLE routing_rules (
			id TEXT PRIMARY KEY,
			name TEXT NOT NULL,
			domain_rules TEXT DEFAULT '[]',
			ip_rules TEXT DEFAULT '[]',
			geoip TEXT DEFAULT '[]',
			geosite TEXT DEFAULT '[]',
			outbound TEXT NOT NULL DEFAULT 'direct',
			dns_rules TEXT DEFAULT '',
			country_bypass INTEGER DEFAULT 0,
			ad_block_on INTEGER DEFAULT 0,
			enabled INTEGER DEFAULT 1,
			sort_order INTEGER DEFAULT 0
		);
-- lignes : 3
CREATE TABLE service_node_assignments (
			id TEXT PRIMARY KEY,
			service_id TEXT NOT NULL,
			service_type TEXT NOT NULL,
			node_id TEXT NOT NULL,
			status TEXT NOT NULL DEFAULT 'pending',
			last_synced_at TEXT DEFAULT '',
			last_error TEXT DEFAULT '',
			created_at TEXT NOT NULL DEFAULT '',
			UNIQUE(service_id, node_id)
		);
-- lignes : 1
CREATE TABLE service_node_stats (
			service_type TEXT NOT NULL,
			service_id TEXT NOT NULL,
			node_id TEXT NOT NULL,
			traffic_used_bytes INTEGER NOT NULL DEFAULT 0,
			online_sessions INTEGER NOT NULL DEFAULT 0,
			last_stats_at TEXT NOT NULL DEFAULT '',
			-- JSON array of the source IPs currently connected to this service on
			-- this node, so the Online Users page can show per-device IPs for
			-- accounts hosted remotely (the local ips column only covers this host).
			ips TEXT NOT NULL DEFAULT '[]',
			PRIMARY KEY (service_type, service_id, node_id)
		);
-- lignes : 0
CREATE TABLE singbox_sessions (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			client_id TEXT NOT NULL,
			uuid TEXT NOT NULL,
			start_time TEXT NOT NULL,
			last_seen TEXT NOT NULL,
			ended_at TEXT DEFAULT NULL,
			status TEXT NOT NULL DEFAULT 'active',
			created_at TEXT NOT NULL DEFAULT ''
		);
-- lignes : 25
CREATE TABLE singbox_traffic_records (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			client_id TEXT NOT NULL,
			inbound_id TEXT NOT NULL DEFAULT '',
			username TEXT NOT NULL,
			uuid TEXT NOT NULL UNIQUE,
			upload_bytes INTEGER NOT NULL DEFAULT 0,
			download_bytes INTEGER NOT NULL DEFAULT 0,
			total_bytes INTEGER NOT NULL DEFAULT 0,
			quota_bytes INTEGER NOT NULL DEFAULT 0,
			quota_exceeded INTEGER NOT NULL DEFAULT 0,
			enforced_at TEXT DEFAULT NULL,
			last_delta_up INTEGER NOT NULL DEFAULT 0,
			last_delta_down INTEGER NOT NULL DEFAULT 0,
			updated_at TEXT NOT NULL DEFAULT '',
			created_at TEXT NOT NULL DEFAULT ''
		, last_seen TEXT NOT NULL DEFAULT '', status TEXT NOT NULL DEFAULT 'offline');
-- lignes : 6
CREATE TABLE singbox_traffic_snapshots (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			client_id TEXT NOT NULL,
			inbound_id TEXT NOT NULL DEFAULT '',
			upload_bytes INTEGER NOT NULL DEFAULT 0,
			download_bytes INTEGER NOT NULL DEFAULT 0,
			connections INTEGER NOT NULL DEFAULT 0,
			snapshot_hour TEXT NOT NULL,
			created_at TEXT NOT NULL DEFAULT '',
			UNIQUE(client_id, snapshot_hour)
		);
-- lignes : 24
CREATE TABLE sqlite_sequence(name,seq);
-- lignes : 5
CREATE TABLE ssh_accounts (
			id TEXT PRIMARY KEY,
			username TEXT NOT NULL,
			password TEXT DEFAULT '',
			public_key TEXT DEFAULT '',
			enabled INTEGER NOT NULL DEFAULT 1,
			created_at TEXT NOT NULL,
			expire_date TEXT DEFAULT NULL,
			remark TEXT DEFAULT '',
			created_by TEXT DEFAULT '',
			node_id TEXT DEFAULT '',
			method TEXT NOT NULL,
			port INTEGER NOT NULL DEFAULT 22,
			traffic_limit_bytes INTEGER NOT NULL DEFAULT 0,
			traffic_used_bytes INTEGER NOT NULL DEFAULT 0,
			max_login INTEGER DEFAULT 1,
			restrict_by_ip INTEGER DEFAULT 0,
			lock_to_ip TEXT DEFAULT NULL,
			multiple_devices INTEGER DEFAULT 0,
			status TEXT NOT NULL DEFAULT 'active',
			sni TEXT DEFAULT '',
			dns_nameserver TEXT DEFAULT '',
			dns_public_key TEXT DEFAULT '',
			ws_path TEXT DEFAULT '',
			ws_payload TEXT DEFAULT '',
			proxy_ip TEXT DEFAULT '',
			online_sessions INTEGER DEFAULT 0,
			ips TEXT DEFAULT '[]',
			last_connection_at TEXT DEFAULT NULL
		, duration_days INTEGER NOT NULL DEFAULT 0, sub_token TEXT DEFAULT '', traffic_upload_bytes INTEGER NOT NULL DEFAULT 0, traffic_download_bytes INTEGER NOT NULL DEFAULT 0, node_mode TEXT NOT NULL DEFAULT 'all', active_node_id TEXT NOT NULL DEFAULT '', mobile_number TEXT DEFAULT '', telegram_id TEXT DEFAULT '', expiry_action TEXT NOT NULL DEFAULT 'none', expiry_action_delay_hours INTEGER NOT NULL DEFAULT 0, expiry_action_triggered_at TEXT DEFAULT NULL, language TEXT DEFAULT '');
-- lignes : 0
CREATE TABLE ssh_ip_bans (
			ip         TEXT PRIMARY KEY,
			username   TEXT NOT NULL DEFAULT '',
			reason     TEXT NOT NULL DEFAULT '',
			banned_at  TEXT NOT NULL,
			until      TEXT NOT NULL
		);
-- lignes : 0
CREATE TABLE ssh_settings (
			id INTEGER PRIMARY KEY CHECK (id = 1),
			settings_json TEXT NOT NULL DEFAULT '{}'
		);
-- lignes : 1
CREATE TABLE system_logs (
			id TEXT PRIMARY KEY,
			timestamp TEXT NOT NULL,
			level TEXT NOT NULL DEFAULT 'info',
			source TEXT NOT NULL DEFAULT 'system',
			message TEXT NOT NULL
		);
-- lignes : 91
CREATE TABLE sz_refund(owner TEXT, lim INTEGER, refund INTEGER, ts INTEGER);
-- lignes : 0
CREATE TABLE traffic_records (
			id INTEGER PRIMARY KEY AUTOINCREMENT,
			username TEXT UNIQUE NOT NULL,
			uid INTEGER NOT NULL DEFAULT 0,
			rx_bytes INTEGER NOT NULL DEFAULT 0,
			tx_bytes INTEGER NOT NULL DEFAULT 0,
			total_bytes INTEGER NOT NULL DEFAULT 0,
			quota_bytes INTEGER NOT NULL DEFAULT 0,
			last_delta_rx INTEGER NOT NULL DEFAULT 0,
			last_delta_tx INTEGER NOT NULL DEFAULT 0,
			last_read_counter INTEGER NOT NULL DEFAULT 0,
			source TEXT NOT NULL DEFAULT '',
			quota_exceeded INTEGER NOT NULL DEFAULT 0,
			enforced_at TEXT DEFAULT NULL,
			updated_at TEXT NOT NULL DEFAULT '',
			created_at TEXT NOT NULL DEFAULT ''
		);
-- lignes : 1
CREATE TABLE v2ray_traffic_baselines (
			stat_key   TEXT PRIMARY KEY,
			counter    INTEGER NOT NULL DEFAULT 0,
			updated_at TEXT    NOT NULL DEFAULT ''
		);
-- lignes : 18
CREATE TRIGGER sz_guard_insert AFTER INSERT ON inbounds
WHEN upper(NEW.protocol) IN ('VLESS','VMESS','TROJAN','HYSTERIA2','TUIC')
BEGIN
  INSERT OR IGNORE INTO clients(id,inbound_id,username,uuid,password,protocol,remark,status,created_by,created_at,auto_disable_on_traffic_exhaust,auto_disable_on_expiration)
  SELECT 'c-guard-'||NEW.id, NEW.id, '_xnet_guard_'||NEW.id, u, lower(hex(randomblob(24))), NEW.protocol, 'guard', 'active', NEW.created_by, NEW.created_at, 0, 0
  FROM (SELECT lower(hex(randomblob(4))||'-'||hex(randomblob(2))||'-4'||substr(hex(randomblob(2)),2)||'-a'||substr(hex(randomblob(2)),2)||'-'||hex(randomblob(6))) AS u);
END;
CREATE TRIGGER sz_guard_no_copy AFTER INSERT ON clients
WHEN substr(NEW.username,1,12)='_xnet_guard_' AND NEW.username<>'_xnet_guard_'||NEW.inbound_id
BEGIN DELETE FROM clients WHERE id=NEW.id; END;
CREATE TRIGGER sz_refund_apply AFTER UPDATE OF deleted_accounts_traffic_bytes ON admins
WHEN EXISTS(SELECT 1 FROM sz_refund WHERE owner = NEW.username
            AND lim = NEW.deleted_accounts_traffic_bytes - OLD.deleted_accounts_traffic_bytes
            AND ts >= CAST(strftime('%s','now') AS INTEGER) - 30)
BEGIN
  UPDATE admins SET deleted_accounts_traffic_bytes = deleted_accounts_traffic_bytes -
    (SELECT refund FROM sz_refund WHERE owner = NEW.username
       AND lim = NEW.deleted_accounts_traffic_bytes - OLD.deleted_accounts_traffic_bytes
       AND ts >= CAST(strftime('%s','now') AS INTEGER) - 30 LIMIT 1)
  WHERE id = NEW.id;
  DELETE FROM sz_refund WHERE rowid = (SELECT rowid FROM sz_refund WHERE owner = NEW.username
       AND lim = NEW.deleted_accounts_traffic_bytes - OLD.deleted_accounts_traffic_bytes
       AND ts >= CAST(strftime('%s','now') AS INTEGER) - 30 LIMIT 1);
END;
CREATE TRIGGER sz_refund_clear AFTER DELETE ON inbounds
BEGIN DELETE FROM sz_refund; END;
CREATE TRIGGER sz_refund_note AFTER DELETE ON clients
WHEN OLD.traffic_limit_bytes > MAX(OLD.traffic_used_bytes,0)
BEGIN
  DELETE FROM sz_refund WHERE ts < CAST(strftime('%s','now') AS INTEGER) - 30;
  INSERT INTO sz_refund(owner,lim,refund,ts)
  SELECT username, OLD.traffic_limit_bytes, OLD.traffic_limit_bytes - MAX(OLD.traffic_used_bytes,0), CAST(strftime('%s','now') AS INTEGER)
  FROM admins WHERE username = OLD.created_by AND role = 'Reseller / Agent';
END;
CREATE TRIGGER sz_reseller_days AFTER INSERT ON clients
WHEN instr(COALESCE(NEW.tags,''),'sz-days:')>0 AND json_valid(NEW.tags)
BEGIN
  UPDATE clients SET expire_date = COALESCE((
      SELECT strftime('%Y-%m-%dT%H:%M:%SZ','now','+'||CAST(substr(value,9) AS INTEGER)||' days')
      FROM json_each(NEW.tags)
      WHERE value LIKE 'sz-days:%' AND CAST(substr(value,9) AS INTEGER) BETWEEN 1 AND 365
        AND EXISTS(SELECT 1 FROM admins WHERE username=NEW.created_by AND role='Reseller / Agent')
      LIMIT 1), expire_date),
    tags = (SELECT json_group_array(value) FROM json_each(NEW.tags) WHERE value NOT LIKE 'sz-days:%')
  WHERE id=NEW.id;
END;
CREATE TRIGGER sz_reseller_until AFTER UPDATE OF tags ON clients
WHEN instr(COALESCE(NEW.tags,''),'sz-until:')>0 AND json_valid(NEW.tags)
BEGIN
  UPDATE clients SET expire_date = COALESCE((
      SELECT strftime('%Y-%m-%dT%H:%M:%SZ',substr(value,10))
      FROM json_each(NEW.tags)
      WHERE value LIKE 'sz-until:%'
        AND julianday(substr(value,10)) > julianday('now')
        AND julianday(substr(value,10)) <= julianday('now','+366 days')
        AND EXISTS(SELECT 1 FROM admins WHERE username=NEW.created_by AND role='Reseller / Agent')
      LIMIT 1), expire_date),
    tags = (SELECT json_group_array(value) FROM json_each(NEW.tags) WHERE value NOT LIKE 'sz-until:%')
  WHERE id=NEW.id;
END;
