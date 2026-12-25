import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/core/preferences/general_preferences.dart';
import 'package:hiddify/features/connection/data/connection_data_providers.dart';
import 'package:hiddify/features/connection/data/connection_repository.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/hiddifycore/hiddify_core_service.dart';
import 'package:hiddify/hiddifycore/hiddify_core_service_provider.dart';
import 'package:hiddify/singbox/model/core_status.dart';
import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';

/// Contrôleur de connexion réel, branché sur le moteur Hiddify (CoreInterface)
/// via [HiddifyCoreService] et [ConnectionRepository].
///
/// Contrairement à [MockConnectionController], il démarre et arrête le vrai
/// moteur VPN à partir du profil actif sélectionné par l'utilisateur.
class RealConnectionController implements ConnectionController {
  RealConnectionController(this._ref) {
    _startStatusWatch();
  }

  final Ref _ref;

  HiddifyCoreService get _core => _ref.read(hiddifyCoreServiceProvider);
  ConnectionRepository get _connRepo => _ref.read(connectionRepositoryProvider);

  final _statusController = StreamController<ConnectionStatus>.broadcast();
  final _disconnectsController = StreamController<int>.broadcast();
  final _usageController = StreamController<int>.broadcast();

  ConnectionStatus _status = ConnectionStatus.disconnected;
  int _unintentionalDisconnections = 0;
  bool _userDisconnecting = false;
  DateTime? _connectedAt;
  StreamSubscription<CoreStatus>? _statusSubscription;
  bool _disposed = false;

  @override
  ConnectionStatus get status => _status;

  @override
  Stream<ConnectionStatus> get statusStream => _statusController.stream;

  @override
  Stream<int> get unintentionalDisconnections => _disconnectsController.stream;

  @override
  Stream<int> get simulatedUsageStream => _usageController.stream;

  @override
  int get unintentionalDisconnectionCount => _unintentionalDisconnections;

  @override
  DateTime? get connectedAt => _connectedAt;

  @override
  int get simulatedQuotaUsedBytes => 0;

  void _emit() {
    if (_disposed) return;
    _statusController.add(_status);
  }

  ConnectionStatus _mapCoreStatus(CoreStatus s) {
    if (s is CoreStarted) return ConnectionStatus.connected;
    if (s is CoreStarting) return ConnectionStatus.connecting;
    if (s is CoreStopping) return ConnectionStatus.disconnecting;
    if (s is CoreStopped) return ConnectionStatus.disconnected;
    return ConnectionStatus.disconnected;
  }

  void _startStatusWatch() {
    _statusSubscription?.cancel();
    _statusSubscription = _core.statusController.stream.listen((s) {
      if (_disposed) return;
      final wasConnected = _status == ConnectionStatus.connected;
      _status = _mapCoreStatus(s);
      if (_status == ConnectionStatus.connected && !wasConnected) {
        _connectedAt = DateTime.now();
        _unintentionalDisconnections = 0;
        _disconnectsController.add(_unintentionalDisconnections);
      }
      if (wasConnected && _status == ConnectionStatus.disconnected && !_userDisconnecting) {
        _unintentionalDisconnections++;
        _disconnectsController.add(_unintentionalDisconnections);
      }
      _emit();
    });
    // Émet l'état courant immédiatement.
    _status = _mapCoreStatus(_core.currentState);
    _emit();
  }

  @override
  Future<void> connect() async {
    _userDisconnecting = false;
    _unintentionalDisconnections = 0;
    _disconnectsController.add(_unintentionalDisconnections);

    final activeProfile = await _ref.read(activeProfileProvider.future);
    if (activeProfile == null) {
      _status = ConnectionStatus.disconnected;
      _emit();
      return;
    }

    final disableMemoryLimit = _ref.read(Preferences.disableMemoryLimit);
    final result = await _connRepo.connect(activeProfile, disableMemoryLimit).run();
    if (result.isLeft()) {
      _status = ConnectionStatus.disconnected;
      _emit();
    }
  }

  @override
  Future<void> disconnect() async {
    _userDisconnecting = true;
    try {
      await _connRepo.disconnect().run();
    } catch (_) {
      // L'état sera mis à jour par le flux de statut du core.
    }
  }

  @override
  void simulateUnintentionalDisconnect() {
    // N'a pas de sens avec un moteur réel : pas de simulation.
  }

  @override
  void dispose() {
    _disposed = true;
    _statusSubscription?.cancel();
    _statusController.close();
    _disconnectsController.close();
    _usageController.close();
  }
}
