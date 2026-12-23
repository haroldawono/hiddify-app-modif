import 'package:freezed_annotation/freezed_annotation.dart';

part 'activation_models.freezed.dart';

enum PlanStatus { active, available, selected, expired, quotaExhausted, suspended, revoked }

enum ConnectionStatus { disconnected, connecting, connected, disconnecting, error }

enum BlockReason {
  sessionRequired,
  sessionChanged,
  accessCancelled,
  quotaExhausted,
  sessionRevoked,
  vpnPermissionRequired,
  consentRequired,
  expired,
  suspended,
  deviceMismatch,
  networkUnavailable,
}

enum ActivationError {
  invalidKey,
  expiredKey,
  alreadyBoundToAnotherDevice,
  suspendedKey,
  quotaExhausted,
  tooManyAttempts,
  network,
  server,
}

@freezed
abstract class PlanSnapshot with _$PlanSnapshot {
  const PlanSnapshot._();

  const factory PlanSnapshot({
    required String subscriptionKey,
    required String planName,
    required String networkName,
    required PlanStatus status,
    required int? quotaTotalBytes,
    required int quotaUsedBytes,
    required DateTime? expiresAt,
    required int? speedLimitKbps,
    String? vendorName,
    String? deviceCode,
  }) = _PlanSnapshot;

  @override
  String toString() =>
      'PlanSnapshot(subscriptionKey: ${_maskKey(subscriptionKey)}, planName: $planName, status: $status)';
}

@freezed
abstract class LicenseSession with _$LicenseSession {
  const LicenseSession._();

  const factory LicenseSession({
    required String userId,
    required String sessionId,
    required String ticket,
    required DateTime ticketExpiresAt,
    required String activeKey,
    required List<PlanSnapshot> plans,
  }) = _LicenseSession;

  @override
  String toString() =>
      'LicenseSession(userId: $userId, sessionId: $sessionId, activeKey: ${_maskKey(activeKey)}, plans: ${plans.length})';
}

class ActivationException implements Exception {
  const ActivationException(this.error);

  final ActivationError error;

  @override
  String toString() => 'ActivationException($error)';
}

String _maskKey(String value) {
  final normalized = value.replaceAll(RegExp('[^A-Za-z0-9]'), '').toUpperCase();
  if (normalized.length < 4) return '****';
  return '${normalized.substring(0, 4)}-****-****';
}
