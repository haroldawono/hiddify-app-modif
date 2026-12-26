import 'dart:async';

import 'package:hiddify/core/localization/translations.dart' as hiddify_translations;
import 'package:hiddify/core/preferences/general_preferences.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/features/connection/data/connection_data_providers.dart';
import 'package:hiddify/features/connection/data/connection_repository.dart';
import 'package:hiddify/features/connection/model/connection_failure.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/hiddifycore/hiddify_core_service.dart';
import 'package:hiddify/hiddifycore/hiddify_core_service_provider.dart';
import 'package:hiddify/singbox/model/core_status.dart';
import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/data/connection_journal_service.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/connection_journal.dart';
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

  // Reprise automatique : tant que l'utilisateur n'a pas arrêté, on relance.
  static const _connectedAtKey = 'zephyr_connected_at';
  static const _watchdogDelay = Duration(seconds: 20);
  bool _wanted = false;
  bool _restarting = false;
  int _attempts = 0;
  Timer? _retryTimer;
  Timer? _watchdog;

  void _log(ConnectionJournalEvent kind, String title, String detail) {
    try {
      _ref.read(connectionJournalProvider.notifier).log(kind, title, detail);
    } catch (_) {
      // Le journal ne doit jamais empêcher la connexion.
    }
  }

  void _cancelTimers() {
    _retryTimer?.cancel();
    _watchdog?.cancel();
    _retryTimer = null;
    _watchdog = null;
  }

  void _saveConnectedAt(DateTime? value) {
    try {
      final prefs = _ref.read(sharedPreferencesProvider).value;
      if (value == null) {
        unawaited(prefs?.remove(_connectedAtKey));
      } else {
        unawaited(prefs?.setInt(_connectedAtKey, value.millisecondsSinceEpoch));
      }
    } catch (_) {}
  }

  DateTime? _readConnectedAt() {
    try {
      final ms = _ref.read(sharedPreferencesProvider).value?.getInt(_connectedAtKey);
      return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
    } catch (_) {
      return null;
    }
  }

  void _armWatchdog() {
    if (!_wanted || _watchdog != null || _retryTimer != null) return;
    _watchdog = Timer(_watchdogDelay, () {
      _watchdog = null;
      if (_wanted && _status != ConnectionStatus.connected) unawaited(_restart());
    });
  }

  void _scheduleRetry() {
    if (!_wanted || _disposed || _retryTimer != null) return;
    _watchdog?.cancel();
    _watchdog = null;
    const delays = [1, 2, 4, 6, 8];
    final delay = delays[_attempts < delays.length ? _attempts : delays.length - 1];
    _attempts++;
    _status = ConnectionStatus.connecting;
    _emit();
    _log(ConnectionJournalEvent.connectDemande, 'Nouvelle tentative ${_attempts + 1}', 'Reprise dans $delay s.');
    _retryTimer = Timer(Duration(seconds: delay), () {
      _retryTimer = null;
      if (_wanted && !_disposed) unawaited(_startAttempt());
    });
  }

  /// Le moteur tourne mais rien ne passe : on l'arrête puis on le relance.
  Future<void> _restart() async {
    if (_restarting || !_wanted || _disposed) return;
    _restarting = true;
    final generation = _operationGeneration;
    _status = ConnectionStatus.connecting;
    _emit();
    // Une tentative bloquée est abandonnée, sinon aucune autre ne partirait.
    if (_connectCancellation != null && !_connectCancellation!.isCompleted) _connectCancellation!.complete();
    _connectCancellation = null;
    _connectFuture = null;
    _log(ConnectionJournalEvent.reseauPerdu, 'Pas de réponse du réseau', 'Relance du tunnel.');
    try {
      await _connRepo.disconnect().run();
    } catch (_) {}
    _restarting = false;
    if (_isCurrent(generation) && _wanted) _scheduleRetry();
  }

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
    switch (coreStatus) {
      case CoreStarted():
        // Arrêt demandé mais le moteur est reparti : on insiste.
        if (_userStopPending) {
          unawaited(_connRepo.disconnect().run());
          return;
        }
        final wasConnected = _status == ConnectionStatus.connected;
        _coreWasActive = true;
        _wanted = true;
        _attempts = 0;
        _cancelTimers();
        _clearFailure();
        _status = ConnectionStatus.connected;
        if (_connectedAt == null) {
          _connectedAt = _readConnectedAt() ?? DateTime.now();
          _saveConnectedAt(_connectedAt);
        }
        if (!wasConnected) _log(ConnectionJournalEvent.connecte, 'Connexion réussie', 'Le tunnel est actif.');
      case CoreStarting() || CoreWaiting() || CoreNoAvailableProxies() || CoreHotReloading():
        if (_userStopPending) return;
        _coreWasActive = coreStatus is! CoreStarting;
        // Jamais « aucun proxy » à l'écran : on reste en connexion et on relance.
        _status = ConnectionStatus.connecting;
        _wanted = true;
        _armWatchdog();
      case CoreStopping():
        if (!_wanted) _status = ConnectionStatus.disconnecting;
      case CoreStopped(:final alert):
        final wasActive = _coreWasActive;
        _coreWasActive = false;
        _userStopPending = false;
        // Pendant une relance ou une tentative, c'est son résultat qui décide.
        if (_restarting || _retryTimer != null) return;
        final denied = alert == CoreAlert.requestVPNPermission || alert == CoreAlert.requestNotificationPermission;
        if (denied) {
          _wanted = false;
          _cancelTimers();
          unawaited(_setFailure(const ConnectionFailure.missingVpnPermission(), _operationGeneration));
          return;
        }
        if (_connectFuture != null) return;
        if (_wanted && alert != null) {
          if (wasActive) {
            _unintentionalDisconnections++;
            _disconnectsController.add(_unintentionalDisconnections);
          }
          _scheduleRetry();
          return;
        }
        // Sans alerte : arrêt depuis la notification ou Android, on le respecte.
        if (wasActive && _wanted) _log(ConnectionJournalEvent.deconnecte, 'Déconnecté', 'Tunnel arrêté.');
        if (_status != ConnectionStatus.error) {
          _wanted = false;
          _cancelTimers();
          _connectedAt = null;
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

      _wanted = true;
      _attempts = 0;
      _userStopPending = false;
      _cancelTimers();
      _connectedAt = null;
      _saveConnectedAt(null);
      _unintentionalDisconnections = 0;
      _disconnectsController.add(_unintentionalDisconnections);
      _log(ConnectionJournalEvent.connectDemande, 'Connexion en cours', 'Préparation du tunnel.');
      await _startAttempt();
      return;
    }
  }

  Future<void> _startAttempt() async {
    if (_connectFuture != null || !_wanted || _disposed) return;
    _watchdog?.cancel();
    _watchdog = null;
    final generation = ++_operationGeneration;
    final cancellation = Completer<void>();
    _connectCancellation = cancellation;
    _clearFailure();
    _status = ConnectionStatus.connecting;
    _emit();

    final callerOperation = Future.any<void>([_runConnect(generation), cancellation.future]);
    _connectFuture = callerOperation;
    try {
      await callerOperation.timeout(const Duration(seconds: 30), onTimeout: () {});
    } finally {
      if (identical(_connectFuture, callerOperation)) _connectFuture = null;
      if (identical(_connectCancellation, cancellation)) _connectCancellation = null;
    }
    if (_isCurrent(generation) && _status == ConnectionStatus.connecting) _armWatchdog();
  }

  Future<void> _runConnect(int generation) async {
    try {
      final activeProfile = await _ref.read(activeProfileProvider.future);
      if (!_isCurrent(generation)) return;
      if (activeProfile == null) {
        _wanted = false;
        await _setFailure(
          const ConnectionFailure.invalidConfig('Forfait à recharger : ajoute ta clé de nouveau.'),
          generation,
        );
        return;
      }

      final disableMemoryLimit = _ref.read(Preferences.disableMemoryLimit);
      final result = await _connRepo.connect(activeProfile, disableMemoryLimit).run();
      if (!_isCurrent(generation)) return;
      final failure = result.match((left) => left, (_) => null);
      if (failure != null) await _onAttemptFailed(failure, generation);
    } catch (error, stackTrace) {
      if (_isCurrent(generation)) {
        await _onAttemptFailed(ConnectionFailure.fromError(error, stackTrace), generation);
      }
    }
  }

  /// Seule une autorisation manquante arrête la reprise.
  Future<void> _onAttemptFailed(ConnectionFailure failure, int generation) async {
    if (failure is MissingVpnPermission || failure is MissingNotificationPermission) {
      _wanted = false;
      _cancelTimers();
      _log(ConnectionJournalEvent.erreur, 'Autorisation refusée', 'Autorise le VPN puis réessaie.');
      await _setFailure(failure, generation);
      return;
    }
    _log(ConnectionJournalEvent.erreur, 'Tentative échouée', 'Le réseau n’a pas répondu.');
    _scheduleRetry();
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
    if (!_wanted && _status == ConnectionStatus.disconnected && _connectFuture == null && !_coreWasActive) {
      return;
    }
    _wanted = false;
    _restarting = false;
    _attempts = 0;
    _cancelTimers();
    _connectedAt = null;
    _saveConnectedAt(null);
    _log(ConnectionJournalEvent.deconnecte, 'Déconnecté', 'Arrêt demandé.');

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
    _cancelTimers();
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
