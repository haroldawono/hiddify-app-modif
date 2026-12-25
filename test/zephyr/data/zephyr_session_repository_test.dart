import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ZephyrSessionRepository', () {
    late ZephyrSessionRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      repository = ZephyrSessionRepository(await SharedPreferences.getInstance());
    });
    tearDown(() => repository.dispose());

    test('starts unknown and publishes session transitions in memory', () async {
      expect(repository.session.status, ZephyrSessionStatus.unknown);
      final states = <ZephyrSession>[];
      final subscription = repository.watchSession().listen(states.add);
      await Future<void>.delayed(Duration.zero);

      await repository.setSignedOut();
      await repository.setActive(
        userId: 'test-user',
        sessionId: 'test-session',
        ticket: 'test-ticket',
        ticketExpiresAt: DateTime.utc(2030),
      );
      await repository.setBlocked(ZephyrBlockReason.expired);
      await Future<void>.delayed(Duration.zero);

      expect(states.map((session) => session.status), [
        ZephyrSessionStatus.unknown,
        ZephyrSessionStatus.signedOut,
        ZephyrSessionStatus.active,
        ZephyrSessionStatus.blocked,
      ]);
      expect(repository.session.reason, ZephyrBlockReason.expired);
      await subscription.cancel();
    });
  });
}
