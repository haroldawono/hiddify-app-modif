import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/mock_activation_services.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeDeviceIdentity implements DeviceIdentity {
  @override
  Future<String> deviceId() async => 'device-test';

  @override
  Future<String> signChallenge(String challenge) async => 'signed:$challenge';
}

MockLicenseService _service() => MockLicenseService(
  deviceIdentity: _FakeDeviceIdentity(),
  latency: Duration.zero,
  clock: () => DateTime.utc(2026, 1, 1),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MockLicenseService', () {
    test('ACTV-TEST-0001 renvoie le plan Pack 30 jours MTN', () async {
      final session = await _service().activate('ACTV-TEST-0001');
      final plan = session.plans.single;

      expect(session.userId, 'mock-user-device-test');
      expect(session.activeKey, 'ACTV-TEST-0001');
      expect(session.ticketExpiresAt, DateTime.utc(2026, 1, 31));
      expect(plan.planName, 'Pack 30 jours');
      expect(plan.networkName, 'MTN');
      expect(plan.status, PlanStatus.active);
      expect(plan.quotaTotalBytes, 10000000000);
      expect(plan.quotaUsedBytes, 2300000000);
    });

    test('UNLM-TEST-0005 renvoie un plan Orange illimité de sept jours', () async {
      final session = await _service().activate('UNLM-TEST-0005');
      final plan = session.plans.single;

      expect(plan.planName, 'Illimité 7 jours');
      expect(plan.networkName, 'Orange');
      expect(plan.quotaTotalBytes, isNull);
      expect(plan.expiresAt, DateTime.utc(2026, 1, 8));
    });

    final expectedBlocks = <String, PlanStatus>{
      'EXPR-TEST-0002': PlanStatus.expired,
      'QUOT-TEST-0003': PlanStatus.quotaExhausted,
      'SUSP-TEST-0004': PlanStatus.suspended,
    };

    for (final entry in expectedBlocks.entries) {
      test('${entry.key} renvoie le statut ${entry.value.name}', () async {
        final session = await _service().activate(entry.key);
        expect(session.plans.single.status, entry.value);
      });
    }

    final expectedErrors = <String, ActivationError>{
      'USED-TEST-0007': ActivationError.alreadyBoundToAnotherDevice,
      'NETW-TEST-0006': ActivationError.network,
      'ABCD-TEST-0009': ActivationError.invalidKey,
    };

    for (final entry in expectedErrors.entries) {
      test('${entry.key} produit ${entry.value.name}', () async {
        await expectLater(
          _service().activate(entry.key),
          throwsA(isA<ActivationException>().having((error) => error.error, 'error', entry.value)),
        );
      });
    }

    test('les représentations de session ne révèlent pas la clé entière', () async {
      final session = await _service().activate('ACTV-TEST-0001');
      expect(session.toString(), isNot(contains('ACTV-TEST-0001')));
      expect(session.toString(), contains('ACTV-****-****'));
      expect(session.plans.single.toString(), isNot(contains('ACTV-TEST-0001')));
    });
  });

  test('MockDeviceIdentity persiste le même UUID v4 sous zephyr_device_id', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final identity = MockDeviceIdentity(preferences);

    final first = await identity.deviceId();
    final second = await MockDeviceIdentity(preferences).deviceId();

    expect(first, second);
    expect(preferences.getString('zephyr_device_id'), first);
    expect(first, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
  });
}
