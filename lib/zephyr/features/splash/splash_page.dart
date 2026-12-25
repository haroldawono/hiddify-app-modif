import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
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
  void _redirectAccordingToSession() {
    if (!mounted) return;
    final session = ref.read(zephyrSessionProvider).maybeWhen(data: (s) => s, orElse: () => null);
    final target = _targetForSession(session ?? const ZephyrSession(status: ZephyrSessionStatus.unknown));
    context.go(target);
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
  Widget build(BuildContext context) {
    final t = ref.watch(translationsProvider);
    return Scaffold(
      body: ZGradientBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: ZephyrResponsive.horizontalPadding(context), vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: ZephyrResponsive.maxContentWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ZLogoMark(size: 100, onAnimationComplete: _redirectAccordingToSession),
                  const SizedBox(height: 24),
                  Text(
                    t.common.appTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(color: ZColors.text, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
