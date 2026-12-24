import 'dart:async';

import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/hiddifycore/generated/v2/hcore/hcore.pb.dart';
import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart' as zephyr;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:rxdart/rxdart.dart';

class LiveConnectionController implements ConnectionController {
  LiveConnectionController({
    required AsyncValue<vpn.ConnectionStatus> initialStatus,
    required AsyncValue<SystemInfo> initialStats,
    required Future<void> Function() toggleConnection,
  }) : _toggleConnection = toggleConnection {
    _status = BehaviorSubject<zephyr.ConnectionStatus>.seeded(_map(initialStatus));
    _usage = BehaviorSubject<int>.seeded(_usageFrom(initialStats));
    if (_status.value == zephyr.ConnectionStatus.connected) {
      _connectedAt = DateTime.now();
    }
  }

  final Future<void> Function() _toggleConnection;
  late final BehaviorSubject<zephyr.ConnectionStatus> _status;
  late final BehaviorSubject<int> _usage;
  final StreamController<int> _disconnects = StreamController<int>.broadcast();

  DateTime? _connectedAt;
  int _unintentionalDisconnections = 0;
  bool _userDisconnecting = false;
  bool _disposed = false;

  @override
  zephyr.ConnectionStatus get status => _status.value;

  @override
  Stream<zephyr.ConnectionStatus> get statusStream => _status.stream;

  @override
  Stream<int> get unintentionalDisconnections => _disconnects.stream;

  @override
  int get unintentionalDisconnectionCount => _unintentionalDisconnections;

  @override
  Stream<int> get simulatedUsageStream => _usage.stream;

  @override
  DateTime? get connectedAt => _connectedAt;

  @override
  int get simulatedQuotaUsedBytes => _usage.value;

  void updateStatus(AsyncValue<vpn.ConnectionStatus>? previous, AsyncValue<vpn.ConnectionStatus> value) {
    if (_disposed) return;
    final next = _map(value);
    if (next == _status.value) return;
    final previous = _status.value;
    if (previous == zephyr.ConnectionStatus.connected &&
        next != zephyr.ConnectionStatus.connected &&
        !_userDisconnecting &&
        (next == zephyr.ConnectionStatus.disconnected || next == zephyr.ConnectionStatus.error)) {
      _unintentionalDisconnections++;
      if (!_disconnects.isClosed) {
        _disconnects.add(_unintentionalDisconnections);
      }
    }
    if (next == zephyr.ConnectionStatus.connected && previous != zephyr.ConnectionStatus.connected) {
      _connectedAt = DateTime.now();
    }
    if (next != zephyr.ConnectionStatus.connected) {
      _connectedAt = null;
    }
    if (!_status.isClosed) _status.add(next);
  }

  void updateStats(AsyncValue<SystemInfo>? previous, AsyncValue<SystemInfo> value) {
    if (_disposed) return;
    final next = _usageFrom(value);
    if (next == _usage.value) return;
    if (!_usage.isClosed) _usage.add(next);
  }

  @override
  Future<void> connect() async {
    if (_status.value == zephyr.ConnectionStatus.connected || _status.value == zephyr.ConnectionStatus.connecting) {
      return;
    }
    _userDisconnecting = false;
    await _toggleConnection();
  }

  @override
  Future<void> disconnect() async {
    if (_status.value == zephyr.ConnectionStatus.disconnected) return;
    _userDisconnecting = true;
    await _toggleConnection();
  }

  @override
  void simulateUnintentionalDisconnect() {
    if (_status.value != zephyr.ConnectionStatus.connected) return;
    _userDisconnecting = false;
    unawaited(_toggleConnection());
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _status.close();
    _usage.close();
    _disconnects.close();
  }

  static zephyr.ConnectionStatus _map(AsyncValue<vpn.ConnectionStatus> value) {
    if (value.hasError) return zephyr.ConnectionStatus.error;
    final v = value.value;
    if (v == null) return zephyr.ConnectionStatus.disconnected;
    return switch (v) {
      vpn.Connected() => zephyr.ConnectionStatus.connected,
      vpn.Connecting() || vpn.Waiting() => zephyr.ConnectionStatus.connecting,
      vpn.Disconnecting() => zephyr.ConnectionStatus.disconnecting,
      vpn.HotReloading() => zephyr.ConnectionStatus.connected,
      vpn.NoAvailableProxies() => zephyr.ConnectionStatus.error,
      vpn.Disconnected(:final connectionFailure) =>
        connectionFailure != null ? zephyr.ConnectionStatus.error : zephyr.ConnectionStatus.disconnected,
    };
  }

  static int _usageFrom(AsyncValue<SystemInfo> value) {
    final v = value.value;
    if (v == null) return 0;
    return v.downlinkTotal.toInt() + v.uplinkTotal.toInt();
  }
}
