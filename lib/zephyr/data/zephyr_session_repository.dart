import 'dart:async';
import 'dart:convert';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _sessionPreferenceKey = 'zephyr_session_v1';

/// Repository de session Zéphyr avec persistance locale.
///
/// La session active (ticket, clé, forfaits) est sauvegardée dans les
/// preferences à chaque changement d'état et restaurée au démarrage, de
/// sorte qu'un redémarrage de l'app ne déconnecte pas l'utilisateur.
class ZephyrSessionRepository {
  ZephyrSessionRepository(this._preferences);

  final SharedPreferences _preferences;

  final _controller = StreamController<ZephyrSession>.broadcast();

  ZephyrSession _session = const ZephyrSession(status: ZephyrSessionStatus.unknown);
  bool _loaded = false;

  ZephyrSession get session => _session;

  Future<void> _ensureLoaded() async {
    if (_loaded) return;
    _loaded = true;
    await _loadSession();
  }

  Future<void> _loadSession() async {
    try {
      final json = _preferences.getString(_sessionPreferenceKey);
      if (json == null || json.isEmpty) {
        _session = const ZephyrSession(status: ZephyrSessionStatus.signedOut);
        return;
      }
      final map = jsonDecode(json) as Map<String, dynamic>;
      _session = _sessionFromJson(map);
    } catch (_) {
      // Ne pas effacer la valeur illisible : elle pourra être examinée ou
      // remplacée seulement après une nouvelle activation explicite.
      _session = const ZephyrSession(status: ZephyrSessionStatus.signedOut);
    }
  }

  Future<void> _saveSession() async {
    await _preferences.setString(_sessionPreferenceKey, jsonEncode(_sessionToJson(_session)));
  }

  Stream<ZephyrSession> watchSession() async* {
    await _ensureLoaded();
    yield _session;
    yield* _controller.stream;
  }

  Future<void> setSignedOut() async {
    await _ensureLoaded();
    _session = const ZephyrSession(status: ZephyrSessionStatus.signedOut);
    await _saveSession();
    _controller.add(_session);
  }

  Future<void> setActive({
    LicenseSession? licenseSession,
    String? userId,
    String? sessionId,
    String? ticket,
    DateTime? ticketExpiresAt,
  }) async {
    await _ensureLoaded();
    if (licenseSession != null) {
      _session = ZephyrSession(
        status: ZephyrSessionStatus.active,
        userId: licenseSession.userId,
        sessionId: licenseSession.sessionId,
        ticket: licenseSession.ticket,
        ticketExpiresAt: licenseSession.ticketExpiresAt,
        licenseSession: licenseSession,
      );
    } else if (userId != null && sessionId != null && ticket != null && ticketExpiresAt != null) {
      _session = ZephyrSession(
        status: ZephyrSessionStatus.active,
        userId: userId,
        sessionId: sessionId,
        ticket: ticket,
        ticketExpiresAt: ticketExpiresAt,
      );
    } else {
      throw ArgumentError('A LicenseSession or complete session fields are required.');
    }
    await _saveSession();
    _controller.add(_session);
  }

  Future<void> setBlocked(ZephyrBlockReason reason) async {
    await _ensureLoaded();
    _session = ZephyrSession(status: ZephyrSessionStatus.blocked, reason: reason);
    await _saveSession();
    _controller.add(_session);
  }

  Future<void> setUnknown() async {
    await _ensureLoaded();
    _session = const ZephyrSession(status: ZephyrSessionStatus.unknown);
    await _saveSession();
    _controller.add(_session);
  }

  Future<void> signOut() async {
    await _ensureLoaded();
    await _preferences.remove(_sessionPreferenceKey);
    _session = const ZephyrSession(status: ZephyrSessionStatus.signedOut);
    _controller.add(_session);
  }

  void dispose() {
    _loaded = false;
    _controller.close();
  }

  // ── Serialisation ──────────────────────────────────────────────

