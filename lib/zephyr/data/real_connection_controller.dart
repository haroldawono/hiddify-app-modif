import 'dart:async';

import 'package:hiddify/core/localization/translations.dart' as hiddify_translations;
import 'package:hiddify/core/preferences/general_preferences.dart';
import 'package:hiddify/features/connection/data/connection_data_providers.dart';
import 'package:hiddify/features/connection/data/connection_repository.dart';
import 'package:hiddify/features/connection/model/connection_failure.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/hiddifycore/hiddify_core_service.dart';
import 'package:hiddify/hiddifycore/hiddify_core_service_provider.dart';
import 'package:hiddify/singbox/model/core_status.dart';
import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Contrôleur de connexion réel, branché sur le moteur Hiddify (CoreInterface)
/// via [HiddifyCoreService] et [ConnectionRepository].
class RealConnectionController implements ConnectionController {
  RealConnectionController(this._ref, {Stream<CoreStatus>? coreStatusStream, CoreStatus? initialCoreState})
    : _injectedCoreStatusStream = coreStatusStream,
      _initialCoreState = initialCoreState {
    _startStatusWatch();
  }

  final Ref _ref;
  final Stream<CoreStatus>? _injectedCoreStatusStream;
  final CoreStatus? _initialCoreState;

  HiddifyCoreService get _core => _ref.read(hiddifyCoreServiceProvider);
  ConnectionRepository get _connRepo => _ref.read(connectionRepositoryProvider);

  final _statusController = StreamController<ConnectionStatus>.broadcast();
  final _disconnectsController = StreamController<int>.broadcast();
  final _usageController = StreamController<int>.broadcast();

  ConnectionStatus _status = ConnectionStatus.disconnected;
  ConnectionStatus? _lastEmittedStatus;
  int _unintentionalDisconnections = 0;
  bool _userDisconnecting = false;
  bool _userStopPending = false;
  bool _suppressStopAlert = false;
  bool _coreWasActive = false;
  DateTime? _connectedAt;
  ConnectionFailure? _connectionFailure;
  String? _connectionErrorMessage;
  StreamSubscription<CoreStatus>? _statusSubscription;
  Future<void>? _connectFuture;
  Completer<void>? _connectCancellation;
  Future<void>? _disconnectFuture;
  int _operationGeneration = 0;
  bool _disposed = false;

  @override
  ConnectionStatus get status => _status;

  /// A subscriber gets a fresh snapshot followed by subsequent changes. The
  /// broadcast source alone cannot provide the current value to late listeners.
  @override
  Stream<ConnectionStatus> get statusStream => Stream<ConnectionStatus>.multi((output) {
    final subscription = _statusController.stream.listen(output.add);
    output.add(_status);
    output.onCancel = subscription.cancel;
  });

  @override
  Stream<int> get unintentionalDisconnections => _disconnectsController.stream;

  @override
  Stream<int> get simulatedUsageStream => _usageController.stream;

  @override
  int get unintentionalDisconnectionCount => _unintentionalDisconnections;

  @override
  DateTime? get connectedAt => _connectedAt;

  @override
  ConnectionFailure? get connectionFailure => _connectionFailure;

  @override
  String? get connectionErrorMessage => _connectionErrorMessage;

  @override
  int get simulatedQuotaUsedBytes => 0;

  void _emit() {
    if (_disposed) return;
    // Le moteur peut republier le même état plusieurs fois (ex. Started
    // répété) : on ne notifie les abonnés que sur un vrai changement.
    if (_lastEmittedStatus == _status) return;
    _lastEmittedStatus = _status;
    _statusController.add(_status);
  }

  void _startStatusWatch() {
    final stream = _injectedCoreStatusStream ?? _core.statusController.stream;
    var receivedSynchronousEvent = false;
    _statusSubscription = stream.listen((status) {
      receivedSynchronousEvent = true;
      _handleCoreStatus(status);
    });
    if (!receivedSynchronousEvent) {
      _handleCoreStatus(_initialCoreState ?? _core.currentState, emit: false);
    }
  }

