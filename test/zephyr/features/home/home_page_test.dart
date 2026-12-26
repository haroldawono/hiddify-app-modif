import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/home/home_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr');
  });
  testWidgets('affiche le plan actif, le r\u00e9seau, les donn\u00e9es et le temps restant', (tester) async {
    // Petit téléphone avec police agrandie : aucun débordement autorisé.
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = ZephyrSessionRepository(prefs);
    await repository.setActive(
      licenseSession: LicenseSession(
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
            quotaTotalBytes: 10 * 1024 * 1024 * 1024,
            quotaUsedBytes: 2355 * 1024 * 1024,
            expiresAt: DateTime(2027, 2, 14),
            speedLimitKbps: null,
          ),
        ],
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          translationsProvider.overrideWith((ref) => AppLocale.en.build()),
          sharedPreferencesProvider.overrideWith((ref) async => prefs),
          zephyrSessionRepositoryProvider.overrideWithValue(repository),
        ],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.text('Pack 30 jours'), findsOneWidget);
    expect(find.text('MTN'), findsOneWidget);
    expect(find.text('7,7 Go'), findsAtLeast(1));
    // L'écran d'accueil Zéphyr utilise le stub synchrone FR
    // (zephyr_translations.dart), aligné sur fr.i18n.json :
    // pages.home.tapToConnect = « Touche pour te connecter ».
    // L'ancienne attente anglaise « Tap to connect » ne correspondait
    // plus à aucun texte rendu par l'écran.
    expect(find.text('Touche pour te connecter'), findsOneWidget);
    expect(find.text('Journaux'), findsOneWidget);
    expect(find.text('Paramètres'), findsOneWidget);
    expect(find.textContaining('Coupures involontaires'), findsNothing);
    expect(tester.takeException(), isNull);

    repository.dispose();
  });
}
