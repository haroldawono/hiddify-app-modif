import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/data/connection_controller_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/home/home_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr');
  });
  testWidgets('affiche le plan actif, le r\u00e9seau, les donn\u00e9es et le temps restant', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = ZephyrSessionRepository();
    await repository.setActive(licenseSession: LicenseSession(
      userId: 'mock-user',
      sessionId: 'mock-session',
      ticket: 'mock-ticket',
      ticketExpiresAt: DateTime(2027, 1, 15),
      activeKey: 'ACTV-TEST-0001',
      plans: <PlanSnapshot>[
        PlanSnapshot(
          subscriptionKey: 'ACTV-TEST-0001',
          planName: 'Pack 30 jours',
          networkName: 'MTN',
          status: PlanStatus.active,
          quotaTotalBytes: 10_000_000_000,
          quotaUsedBytes: 2_300_000_000,
          expiresAt: DateTime(2027, 2, 14),
          speedLimitKbps: null,
        ),
      ],
    ));

    await tester.pumpWidget(ProviderScope(
      overrides: [
        translationsProvider.overrideWith((ref) => AppLocale.en.build()),
        sharedPreferencesProvider.overrideWith((ref) => prefs),
        zephyrSessionRepositoryProvider.overrideWithValue(repository),
        connectionControllerProvider.overrideWith((ref) => ref.watch(mockConnectionControllerProvider)),
      ],
      child: const MaterialApp(home: HomePage()),
    ));
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Pack 30 jours'), findsOneWidget);
    expect(find.text('MTN'), findsOneWidget);
    expect(find.text('7,7 Go'), findsAtLeast(1));
    expect(find.text('Tap to connect'), findsOneWidget);
    expect(find.text('Coupures involontaires : 0'), findsOneWidget);

    repository.dispose();
  });
}
