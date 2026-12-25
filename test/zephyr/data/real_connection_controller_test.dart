import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hiddify/core/localization/translations.dart' as translations;
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/features/connection/data/connection_data_providers.dart';
import 'package:hiddify/features/connection/data/connection_repository.dart';
import 'package:hiddify/features/connection/model/connection_failure.dart';
import 'package:hiddify/features/connection/model/connection_status.dart' as feature_status;
import 'package:hiddify/features/profile/model/profile_entity.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/singbox/model/core_status.dart';
import 'package:hiddify/singbox/model/singbox_config_option.dart';
import 'package:hiddify/zephyr/data/connection_controller_providers.dart';
import 'package:hiddify/zephyr/data/real_connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('RealConnectionController status lifecycle', () {
    late StreamController<CoreStatus> coreStatuses;
    late Completer<ProfileEntity?> activeProfile;
    late ProviderContainer container;
    late ProviderSubscription<AsyncValue<ProfileEntity?>> activeProfileSubscription;
    late RealConnectionController controller;
    late _FakeConnectionRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      await SharedPreferences.getInstance();
      activeProfile = Completer<ProfileEntity?>();
      coreStatuses = StreamController<CoreStatus>.broadcast();
      repository = _FakeConnectionRepository();
      container = ProviderContainer(
        overrides: [
          activeProfileProvider.overrideWith(
            () => _FakeActiveProfile(() => Stream<ProfileEntity?>.fromFuture(activeProfile.future)),
          ),
          connectionRepositoryProvider.overrideWithValue(repository),
          translations.translationsProvider.overrideWith(
            (ref) => Future<Never>.error(StateError('Traductions indisponibles dans ce test')),
          ),
          liveConnectionControllerProvider.overrideWith((ref) {
            controller = RealConnectionController(
              ref,
              coreStatusStream: coreStatuses.stream,
              initialCoreState: const CoreStatus.stopped(),
            );
            ref.onDispose(controller.dispose);
            return controller;
          }),
        ],
      );
      activeProfileSubscription = container.listen(activeProfileProvider, (previous, next) {});
      await container.read(sharedPreferencesProvider.future);
      container.read(liveConnectionControllerProvider);
    });

    tearDown(() async {
      activeProfileSubscription.close();
      container.dispose();
      await coreStatuses.close();
    });

    test('initial core state is available to every new status subscriber', () async {
      expect(controller.status, ConnectionStatus.disconnected);
      expect(await controller.statusStream.first, ConnectionStatus.disconnected);

      coreStatuses.add(const CoreStatus.noAvailableProxies());
      await Future<void>.delayed(Duration.zero);
      expect(controller.status, ConnectionStatus.noAvailableProxies);

      expect(await controller.statusStream.first, ConnectionStatus.noAvailableProxies);
    });

    test('waiting and no proxies remain distinct non-error states', () async {
      coreStatuses.add(const CoreStatus.waiting());
      await Future<void>.delayed(Duration.zero);
      expect(controller.status, ConnectionStatus.waiting);
      expect(controller.connectionFailure, isNull);

      coreStatuses.add(const CoreStatus.noAvailableProxies());
      await Future<void>.delayed(Duration.zero);
      expect(controller.status, ConnectionStatus.noAvailableProxies);
      expect(controller.connectionFailure, isNull);
    });

    test('hot reload is distinct and preserves connectedAt', () async {
      coreStatuses.add(const CoreStatus.started());
      await Future<void>.delayed(Duration.zero);
      final connectedAt = controller.connectedAt;
      expect(connectedAt, isNotNull);

      coreStatuses.add(const CoreStatus.hotReloading());
      await Future<void>.delayed(Duration.zero);
      expect(controller.status, ConnectionStatus.hotReloading);
      expect(controller.connectedAt, connectedAt);
    });

    test('disconnect cancels a connect waiting for a profile and permits retry', () async {
      final pendingConnect = controller.connect();
      expect(controller.status, ConnectionStatus.connecting);

      await controller.disconnect();
      expect(controller.status, ConnectionStatus.disconnected);

      await pendingConnect;

      activeProfile.complete(_profile);
      await _pumpStreamEvents();
      await pendingConnect;
      expect(repository.connectCalls, 0);

      await controller.connect();
      expect(repository.connectCalls, 1);
    });

    test('overlapping connect calls share a single repository call', () async {
      final firstConnect = controller.connect();
      final secondConnect = controller.connect();

      activeProfile.complete(_profile);
      await _pumpStreamEvents();
      await Future.wait([firstConnect, secondConnect]);

      expect(repository.connectCalls, 1);
    });

    test('repository failure becomes a readable French error', () async {
      repository.connectFailure = const ConnectionFailure.missingVpnPermission();
      final attempt = controller.connect();

      activeProfile.complete(_profile);
      await _pumpStreamEvents();
      await attempt;

      expect(controller.status, ConnectionStatus.error);
      expect(controller.connectionFailure, isA<MissingVpnPermission>());
      expect(controller.connectionErrorMessage, contains('Autorisation VPN requise'));
    });

    test('late repository failure after disconnect does not restore error', () async {
      final connectResult = Completer<Either<ConnectionFailure, Unit>>();
      repository.connectResult = connectResult;
      final attempt = controller.connect();

      activeProfile.complete(_profile);
      await _pumpStreamEvents();
      await repository.connectCalled.future;

      await controller.disconnect();
      connectResult.complete(const Left<ConnectionFailure, Unit>(ConnectionFailure.missingVpnPermission()));
      await attempt;

      expect(controller.status, ConnectionStatus.disconnected);
      expect(controller.connectionFailure, isNull);
    });

    test('an unsolicited started-stopping-stopped cycle is counted', () async {
      coreStatuses.add(const CoreStatus.started());
      await _pumpStreamEvents();
      coreStatuses.add(const CoreStatus.stopping());
      coreStatuses.add(const CoreStatus.stopped());
      await _pumpStreamEvents();

      expect(controller.unintentionalDisconnectionCount, 1);
    });

    test('a started-stopping-stopped cycle during disconnect is not counted', () async {
      coreStatuses.add(const CoreStatus.started());
      await _pumpStreamEvents();
      final disconnectResult = Completer<Either<ConnectionFailure, Unit>>();
      repository.disconnectResult = disconnectResult;

      final disconnect = controller.disconnect();
      coreStatuses.add(const CoreStatus.stopping());
      coreStatuses.add(const CoreStatus.stopped());
      await _pumpStreamEvents();
      disconnectResult.complete(const Right<ConnectionFailure, Unit>(unit));
      await disconnect;

      expect(controller.unintentionalDisconnectionCount, 0);
    });

    test('a recent stream status supersedes the initial core snapshot', () async {
      late RealConnectionController synchronousController;
      final synchronousContainer = ProviderContainer(
        overrides: [
          liveConnectionControllerProvider.overrideWith((ref) {
            synchronousController = RealConnectionController(
              ref,
              coreStatusStream: Stream<CoreStatus>.value(const CoreStatus.started()),
              initialCoreState: const CoreStatus.waiting(),
            );
            ref.onDispose(synchronousController.dispose);
            return synchronousController;
          }),
        ],
      );
      addTearDown(() async {
        synchronousContainer.dispose();
      });

      synchronousContainer.read(liveConnectionControllerProvider);

      await synchronousController.statusStream.firstWhere((status) => status == ConnectionStatus.connected);
      expect(synchronousController.status, ConnectionStatus.connected);
      expect(synchronousController.connectedAt, isNotNull);
    });

    test('repeated identical core statuses are not re-emitted to subscribers', () async {
      coreStatuses.add(const CoreStatus.started());
      await _pumpStreamEvents();

      final events = <ConnectionStatus>[];
      final subscription = controller.statusStream.listen(events.add);
      addTearDown(subscription.cancel);
      await _pumpStreamEvents();
      events.clear();

      coreStatuses.add(const CoreStatus.started());
      coreStatuses.add(const CoreStatus.started());
      await _pumpStreamEvents();

      expect(events, isEmpty);
      expect(controller.status, ConnectionStatus.connected);
    });

    test('an unsolicited started-stopped cycle without stopping is counted once', () async {
      coreStatuses.add(const CoreStatus.started());
      await _pumpStreamEvents();
      coreStatuses.add(const CoreStatus.stopped());
      await _pumpStreamEvents();

      expect(controller.unintentionalDisconnectionCount, 1);
      expect(controller.status, ConnectionStatus.disconnected);
    });
  });
}

