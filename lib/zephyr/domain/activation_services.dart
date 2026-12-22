import 'package:hiddify/zephyr/domain/activation_models.dart';

abstract interface class LicenseService {
  Future<LicenseSession> activate(String licenseKey);

  Future<LicenseSession?> refresh();

  Future<LicenseSession> selectPlan(String subscriptionKey);

  Future<void> signOut();
}

abstract interface class DeviceIdentity {
  Future<String> deviceId();

  Future<String> signChallenge(String challenge);
}
