import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/iphone_file_service.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';

void main() {
  final npvsV6 = Uint8List.fromList(<int>[...ascii.encode('NPVS'), 6, 0, 1, 2, 3]);

  test('posts sale details with Bearer auth and accepts only a server-returned NPVS v6', () async {
    RequestOptions? captured;
    final api = _api((request) {
      captured = request;
      return _ok({
        'npvsFile': base64Url.encode(npvsV6).replaceAll('=', ''),
        'wireVersion': 6,
        'activationKey': 'ZP-TEST-KEY',
        'deviceCode': 'ZP-123456',
        'activationUrl': 'https://zephyr.spectrezones.top/iphone',
        'displayMessage':
            '➡️ RÉSEAU : Orange 🍊\n➡️ USER: Client Zoé\n➡️ SOLDE: 8 Go\n➡️ EXP: 30 jours après activation',
      });
    });

    final artifact = await IphoneFileService(api: api).create(
      token: 'seller-token',
      clientName: 'Client Zoé',
      recipientPublicKey: 'recipient-public-key',
      quotaGb: 8,
      durationDays: 30,
    );

    expect(artifact.bytes, npvsV6);
    expect(artifact.activationKey, 'ZP-TEST-KEY');
    expect(artifact.deviceCode, 'ZP-123456');
    expect(artifact.activationUrl, 'https://zephyr.spectrezones.top/iphone');
    expect(artifact.displayMessage, contains('➡️ RÉSEAU : Orange 🍊'));
    expect(artifact.displayMessage, contains('➡️ USER: Client Zoé'));
    expect(captured!.uri.path, '/v1/reseller/iphone-file');
    expect(captured!.headers['Authorization'], 'Bearer seller-token');

    final body = jsonDecode(captured!.data as String) as Map<String, dynamic>;
    expect(body['idempotencyKey'], matches(RegExp(r'^[A-Za-z0-9_-]{32}$')));
    expect(body['customerName'], 'Client Zoé');
    expect(body.containsKey('rewardName'), isFalse);
    expect(body.containsKey('creatorMessage'), isFalse);
    expect(body['recipientPublicKey'], 'recipient-public-key');
    expect(body['gigabytes'], 8.0);
    expect(body['days'], 30);
    expect(body['activationMode'], 'deferred');
    expect(body.containsKey('creatorApiKey'), isFalse);
  });

  test('accepts the official Creator API configs[].file shape when wrapped by Zephyr', () {
    final artifact = IphoneFileArtifact.fromJson({
      'configs': [
        {'file': base64Url.encode(npvsV6).replaceAll('=', ''), 'wireVersion': 6},
      ],
      'activationKey': 'ZP-TEST-KEY',
      'deviceCode': 'ZP-123456',
    });
    expect(artifact.bytes, npvsV6);
  });

  test('rejects a locally generated v5 file even if the server labels it version 6', () {
    final bytesV5 = Uint8List.fromList(<int>[...ascii.encode('NPVS'), 5, 0, 1, 2, 3]);
    expect(
      () => IphoneFileArtifact.fromJson({
        'npvsFile': base64Url.encode(bytesV5),
        'wireVersion': 6,
        'activationKey': 'ZP-TEST-KEY',
        'deviceCode': 'ZP-123456',
      }),
      throwsFormatException,
    );
  });

  test('rejects missing activation metadata or malformed base64', () {
    expect(
      () => IphoneFileArtifact.fromJson({'npvsFile': base64Url.encode(npvsV6), 'wireVersion': 6}),
      throwsFormatException,
    );
    expect(
      () => IphoneFileArtifact.fromJson({
        'npvsFile': '###not-base64###',
        'wireVersion': 6,
        'activationKey': 'ZP-TEST-KEY',
        'deviceCode': 'ZP-123456',
      }),
      throwsFormatException,
    );
  });
}

ZephyrApiClient _api(Map<String, dynamic> Function(RequestOptions) respond) {
  final dio = Dio(BaseOptions(baseUrl: 'https://zephyr.test'));
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        handler.resolve(Response<dynamic>(requestOptions: options, statusCode: 200, data: respond(options)));
      },
    ),
  );
  return ZephyrApiClient(baseUrl: 'https://zephyr.test', dio: dio);
}

Map<String, dynamic> _ok(Map<String, dynamic> body) => body;
