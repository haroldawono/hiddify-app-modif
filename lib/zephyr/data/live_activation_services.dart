import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hiddify/features/profile/data/profile_repository.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/data/device_activation_service.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _ticketStorageKey = 'zephyr_session_ticket';
const _snapshotPreferenceKey = 'zephyr_session_snapshot';
const _profileIdPreferenceKey = 'zephyr_xnet_profile_id';
const _planIdPreferenceKey = 'zephyr_xnet_plan_id';

class LiveLicenseService implements LicenseService {
  LiveLicenseService(
    this.preferences,
    this.profiles,
    this.deviceActivation, {
    Dio? client,
    FlutterSecureStorage? secureStorage,
  }) : _client = client ?? Dio(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final SharedPreferences preferences;
  final ProfileRepository profiles;
  final DeviceActivationService deviceActivation;
  final Dio _client;
  final FlutterSecureStorage _secureStorage;

  @override
  Future<LicenseSession> activate(String licenseKey) async {
    if (ZephyrConfig.apiBaseUrl.isEmpty) {
      throw const ActivationException(ActivationError.server);
    }
    try {
      final deviceCode = await deviceActivation.deviceCode();
      final response = await _client.post<Map<String, dynamic>>(
        '${ZephyrConfig.apiBaseUrl}/v1/activate',
        data: {'key': licenseKey, 'deviceCode': deviceCode},
        options: Options(receiveTimeout: const Duration(seconds: 20), sendTimeout: const Duration(seconds: 20)),
      );
      final data = response.data ?? const <String, dynamic>{};
      final session = _session(data);
      await _acceptProfile(data, session);
      await _saveSession(session);
      return session;
    } on DioException catch (error) {
      throw ActivationException(_mapDioError(error));
    } on ActivationException {
      rethrow;
    } catch (_) {
      throw const ActivationException(ActivationError.server);
    }
  }

  /// Restores the last verified snapshot without waiting for a network request.
  /// The ticket must still be within its server-issued lifetime; otherwise the
  /// caller must wait for refresh() before granting access.
  Future<LicenseSession?> restoreCachedSession() async {
    final ticket = await _secureStorage.read(key: _ticketStorageKey);
    final snapshot = preferences.getString(_snapshotPreferenceKey);
    if (ticket == null || ticket.isEmpty || snapshot == null || snapshot.isEmpty) return null;
    try {
      final session = _session(jsonDecode(snapshot) as Map<String, dynamic>, ticketOverride: ticket);
      if (!session.ticketExpiresAt.isAfter(DateTime.now())) return null;
      return session;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<LicenseSession?> refresh() async {
    final ticket = await _secureStorage.read(key: _ticketStorageKey);
    if (ticket == null || ticket.isEmpty) return null;
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '${ZephyrConfig.apiBaseUrl}/v1/refresh',
        options: Options(
          headers: {'Authorization': 'Bearer $ticket'},
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 15),
        ),
      );
      final data = response.data ?? const <String, dynamic>{};
      final session = _session(data);
      await _acceptProfile(data, session);
      await _saveSession(session);
      return session;
    } on DioException catch (error) {
      final snapshot = preferences.getString(_snapshotPreferenceKey);
      if (snapshot != null && _isOffline(error)) {
        try {
          return _session(jsonDecode(snapshot) as Map<String, dynamic>, ticketOverride: ticket);
        } catch (_) {
          // A corrupted offline snapshot is not treated as an authenticated session.
        }
      }
      if (error.response?.statusCode == 401 || error.response?.statusCode == 403) {
        await _secureStorage.delete(key: _ticketStorageKey);
        await preferences.remove(_snapshotPreferenceKey);
        await preferences.remove(_profileIdPreferenceKey);
        await preferences.remove(_planIdPreferenceKey);
        return null;
      }
      throw ActivationException(_mapDioError(error));
    } on ActivationException {
      rethrow;
    } catch (_) {
      throw const ActivationException(ActivationError.server);
    }
  }

