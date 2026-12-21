import 'package:flutter_test/flutter_test.dart';

import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/data/mock_connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';

void main() {
  group('MockConnectionController', () {
    late MockConnectionController controller;

    setUp(() {
      controller = MockConnectionController(clock: () => DateTime(2027, 1, 15, 12, 0, 0));
    });

    tearDown(() {
      controller.dispose();
    });

    test('initial state is disconnected', () {
      expect(controller.status, ConnectionStatus.disconnected);
      expect(controller.unintentionalDisconnectionCount, 0);
    });

    test('connect: connecting pendant 1,5 s puis connected', () async {
      expect(controller.status, ConnectionStatus.disconnected);

      controller.connect();

      await Future<void>.delayed(Duration.zero);
      expect(controller.status, ConnectionStatus.connecting);

      await Future<void>.delayed(const Duration(milliseconds: 1600));
      expect(controller.status, ConnectionStatus.connected);
      expect(controller.connectedAt, DateTime(2027, 1, 15, 12, 0, 0));
    });

    test('disconnect: disconnecting pendant 0,6 s puis disconnected', () async {
      await controller.connect();
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      expect(controller.status, ConnectionStatus.connected);

      controller.disconnect();

      await Future<void>.delayed(Duration.zero);
      expect(controller.status, ConnectionStatus.disconnecting);

      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(controller.status, ConnectionStatus.disconnected);
    });

    test('simulated usage increases by 1 Mo every 10 s while connected', () async {
      await controller.connect();
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      expect(controller.simulatedQuotaUsedBytes, 0);

      await Future<void>.delayed(const Duration(seconds: 11));
      expect(controller.simulatedQuotaUsedBytes, 1024 * 1024);

      await Future<void>.delayed(const Duration(seconds: 10));
      expect(controller.simulatedQuotaUsedBytes, 2 * 1024 * 1024);
    });

    test('unintentional disconnect counter increments on connected -> disconnected without user disconnect', () async {
      await controller.connect();
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      expect(controller.status, ConnectionStatus.connected);
      expect(controller.unintentionalDisconnectionCount, 0);

      controller.simulateUnintentionalDisconnect();
      await Future<void>.delayed(const Duration(milliseconds: 700));

      expect(controller.status, ConnectionStatus.disconnected);
      expect(controller.unintentionalDisconnectionCount, 1);
    });

    test('counter resets to 0 on connect', () async {
      await controller.connect();
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      controller.simulateUnintentionalDisconnect();
      await Future<void>.delayed(const Duration(milliseconds: 700));
      expect(controller.unintentionalDisconnectionCount, 1);

      await controller.connect();
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      expect(controller.unintentionalDisconnectionCount, 0);
    });

    test('counter does not increment when user calls disconnect', () async {
      await controller.connect();
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      expect(controller.unintentionalDisconnectionCount, 0);

      controller.disconnect();
      await Future<void>.delayed(const Duration(milliseconds: 700));

      expect(controller.status, ConnectionStatus.disconnected);
      expect(controller.unintentionalDisconnectionCount, 0);
    });

    test('simulateUnintentionalDisconnect does nothing when not connected', () {
      controller.simulateUnintentionalDisconnect();
      expect(controller.status, ConnectionStatus.disconnected);
      expect(controller.unintentionalDisconnectionCount, 0);
    });
  });
}
