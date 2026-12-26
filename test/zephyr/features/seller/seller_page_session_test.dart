import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/seller_session_store.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/features/seller/seller_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('restaure le compte hors ligne sans afficher le formulaire de connexion', (tester) async {
    final store = _FakeSellerSessionStore(
      const SellerSession(token: 'stored-server-token', role: 'reseller', accountName: 'compte-test'),
    );
    final dio = Dio(BaseOptions(baseUrl: 'https://offline.test'))..httpClientAdapter = _OfflineAdapter();
    final api = ZephyrApiClient(baseUrl: 'https://offline.test', dio: dio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sellerSessionStoreProvider.overrideWithValue(store),
          zephyrApiClientProvider.overrideWithValue(api),
        ],
        child: const MaterialApp(home: SellerPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Connecté en tant que compte-test'), findsOneWidget);
    expect(find.text('Réessayer'), findsOneWidget);
    expect(find.text('Se déconnecter'), findsOneWidget);
    expect(find.text('Se connecter'), findsNothing);
    expect(find.text('Identifiant'), findsNothing);
    expect(store.session?.token, 'stored-server-token');
    expect(store.session?.role, 'reseller');
    expect(store.session?.accountName, 'compte-test');
    expect(store.clearCount, 0);
  });
}

class _FakeSellerSessionStore implements SellerSessionStore {
  _FakeSellerSessionStore(this.session);

  SellerSession? session;
  int clearCount = 0;

  @override
  Future<SellerSession?> read() => Future<SellerSession?>.value(session);

  @override
  Future<void> save(SellerSession value) {
    session = value;
    return Future<void>.value();
  }

  @override
  Future<void> clear() async {
    clearCount++;
    session = null;
  }
}

class _OfflineAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) =>
      Future<ResponseBody>.error(DioException.connectionError(requestOptions: options, reason: 'offline test'));

  @override
  void close({bool force = false}) {}
}
