import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/app_info/app_info_provider.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/model/app_info_entity.dart';
import 'package:hiddify/core/model/environment.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_api_client.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/home/home_page.dart';
import 'package:hiddify/zephyr/features/splash/splash_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('opens cached home from a restored session while the API is offline', (tester) async {
    await initializeDateFormatting('fr');
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final previousRun = ZephyrSessionRepository(preferences);
    await previousRun.setActive(
      licenseSession: LicenseSession(
        userId: 'offline-test-user',
        sessionId: 'offline-test-session',
        ticket: 'fake-offline-ticket',
        ticketExpiresAt: DateTime.utc(2032),
        activeKey: 'FAKE-OFFLINE-KEY',
        plans: [
          PlanSnapshot(
            subscriptionKey: 'FAKE-OFFLINE-KEY',
            planName: 'Forfait hors ligne',
            networkName: 'Réseau de test',
            status: PlanStatus.active,
            quotaTotalBytes: 10_000_000_000,
            quotaUsedBytes: 1_000_000_000,
            expiresAt: DateTime.utc(2032),
            speedLimitKbps: null,
          ),
        ],
      ),
    );
    previousRun.dispose();
    final restoredRepository = ZephyrSessionRepository(preferences);
    final router = GoRouter(
      initialLocation: '/splash',
      routes: [
        GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
        GoRoute(path: '/home', builder: (_, _) => const HomePage()),
      ],
    );
    final offlineClient = ZephyrApiClient(
      baseUrl: 'http://127.0.0.1:1',
      dio: Dio(
        BaseOptions(
          baseUrl: 'http://127.0.0.1:1',
          connectTimeout: const Duration(milliseconds: 100),
          receiveTimeout: const Duration(milliseconds: 100),
        ),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWith((ref) async => preferences),
          zephyrSessionRepositoryProvider.overrideWithValue(restoredRepository),
          translationsProvider.overrideWith((ref) => AppLocale.en.build()),
          appInfoProvider.overrideWith(_TestAppInfo.new),
          zephyrApiClientProvider.overrideWithValue(offlineClient),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();

    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('Forfait hors ligne'), findsOneWidget);
    expect(find.text('Réseau de test'), findsOneWidget);
    expect(restoredRepository.session.status, ZephyrSessionStatus.active);

    await tester.pumpWidget(const SizedBox.shrink());
    router.dispose();
  });
}

class _TestAppInfo extends AppInfo {
  @override
  Future<AppInfoEntity> build() async => const AppInfoEntity(
    name: 'Zéphyr test',
    version: '1.0.0',
    buildNumber: '1',
    release: Release.general,
    operatingSystem: 'test',
    operatingSystemVersion: 'test',
    environment: Environment.dev,
  );
}
