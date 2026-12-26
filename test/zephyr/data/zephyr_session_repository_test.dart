import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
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