  Map<String, dynamic> _sessionToJson(ZephyrSession s) {
    final data = <String, dynamic>{'status': s.status.name};
    if (s.reason != null) data['reason'] = s.reason!.name;
    if (s.userId != null) data['userId'] = s.userId;
    if (s.sessionId != null) data['sessionId'] = s.sessionId;
    if (s.ticket != null) data['ticket'] = s.ticket;
    if (s.ticketExpiresAt != null) data['ticketExpiresAt'] = s.ticketExpiresAt!.toUtc().toIso8601String();
    if (s.licenseSession != null) data['licenseSession'] = _licenseSessionToJson(s.licenseSession!);
    return data;
  }

  ZephyrSession _sessionFromJson(Map<String, dynamic> m) {
    final status = ZephyrSessionStatus.values.firstWhere(
      (e) => e.name == m['status'],
      orElse: () => ZephyrSessionStatus.unknown,
    );
    return ZephyrSession(
      status: status,
      reason: m['reason'] != null
          ? BlockReason.values.firstWhere((e) => e.name == m['reason'], orElse: () => BlockReason.sessionRequired)
          : null,
      userId: m['userId'] as String?,
      sessionId: m['sessionId'] as String?,
      ticket: m['ticket'] as String?,
      ticketExpiresAt: m['ticketExpiresAt'] != null ? DateTime.tryParse(m['ticketExpiresAt'] as String) : null,
      licenseSession: m['licenseSession'] != null
          ? _licenseSessionFromJson(m['licenseSession'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> _licenseSessionToJson(LicenseSession s) {
    return {
      'userId': s.userId,
      'sessionId': s.sessionId,
      'ticket': s.ticket,
      'ticketExpiresAt': s.ticketExpiresAt.toUtc().toIso8601String(),
      'activeKey': s.activeKey,
      'plans': s.plans.map(_planSnapshotToJson).toList(),
    };
  }

  LicenseSession _licenseSessionFromJson(Map<String, dynamic> m) {
    return LicenseSession(
      userId: m['userId'] as String? ?? '',
      sessionId: m['sessionId'] as String? ?? '',
      ticket: m['ticket'] as String? ?? '',
      ticketExpiresAt:
          DateTime.tryParse(m['ticketExpiresAt'] as String? ?? '') ??
          DateTime.now().toUtc().add(const Duration(days: 30)),
      activeKey: m['activeKey'] as String? ?? '',
      plans: (m['plans'] as List? ?? const []).map((e) => _planSnapshotFromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Map<String, dynamic> _planSnapshotToJson(PlanSnapshot p) {
    return {
      'subscriptionKey': p.subscriptionKey,
      'planName': p.planName,
      'networkName': p.networkName,
      'status': p.status.name,
      'quotaTotalBytes': p.quotaTotalBytes,
      'quotaUsedBytes': p.quotaUsedBytes,
      'expiresAt': p.expiresAt?.toUtc().toIso8601String(),
      'speedLimitKbps': p.speedLimitKbps,
    };
  }

  PlanSnapshot _planSnapshotFromJson(Map<String, dynamic> m) {
    return PlanSnapshot(
      subscriptionKey: m['subscriptionKey'] as String? ?? '',
      planName: m['planName'] as String? ?? '',
      networkName: m['networkName'] as String? ?? '',
      status: PlanStatus.values.firstWhere((e) => e.name == m['status'], orElse: () => PlanStatus.active),
      quotaTotalBytes: m['quotaTotalBytes'] as int?,
      quotaUsedBytes: m['quotaUsedBytes'] as int? ?? 0,
      expiresAt: m['expiresAt'] != null ? DateTime.tryParse(m['expiresAt'] as String) : null,
      speedLimitKbps: m['speedLimitKbps'] as int?,
    );
  }
}

/// Provider du repository de session Zéphyr (persistant).
final zephyrSessionRepositoryProvider = Provider<ZephyrSessionRepository>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider).requireValue;
  return ZephyrSessionRepository(prefs);
});

/// Provider qui expose l'état courant de session comme un flux.
final zephyrSessionStateProvider = StreamProvider<ZephyrSessionState>((ref) {
  final repo = ref.watch(zephyrSessionRepositoryProvider);
  ref.onDispose(repo.dispose);
  return repo.watchSession();
});

/// Alias conservé pour les consommateurs déjà intégrés pendant P2.
final zephyrSessionProvider = zephyrSessionStateProvider;
