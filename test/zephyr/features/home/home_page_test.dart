import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/gen/translations.g.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/features/blocked/blocked_page.dart';
import 'package:hiddify/zephyr/features/home/home_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('le menu debug affiche la bannière hors ligne prescrite', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = ZephyrSessionRepository();
    await repository.setSignedOut();

    await tester.pumpWidget(_homeApp(repository, prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.bug_report_outlined));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Basculer hors ligne'));
    await tester.pumpAndSettle();

    expect(find.text('Hors ligne. Dernier état connu affiché.'), findsOneWidget);
    repository.dispose();
  });

  testWidgets('la première connexion mémorise le consentement puis présente VPN et annulation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = ZephyrSessionRepository();
    await repository.setSignedOut();

    await tester.pumpWidget(_homeApp(repository, prefs));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('Avant de te connecter'), findsOneWidget);
    expect(
      find.text(
        'Pour faire fonctionner ton forfait, Zéphyr traite le volume de données que tu utilises et l’état de ta licence.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Accepter'));
    await tester.pumpAndSettle();
    expect(prefs.getBool(zephyrPrivacyConsentKey), isTrue);

    expect(find.text('Autorisation VPN requise'), findsOneWidget);
    expect(find.text('Zéphyr a besoin de ton accord pour créer la connexion sécurisée.'), findsOneWidget);
    expect(find.text('Autoriser'), findsOneWidget);
    expect(find.text('Plus tard'), findsOneWidget);
    await tester.tap(find.text('Plus tard'));
    await tester.pumpAndSettle();
    expect(find.text('Connexion annulée.'), findsOneWidget);
    repository.dispose();
  });

  for (final scenario in const [
    ('Simuler quota épuisé', 'Tes données sont épuisées'),
    ('Simuler expiration', 'Ton forfait est terminé'),
    ('Simuler suspension', 'Accès suspendu'),
    ('Simuler révocation', 'Licence retirée'),
    ('Simuler changement d’appareil', 'Licence utilisée sur un autre téléphone'),
  ]) {
    testWidgets('le debug ${scenario.$1} ouvre ${scenario.$2}', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repository = ZephyrSessionRepository();
      await repository.setSignedOut();
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(path: '/home', builder: (context, state) => const HomePage()),
          GoRoute(path: '/blocked', builder: (context, state) => const BlockedPage()),
        ],
      );

      await tester.pumpWidget(_debugApp(repository, prefs, router));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.bug_report_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text(scenario.$1));
      await tester.pumpAndSettle();

      expect(find.text(scenario.$2), findsOneWidget);
      router.dispose();
      repository.dispose();
    });
  }
}

Widget _homeApp(ZephyrSessionRepository repository, SharedPreferences prefs) => ProviderScope(
  overrides: [
    translationsProvider.overrideWith((ref) => AppLocale.fr.build()),
    sharedPreferencesProvider.overrideWith((ref) async => prefs),
    zephyrSessionRepositoryProvider.overrideWithValue(repository),
  ],
  child: const MaterialApp(home: HomePage()),
);

Widget _debugApp(ZephyrSessionRepository repository, SharedPreferences prefs, GoRouter router) => ProviderScope(
  overrides: [
    translationsProvider.overrideWith((ref) => AppLocale.fr.build()),
    sharedPreferencesProvider.overrideWith((ref) async => prefs),
    zephyrSessionRepositoryProvider.overrideWithValue(repository),
  ],
  child: MaterialApp.router(routerConfig: router),
);
