import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';

class ZephyrSessionRepository {
  ZephyrSessionRepository();

  final _controller = StreamController<ZephyrSession>.broadcast();

  ZephyrSession _session = const ZephyrSession(status: ZephyrSessionStatus.unknown);

  ZephyrSession get session => _session;

  Stream<ZephyrSession> watchSession() async* {
    yield _session;
    yield* _controller.stream;
  }

  Future<void> setSignedOut() async {
    _session = const ZephyrSession(status: ZephyrSessionStatus.signedOut);
    _controller.add(_session);
  }

  Future<void> restore(SharedPreferences preferences) async {
    final key = preferences.getString('zephyr_active_license_key');
    if (key == null || key.isEmpty) {
      await setSignedOut();
      return;
    }
    _session = ZephyrSession(
      status: ZephyrSessionStatus.active,
      userId: 'restored-user',
      sessionId: 'restored-session',
      ticket: key,
      ticketExpiresAt: DateTime.now().add(const Duration(minutes: 5)),
    );
    _controller.add(_session);
  }

  Future<void> setActive({
    LicenseSession? licenseSession,
    String? userId,
    String? sessionId,
    String? ticket,
    DateTime? ticketExpiresAt,
  }) async {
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
    _controller.add(_session);
  }

  Future<void> setBlocked(ZephyrBlockReason reason) async {
    _session = ZephyrSession(status: ZephyrSessionStatus.blocked, reason: reason);
    _controller.add(_session);
  }

  Future<void> setUnknown() async {
    _session = const ZephyrSession(status: ZephyrSessionStatus.unknown);
    _controller.add(_session);
  }

  Future<void> signOut() async {
    _session = const ZephyrSession(status: ZephyrSessionStatus.signedOut);
    _controller.add(_session);
  }

  void dispose() {
    _controller.close();
  }
}

/// Provider de la session Zéphyr.
final zephyrSessionRepositoryProvider = Provider<ZephyrSessionRepository>((ref) {
  return ZephyrSessionRepository();
});

/// Provider qui expose l'état courant de session comme un flux.
final zephyrSessionStateProvider = StreamProvider<ZephyrSessionState>((ref) {
  final repo = ref.watch(zephyrSessionRepositoryProvider);
  ref.onDispose(repo.dispose);
  return repo.watchSession();
});

/// Alias conservé pour les consommateurs déjà intégrés pendant P2.
final zephyrSessionProvider = zephyrSessionStateProvider;
