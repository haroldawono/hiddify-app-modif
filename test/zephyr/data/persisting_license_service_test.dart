import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('persists a definitive server rejection as blocked, not active', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = ZephyrSessionRepository(preferences);
    await repository.setActive(licenseSession: _session('persisted-ticket', '1'));
    final service = PersistingLicenseService(
      _FakeLicenseService(
        onRefresh: () async => throw const LicenseSessionInvalidException(BlockReason.quotaExhausted),
      ),
      repository,
    );

    await expectLater(service.refresh(), throwsA(isA<LicenseSessionInvalidException>()));

    expect(repository.session.status, ZephyrSessionStatus.blocked);
    expect(repository.session.reason, BlockReason.quotaExhausted);
    repository.dispose();
  });

  test('serializes refresh and plan change and leaves the newest ticket persisted', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final repository = ZephyrSessionRepository(preferences);
    await repository.setActive(licenseSession: _session('starting-ticket', '1'));
    final delegate = _QueuedLicenseService();
    final service = PersistingLicenseService(delegate, repository);

    final refreshing = service.refresh();
    await delegate.refreshStarted.future;
    final selecting = service.selectPlan('2');
    await Future<void>.delayed(Duration.zero);
    expect(delegate.calls, ['refresh:start']);

    delegate.releaseRefresh.complete();
    await Future.wait([refreshing, selecting]);

    expect(delegate.calls, ['refresh:start', 'refresh:end', 'select:2']);
    expect(repository.session.ticket, 'plan-ticket');
    expect(repository.session.licenseSession?.activeKey, '2');
    repository.dispose();
  });
}

LicenseSession _session(String ticket, String planId) => LicenseSession(
  userId: 'test-user',
  sessionId: 'session-$ticket',
  ticket: ticket,
  ticketExpiresAt: DateTime.utc(2032),
  activeKey: planId,
  plans: [
    PlanSnapshot(
      subscriptionKey: planId,
      planName: 'Pack test',
      networkName: 'Réseau test',
      status: PlanStatus.active,
      quotaTotalBytes: 10_000_000_000,
      quotaUsedBytes: 0,
      expiresAt: DateTime.utc(2032),
      speedLimitKbps: null,
    ),
  ],
);

class _FakeLicenseService implements LicenseService {
  _FakeLicenseService({this.onRefresh});

  final Future<LicenseSession?> Function()? onRefresh;

  @override
  Future<LicenseSession> activate(String licenseKey) async => _session('activated-ticket', '1');

  @override
  Future<LicenseSession?> refresh() => onRefresh?.call() ?? Future<LicenseSession?>.value(null);

  @override
  Future<LicenseSession> selectPlan(String planId) async => _session('plan-ticket', planId);

  @override
  Future<void> signOut() async {}
}

class _QueuedLicenseService extends _FakeLicenseService {
  final refreshStarted = Completer<void>();
  final releaseRefresh = Completer<void>();
  final calls = <String>[];

  @override
  Future<LicenseSession?> refresh() async {
    calls.add('refresh:start');
    refreshStarted.complete();
    await releaseRefresh.future;
    calls.add('refresh:end');
    return _session('refresh-ticket', '1');
  }

  @override
  Future<LicenseSession> selectPlan(String planId) async {
    calls.add('select:$planId');
    return _session('plan-ticket', planId);
  }
}
