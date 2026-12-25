import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_connection_button.dart';

void main() {
  Widget _wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

  testWidgets('disconnected state shows tap text', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ZConnectionButton(
          status: ConnectionStatus.disconnected,
          size: 200,
          onPressed: _dummy,
          connectedDuration: null,
          text: 'Touche pour te connecter',
          subtext: 'Touche pour te connecter',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Touche pour te connecter'), findsOneWidget);
  });

  testWidgets('connecting state shows connecting text', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ZConnectionButton(
          status: ConnectionStatus.connecting,
          size: 200,
          onPressed: _dummy,
          connectedDuration: null,
          text: 'Connexion en cours',
          subtext: 'Connexion en cours',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 2500));
    expect(find.text('Connexion en cours'), findsOneWidget);
  });

  testWidgets('connected state shows duration text', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ZConnectionButton(
          status: ConnectionStatus.connected,
          size: 200,
          onPressed: _dummy,
          connectedDuration: Duration(hours: 1, minutes: 23, seconds: 45),
          text: 'Connecté',
          subtext: '01:23:45',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('01:23:45'), findsAtLeast(1));
  });

  testWidgets('disconnecting state shows disconnecting text', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ZConnectionButton(
          status: ConnectionStatus.disconnecting,
          size: 200,
          onPressed: _dummy,
          connectedDuration: null,
          text: 'Déconnexion en cours',
          subtext: 'Déconnexion en cours',
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Déconnexion en cours'), findsOneWidget);
  });

  testWidgets('error state shows error text', (tester) async {
    await tester.pumpWidget(
      _wrap(
        const ZConnectionButton(
          status: ConnectionStatus.error,
          size: 200,
          onPressed: _dummy,
          connectedDuration: null,
          text: 'Échec de la connexion.',
          subtext: 'Échec de la connexion.\nTouche pour réessayer.',
        ),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Touche pour réessayer.'), findsOneWidget);
  });

  testWidgets('tapping disconnected button calls onPressed', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrap(
        ZConnectionButton(
          status: ConnectionStatus.disconnected,
          size: 200,
          onPressed: () => tapped = true,
          connectedDuration: null,
          text: 'Touche pour te connecter',
          subtext: 'Touche pour te connecter',
        ),
      ),
    );
    await tester.pump();
    await tester.tap(find.byType(GestureDetector).first);
    expect(tapped, true);
  });
}

void _dummy() {}
