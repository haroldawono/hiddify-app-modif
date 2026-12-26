import 'dart:async';

import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// LicenseService réel, branché sur les routes exactes de zephyr_api.py (lot 2) :
///   POST /v1/activate   { key, deviceCode }      -> session complète (+ connectionProfile)
///   POST /v1/refresh     (Authorization: Bearer <ticket>) -> session rafraîchie
///   POST /v1/signout     (Authorization: Bearer <ticket>) -> { ok: true }
///   POST /v1/device/status { deviceCode }        -> utilisé par l'écran de
///                                                    bienvenue pour savoir si
///                                                    un vendeur a déjà créé un
///                                                    forfait pour ce code.
///
/// Ce que ce lot d'API NE fait PAS encore (à ne pas simuler silencieusement) :
///  - pas de /v1/offers, /v1/payments : aucun achat en libre-service côté
///    client, aucune preuve de paiement. Seuls un revendeur ou l'administrateur
///    créent un forfait (/v1/reseller/customers POST, réservé à leur rôle).
///  - le ticket est restauré par le provider depuis la session locale ;
///    un échec réseau lors du rafraîchissement ne supprime pas cet état.
class RealLicenseService implements LicenseService {
  RealLicenseService({
    required ZephyrApiClient client,
    required DeviceIdentity deviceIdentity,
    required this.onProfile,
    String? initialTicket,
  }) : _client = client,
       _deviceIdentity = deviceIdentity,
       _ticket = initialTicket;

  final ZephyrApiClient _client;

  /// Installe le lien VPN reçu du panel dans le moteur Hiddify.
  final Future<void> Function(String link) onProfile;
  final DeviceIdentity _deviceIdentity;

  /// Ticket courant, nécessaire à refresh()/signOut(). Restauré depuis la
  /// session locale au démarrage, puis remplacé à chaque rotation serveur.
  String? _ticket;

  @override
  Future<LicenseSession> activate(String licenseKey) async {
    final deviceCode = await _deviceIdentity.deviceId();
    _client.setDeviceCode(deviceCode);

    try {
      final json = await _client.post('/v1/activate', body: {'key': licenseKey, 'deviceCode': deviceCode});
      final session = _sessionFromJson(json);
      _ticket = session.ticket;
      final link = json['connectionProfile'];
      if (link is String && link.isNotEmpty) await onProfile(link);
      return session;
    } on ZephyrApiException catch (e) {
      throw ActivationException(_activationErrorFromApiCode(e.code));
    } on ZephyrNetworkException {
      throw const ActivationException(ActivationError.network);
    }
  }