  @override
  Future<LicenseSession> selectPlan(String subscriptionKey) async {
    final ticket = await _secureStorage.read(key: _ticketStorageKey);
    final planId = int.tryParse(subscriptionKey);
    if (ticket == null || ticket.isEmpty || planId == null) {
      throw const ActivationException(ActivationError.server);
    }
    try {
      final response = await _client.post<Map<String, dynamic>>(
        '${ZephyrConfig.apiBaseUrl}/v1/plans/select',
        data: {'planId': planId},
        options: Options(headers: {'Authorization': 'Bearer $ticket'}),
      );
      final data = response.data ?? const <String, dynamic>{};
      final session = _session(data);
      await _acceptProfile(data, session);
      await _saveSession(session);
      return session;
    } on DioException catch (error) {
      throw ActivationException(_mapDioError(error));
    } on ActivationException {
      rethrow;
    } catch (_) {
      throw const ActivationException(ActivationError.server);
    }
  }

  @override
  Future<void> signOut() async {
    final ticket = await _secureStorage.read(key: _ticketStorageKey);
    if (ticket != null && ticket.isNotEmpty) {
      try {
        await _client.post<void>(
          '${ZephyrConfig.apiBaseUrl}/v1/signout',
          options: Options(
            headers: {'Authorization': 'Bearer $ticket'},
            receiveTimeout: const Duration(seconds: 12),
            sendTimeout: const Duration(seconds: 12),
          ),
        );
      } on DioException catch (error) {
        throw ActivationException(_mapDioError(error));
      }
    }
    await _secureStorage.delete(key: _ticketStorageKey);
    await preferences.remove(_snapshotPreferenceKey);
    await preferences.remove(_profileIdPreferenceKey);
    await preferences.remove(_planIdPreferenceKey);
  }

  Future<void> _saveSession(LicenseSession session) async {
    await _secureStorage.write(key: _ticketStorageKey, value: session.ticket);
    await preferences.setString(
      _snapshotPreferenceKey,
      jsonEncode({
        'userId': session.userId,
        'sessionId': session.sessionId,
        'ticketExpiresAt': session.ticketExpiresAt.toUtc().toIso8601String(),
        'activeKey': session.activeKey,
        'plans': [for (final plan in session.plans) _planJson(plan)],
      }),
    );
  }

  Map<String, dynamic> _planJson(PlanSnapshot plan) => {
    'subscriptionKey': plan.subscriptionKey,
    'planName': plan.planName,
    'network': plan.networkName,
    'status': _statusName(plan.status),
    'quotaBytes': plan.quotaTotalBytes,
    'usedBytes': plan.quotaUsedBytes,
    'expiresAt': plan.expiresAt?.toUtc().toIso8601String(),
    'speedLimitKbps': plan.speedLimitKbps,
    'vendorName': plan.vendorName,
    'deviceCode': plan.deviceCode,
  };

  Future<void> _acceptProfile(Map<String, dynamic> data, LicenseSession session) async {
    final link = data['connectionProfile']?.toString();
    if (link == null || !link.startsWith(RegExp('^(vless|vmess|trojan|hysteria2|tuic)://', caseSensitive: false))) {
      throw const ActivationException(ActivationError.server);
    }
    final savedPlanId = preferences.getString(_planIdPreferenceKey);
    final savedProfileId = preferences.getString(_profileIdPreferenceKey);
    String profileId;
    if (savedPlanId == session.activeKey && savedProfileId != null) {
      final found = await profiles.getById(savedProfileId).run();
      final existing = found.match((_) => null, (profile) => profile);
      if (existing == null) {
        profileId = await _importProfile(link);
      } else {
        profileId = savedProfileId;
      }
    } else {
      profileId = await _importProfile(link);
    }
    final activated = await profiles.setAsActive(profileId).run();
    if (activated.isLeft()) throw const ActivationException(ActivationError.server);
    await preferences.setString(_profileIdPreferenceKey, profileId);
    await preferences.setString(_planIdPreferenceKey, session.activeKey);
  }

  // Hiddify's ProfileRepository converts the authenticated X-Net URI to its internal sing-box config.
  Future<String> _importProfile(String link) async {
    final result = await profiles.addLocal(link).run();
    return result.match((_) => throw const ActivationException(ActivationError.server), (id) => id);
  }

