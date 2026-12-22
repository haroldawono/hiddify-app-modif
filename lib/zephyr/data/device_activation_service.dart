import 'dart:math';

import 'package:dio/dio.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

const zephyrDeviceCodeKey = 'zephyr_device_code';

class DeviceActivationService {
  DeviceActivationService(this.preferences, {Dio? client}) : _client = client ?? Dio();
  final SharedPreferences preferences;
  final Dio _client;
  static const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  Future<String> deviceCode() async {
    final current = preferences.getString(zephyrDeviceCodeKey);
    if (current != null && RegExp(r'^ZP-[A-Z2-9]{6}$').hasMatch(current)) return current;
    final random = Random.secure();
    final code = 'ZP-${List.generate(6, (_) => alphabet[random.nextInt(alphabet.length)]).join()}';
    await preferences.setString(zephyrDeviceCodeKey, code);
    return code;
  }

  Future<DeviceActivationResult> refresh() async {
    final code = await deviceCode();
    if (ZephyrConfig.apiBaseUrl.isEmpty) return DeviceActivationResult.pending(code);
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '${ZephyrConfig.apiBaseUrl}/v1/device/status',
        data: {'deviceCode': code},
        options: Options(receiveTimeout: const Duration(seconds: 8), sendTimeout: const Duration(seconds: 8)),
      );
      final data = response.data ?? const <String, dynamic>{};
      return DeviceActivationResult(code, data['status']?.toString() ?? 'pending', data);
    } catch (_) {
      return DeviceActivationResult.offline(code);
    }
  }
}

class DeviceActivationResult {
  const DeviceActivationResult(this.code, this.status, this.data);
  factory DeviceActivationResult.pending(String code) => DeviceActivationResult(code, 'pending', const {});
  factory DeviceActivationResult.offline(String code) => DeviceActivationResult(code, 'offline', const {});
  final String code;
  final String status;
  final Map<String, dynamic> data;
  /// A code match only confirms that a reseller registered this identifier.
  /// It never authenticates a session or grants VPN access.
  bool get isAssociated => status == 'associated';
}
