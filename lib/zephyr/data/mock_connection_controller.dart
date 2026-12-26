import 'dart:async';

import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/features/connection/model/connection_failure.dart';

/// Implémentation simulée du ConnectionController.
///
/// connect : connecting pendant 1,5 s puis connected.
/// disconnect : disconnecting pendant 0,6 s puis disconnected.
/// Tant que l'état est connected, la consommation simulée augmente de 1 Mo
/// toutes les 10 s pour faire bouger l'anneau de données.
///
/// Le compteur de coupures involontaires augmente quand l'état passe de
/// connected à disconnected ou error sans qu'un appel à disconnect() de
/// l'utilisateur soit en cours. Il revient à 0 à chaque nouvel appui sur
/// Connecter. Il n'est pas persisté.
class MockConnectionController implements ConnectionController {
  MockConnectionController({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final _statusController = StreamController<ConnectionStatus>.broadcast();
  final _disconnectsController = StreamController<int>.broadcast();
  final _usageController = StreamController<int>.broadcast();

  ConnectionStatus _status = ConnectionStatus.disconnected;
  int _unintentionalDisconnections = 0;
  bool _userDisconnecting = false;
  DateTime? _connectedAt;
  Timer? _usageTimer;
  int _simulatedQuotaUsedBytes = 0;
  bool _disposed = false;

  @override
  ConnectionStatus get status => _status;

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
  ConnectionFailure? get connectionFailure => null;

  @override
  String? get connectionErrorMessage => null;

  @override
  int get simulatedQuotaUsedBytes => _simulatedQuotaUsedBytes;

  void _emit() {
    if (_disposed) return;
    _statusController.add(_status);
  }

  void _emitUsage() {
    if (_disposed) return;
    _usageController.add(_simulatedQuotaUsedBytes);
  }

  void _startUsageTimer() {
    _usageTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      _simulatedQuotaUsedBytes += 1024 * 1024;
      _emitUsage();
    });
  }

  void _stopUsageTimer() {
    _usageTimer?.cancel();
    _usageTimer = null;
  }

  Future<void> _doDisconnect({required bool userInitiated}) async {
    _userDisconnecting = userInitiated;
    _status = ConnectionStatus.disconnecting;
    _emit();
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (_disposed) return;
    _status = ConnectionStatus.disconnected;
    _connectedAt = null;
    _emit();
    _stopUsageTimer();
    _userDisconnecting = false;
  }

  @override
  Future<void> connect() async {
    _unintentionalDisconnections = 0;
    if (!_disposed) _disconnectsController.add(_unintentionalDisconnections);
    _userDisconnecting = false;
    _status = ConnectionStatus.connecting;
    _emit();
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (_disposed) return;
    _status = ConnectionStatus.connected;
    _connectedAt = _clock();
    _emit();
    _startUsageTimer();
  }

  @override
  Future<void> disconnect() async {
    if (_status == ConnectionStatus.disconnected) return;
    await _doDisconnect(userInitiated: true);
  }

  @override
  void simulateUnintentionalDisconnect() {
    if (_status != ConnectionStatus.connected || _userDisconnecting) return;
    _unintentionalDisconnections++;
    if (!_disposed) _disconnectsController.add(_unintentionalDisconnections);
    _doDisconnect(userInitiated: false);
  }

  @override
  void dispose() {
    _disposed = true;
    _stopUsageTimer();
    _statusController.close();
    _disconnectsController.close();
    _usageController.close();
  }
}