final _profile = ProfileEntity.local(
  id: 'test-profile',
  active: true,
  name: 'Test profile',
  lastUpdate: DateTime.utc(2026),
);

Future<void> _pumpStreamEvents() => Future<void>.delayed(Duration.zero);

class _FakeActiveProfile extends ActiveProfile {
  _FakeActiveProfile(this._stream);

  final Stream<ProfileEntity?> Function() _stream;

  @override
  Stream<ProfileEntity?> build() => _stream();
}

class _FakeConnectionRepository implements ConnectionRepository {
  int connectCalls = 0;
  int disconnectCalls = 0;
  ConnectionFailure? connectFailure;
  Completer<Either<ConnectionFailure, Unit>>? connectResult;
  Completer<Either<ConnectionFailure, Unit>>? disconnectResult;
  final connectCalled = Completer<void>();

  @override
  SingboxConfigOption? get configOptionsSnapshot => null;

  @override
  TaskEither<ConnectionFailure, Unit> setup() => TaskEither.of(unit);

  @override
  Stream<feature_status.ConnectionStatus> watchConnectionStatus() => const Stream.empty();

  @override
  TaskEither<ConnectionFailure, Unit> connect(ProfileEntity activeProfile, bool disableMemoryLimit) {
    connectCalls++;
    if (!connectCalled.isCompleted) connectCalled.complete();
    final result = connectResult;
    if (result != null) {
      return TaskEither<ConnectionFailure, Unit>(() => result.future);
    }
    final failure = connectFailure;
    if (failure != null) return TaskEither.left(failure);
    return TaskEither.of(unit);
  }

  @override
  TaskEither<ConnectionFailure, Unit> disconnect() {
    disconnectCalls++;
    final result = disconnectResult;
    if (result != null) {
      return TaskEither<ConnectionFailure, Unit>(() => result.future);
    }
    return TaskEither.of(unit);
  }

  @override
  TaskEither<ConnectionFailure, Unit> reconnect(ProfileEntity activeProfile, bool disableMemoryLimit) =>
      TaskEither.of(unit);
}