  void _handleCoreStatus(CoreStatus coreStatus, {bool emit = true}) {
    if (_disposed) return;
    final wasCoreActive = _coreWasActive;
    final wasError = _status == ConnectionStatus.error;
    // Évite de recompter une coupure si le moteur republie Stopped.
    final wasAlreadyStopped = coreStatus is CoreStopped && !_coreWasActive && _status == ConnectionStatus.disconnected;

    switch (coreStatus) {
      case CoreStarted():
        _coreWasActive = true;
        _status = ConnectionStatus.connected;
        _suppressStopAlert = false;
        _clearFailure();
        if (_connectedAt == null) {
          _connectedAt = DateTime.now();
          _unintentionalDisconnections = 0;
          _disconnectsController.add(_unintentionalDisconnections);
        }
      case CoreStarting():
        _status = ConnectionStatus.connecting;
        _suppressStopAlert = false;
      case CoreWaiting():
        _coreWasActive = true;
        _status = ConnectionStatus.waiting;
        _suppressStopAlert = false;
      case CoreNoAvailableProxies():
        _coreWasActive = true;
        _status = ConnectionStatus.noAvailableProxies;
        _suppressStopAlert = false;
      case CoreHotReloading():
        _coreWasActive = true;
        _status = ConnectionStatus.hotReloading;
        _suppressStopAlert = false;
      case CoreStopping():
        _status = ConnectionStatus.disconnecting;
      case CoreStopped(:final alert, :final message):
        _coreWasActive = false;
        _connectedAt = null;
        final userInitiatedStop = _userDisconnecting || _userStopPending;
        _userStopPending = false;
        if (wasCoreActive && !userInitiatedStop && !wasAlreadyStopped) {
          _unintentionalDisconnections++;
          _disconnectsController.add(_unintentionalDisconnections);
        }
        final failure = alert == null
            ? null
            : coreStatus.getCoreAlert() ??
                  ConnectionFailure.unexpected(
                    'Alerte du moteur : ${alert.name}${message == null || message.isEmpty ? '' : ' — $message'}',
                  );
        if (failure != null && !userInitiatedStop && !_suppressStopAlert) {
          unawaited(_setFailure(failure, _operationGeneration));
        } else if (wasError && !userInitiatedStop && !_suppressStopAlert) {
          _status = ConnectionStatus.error;
        } else {
          _status = ConnectionStatus.disconnected;
          _clearFailure();
        }
    }

    if (emit) _emit();
  }

  void _clearFailure() {
    _connectionFailure = null;
    _connectionErrorMessage = null;
  }

  bool _isCurrent(int generation) => !_disposed && generation == _operationGeneration;

  @override
  Future<void> connect() async {
    while (true) {
      final disconnecting = _disconnectFuture;
      if (disconnecting != null) {
        await disconnecting;
        continue;
      }

      final connecting = _connectFuture;
      if (connecting != null) {
        await connecting;
        return;
      }
      if (_status != ConnectionStatus.disconnected && _status != ConnectionStatus.error) {
        return;
      }

      final generation = ++_operationGeneration;
      final cancellation = Completer<void>();
      _connectCancellation = cancellation;
      _userDisconnecting = false;
      _userStopPending = false;
      _suppressStopAlert = false;
      _clearFailure();
      _unintentionalDisconnections = 0;
      _disconnectsController.add(_unintentionalDisconnections);
      _status = ConnectionStatus.connecting;
      _emit();

      final operation = _runConnect(generation);
      final callerOperation = Future.any<void>([operation, cancellation.future]);
      _connectFuture = callerOperation;
      try {
        await callerOperation;
      } finally {
        if (identical(_connectFuture, callerOperation)) {
          _connectFuture = null;
        }
        if (identical(_connectCancellation, cancellation)) {
          _connectCancellation = null;
        }
      }
      return;
    }
  }

  Future<void> _runConnect(int generation) async {
    try {
      final activeProfile = await _ref.read(activeProfileProvider.future);
      if (!_isCurrent(generation)) return;
      if (activeProfile == null) {
        _status = ConnectionStatus.disconnected;
        _connectedAt = null;
        _emit();
        return;
      }

      final disableMemoryLimit = _ref.read(Preferences.disableMemoryLimit);
      final result = await _connRepo.connect(activeProfile, disableMemoryLimit).run();
      if (!_isCurrent(generation)) return;
      final failure = result.match((left) => left, (_) => null);
      if (failure != null) await _setFailure(failure, generation);
    } catch (error, stackTrace) {
      if (_isCurrent(generation)) {
        await _setFailure(ConnectionFailure.fromError(error, stackTrace), generation);
      }
    }
  }

