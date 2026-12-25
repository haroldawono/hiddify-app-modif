import 'activation_models.dart';

abstract interface class LicenseService {
  Future<LicenseSession> activate(String licenseKey);

  Future<LicenseSession?> refresh();

  /// Sélectionne un autre forfait déjà lié à cet appareil
  /// (POST /v1/plans/select côté serveur, ticket en Bearer).
  /// [planId] est l'identifiant numérique du forfait côté serveur,
  /// exposé par le client dans `PlanSnapshot.subscriptionKey`.
  /// Le serveur échoue (409/404) si le forfait ne peut pas être
  /// sélectionné : l'appelant doit alors garder la session actuelle.
  Future<LicenseSession> selectPlan(String planId);

  Future<void> signOut();
}

abstract interface class DeviceIdentity {
  Future<String> deviceId();

  Future<String> signChallenge(String challenge);
}
