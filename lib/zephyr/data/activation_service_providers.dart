import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/features/profile/data/profile_data_providers.dart';
import 'package:hiddify/zephyr/data/device_activation_service.dart';
import 'package:hiddify/zephyr/data/live_activation_services.dart';
import 'package:hiddify/zephyr/data/mock_activation_services.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:hiddify/zephyr/domain/zephyr_flags.dart';

final mockDeviceIdentityProvider = FutureProvider<DeviceIdentity>((ref) async {
  final preferences = await ref.watch(sharedPreferencesProvider.future);
  return MockDeviceIdentity(preferences);
});

final deviceActivationServiceProvider = FutureProvider<DeviceActivationService>((ref) async {
  final preferences = await ref.watch(sharedPreferencesProvider.future);
  return DeviceActivationService(preferences);
});

final liveDeviceIdentityProvider = FutureProvider<DeviceIdentity>((ref) async {
  final activation = await ref.watch(deviceActivationServiceProvider.future);
  return LiveDeviceIdentity(activation);
});

final deviceIdentityProvider = FutureProvider<DeviceIdentity>((ref) async {
  if (ZephyrFlags.useMockServices) return ref.watch(mockDeviceIdentityProvider.future);
  return ref.watch(liveDeviceIdentityProvider.future);
});

final mockLicenseServiceProvider = FutureProvider<LicenseService>((ref) async {
  final identity = await ref.watch(deviceIdentityProvider.future);
  return MockLicenseService(deviceIdentity: identity);
});

final liveLicenseServiceProvider = FutureProvider<LicenseService>((ref) async {
  final preferences = await ref.watch(sharedPreferencesProvider.future);
  final profiles = await ref.watch(profileRepositoryProvider.future);
  final deviceActivation = await ref.watch(deviceActivationServiceProvider.future);
  return LiveLicenseService(preferences, profiles, deviceActivation);
});

final licenseServiceProvider = FutureProvider<LicenseService>((ref) async {
  if (ZephyrFlags.useMockServices) return ref.watch(mockLicenseServiceProvider.future);
  return ref.watch(liveLicenseServiceProvider.future);
});
