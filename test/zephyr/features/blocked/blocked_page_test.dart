import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/gen/translations.g.dart';
import 'package:hiddify/zephyr/data/zephyr_access_controller.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/blocked/blocked_page.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _BlockedVariant {
  const _BlockedVariant(this.reason, this.title, this.message);
  final BlockReason reason;
  final String title;
  final String message;
}

const _variants = <_BlockedVariant>[
  _BlockedVariant(BlockReason.expired, 'Ton forfait est terminé', 'Renouvelle ta licence pour te reconnecter.'),
  _BlockedVariant(
    BlockReason.quotaExhausted,
    'Tes données sont épuisées',
    'Ton quota est atteint. Renouvelle ta licence pour continuer.',
  ),
  _BlockedVariant(BlockReason.suspended, 'Accès suspendu', 'Ta licence est suspendue. Contacte le support.'),
  _BlockedVariant(BlockReason.sessionRevoked, 'Licence retirée', 'Cette licence n’est plus valide sur ce téléphone.'),
  _BlockedVariant(
    BlockReason.deviceMismatch,
    'Licence utilisée sur un autre téléphone',
    'Cette clé est maintenant liée à un autre téléphone.',
  ),
  _BlockedVariant(
    BlockReason.sessionChanged,
    'Licence utilisée sur un autre téléphone',
    'Cette clé est maintenant liée à un autre téléphone.',
  ),
];

final _connectionEvents = <String>[];

Future<SharedPreferences> _mockPreferences() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final variant in _variants) {
    testWidgets('écran bloqué ${variant.reason.name} affiche les textes prescrits', (tester) async {
      final repository = ZephyrSessionRepository(await _mockPreferences());
      await repository.setBlocked(variant.reason);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            translationsProvider.overrideWith((ref) => AppLocale.fr.build()),
            zephyrSessionRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(home: const BlockedPage()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(variant.title), findsOneWidget);
      expect(find.text(variant.message), findsOneWidget);
      expect(find.text('Saisir une nouvelle clé'), findsOneWidget);
      repository.dispose();
    });
  }

  testWidgets('la déconnexion est achevée avant que la session devienne bloquée', (tester) async {
    final repository = _ObservedSessionRepository(await _mockPreferences());
    _connectionEvents.clear();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          zephyrSessionRepositoryProvider.overrideWithValue(repository),
          zephyrConnectionControllerProvider.overrideWith(_ConnectedController.new),
        ],
        child: MaterialApp(
          home: Consumer(
            builder: (context, ref, child) => TextButton(
              onPressed: () async {
                final controller = ref.read(zephyrConnectionControllerProvider.notifier);
                await blockAccess(ref, BlockReason.expired);
                if (controller.isConnected) _connectionEvents.add('still-connected');
              },
              child: Text(ref.watch(zephyrSessionStateProvider).value?.isBlocked == true ? '/blocked' : '/home'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('/home'));
    await tester.pump();
    await tester.pump();
    expect(find.text('/blocked'), findsOneWidget);
    expect(_connectionEvents, containsAllInOrder(['disconnecting', 'disconnected', 'blocked']));
    expect(_connectionEvents, isNot(contains('still-connected')));
    repository.dispose();
  });
}

class _ObservedSessionRepository extends ZephyrSessionRepository {
  _ObservedSessionRepository(SharedPreferences preferences) : super(preferences);

  @override
  Future<void> setBlocked(ZephyrBlockReason reason) async {
    _connectionEvents.add('blocked');
    await super.setBlocked(reason);
  }
}

class _ConnectedController extends ZephyrConnectionNotifier {
  @override
  bool build() => true;

  @override
  Future<void> disconnect() async {
    _connectionEvents.add('disconnecting');
    state = false;
    _connectionEvents.add('disconnected');
  }
}