  Future<void> _setFailure(ConnectionFailure failure, int generation) async {
    if (!_isCurrent(generation)) return;
    _connectionFailure = failure;
    _connectionErrorMessage = _fallbackFailurePresentation(failure);
    _status = ConnectionStatus.error;
    _connectedAt = null;
    _emit();

    try {
      final translations = await _ref.read(hiddify_translations.translationsProvider.future);
      final (:type, :message) = failure.present(translations);
      if (!_isCurrent(generation) || _status != ConnectionStatus.error || !identical(_connectionFailure, failure)) {
        return;
      }
      _connectionErrorMessage = message == null || message.trim().isEmpty ? type : '$type\n$message';
      _emit();
    } catch (_) {
      // Keep the French, readable fallback if localization is not available yet.
    }
  }

  String _fallbackFailurePresentation(ConnectionFailure failure) => switch (failure) {
    MissingVpnPermission() => 'Autorisation VPN requise',
    MissingNotificationPermission() => 'Autorisation de notification requise',
    MissingPrivilege() => 'Autorisation administrateur requise',
    TunAddressInUse() => 'L’adresse réseau est déjà utilisée',
    InvalidConfigOption(:final message) || InvalidConfig(:final message) =>
      message == null || message.isEmpty ? 'Configuration de connexion invalide' : 'Configuration invalide\n$message',
    BackgroundCoreNotAvailable(:final message) => message ?? 'Le moteur VPN est indisponible',
    ServiceLost(:final message) => message ?? 'Le service VPN s’est interrompu',
    MissingWarpLicense() => 'Licence WARP requise',
    MissingPsiphonLicense() => 'Licence Psiphon requise',
    UnexpectedConnectionFailure(:final error) =>
      error is String && error.isNotEmpty
          ? 'Échec de connexion\n$error'
          : 'Échec de connexion (${failure.runtimeType})',
  };

  @override
  Future<void> disconnect() async {
    final disconnecting = _disconnectFuture;
    if (disconnecting != null) {
      await disconnecting;
      return;
    }
    if (_status == ConnectionStatus.disconnected && _connectFuture == null && !_coreWasActive) {
      return;
    }

    final generation = ++_operationGeneration;
    _userDisconnecting = true;
    _userStopPending = true;
    _suppressStopAlert = true;
    _clearFailure();
    _connectCancellation?.complete();
    _connectCancellation = null;
    _connectFuture = null;
    _status = ConnectionStatus.disconnecting;
    _emit();

    final operation = _runDisconnect(generation);
    _disconnectFuture = operation;
    try {
      await operation;
    } finally {
      _userDisconnecting = false;
      if (identical(_disconnectFuture, operation)) _disconnectFuture = null;
    }
  }

  Future<void> _runDisconnect(int generation) async {
    try {
      final result = await _connRepo.disconnect().run();
      if (!_isCurrent(generation)) return;
      final failure = result.match((left) => left, (_) => null);
      if (failure != null) {
        await _setFailure(failure, generation);
      } else if (_status == ConnectionStatus.disconnecting) {
        _status = ConnectionStatus.disconnected;
        _connectedAt = null;
        _coreWasActive = false;
        _clearFailure();
        _emit();
      }
    } catch (error, stackTrace) {
      if (_isCurrent(generation)) {
        await _setFailure(ConnectionFailure.fromError(error, stackTrace), generation);
      }
    }
  }

  @override
  void simulateUnintentionalDisconnect() {
    // N'a pas de sens avec un moteur réel : pas de simulation.
  }

  @override
  void dispose() {
    _disposed = true;
    _operationGeneration++;
    final cancellation = _connectCancellation;
    if (cancellation != null && !cancellation.isCompleted) {
      cancellation.complete();
    }
    _connectCancellation = null;
    _statusSubscription?.cancel();
    _statusController.close();
    _disconnectsController.close();
    _usageController.close();
  }
}
