import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Écran de splash Zéphyr : ZLogoMark avec fondu et zoom sur 600 ms,
/// puis redirection selon la session.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  Timer? _redirectTimer;
  StreamSubscription<ZephyrSession>? _sessionSubscription;

  @override
  void initState() {
    super.initState();
    // Attend la fin de l'animation du logo (600 ms) puis redirige selon la session
    _redirectTimer = Timer(const Duration(milliseconds: 600), _redirectAccordingToSession);
    // Si la session change après l'animation, redirige immédiatement.
    _sessionSubscription = ref.listen(zephyrSessionProvider, (_, next) {
      if (next case AsyncData(:final value)) {
        if (value.status != ZephyrSessionStatus.unknown) {
          _redirectAccordingToSession();
        }
      }
    });
  }

  void _redirectAccordingToSession() {
    if (!mounted) return;
    final session = ref.read(zephyrSessionProvider).maybeWhen(
      data: (s) => s,
      orElse: () => null,
    );
    final target = _targetForSession(session ?? const ZephyrSession(status: ZephyrSessionStatus.unknown));
    if (GoRouter.of(context).location != target) {
      context.go(target);
    }
  }

  String _targetForSession(ZephyrSession session) {
    switch (session.status) {
      case ZephyrSessionStatus.unknown:
        return '/splash';
      case ZephyrSessionStatus.signedOut:
        return '/activation';
      case ZephyrSessionStatus.active:
        return '/home';
      case ZephyrSessionStatus.blocked:
        return '/blocked';
    }
  }

  @override
  void dispose() {
    _redirectTimer?.cancel();
    _sessionSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationsProvider).requireValue;
    return Scaffold(
      body: ZGradientBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const ZLogoMark(size: 100),
              const SizedBox(height: 24),
              Text(
                t.common.appTitle,
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      color: ZColors.text,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
