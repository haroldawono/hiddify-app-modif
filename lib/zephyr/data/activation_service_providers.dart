import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/features/profile/data/profile_data_providers.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/data/mock_activation_services.dart';
import 'package:hiddify/zephyr/data/real_device_identity.dart';
import 'package:hiddify/zephyr/data/real_license_service.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:hiddify/zephyr/domain/zephyr_flags.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';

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
  final session = await ref.watch(zephyrSessionStateProvider.future);
  final client = ref.watch(zephyrApiClientProvider);
  return RealLicenseService(
    client: client,
    deviceIdentity: identity,
    initialTicket: session.status == ZephyrSessionStatus.active ? session.ticket : null,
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
  final delegate = ZephyrFlags.useMockServices
      ? await ref.watch(mockLicenseServiceProvider.future)
      : await ref.watch(liveLicenseServiceProvider.future);
  return PersistingLicenseService(delegate, ref.read(zephyrSessionRepositoryProvider));
});

/// Sérialise les opérations qui partagent le ticket et écrit chaque résultat
/// avant de laisser démarrer le suivant. Une réponse de refresh ancienne ne
/// peut donc pas écraser la session issue d'un changement de forfait.
class PersistingLicenseService implements LicenseService {
  PersistingLicenseService(this._delegate, this._repository);

  final LicenseService _delegate;
  final ZephyrSessionRepository _repository;
  Future<void> _tail = Future<void>.value();

  Future<T> _serialize<T>(Future<T> Function() operation) {
    final result = _tail.then<T>((_) => operation());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<T> _withInvalidation<T>(Future<T> Function() operation) => _serialize(() async {
    try {
      return await operation();
    } on LicenseSessionInvalidException catch (error) {
      await _repository.setBlocked(error.reason);
      rethrow;
    }
  });

  @override
  Future<LicenseSession> activate(String licenseKey) => _withInvalidation(() async {
    final session = await _delegate.activate(licenseKey);
    await _repository.setActive(licenseSession: session);
    return session;
  });

  @override
  Future<LicenseSession?> refresh() => _withInvalidation(() async {
    final session = await _delegate.refresh();
    if (session != null) await _repository.setActive(licenseSession: session);
    return session;
  });

  @override
  Future<LicenseSession> selectPlan(String planId) => _withInvalidation(() async {
    final session = await _delegate.selectPlan(planId);
    await _repository.setActive(licenseSession: session);
    return session;
  });

  @override
  Future<void> signOut() => _withInvalidation(_delegate.signOut);
}