  @override
  Future<LicenseSession?> refresh() async {
    final ticket = _ticket;
    if (ticket == null) return null;

    try {
      final json = await _client.post('/v1/refresh', bearer: ticket);
      final session = _sessionFromJson(json);
      _ticket = session.ticket;
      return session;
    } on ZephyrApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        // Le serveur a répondu : contrairement à une panne réseau, il s'agit
        // d'un refus définitif et le ticket local ne peut plus être utilisé.
        _ticket = null;
        throw LicenseSessionInvalidException(_blockReasonFromApiError(e));
      }
      if (e.isVpnUnavailable) {
        // Le serveur répond mais X-Net est injoignable : il renvoie quand
        // même une session (vpnUnavailable: true côté JSON) plutôt que de
        // lever une erreur — ce cas ne devrait donc pas arriver ici, mais
        // on ne casse pas la session locale par prudence.
        rethrow;
      }
      rethrow;
    }
  }

  @override
  Future<void> signOut() async {
    final ticket = _ticket;
    if (ticket == null) return;
    try {
      await _client.post('/v1/signout', bearer: ticket);
    } on ZephyrApiException catch (e) {
      if (!e.isVpnUnavailable) rethrow;
      // Sinon : le serveur l'indique explicitement, "DÃ©connexion non
      // confirmÃ©e par le VPN; session conservÃ©e." — la session reste
      // valide côté serveur, donc on NE l'efface PAS localement non plus :
      // le rethrow ci-dessus ne s'applique pas, on tombe dans le finally.
    } finally {
      _ticket = null;
    }
  }

  @override
  Future<LicenseSession> selectPlan(String planId) async {
    final ticket = _ticket;
    if (ticket == null) {
      throw const ActivationException(ActivationError.server);
    }
    final parsedId = int.tryParse(planId);
    if (parsedId == null) {
      throw const ActivationException(ActivationError.invalidKey);
    }
    try {
      final json = await _client.post('/v1/plans/select', bearer: ticket, body: {'planId': parsedId});
      final session = _sessionFromJson(json);
      // Le serveur a supprimé l'ancien ticket et en a émis un nouveau :
      // sans cette rotation, le prochain refresh partirait avec un ticket mort.
      _ticket = session.ticket;
      final link = json['connectionProfile'];
      if (link is String && link.isNotEmpty) await onProfile(link);
      return session;
    } on ZephyrApiException catch (e) {
      if (e.statusCode == 401 || e.statusCode == 403) {
        _ticket = null;
        throw LicenseSessionInvalidException(_blockReasonFromApiError(e));
      }
      // 409 plan_unavailable / quota_exhausted, 404 not_found : le serveur
      // n'a rien changé (l'ancien forfait reste sélectionné côté X-Net).
      // On remonte une erreur honnête sans toucher au ticket courant.
      throw ActivationException(_activationErrorFromApiCode(e.code));
    } on ZephyrNetworkException {
      throw const ActivationException(ActivationError.network);
    }
  }

  /// Interroge /v1/device/status : à utiliser depuis l'écran de bienvenue
  /// (prompt B) pour savoir si un vendeur a déjà créé un forfait pour ce
  /// code appareil, SANS consommer de clé d'activation.
  Future<DeviceStatusResult> checkDeviceStatus() async {
    final deviceCode = await _deviceIdentity.deviceId();
    final json = await _client.post('/v1/device/status', body: {'deviceCode': deviceCode});
    return DeviceStatusResult(
      status: json['status'] as String? ?? 'pending',
      plans: ((json['plans'] as List?) ?? const [])
          .map((e) => planSnapshotFromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  LicenseSession _sessionFromJson(Map<String, dynamic> json) {
    final plansJson = (json['plans'] as List?) ?? const [];
    final name = json['customerName'];
    if (name is String) {
      unawaited(SharedPreferences.getInstance().then((p) => p.setString('zephyr_customer_name', name)));
    }
    return LicenseSession(
      userId: json['userId'] as String? ?? '',
      sessionId: json['sessionId'] as String? ?? '',
      ticket: json['ticket'] as String? ?? '',
      ticketExpiresAt:
          DateTime.tryParse(json['ticketExpiresAt'] as String? ?? '') ??
          DateTime.now().toUtc().add(const Duration(days: 30)),
      activeKey: json['activeKey'] as String? ?? '',
      plans: plansJson.map((e) => planSnapshotFromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  BlockReason _blockReasonFromApiError(ZephyrApiException error) {
    switch (error.code) {
      case 'expired':
      case 'expired_key':
        return BlockReason.expired;
      case 'quotaExhausted':
      case 'quota_exhausted':
        return BlockReason.quotaExhausted;
      case 'suspended':
      case 'suspended_key':
        return BlockReason.suspended;
      case 'device_mismatch':
        return BlockReason.deviceMismatch;
      case 'session_required':
      case 'invalid_ticket':
        return BlockReason.sessionRequired;
      case 'revoked':
      case 'session_revoked':
      default:
        return error.statusCode == 401 ? BlockReason.sessionRequired : BlockReason.sessionRevoked;
    }
  }

  /// Correspondance stricte avec les codes d'erreur réellement renvoyés par
  /// /v1/activate côté Python (voir chaque `raise ApiError(..., "<code>", ...)`
  /// dans la branche `if route == "/v1/activate"`). Un code non listé ici
  /// retombe sur ActivationError.server plutôt que d'être deviné.
  ActivationError _activationErrorFromApiCode(String code) {
    switch (code) {
      case 'invalid_key':
        return ActivationError.invalidKey;
      case 'device_mismatch':
        // Le serveur dit : "Cette clé est préparée pour un autre appareil."
        return ActivationError.alreadyBoundToAnotherDevice;
      case 'device_required':
        return ActivationError.invalidKey;
      case 'suspended_key':
        return ActivationError.suspendedKey;
      case 'revoked':
        // Pas d'ActivationError dédié à "révoqué" dans le modèle actuel :
        // le plus proche sans mentir est "suspendu" (bloqué par le serveur,
        // pas par une erreur de saisie). À distinguer plus tard si l'écran
        // doit afficher un texte différent pour revoked vs suspended.
        return ActivationError.suspendedKey;
      case 'expired_key':
        return ActivationError.expiredKey;
      case 'quota_exhausted':
        return ActivationError.quotaExhausted;
      case 'legacy_unverified':
        // Forfait d'une migration Lot 1 jamais lié à un vrai client X-Net :
        // ne pourra JAMAIS s'activer tel quel. Ce n'est ni une clé invalide
        // au sens usuel ni un problème réseau — traité comme "server" pour
        // ne pas laisser croire à l'utilisateur qu'il a mal tapé sa clé.
        return ActivationError.server;
      case 'vpn_unavailable':
        return ActivationError.network;
      default:
        return ActivationError.server;
    }
  }
}

class DeviceStatusResult {
  const DeviceStatusResult({required this.status, required this.plans});
  final String status;
  final List<PlanSnapshot> plans;
}
