import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';

Widget _host() => Builder(
  builder: (context) => Text(
    'button=${ZephyrResponsive.connectionButtonSize(context).toStringAsFixed(1)} '
    'badge=${ZephyrResponsive.badgeSize(context).toStringAsFixed(1)} '
    'cols=${ZephyrResponsive.gridColumns(context)} '
    'pad=${ZephyrResponsive.horizontalPadding(context).toStringAsFixed(1)}',
  ),
);

Future<String> _renderAt(WidgetTester tester, double width) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: _host())));
  await tester.pump();
  return tester.widget<Text>(find.byType(Text)).data!;
}

void main() {
  testWidgets("sur très petit écran (320), le bouton reste dans l'écran", (tester) async {
    final text = await _renderAt(tester, 320);
    // 320 - 2*16 = 288 utilisable ; 288*0.62 = 178.6 (borné [168, 220]).
    expect(text, contains('button=178.6'));
    expect(text, contains('pad=16.0'));
    expect(text, contains('cols=1'));
  });

  testWidgets('sur écran standard (390), marges confortables', (tester) async {
    final text = await _renderAt(tester, 390);
    // 390 - 2*24 = 342 ; 342*0.62 = 212.0
    expect(text, contains('button=212.0'));
    expect(text, contains('pad=24.0'));
    expect(text, contains('cols=2'));
  });

  testWidgets('sur grand écran, le bouton est plafonné à 220', (tester) async {
    final text = await _renderAt(tester, 800);
    expect(text, contains('button=220.0'));
  });

  testWidgets('le badge décoratif ne dépasse jamais la largeur utile', (tester) async {
    final text = await _renderAt(tester, 320);
    // 288 - 48 = 240 >= 156 : badge plein.
    expect(text, contains('badge=156.0'));
  });
}
