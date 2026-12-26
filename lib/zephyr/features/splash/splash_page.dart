import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:hiddify/core/app_info/app_info_provider.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
import 'package:hiddify/zephyr/data/app_version_service.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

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
  static const _refusalsKey = 'zephyr_app_update_refusals';
  static const _refusalsVersionKey = 'zephyr_app_update_refusals_version';

  bool _animationDone = false;
  bool _redirected = false;
  bool _startupTimedOut = false;
  Object? _sessionError;
  StreamSubscription<dynamic>? _watchSub;
  Timer? _watchTimer;
  bool _versionChecked = false;
  bool _versionBlocked = false;
  AppVersionInfo? _versionInfo;
  int _currentVersionCode = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_checkAppVersion());
    _watchTimer = Timer(_sessionTimeout, _onStartupTimeout);
  }

  @override
  void dispose() {
    _watchTimer?.cancel();
    _watchSub?.cancel();
    super.dispose();
  }

  /// Contrôle de version au démarrage, sans retarder le premier écran :
  /// la session continue de se charger pendant la requête.
  /// La mise à jour devient bloquante après 5 refus explicites.
  Future<void> _checkAppVersion() async {
    AppVersionInfo info;
    try {
      final prefs = await ref.read(sharedPreferencesProvider.future);
      if (_startupTimedOut) return;
      final appInfo = await ref.read(appInfoProvider.future);
      if (_startupTimedOut) return;
      _currentVersionCode = int.tryParse(appInfo.buildNumber) ?? 0;
      info = await AppVersionService(ref.read(zephyrApiClientProvider)).fetch().timeout(const Duration(seconds: 6));
      if (_startupTimedOut) return;
      final target = info.minVersionCode > 0 ? info.minVersionCode : info.latestVersionCode;
      var refusals = 0;
      if (prefs.getInt(_refusalsVersionKey) == target) {
        refusals = prefs.getInt(_refusalsKey) ?? 0;
      }
      final decision = decideAppUpdate(
        currentVersionCode: _currentVersionCode,
        info: info,
        refusalsForMinVersion: refusals,
      );
      if (!mounted) return;
      setState(() {
        _versionInfo = info;
        _versionBlocked = decision == AppUpdateDecision.blocked;
        _versionChecked = true;
      });
      if (decision == AppUpdateDecision.blocked) {
        await _showUpdateDialog(info, blocked: true);
      } else if (decision == AppUpdateDecision.notify) {
        await _showUpdateDialog(info, blocked: false);
      }
    } catch (_) {
      // Réseau indisponible ou serveur muet : l'application démarre normalement.
      if (mounted && !_startupTimedOut) setState(() => _versionChecked = true);
    }
  }

  void _onStartupTimeout() {
    if (!mounted || _redirected) return;
    _startupTimedOut = true;
    final session = ref.read(zephyrSessionProvider);
    if (session.hasValue) {
      // Le contrôle de version est facultatif et fail-open : il ne doit pas
      // garder l'utilisateur sur le splash si une dépendance locale bloque.
      setState(() => _versionChecked = true);
      _maybeRedirect();
      return;
    }
    setState(() {
      _versionChecked = true;
      _sessionError =
          session.asError?.error ??
          TimeoutException('Le chargement de la session dépasse le délai prévu.', _sessionTimeout);
    });
  }

  Future<void> _recordRefusal(AppVersionInfo info) async {
    final target = info.minVersionCode > 0 ? info.minVersionCode : info.latestVersionCode;
    final prefs = await ref.read(sharedPreferencesProvider.future);
    var refusals = prefs.getInt(_refusalsVersionKey) == target ? (prefs.getInt(_refusalsKey) ?? 0) : 0;
    refusals += 1;
    await prefs.setInt(_refusalsVersionKey, target);
    await prefs.setInt(_refusalsKey, refusals);
    if (!mounted) return;
    setState(() => _versionBlocked = refusals >= AppVersionService.maxRefusals && (info.forceUpdate || info.minVersionCode > _currentVersionCode));
  }

  Future<void> _openUpdateUrl(AppVersionInfo info) async {
    final uri = Uri.tryParse(info.url);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir le lien de mise à jour.')));
      }
    }
  }

  Future<void> _showUpdateDialog(AppVersionInfo info, {required bool blocked}) async {
    if (!mounted) return;
    final message = info.message.isNotEmpty
        ? info.message
        : blocked
        ? 'Cette version de Zéphyr n’est plus prise en charge. Mettez l’application à jour pour continuer.'
        : 'Une nouvelle version de Zéphyr est disponible.';
    final refused = await showDialog<bool>(
      context: context,
      barrierDismissible: !blocked,
      builder: (d) => AlertDialog(
        title: const Text('Mise à jour de Zéphyr'),
        content: Text(message),
        actions: [
          if (!blocked)
            TextButton(
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Plus tard'),
            ),
          FilledButton(
            onPressed: () async {
              Navigator.pop(d, false);
              await _openUpdateUrl(info);
            },
            child: const Text('Mettre à jour'),
          ),
        ],
      ),
    );
    if (refused == true && !blocked) {
      await _recordRefusal(info);
      if (mounted && _versionBlocked) {
        await _showUpdateDialog(info, blocked: true);
      }
    }
  }

  void _onAnimationComplete() {
    _animationDone = true;
    _maybeRedirect();
  }

  void _maybeRedirect() {
    if (!mounted || _redirected || !_animationDone || !_versionChecked || _versionBlocked) return;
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
    _watchTimer = Timer(_sessionTimeout, _onStartupTimeout);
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
                    if (_versionBlocked) ...[
                      const SizedBox(height: 16),
                      const Text(
                        'Mise à jour requise pour continuer.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: ZColors.warning),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _versionInfo == null ? null : () => _openUpdateUrl(_versionInfo!),
                        icon: const Icon(Icons.system_update_outlined),
                        label: const Text('Mettre à jour'),
                      ),
                    ],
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
