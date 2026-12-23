import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/profile/model/profile_entity.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hiddify/hiddifycore/generated/v2/hcore/hcore.pb.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/account/profiles_page.dart';
import 'package:hiddify/zephyr/features/home/live_home_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLicenseService implements LicenseService {
  _FakeLicenseService(this.session);

  final LicenseSession session;

  @override
  Future<LicenseSession> activate(String licenseKey) async => session;

  @override
  Future<LicenseSession?> refresh() async => session;

  @override
  Future<LicenseSession> selectPlan(String subscriptionKey) async => session;

  @override
  Future<void> signOut() async {}
}

class _NoActiveProfile extends ActiveProfile {
  @override
  Stream<ProfileEntity?> build() => Stream.value(null);
}

class _FakeConnectionNotifier extends ConnectionNotifier {
  @override
  Stream<vpn.ConnectionStatus> build() => Stream.value(const vpn.Disconnected());
}

class _FakeStatsNotifier extends StatsNotifier {
  @override
  Stream<SystemInfo> build() => Stream.value(SystemInfo.create());
}

LicenseSession _session() {
  final plan = PlanSnapshot(
    subscriptionKey: '1',
    planName: 'Pack 30 jours',
    networkName: 'Ocean',
    status: PlanStatus.active,
    quotaTotalBytes: 5 * 1024 * 1024 * 1024,
    quotaUsedBytes: 1 * 1024 * 1024 * 1024,
    expiresAt: DateTime.now().add(const Duration(days: 20)),
    speedLimitKbps: null,
    vendorName: 'Vendeur Test',
    deviceCode: 'ZP-TEST01',
  );
  return LicenseSession(
    userId: 'user-1',
    sessionId: 'session-1',
    ticket: '',
    ticketExpiresAt: DateTime.now().add(const Duration(hours: 1)),
    activeKey: '1',
    plans: [plan],
  );
}

Widget _app(Widget child, LicenseSession session, SharedPreferences prefs) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWith((ref) => prefs),
      licenseServiceProvider.overrideWith((ref) => _FakeLicenseService(session)),
      zephyrSessionProvider.overrideWith((ref) => Stream.value(ZephyrSession(status: ZephyrSessionStatus.active, licenseSession: session))),
      activeProfileProvider.overrideWith(_NoActiveProfile.new),
      connectionNotifierProvider.overrideWith(_FakeConnectionNotifier.new),
      statsNotifierProvider.overrideWith(_FakeStatsNotifier.new),
    ],
    child: MaterialApp(
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        DefaultMaterialLocalizations.delegate,
      ],
      home: child,
    ),
  );
}

void main() {
  testWidgets('LiveHomePage affiche les cartes et les onglets', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final session = _session();

    await tester.pumpWidget(_app(const LiveHomePage(), session, prefs));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Zéphyr', skipOffstage: false), findsOneWidget);
    expect(find.text('Quota', skipOffstage: false), findsOneWidget);
    expect(find.text('Temps restant', skipOffstage: false), findsOneWidget);
    expect(find.text('Réseau', skipOffstage: false), findsOneWidget);
    expect(find.text('Appareils', skipOffstage: false), findsOneWidget);
    expect(find.text('Flamme', skipOffstage: false), findsOneWidget);
    expect(find.text('Accueil', skipOffstage: false), findsOneWidget);
    expect(find.text('Journal', skipOffstage: false), findsOneWidget);
    expect(find.text('Profils', skipOffstage: false), findsOneWidget);
  });

  testWidgets('LiveHomePage bascule en style Flamme', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final session = _session();

    await tester.pumpWidget(_app(const LiveHomePage(), session, prefs));
    await tester.pump();

    await tester.tap(find.text('Flamme'));
    await tester.pump();

    expect(find.text('CONNECTER'), findsOneWidget);
  });

  testWidgets('ProfilesPage affiche le forfait actif', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();
    final session = _session();

    await tester.pumpWidget(_app(const ProfilesPage(), session, prefs));
    await tester.pump();

    expect(find.text('Pack 30 jours'), findsOneWidget);
    expect(find.text('Actif'), findsOneWidget);
    expect(find.text('Go restants'), findsOneWidget);
    expect(find.text('Ajouter une clé'), findsOneWidget);
  });
}