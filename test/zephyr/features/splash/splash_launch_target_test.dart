import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/splash/splash_page.dart';

void main() {
  test('session active : l\'accueil s\'affiche directement', () {
    expect(launchTargetFor(const ZephyrSession(status: ZephyrSessionStatus.active)), '/home');
  });

  test('sans session : la fenêtre de clé, sans écran d\'introduction', () {
    expect(launchTargetFor(const ZephyrSession(status: ZephyrSessionStatus.signedOut)), '/activation');
  });

  test('session bloquée : l\'écran bloqué', () {
    expect(launchTargetFor(const ZephyrSession(status: ZephyrSessionStatus.blocked)), '/blocked');
  });

  test('session inconnue : le splash reste affiché', () {
    expect(launchTargetFor(const ZephyrSession(status: ZephyrSessionStatus.unknown)), '/splash');
  });
}
