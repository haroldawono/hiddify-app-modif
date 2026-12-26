import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';

const _deviceIdPreferenceKey = 'zephyr_device_id';
const _mockLatency = Duration(milliseconds: 900);

class MockDeviceIdentity implements DeviceIdentity {
  MockDeviceIdentity(this._preferences);

  final SharedPreferences _preferences;

  @override
  Future<String> deviceId() async {
    final saved = _preferences.getString(_deviceIdPreferenceKey);
    if (saved != null && saved.isNotEmpty) return saved;

    const uuid = Uuid();
    final generated = uuid.v4();
    await _preferences.setString(_deviceIdPreferenceKey, generated);
    return generated;
  }

  @override
  Future<String> signChallenge(String challenge) async {
    final id = await deviceId();
    return Hmac(sha256, utf8.encode(id)).convert(utf8.encode(challenge)).toString();
  }
}

class MockLicenseService implements LicenseService {
  MockLicenseService({required DeviceIdentity deviceIdentity, this.latency = _mockLatency, DateTime Function()? clock})
    : _deviceIdentity = deviceIdentity,
      _clock = clock ?? DateTime.now;

  final DeviceIdentity _deviceIdentity;
  final Duration latency;
  final DateTime Function() _clock;

  @override
  Future<LicenseSession> activate(String licenseKey) async {
    await Future<void>.delayed(latency);
    final normalized = licenseKey.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase();
    if (normalized.length != 12) throw const ActivationException(ActivationError.invalidKey);

    final deviceId = await _deviceIdentity.deviceId();
    final now = _clock();
    switch (normalized) {
      case 'ACTVTEST0001':
        return _session(
          licenseKey,
          deviceId,
          now,
          planName: 'Pack 30 jours',
          networkName: 'MTN',
          quotaTotalBytes: 10_000_000_000,
          quotaUsedBytes: 2_300_000_000,
          expiresIn: const Duration(days: 30),
        );
      case 'UNLMTEST0005':
        return _session(
          licenseKey,
          deviceId,
          now,
          planName: 'Illimité 7 jours',
          networkName: 'Orange',
          quotaTotalBytes: null,
          quotaUsedBytes: 0,
          expiresIn: const Duration(days: 7),
        );
      case 'EXPRTEST0002':
        return _session(
          licenseKey,
          deviceId,
          now,
          planName: 'Forfait terminé',
          networkName: 'MTN',
          quotaTotalBytes: 10_000_000_000,
          quotaUsedBytes: 2_300_000_000,
          expiresIn: Duration.zero,
          planStatus: PlanStatus.expired,
        );
      case 'QUOTTEST0003':
        return _session(
          licenseKey,
          deviceId,
          now,
          planName: 'Données épuisées',
          networkName: 'MTN',
          quotaTotalBytes: 10_000_000_000,
          quotaUsedBytes: 10_000_000_000,
          expiresIn: const Duration(days: 30),
          planStatus: PlanStatus.quotaExhausted,
        );
      case 'SUSPTEST0004':
        return _session(
          licenseKey,
          deviceId,
          now,
          planName: 'Accès suspendu',
          networkName: 'MTN',
          quotaTotalBytes: 10_000_000_000,
          quotaUsedBytes: 0,
          expiresIn: const Duration(days: 30),
          planStatus: PlanStatus.suspended,
        );
      case 'USEDTEST0007':
        throw const ActivationException(ActivationError.alreadyBoundToAnotherDevice);
      case 'NETWTEST0006':
        throw const ActivationException(ActivationError.network);
      default:
        throw const ActivationException(ActivationError.invalidKey);
    }
  }

  LicenseSession _session(
    String licenseKey,
    String deviceId,
    DateTime now, {
    required String planName,
    required String networkName,
    required int? quotaTotalBytes,
    required int quotaUsedBytes,
    required Duration expiresIn,
    PlanStatus planStatus = PlanStatus.active,
  }) {
    final expiry = now.add(expiresIn);
    return LicenseSession(
      userId: 'mock-user-$deviceId',
      sessionId: 'mock-session-${expiry.millisecondsSinceEpoch}',
      ticket: 'mock-ticket-${expiry.millisecondsSinceEpoch}',
      ticketExpiresAt: expiry,
      activeKey: licenseKey,
      plans: [
        PlanSnapshot(
          subscriptionKey: licenseKey,
          planName: planName,
          networkName: networkName,
          status: planStatus,
          quotaTotalBytes: quotaTotalBytes,
          quotaUsedBytes: quotaUsedBytes,
          expiresAt: expiry,
          speedLimitKbps: null,
        ),
      ],
    );
  }

  @override
  Future<LicenseSession?> refresh() async => null;

  @override
  Future<LicenseSession> selectPlan(String planId) async {
    await Future<void>.delayed(latency);
    // Le mock ne connaît qu'un seul forfait par session : sélectionner un
    // autre id est une erreur explicite plutôt qu'un succès simulé.
    throw const ActivationException(ActivationError.invalidKey);
  }

  @override
  Future<void> signOut() async {}
}
