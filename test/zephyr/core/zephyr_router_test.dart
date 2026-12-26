import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/core/zephyr_router.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';

void main() {
  test('registers the required Zephyr routes and no Hiddify routes', () {
    final paths = ZephyrRouter.zephyrRoutes.map((route) => route.path).toSet();

    expect(paths, containsAll({'/splash', '/activation', '/home', '/blocked', '/settings', '/about'}));
    expect(paths, contains('/zephyr-gallery'));
    expect(paths, isNot(contains('/profiles')));
    expect(paths, isNot(contains('/intro')));
  });

  test('does not allow a session-less user to open home', () {
    const signedOut = ZephyrSession(status: ZephyrSessionStatus.signedOut);
    const active = ZephyrSession(status: ZephyrSessionStatus.active);

    expect(ZephyrRedirect.redirectForLocation('/home', signedOut), '/activation');
    expect(ZephyrRedirect.redirectForLocation('/home', active), isNull);
  });

  test('does not redirect a resolved unknown session back to the splash forever', () {
    const unknown = ZephyrSession(status: ZephyrSessionStatus.unknown);

    expect(ZephyrRedirect.redirectForLocation('/home', unknown), '/activation');
  });
}