  LicenseSession _session(Map<String, dynamic> data, {String? ticketOverride}) {
    final ticket = data['ticket']?.toString() ?? ticketOverride;
    final expiry = DateTime.tryParse(data['ticketExpiresAt']?.toString() ?? '');
    final rawPlans = data['plans'];
    if (ticket == null || ticket.isEmpty || expiry == null || rawPlans is! List || rawPlans.isEmpty) {
      throw const ActivationException(ActivationError.server);
    }
    final plans = <PlanSnapshot>[];
    for (final raw in rawPlans) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final quota = (map['quotaBytes'] ?? map['quotaTotalBytes']) as num?;
      final used = (map['usedBytes'] ?? map['quotaUsedBytes'] ?? 0) as num;
      plans.add(
        PlanSnapshot(
          subscriptionKey: map['subscriptionKey']?.toString() ?? map['id']?.toString() ?? '',
          planName: map['planName']?.toString() ?? 'Forfait Zéphyr',
          networkName: map['network']?.toString() ?? map['networkName']?.toString() ?? '',
          status: _status(map['status']?.toString()),
          quotaTotalBytes: quota?.toInt(),
          quotaUsedBytes: used.toInt(),
          expiresAt: DateTime.tryParse(map['expiresAt']?.toString() ?? ''),
          speedLimitKbps: (map['speedLimitKbps'] as num?)?.toInt(),
          vendorName: map['customerName']?.toString(),
          deviceCode: map['deviceCode']?.toString(),
        ),
      );
    }
    if (plans.isEmpty) throw const ActivationException(ActivationError.server);
    return LicenseSession(
      userId: data['userId']?.toString() ?? '',
      sessionId: data['sessionId']?.toString() ?? '',
      ticket: ticket,
      ticketExpiresAt: expiry,
      activeKey: data['activeKey']?.toString() ?? '',
      plans: plans,
    );
  }

  PlanStatus _status(String? value) => switch (value) {
    'available' => PlanStatus.available,
    'selected' => PlanStatus.selected,
    'expired' => PlanStatus.expired,
    'quotaExhausted' => PlanStatus.quotaExhausted,
    'suspended' => PlanStatus.suspended,
    'revoked' || 'deleted' => PlanStatus.revoked,
    _ => PlanStatus.active,
  };

  String _statusName(PlanStatus value) => switch (value) {
    PlanStatus.active => 'active',
    PlanStatus.available => 'available',
    PlanStatus.selected => 'selected',
    PlanStatus.expired => 'expired',
    PlanStatus.quotaExhausted => 'quotaExhausted',
    PlanStatus.suspended => 'suspended',
    PlanStatus.revoked => 'revoked',
  };

  ActivationError _mapDioError(DioException error) {
    if (_isOffline(error)) return ActivationError.network;
    final response = error.response?.data;
    final code = response is Map ? response['error']?.toString() : null;
    return switch (code) {
      'invalid_key' || 'invalidKey' => ActivationError.invalidKey,
      'device_mismatch' || 'deviceMismatch' => ActivationError.alreadyBoundToAnotherDevice,
      'expired_key' || 'expired' => ActivationError.expiredKey,
      'quota_exhausted' || 'quotaExhausted' => ActivationError.quotaExhausted,
      'suspended_key' || 'suspended' => ActivationError.suspendedKey,
      'too_many_attempts' || 'tooManyAttempts' => ActivationError.tooManyAttempts,
      _ => ActivationError.server,
    };
  }

  bool _isOffline(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.connectionError => true,
    _ => error.response == null,
  };
}

/// Concrete identity for activation. Device proof is deliberately unavailable until the API exposes a challenge route.
class LiveDeviceIdentity implements DeviceIdentity {
  LiveDeviceIdentity(this.activation);
  final DeviceActivationService activation;

  @override
  Future<String> deviceId() => activation.deviceCode();

  @override
  Future<String> signChallenge(String challenge) {
    throw UnsupportedError('Aucune route de défi signé n’est exposée par l’API Zéphyr.');
  }
}
