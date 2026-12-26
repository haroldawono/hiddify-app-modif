import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/data/mock_connection_controller.dart';
import 'package:hiddify/zephyr/data/real_connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_flags.dart';

final mockConnectionControllerProvider = Provider<ConnectionController>((ref) {
  final controller = MockConnectionController();
  ref.onDispose(controller.dispose);
  return controller;
});

final liveConnectionControllerProvider = Provider<ConnectionController>((ref) {
  final controller = RealConnectionController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});

final connectionStatusProvider = StreamProvider<ConnectionStatus>((ref) {
  final controller = ref.watch(connectionControllerProvider);
  return controller.statusStream;
});

final unintentionalDisconnectsProvider = StreamProvider<int>((ref) {
  final controller = ref.watch(connectionControllerProvider);
  return controller.unintentionalDisconnections;
});

final simulatedUsageProvider = StreamProvider<int>((ref) {
  final controller = ref.watch(connectionControllerProvider);
  return controller.simulatedUsageStream;
});

final connectionControllerProvider = Provider<ConnectionController>((ref) {
  if (ZephyrFlags.useMockServices) {
    return ref.watch(mockConnectionControllerProvider);
  }
  return ref.watch(liveConnectionControllerProvider);
});
