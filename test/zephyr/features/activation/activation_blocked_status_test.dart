import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/gen/translations.g.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/mock_activation_services.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/features/activation/activation_page.dart';
import 'package:hiddify/zephyr/features/blocked/blocked_page.dart';
import 'package:hiddify/zephyr/features/home/home_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final scenario in const [
    ('EXPR-TEST-0002', 'Ton forfait est terminé'),
    ('QUOT-TEST-0003', 'Tes données sont épuisées'),
    ('SUSP-TEST-0004', 'Accès suspendu'),
  ]) {
    testWidgets('${scenario.$1} ouvre « ${scenario.$2} »', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = ZephyrSessionRepository(prefs);
      final router = GoRouter(
        initialLocation: '/activation',
        routes: [
          GoRoute(path: '/activation', builder: (context, state) => const ActivationPage()),
          GoRoute(path: '/home', builder: (context, state) => const HomePage()),
          GoRoute(path: '/blocked', builder: (context, state) => const BlockedPage()),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            translationsProvider.overrideWith((ref) => AppLocale.fr.build()),
            sharedPreferencesProvider.overrideWith((ref) async => prefs),
            zephyrSessionRepositoryProvider.overrideWithValue(repository),
            licenseServiceProvider.overrideWith(
              (ref) async => MockLicenseService(deviceIdentity: MockDeviceIdentity(prefs), latency: Duration.zero),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), scenario.$1);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.text(scenario.$2), findsOneWidget);
      expect(prefs.getString('zephyr_device_id'), isNotEmpty);
      router.dispose();
      repository.dispose();
    });
  }
}
