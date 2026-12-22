import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Écran de splash Zéphyr : le logo tourne au démarrage, le nom apparaît
/// en fondu fluide dès qu'il est prêt, puis redirection selon la session.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  bool _redirected = false;

  void _tryRedirect() {
    if (_redirected || !mounted) return;
    final session = ref.read(zephyrSessionProvider).maybeWhen(data: (s) => s, orElse: () => null);
    if (session == null || session.isUnknown) return;
    _redirected = true;
    final target = _targetForSession(session);
    context.go(target);
  }

  String _targetForSession(ZephyrSession session) {
    switch (session.status) {
      case ZephyrSessionStatus.unknown:
        return '/splash';
      case ZephyrSessionStatus.signedOut:
        return '/welcome';
      case ZephyrSessionStatus.active:
        return '/home';
      case ZephyrSessionStatus.blocked:
        return '/blocked';
    }
  }

  @override
  void initState() {
    super.initState();
    // Vérifie la session toutes les 100 ms jusqu'à ce qu'elle soit déterminée.
    _pollSession();
  }

  void _pollSession() {
    if (_redirected || !mounted) return;
    _tryRedirect();
    if (!_redirected) {
      Future.delayed(const Duration(milliseconds: 100), _pollSession);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationsProvider).maybeWhen(data: (t) => t, orElse: () => null);
    return Scaffold(
      body: ZGradientBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ZLogoMark(size: 100),
              const SizedBox(height: 24),
              AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 400),
                child: Text(
                  t?.common.appTitle ?? 'Zéphyr',
                  style: Theme.of(
                    context,
                  ).textTheme.displayMedium?.copyWith(
                    color: ZColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
