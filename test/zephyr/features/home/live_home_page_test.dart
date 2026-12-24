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
import 'package:hiddify/zephyr/data/device_activation_service.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/home/live_home_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeLicenseService implements LicenseService {
  @override
  Future<LicenseSession> activate(String licenseKey) async =>
      throw UnimplementedError();

  @override
  Future<LicenseSession?> refresh() async => null;

  @override
  Future<LicenseSession> selectPlan(String subscriptionKey) async =>
      throw UnimplementedError();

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

void main() {
  testWidgets('LiveHomePage mounts without crashing', (tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWith((ref) => prefs),
          deviceActivationServiceProvider.overrideWith(
            (ref) => DeviceActivationService(prefs),
          ),
          licenseServiceProvider.overrideWith((ref) => _FakeLicenseService()),
          zephyrSessionProvider.overrideWith(
            (ref) => Stream.value(
              const ZephyrSession(status: ZephyrSessionStatus.signedOut),
            ),
          ),
          activeProfileProvider.overrideWith(_NoActiveProfile.new),
          connectionNotifierProvider.overrideWith(_FakeConnectionNotifier.new),
          statsNotifierProvider.overrideWith(_FakeStatsNotifier.new),
        ],
        child: MaterialApp(
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          DefaultMaterialLocalizations.delegate,
        ],
        home: LiveHomePage(),
      ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(LiveHomePage), findsOneWidget);
  });
}
