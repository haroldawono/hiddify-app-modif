import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ZephyrSessionRepository', () {
    late ZephyrSessionRepository repository;
    late SharedPreferences preferences;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      preferences = await SharedPreferences.getInstance();
      repository = ZephyrSessionRepository(preferences);
    });
    tearDown(() => repository.dispose());

    test('loads a missing session as signed out and publishes later transitions', () async {
      expect(repository.session.status, ZephyrSessionStatus.unknown);
      final states = <ZephyrSession>[];
      final subscription = repository.watchSession().listen(states.add);
      await Future<void>.delayed(Duration.zero);

      expect(repository.session.status, ZephyrSessionStatus.signedOut);
      await repository.setActive(
        userId: 'test-user',
        sessionId: 'test-session',
        ticket: 'test-ticket',
        ticketExpiresAt: DateTime.utc(2030),
      );
      await repository.setBlocked(ZephyrBlockReason.expired);
      await Future<void>.delayed(Duration.zero);

      expect(states.map((session) => session.status), [
        ZephyrSessionStatus.signedOut,
        ZephyrSessionStatus.active,
        ZephyrSessionStatus.blocked,
      ]);
      expect(repository.session.reason, ZephyrBlockReason.expired);
      await subscription.cancel();
    });

    test('restores a complete active session after repository restart', () async {
      final ticketExpiresAt = DateTime.utc(2032, 5, 4, 3, 2, 1);
      final expectedLicenseSession = LicenseSession(
        userId: 'restart-test-user',
        sessionId: 'restart-test-session',
        ticket: 'fake-restart-test-ticket',
        ticketExpiresAt: ticketExpiresAt,
        activeKey: 'FAKE-ACTIVE-KEY-2032',
        plans: [
          PlanSnapshot(
            subscriptionKey: 'FAKE-ARCHIVED-KEY-2031',
            planName: 'Forfait test archivé',
            networkName: 'Réseau test ancien',
            status: PlanStatus.expired,
            quotaTotalBytes: 8_000_000_000,
            quotaUsedBytes: 8_000_000_000,
            expiresAt: DateTime.utc(2031, 12, 31),
            speedLimitKbps: 5_000,
          ),
          PlanSnapshot(
            subscriptionKey: 'FAKE-ACTIVE-KEY-2032',
            planName: 'Forfait test actif',
            networkName: 'Réseau test actuel',
            status: PlanStatus.active,
            quotaTotalBytes: 20_000_000_000,
            quotaUsedBytes: 3_250_000_000,
            expiresAt: DateTime.utc(2032, 12, 31, 23, 59, 59),
            speedLimitKbps: 12_000,
          ),
        ],
      );

      await repository.setActive(licenseSession: expectedLicenseSession);
      repository.dispose();
      repository = ZephyrSessionRepository(preferences);

      final restored = await repository.watchSession().first;
      expect(restored.status, ZephyrSessionStatus.active);
      expect(restored.userId, expectedLicenseSession.userId);
      expect(restored.sessionId, expectedLicenseSession.sessionId);
      expect(restored.ticket, expectedLicenseSession.ticket);
      expect(restored.ticketExpiresAt, ticketExpiresAt);
      expect(restored.licenseSession, expectedLicenseSession);
    });

    test('restores signed-out state after repository restart', () async {
      await repository.setSignedOut();
      repository.dispose();
      repository = ZephyrSessionRepository(preferences);

      final restored = await repository.watchSession().first;
      expect(restored.status, ZephyrSessionStatus.signedOut);
      expect(restored.isSignedOut, isTrue);
    });

    test('preserves an unreadable saved value and resolves to signed out', () async {
      const unreadable = '{not valid json';
      await preferences.setString('zephyr_session_v1', unreadable);

      final states = <ZephyrSession>[];
      final subscription = repository.watchSession().listen(states.add);
      await Future<void>.delayed(Duration.zero);

      expect(states.single.status, ZephyrSessionStatus.signedOut);
      expect(preferences.getString('zephyr_session_v1'), unreadable);
      await subscription.cancel();
    });
  });
}
