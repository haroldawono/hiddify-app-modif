import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemNavigator;
import 'package:go_router/go_router.dart';
import 'package:hiddify/core/localization/translations.dart';
import 'package:hiddify/core/preferences/preferences_provider.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/zephyr_access_controller.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

const zephyrPrivacyConsentKey = 'zephyr_privacy_consent';

/// Gabarit provisoire de l'écran d'accueil Zéphyr.
class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  bool _offline = false;
  bool _showDataAlert = true;
  bool _showExpiryAlert = true;
  bool _forceDataWarning = false;
  bool _forceExpiryWarning = false;

  Future<void> _connect() async {
    final prefs = await ref.read(sharedPreferencesProvider.future);
    if (!mounted) return;
    if (prefs.getBool(zephyrPrivacyConsentKey) != true) {
      final accepted = await _showSheet(
        ref.read(translationsProvider).requireValue.pages.home.consentTitle,
        ref.read(translationsProvider).requireValue.pages.home.consentMessage,
        ref.read(translationsProvider).requireValue.pages.home.accept,
      );
      if (!accepted || !mounted) return;
      await prefs.setBool(zephyrPrivacyConsentKey, true);
    }
    if (!mounted) return;
    final t = ref.read(translationsProvider).requireValue;
    final authorized = await _showSheet(
      t.pages.home.vpnTitle,
      t.pages.home.vpnMessage,
      t.pages.home.authorize,
      secondary: t.pages.home.later,
    );
    if (!authorized || !mounted) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.pages.home.accessCancelled)));
      return;
    }
    await ref.read(zephyrConnectionControllerProvider.notifier).connect();
  }

  Future<bool> _showSheet(String title, String message, String primary, {String? secondary}) async =>
      await showModalBottomSheet<bool>(
        context: context,
        backgroundColor: ZColors.bg1,
        isScrollControlled: true,
        builder: (context) => _ZephyrSheet(
          title: title,
          message: message,
          primary: primary,
          secondary: secondary,
          onPrimary: () => Navigator.pop(context, true),
          onSecondary: () => Navigator.pop(context, false),
        ),
      ) ??
      false;

  Future<void> _simulateBlock(BlockReason reason) async {
    await blockAccess(ref, reason);
    if (mounted) context.go('/blocked');
  }

  Future<void> _showDebugMenu() async {
    final t = ref.read(translationsProvider).requireValue;
    final choice = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: ZColors.bg1,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            _debugTile(t.pages.home.debugQuota, 'quota'),
            _debugTile(t.pages.home.debugExpired, 'expired'),
            _debugTile(t.pages.home.debugSuspended, 'suspended'),
            _debugTile(t.pages.home.debugRevoked, 'revoked'),
            _debugTile(t.pages.home.debugDevice, 'device'),
            _debugTile(t.pages.home.debugOffline, 'offline'),
            _debugTile(t.pages.home.debugVpn, 'vpn'),
            _debugTile(t.pages.home.debugConsent, 'consent'),
            _debugTile(t.pages.home.debugCancelled, 'cancelled'),
            _debugTile(t.pages.home.debugDataWarning, 'data-warning'),
            _debugTile(t.pages.home.debugExpiryWarning, 'expiry-warning'),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    switch (choice) {
      case 'quota':
        await _simulateBlock(BlockReason.quotaExhausted);
        return;
      case 'expired':
        await _simulateBlock(BlockReason.expired);
        return;
      case 'suspended':
        await _simulateBlock(BlockReason.suspended);
        return;
      case 'revoked':
        await _simulateBlock(BlockReason.sessionRevoked);
        return;
      case 'device':
        await _simulateBlock(BlockReason.deviceMismatch);
        return;
      case 'offline':
        setState(() => _offline = !_offline);
        return;
      case 'vpn':
        await _showSheet(
          t.pages.home.vpnTitle,
          t.pages.home.vpnMessage,
          t.pages.home.authorize,
          secondary: t.pages.home.later,
        );
        return;
      case 'consent':
        await _showSheet(t.pages.home.consentTitle, t.pages.home.consentMessage, t.pages.home.accept);
        return;
      case 'cancelled':
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(t.pages.home.accessCancelled)));
        return;
      case 'data-warning':
        setState(() {
          _forceDataWarning = true;
          _showDataAlert = true;
        });
        return;
      case 'expiry-warning':
        setState(() {
          _forceExpiryWarning = true;
          _showExpiryAlert = true;
        });
        return;
    }
  }

  Widget _debugTile(String title, String value) => ListTile(
    minTileHeight: 48,
    title: Text(title, style: const TextStyle(color: ZColors.text)),
    onTap: () => Navigator.pop(context, value),
  );

  @override
  Widget build(BuildContext context) {
    final translations = ref.watch(translationsProvider);
    final sessionState = ref.watch(zephyrSessionStateProvider);
    if (!translations.hasValue || !sessionState.hasValue) return const Scaffold(body: SizedBox.shrink());
    final t = translations.requireValue;
    final connected = ref.watch(zephyrConnectionControllerProvider);
    final session = sessionState.requireValue;
    final plan = session.licenseSession?.plans.firstOrNull;
    final dataWarning = plan?.quotaTotalBytes != null && plan!.quotaUsedBytes / plan.quotaTotalBytes! >= 0.8;
    final expiryWarning =
        plan?.expiresAt != null &&
        plan!.expiresAt!.difference(DateTime.now()) < const Duration(days: 3) &&
        plan.expiresAt!.isAfter(DateTime.now());
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) SystemNavigator.pop();
      },
      child: Scaffold(
        body: ZGradientBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      const ZLogoMark(size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          t.pages.home.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: ZColors.text,
                            fontFamily: 'Sora',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (kDebugMode)
                        IconButton(
                          tooltip: t.pages.home.debugMenu,
                          onPressed: _showDebugMenu,
                          icon: const Icon(Icons.bug_report_outlined, color: ZColors.textSecondary),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_offline)
                    _Banner(text: t.pages.home.networkUnavailable, onClose: () => setState(() => _offline = false)),
                  if (_showDataAlert && (dataWarning || _forceDataWarning))
                    _Banner(text: t.pages.home.dataWarning, onClose: () => setState(() => _showDataAlert = false)),
                  if (_showExpiryAlert && (expiryWarning || _forceExpiryWarning))
                    _Banner(text: t.pages.home.expiryWarning, onClose: () => setState(() => _showExpiryAlert = false)),
                  const Spacer(),
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ZColors.bg1,
                      border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                      boxShadow: [BoxShadow(color: ZColors.accent.withValues(alpha: 0.22), blurRadius: 48)],
                    ),
                    child: Center(
                      child: Semantics(
                        button: true,
                        label: connected ? t.pages.home.disconnect : t.pages.home.connect,
                        child: IconButton(
                          iconSize: 96,
                          onPressed: connected
                              ? ref.read(zephyrConnectionControllerProvider.notifier).disconnect
                              : _connect,
                          icon: const ZLogoMark(size: 90),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    connected ? t.pages.home.connected : t.pages.home.tapToConnect,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ZColors.text),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    connected ? t.pages.home.tunnelActive : t.pages.home.tunnelInactive,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary),
                  ),
                  const Spacer(),
                  if (plan != null)
                    _PlanCard(
                      plan: plan,
                      connected: connected,
                      activeLabel: t.pages.home.tunnelActive,
                      inactiveLabel: t.pages.home.tunnelInactive,
                    ),
                  const SizedBox(height: 16),
                  if (ZephyrConfig.supportWhatsApp.isNotEmpty)
                    TextButton(
                      onPressed: () =>
                          launchUrl(Uri.parse(ZephyrConfig.supportWhatsApp), mode: LaunchMode.externalApplication),
                      child: Text(t.pages.home.contactSupport),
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

class _Banner extends StatelessWidget {
  const _Banner({required this.text, required this.onClose});
  final String text;
  final VoidCallback onClose;
  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: ZColors.warning.withValues(alpha: 0.12),
      border: Border.all(color: ZColors.warning.withValues(alpha: 0.4)),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(text, style: const TextStyle(color: ZColors.warning)),
        ),
        IconButton(
          onPressed: onClose,
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: const Icon(Icons.close, color: ZColors.warning),
        ),
      ],
    ),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.connected,
    required this.activeLabel,
    required this.inactiveLabel,
  });
  final PlanSnapshot plan;
  final bool connected;
  final String activeLabel;
  final String inactiveLabel;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(plan.planName, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ZColors.text)),
        const SizedBox(height: 8),
        Text(plan.networkName, style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary)),
        const SizedBox(height: 8),
        Text(
          connected ? activeLabel : inactiveLabel,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: ZColors.textSecondary),
        ),
      ],
    ),
  );
}

class _ZephyrSheet extends StatelessWidget {
  const _ZephyrSheet({
    required this.title,
    required this.message,
    required this.primary,
    required this.onPrimary,
    this.secondary,
    this.onSecondary,
  });
  final String title, message, primary;
  final VoidCallback onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          const SizedBox(height: 20),
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(color: ZColors.text)),
          const SizedBox(height: 12),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: ZColors.textSecondary, height: 1.5),
          ),
          const SizedBox(height: 20),
          ZPrimaryButton(label: primary, onPressed: onPrimary),
          if (secondary != null) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: onSecondary,
              style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: Text(secondary!),
            ),
          ],
        ],
      ),
    ),
  );
}
