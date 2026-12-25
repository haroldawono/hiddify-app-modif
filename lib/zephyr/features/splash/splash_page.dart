import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Écran de démarrage Zéphyr.
///
/// Affiche le logo (fondu et zoom sur 600 ms), puis redirige selon la
/// session restaurée. Si la session met trop longtemps à se charger (ou
/// échoue), un état explicite avec bouton « Réessayer » est proposé au
/// lieu de rester bloqué indéfiniment sur le splash.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  static const _sessionTimeout = Duration(seconds: 8);

  bool _animationDone = false;
  bool _redirected = false;
  Object? _sessionError;
  StreamSubscription<dynamic>? _watchSub;
  Timer? _watchTimer;

  @override
  void initState() {
    super.initState();
    _watchTimer = Timer(_sessionTimeout, () {
      if (!mounted || _redirected) return;
      final session = ref.read(zephyrSessionProvider);
      if (!session.hasValue && session.asError?.error != null) {
        setState(() => _sessionError = session.asError!.error);
      }
    });
  }

  @override
  void dispose() {
    _watchTimer?.cancel();
    _watchSub?.cancel();
    super.dispose();
  }

  void _onAnimationComplete() {
    _animationDone = true;
    _maybeRedirect();
  }

  void _maybeRedirect() {
    if (!mounted || _redirected || !_animationDone) return;
    final session = ref.read(zephyrSessionProvider);
    if (session.hasError && !session.hasValue) {
      setState(() => _sessionError = session.asError!.error);
      return;
    }
    if (!session.hasValue) return; // encore en chargement : on attend.
    _redirected = true;
    _watchTimer?.cancel();
    context.go(_targetForSession(session.requireValue));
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

  void _retry() {
    setState(() => _sessionError = null);
    ref.invalidate(zephyrSessionProvider);
    _watchTimer?.cancel();
    _watchTimer = Timer(_sessionTimeout, _maybeRedirect);
    _maybeRedirect();
  }

  @override
  Widget build(BuildContext context) {
    final t = ref.watch(translationsProvider);
    ref.listen(zephyrSessionProvider, (previous, next) => _maybeRedirect());

    final failed = _sessionError != null;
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
                  ZLogoMark(size: 100, onAnimationComplete: _onAnimationComplete),
                  const SizedBox(height: 24),
                  Text(
                    'Zéphyr',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.displayMedium?.copyWith(color: ZColors.text, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t.pages.splash.tagline,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary),
                  ),
                  const SizedBox(height: 28),
                  if (!failed) ...[
                    const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: ZColors.accent2),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      t.pages.splash.loading,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ZColors.textSecondary),
                    ),
                  ] else ...[
                    Text(
                      t.pages.splash.errorTitle,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ZColors.error),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      t.pages.splash.errorMessage,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ZColors.textSecondary),
                    ),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(t.pages.splash.retry),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
