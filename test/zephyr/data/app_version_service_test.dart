import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/app_version_service.dart';

AppVersionInfo info({int min = 0, int latest = 0, bool force = false}) => AppVersionInfo(
  minVersionCode: min,
  latestVersionCode: latest,
  forceUpdate: force,
  url: 'https://zephyr.spectrezones.top/telecharger',
  message: '',
);

void main() {
  group('decideAppUpdate', () {
    test('serveur muet : jamais de blocage', () {
      expect(
        decideAppUpdate(currentVersionCode: 1, info: info(), refusalsForMinVersion: 99),
        AppUpdateDecision.upToDate,
      );
    });

    test('version à jour : rien à signaler', () {
      expect(
        decideAppUpdate(currentVersionCode: 60000, info: info(latest: 60000, min: 60000), refusalsForMinVersion: 0),
        AppUpdateDecision.upToDate,
      );
    });

    test('nouvelle version sans obligation : notification, même après refus', () {
      expect(
        decideAppUpdate(currentVersionCode: 59999, info: info(latest: 60000), refusalsForMinVersion: 5),
        AppUpdateDecision.notify,
      );
    });

    test('version minimale imposée : notification avant 5 refus explicites', () {
      for (var refusals = 0; refusals < 5; refusals++) {
        expect(
          decideAppUpdate(currentVersionCode: 59999, info: info(min: 60000, latest: 60000), refusalsForMinVersion: refusals),
          AppUpdateDecision.notify,
          reason: 'refusals=$refusals',
        );
      }
    });

    test('version minimale imposée : blocage au 5e refus explicite', () {
      expect(
        decideAppUpdate(currentVersionCode: 59999, info: info(min: 60000, latest: 60000), refusalsForMinVersion: 5),
        AppUpdateDecision.blocked,
      );
      expect(
        decideAppUpdate(currentVersionCode: 59999, info: info(min: 60000, latest: 60000), refusalsForMinVersion: 9),
        AppUpdateDecision.blocked,
      );
    });

    test('forceUpdate serveur : même règle des 5 refus', () {
      expect(
        decideAppUpdate(currentVersionCode: 1, info: info(latest: 2, force: true), refusalsForMinVersion: 4),
        AppUpdateDecision.notify,
      );
      expect(
        decideAppUpdate(currentVersionCode: 1, info: info(latest: 2, force: true), refusalsForMinVersion: 5),
        AppUpdateDecision.blocked,
      );
    });
  });

  test('AppVersionInfo lit la réponse /v1/app-version', () {
    final parsed = AppVersionInfo.fromJson({
      'minVersionCode': 60000,
      'latestVersionCode': 60001,
      'forceUpdate': true,
      'url': 'https://zephyr.spectrezones.top/telecharger',
      'message': 'Mettez à jour.',
    });
    expect(parsed.minVersionCode, 60000);
    expect(parsed.latestVersionCode, 60001);
    expect(parsed.forceUpdate, isTrue);
    expect(parsed.url, contains('telecharger'));
  });
}
