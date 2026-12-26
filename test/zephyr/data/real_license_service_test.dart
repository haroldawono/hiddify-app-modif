import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/real_license_service.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';

void main() {
  test('uses a restored ticket for refresh and follows the rotated ticket', () async {
    final authorizationHeaders = <String?>[];
    var call = 0;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          authorizationHeaders.add(options.headers['Authorization'] as String?);
          call++;
          handler.resolve(
            Response<dynamic>(
              requestOptions: options,
              statusCode: 200,
              data: {
                'userId': 'fake-user',
                'sessionId': 'fake-session',
                'ticket': call == 1 ? 'fake-rotated-ticket' : 'fake-next-ticket',
                'ticketExpiresAt': '2032-01-01T00:00:00Z',
                'activeKey': 'FAKE-KEY',
                'plans': const [],
              },
            ),
          );
        },
      ),
    );
    final service = RealLicenseService(
      client: ZephyrApiClient(baseUrl: 'https://api.example.test', dio: dio),
      deviceIdentity: _FakeDeviceIdentity(),
      onProfile: (_) async {},
      initialTicket: 'fake-persisted-ticket',
    );

    final firstRefresh = await service.refresh();
    final secondRefresh = await service.refresh();

    expect(firstRefresh?.ticket, 'fake-rotated-ticket');
    expect(secondRefresh?.ticket, 'fake-next-ticket');
    expect(authorizationHeaders, ['Bearer fake-persisted-ticket', 'Bearer fake-rotated-ticket']);
  });

  test('maps an explicit 403 to the server block reason and clears the stale ticket', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test', validateStatus: (_) => true));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.resolve(
          Response<dynamic>(
            requestOptions: options,
            statusCode: 403,
            data: {'error': 'quotaExhausted', 'message': 'Quota épuisé.', 'requestId': 'fake-request'},
          ),
        ),
      ),
    );
    final service = RealLicenseService(
      client: ZephyrApiClient(baseUrl: 'https://api.example.test', dio: dio),
      deviceIdentity: _FakeDeviceIdentity(),
      onProfile: (_) async {},
      initialTicket: 'fake-persisted-ticket',
    );

    await expectLater(
      service.refresh(),
      throwsA(
        isA<LicenseSessionInvalidException>().having((error) => error.reason, 'reason', BlockReason.quotaExhausted),
      ),
    );
    expect(await service.refresh(), isNull);
  });
}

class _FakeDeviceIdentity implements DeviceIdentity {
  @override
  Future<String> deviceId() async => 'ZP-TEST01';

  @override
  Future<String> signChallenge(String challenge) async => challenge;
}
