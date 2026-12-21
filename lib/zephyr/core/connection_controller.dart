import 'package:hiddify/zephyr/domain/activation_models.dart';

/// Contrôleur de connexion (contrat section 8).
/// - flux d'état ConnectionStatus
/// - connect() / disconnect()
/// - flux de coupures involontaires
abstract interface class ConnectionController {
  ConnectionStatus get status;
  Stream<ConnectionStatus> get statusStream;
  Stream<int> get unintentionalDisconnections;
  int get unintentionalDisconnectionCount;
  Stream<int> get simulatedUsageStream;
  DateTime? get connectedAt;
  int get simulatedQuotaUsedBytes;
  Future<void> connect();
  Future<void> disconnect();
  /// Simule une coupure involontaire (menu debug).
  void simulateUnintentionalDisconnect();
  void dispose();
}
