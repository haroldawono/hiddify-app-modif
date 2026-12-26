import 'package:freezed_annotation/freezed_annotation.dart';

part 'activation_models.freezed.dart';

enum PlanStatus {
  active,
  expired,
  quotaExhausted,
  suspended,
  revoked,
  // --- Ajoutés pour correspondre exactement aux états renvoyés par zephyr_api.py (lot 2) ---
  /// `available` côté serveur : le forfait existe pour cet appareil mais n'est pas
  /// (ou plus) le forfait sélectionné/actif de la session courante.
  available,

  /// `selected` côté serveur : forfait choisi par /v1/plans/select ou /v1/activate
  /// mais dont l'état exact (actif/épuisé/expiré) n'a pas encore été confirmé par X-Net
  /// lors de ce calcul (cas transitoire, voir _plan_state côté serveur).
  selected,

  /// `legacy_unverified` côté serveur : forfait issu d'une migration Lot 1 → Lot 2,
  /// jamais lié à un vrai client X-Net. Ne peut jamais être activé (403 côté serveur).
  legacyUnverified,
}

enum ConnectionStatus {
  disconnected,
  connecting,
  waiting,
  noAvailableProxies,
  connected,
  disconnecting,
  hotReloading,
  error,
}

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
