import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/features/connection/model/connection_failure.dart';
import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/zephyr/data/connection_journal_service.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/connection_journal.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

LicenseSession _session({PlanStatus status = PlanStatus.active}) {
  final plan = PlanSnapshot(
    subscriptionKey: '1',
    planName: 'Pack 30 jours',
    networkName: 'Ocean',
    status: status,
    quotaTotalBytes: 5 * 1024 * 1024 * 1024,
    quotaUsedBytes: 1 * 1024 * 1024 * 1024,
    expiresAt: DateTime.now().add(const Duration(days: 20)),
    speedLimitKbps: null,
  );
  return LicenseSession(
    userId: 'user-1',
    sessionId: 'session-1',
    ticket: '',
    ticketExpiresAt: DateTime.now().add(const Duration(hours: 1)),
    activeKey: '1',
    plans: [plan],
  );
}

AsyncValue<ZephyrSession> _sessionValue({PlanStatus status = PlanStatus.active}) {
  return AsyncData(
    ZephyrSession(
      status: ZephyrSessionStatus.active,
      licenseSession: _session(status: status),
    ),
  );
}

void main() {
  test('Journal : connecté puis déconnecté produit les bonnes entrées', () {
    final notifier = ConnectionJournalNotifier();

    notifier.onStatusChanged(null, const AsyncData(vpn.Connecting()));
    expect(notifier.state.first.kind, ConnectionJournalEvent.connectDemande);

    notifier.onStatusChanged(const AsyncData(vpn.Connecting()), const AsyncData(vpn.Connected()));
    expect(notifier.state.first.kind, ConnectionJournalEvent.connecte);
    expect(notifier.state.first.duration, isNull);

    notifier.onStatusChanged(const AsyncData(vpn.Connected()), const AsyncData(vpn.Disconnecting()));
    expect(notifier.state.first.kind, ConnectionJournalEvent.deconnecte);

    notifier.onStatusChanged(const AsyncData(vpn.Disconnecting()), const AsyncData(vpn.Disconnected()));
    final last = notifier.state.first;
    expect(last.kind, ConnectionJournalEvent.deconnecte);
    expect(last.cause, isNull);
  });

  test('Journal : reconnecté calcule la durée depuis la déconnexion', () async {
    final notifier = ConnectionJournalNotifier();

    notifier.onStatusChanged(const AsyncData(vpn.Connected()), const AsyncData(vpn.Disconnected()));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    notifier.onStatusChanged(const AsyncData(vpn.Disconnected()), const AsyncData(vpn.Connected()));

    final entry = notifier.state.where((e) => e.kind == ConnectionJournalEvent.connecte).first;
    expect(entry.duration, isNotNull);
    expect(entry.duration!.inMilliseconds, greaterThan(0));
  });

  test('Journal : déconnexion avec erreur garde la cause', () {
    final notifier = ConnectionJournalNotifier();

    notifier.onStatusChanged(null, const AsyncData(vpn.Disconnected(ServiceLost())));
    final entry = notifier.state.first;
    expect(entry.kind, ConnectionJournalEvent.erreur);
    expect(entry.cause, 'Service VPN interrompu.');
  });

  test('Journal : forfait expiré produit une entrée forfaitTermine', () {
    final notifier = ConnectionJournalNotifier();

    notifier.onSessionChanged(null, _sessionValue(status: PlanStatus.expired));
    expect(notifier.state.first.kind, ConnectionJournalEvent.forfaitTermine);
    expect(notifier.state.first.title, contains('expiré'));
  });
}