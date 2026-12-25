import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/features/profile/data/profile_data_providers.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/data/mock_activation_services.dart';
import 'package:hiddify/zephyr/data/real_device_identity.dart';
import 'package:hiddify/zephyr/data/real_license_service.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:hiddify/zephyr/domain/zephyr_flags.dart';

final mockDeviceIdentityProvider = FutureProvider<DeviceIdentity>((ref) async {
  final preferences = await ref.watch(sharedPreferencesProvider.future);
  return MockDeviceIdentity(preferences);
});

final liveDeviceIdentityProvider = FutureProvider<DeviceIdentity>((ref) async {
  final preferences = await ref.watch(sharedPreferencesProvider.future);
  return RealDeviceIdentity(preferences);
});

final deviceIdentityProvider = FutureProvider<DeviceIdentity>((ref) async {
  if (ZephyrFlags.useMockServices) return ref.watch(mockDeviceIdentityProvider.future);
  return ref.watch(liveDeviceIdentityProvider.future);
});

/// Code ZP-XXXXXX affiché à l'écran pour le transmettre au vendeur.
final deviceCodeProvider = FutureProvider<String>((ref) async {
  final identity = await ref.watch(deviceIdentityProvider.future);
  return identity.deviceId();
});

/// Un seul client HTTP partagé pour toute l'app (réutilise les connexions TLS).
final zephyrApiClientProvider = Provider<ZephyrApiClient>((ref) {
  return ZephyrApiClient(baseUrl: ZephyrConfig.apiBaseUrl);
});

final mockLicenseServiceProvider = FutureProvider<LicenseService>((ref) async {
  final identity = await ref.watch(deviceIdentityProvider.future);
  return MockLicenseService(deviceIdentity: identity);
});

final liveLicenseServiceProvider = FutureProvider<LicenseService>((ref) async {
  final identity = await ref.watch(deviceIdentityProvider.future);
  final client = ref.watch(zephyrApiClientProvider);
  return RealLicenseService(
    client: client,
    deviceIdentity: identity,
    onProfile: (link) async {
      final profiles = await ref.read(profileRepositoryProvider.future);
      final added = await profiles.addLocal(link).run();
      final id = added.getOrElse((failure) => throw StateError('Profil VPN refusé : $failure'));
      final active = await profiles.setAsActive(id).run();
      active.getOrElse((failure) => throw StateError('Profil VPN non activé : $failure'));
    },
  );
});

final licenseServiceProvider = FutureProvider<LicenseService>((ref) async {
  if (ZephyrFlags.useMockServices) return ref.watch(mockLicenseServiceProvider.future);
  return ref.watch(liveLicenseServiceProvider.future);
});
