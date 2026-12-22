import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/mock_account_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('10 appareils au maximum, principal compris', () async {
    final s = MockAccountService();
    for (var i = 0; i < 9; i++) {
      expect(await s.addDevice('$i', paid: true), isTrue);
    }
    expect(await s.addDevice('de trop', paid: true), isFalse);
  });

  test('clonage : expiration et usage unique', () async {
    var time = DateTime(2026);
    final s = MockAccountService(now: () => time);
    var c = s.newClone();
    time = time.add(const Duration(minutes: 16));
    expect(await s.useClone(c), isNotNull);
    c = s.newClone();
    expect(await s.useClone(c), isNull);
    expect(await s.useClone(c), isNotNull);
  });
}
