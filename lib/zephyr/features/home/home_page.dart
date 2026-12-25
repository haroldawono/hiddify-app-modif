import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'package:hiddify/zephyr/core/connection_controller.dart';
import 'package:hiddify/zephyr/core/format.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/connection_controller_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_bottom_bar.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_donnees_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_formule_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_reseau_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_temps_restant_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_connection_button.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_status_chip.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';

/// Tick toutes les secondes pour rafraîchir l'affichage du temps de connexion.
final _homeTickProvider = StreamProvider<int>((ref) {
  return Stream.periodic(const Duration(seconds: 1));
});

/// Plan actif : celui de LicenseSession.plans dont la clé est activeKey.
final activePlanProvider = Provider<PlanSnapshot?>((ref) {
  final session = ref.watch(zephyrSessionStateProvider);
  if (!session.hasValue) return null;
  final licenseSession = session.value?.licenseSession;
  if (licenseSession == null) return null;
  return licenseSession.plans.firstWhere(
    (p) => p.subscriptionKey == licenseSession.activeKey,
    orElse: () => licenseSession.plans.first,
  );
});

class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tr = ref.watch(translationsProvider);

    final visible = useState(true);

    // Actualise le plan à la reprise de l'application et toutes les 30 s
    // tant que l'écran est visible.
    useEffect(() {
      void handle(AppLifecycleState state) {
        final wasVisible = visible.value;
        visible.value =
            state == AppLifecycleState.resumed ||
            state == AppLifecycleState.inactive;
        if (!wasVisible && visible.value) _refreshPlan(ref);
      }

      final listener = AppLifecycleListener(onStateChange: handle);
      final timer = Timer.periodic(const Duration(seconds: 30), (_) {
        if (visible.value) _refreshPlan(ref);
      });
      return () {
        listener.dispose();
        timer.cancel();
      };
    }, const []);

    final sessionState = ref.watch(zephyrSessionStateProvider);
    if (!sessionState.hasValue) return const Scaffold(body: SizedBox.shrink());
    final session = sessionState.requireValue;
    final licenseSession = session.licenseSession;

    final plan = licenseSession != null
        ? licenseSession.plans.firstWhere(
            (p) => p.subscriptionKey == licenseSession.activeKey,
            orElse: () => licenseSession.plans.first,
          )
        : null;

    final controller = ref.watch(connectionControllerProvider);
    final statusAsync = ref.watch(connectionStatusProvider);
    final disconnectsAsync = ref.watch(unintentionalDisconnectsProvider);
    final usageAsync = ref.watch(simulatedUsageProvider);
    ref.watch(_homeTickProvider); // force rebuild every second

    final status = statusAsync.value ?? controller.status;
    final disconnectCount = disconnectsAsync.value ?? 0;
    final simulatedUsageBytes = usageAsync.value ?? 0;

    final isNarrow = MediaQuery.of(context).size.width < 360;
    final buttonSize = isNarrow ? 176.0 : 220.0;

    Duration? connectionDuration;
    if (controller.connectedAt != null &&
        (status == ConnectionStatus.connected ||
            status == ConnectionStatus.waiting ||
            status == ConnectionStatus.noAvailableProxies ||
            status == ConnectionStatus.hotReloading)) {
      connectionDuration = DateTime.now().difference(controller.connectedAt!);
    }

    String buttonText;
    String buttonSubtext;
    switch (status) {
      case ConnectionStatus.connected:
        buttonText = tr.pages.home.connected;
        buttonSubtext = _formatDuration(connectionDuration);
        break;
      case ConnectionStatus.connecting:
        buttonText = tr.pages.home.connecting;
        buttonSubtext = tr.pages.home.connecting;
        break;
      case ConnectionStatus.waiting:
        buttonText = tr.pages.home.waiting;
        buttonSubtext = tr.pages.home.waiting;
        break;
      case ConnectionStatus.noAvailableProxies:
        buttonText = tr.pages.home.noAvailableProxies;
        buttonSubtext = tr.pages.home.noAvailableProxies;
        break;
      case ConnectionStatus.hotReloading:
        buttonText = tr.pages.home.hotReloading;
        buttonSubtext = controller.connectedAt == null
            ? tr.pages.home.hotReloading
            : '${tr.pages.home.hotReloading}\n${_formatDuration(connectionDuration)}';
        break;
      case ConnectionStatus.disconnecting:
        buttonText = tr.pages.home.disconnecting;
        buttonSubtext = tr.pages.home.disconnecting;
        break;
      case ConnectionStatus.error:
        buttonText = tr.pages.home.error;
        final cause = controller.connectionErrorMessage;
        buttonSubtext = cause == null || cause.isEmpty
            ? '${tr.pages.home.error}\n${tr.pages.home.errorRetry}'
            : '$cause\n${tr.pages.home.errorRetry}';
        break;
      case ConnectionStatus.disconnected:
        buttonText = tr.pages.home.tapToConnect;
        buttonSubtext = tr.pages.home.tapToConnect;
        break;
    }

    final planName = plan?.planName ?? '—';
    final networkName = plan?.networkName ?? '—';
    final planStatus = plan?.status ?? PlanStatus.active;
    final isActive = planStatus == PlanStatus.active;
    final quotaTotal = plan?.quotaTotalBytes;
    final quotaUsed = plan?.quotaUsedBytes ?? 0;
    final totalUsed = quotaUsed + simulatedUsageBytes;
    final expiresAt = plan?.expiresAt;

    final isUnlimited = quotaTotal == null;
    String remainingText;
    double progress;
    if (isUnlimited) {
      remainingText = tr.pages.home.donneesIllimite;
      progress = 0;
    } else {
      final remainingBytes = (quotaTotal - totalUsed).clamp(0, quotaTotal);
      remainingText = formatBytes(remainingBytes);
      progress = quotaTotal > 0 ? totalUsed / quotaTotal : 0;
    }

    final remainingTimeText = formatRemaining(expiresAt);
    final expiryText = formatExpiry(expiresAt);
    final timeWarning =
        expiresAt != null &&
        expiresAt.isAfter(DateTime.now()) &&
        expiresAt.difference(DateTime.now()) < const Duration(days: 3);

    return Scaffold(
      body: ZGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context, ref, tr),
              const SizedBox(height: 20),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => _refreshPlan(ref),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      children: [
                        ZConnectionButton(
                          status: status,
                          size: buttonSize,
                          onPressed: () => _onConnectTap(controller, status),
                          connectedDuration: connectionDuration,
                          text: buttonText,
                          subtext: buttonSubtext,
                        ),
                        const SizedBox(height: 16),
                        ZStatusChip(
                          label: _isCoreRunning(status)
                              ? tr.pages.home.tunnelActive
                              : tr.pages.home.tunnelInactive,
                          active: _isCoreRunning(status),
                        ),
                        const SizedBox(height: 24),
                        _buildCards(
                          context: context,
                          tr: tr,
                          planName: planName,
                          networkName: networkName,
                          isActive: isActive,
                          remainingText: remainingText,
                          totalText: isUnlimited ? '' : formatBytes(quotaTotal),
                          progress: progress,
                          isUnlimited: isUnlimited,
                          remainingTimeText: remainingTimeText,
                          expiryText: expiryText,
                          timeWarning: timeWarning,
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Localizations(
              locale: Locale('fr', 'FR'),
              delegates: [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
              ],
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.menu),
                tooltip: 'Menu',
                onSelected: (p) => context.push(p),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: '/account', child: Text('Mon compte')),
                  PopupMenuItem(
                    value: '/sharing',
                    child: Text('Partage de connexion'),
                  ),
                  PopupMenuItem(
                    value: '/support',
                    child: Text('Service client'),
                  ),
                ],
              ),
            ),
            HomeBottomBar(
              count: disconnectCount,
              onInfoPressed: () => _showCoupuresInfoSheet(context, tr),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, Translations tr) {
    return Row(
      children: [
        GestureDetector(
          onLongPress: kDebugMode
              ? () => _showDebugMenu(context, ref, tr)
              : null,
          child: const ZLogoMark(size: 36),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            tr.pages.home.title,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: ZColors.text,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          onPressed: () => context.go('/settings'),
          icon: const Icon(Icons.settings, color: ZColors.textSecondary),
          tooltip: tr.pages.home.settings,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        ),
      ],
    );
  }

  Widget _buildCards({
    required BuildContext context,
    required Translations tr,
    required String planName,
    required String networkName,
    required bool isActive,
    required String remainingText,
    required String totalText,
    required double progress,
    required bool isUnlimited,
    required String remainingTimeText,
    required String expiryText,
    required bool timeWarning,
  }) {
    final isNarrow = MediaQuery.of(context).size.width < 360;
    final chips = <Widget>[
      HomeFormuleCard(
        planName: planName,
        statusLabel: isActive
            ? tr.pages.home.tunnelActive
            : tr.pages.home.tunnelInactive,
        isActive: isActive,
      ),
      HomeReseauCard(networkName: networkName, subtitle: 'Connexion stable'),
      HomeDonneesCard(
        remainingText: remainingText,
        totalText: totalText.isEmpty
            ? ''
            : tr.pages.home.donneesSur.replaceAll('{total}', totalText),
        progress: progress,
        isUnlimited: isUnlimited,
      ),
      HomeTempsRestantCard(
        remainingText: remainingTimeText,
        expiryText: expiryText,
        warning: timeWarning,
      ),
    ];

    if (isNarrow) {
      return Column(
        children: chips
            .map(
              (c) =>
                  Padding(padding: const EdgeInsets.only(bottom: 12), child: c),
            )
            .toList(),
      );
    }
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.15,
      children: chips,
    );
  }

  String _formatDuration(Duration? d) {
    if (d == null) return '00:00:00';
    return '${d.inHours.toString().padLeft(2, '0')}:${d.inMinutes.remainder(60).toString().padLeft(2, '0')}:${d.inSeconds.remainder(60).toString().padLeft(2, '0')}';
  }

  Future<void> _refreshPlan(WidgetRef ref) async {
    try {
      final service = await ref.read(licenseServiceProvider.future);
      await service.refresh();
    } catch (_) {
      // Hors ligne d'abord : on garde le dernier état connu.
    }
  }

  bool _isCoreRunning(ConnectionStatus status) => switch (status) {
    ConnectionStatus.waiting ||
    ConnectionStatus.noAvailableProxies ||
    ConnectionStatus.connected ||
    ConnectionStatus.hotReloading => true,
    _ => false,
  };

  void _onConnectTap(ConnectionController controller, ConnectionStatus status) {
    switch (status) {
      case ConnectionStatus.disconnected || ConnectionStatus.error:
        controller.connect();
      case ConnectionStatus.connecting ||
          ConnectionStatus.waiting ||
          ConnectionStatus.connected ||
          ConnectionStatus.noAvailableProxies ||
          ConnectionStatus.hotReloading:
        controller.disconnect();
      case ConnectionStatus.disconnecting:
        return;
    }
  }

  void _showDebugMenu(BuildContext context, WidgetRef ref, Translations tr) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ZColors.bg1,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _debugTile(tr.pages.home.debugCoupureInvolontaire, () {
              Navigator.pop(context);
              ref
                  .read(connectionControllerProvider)
                  .simulateUnintentionalDisconnect();
            }),
            _debugTile(tr.pages.home.debugQuota, () {
              Navigator.pop(context);
              _simulateQuotaExhausted(ref);
            }),
            _debugTile(tr.pages.home.debugExpired, () {
              Navigator.pop(context);
              _simulateExpiration(ref);
            }),
            _debugTile(tr.pages.home.debugChangerCle, () {
              Navigator.pop(context);
              _showChangeKeyDialog(context, ref);
            }),
          ],
        ),
      ),
    );
  }

  Widget _debugTile(String title, VoidCallback onTap) {
    return ListTile(
      minTileHeight: 48,
      title: Text(title, style: const TextStyle(color: ZColors.text)),
      onTap: onTap,
    );
  }

  void _simulateQuotaExhausted(WidgetRef ref) {
    final session = ref.read(zephyrSessionStateProvider);
    if (!session.hasValue || session.value?.licenseSession == null) return;
    final current = session.value!.licenseSession!;
    final first = current.plans.first;
    final modifiedPlan = first.copyWith(
      status: PlanStatus.quotaExhausted,
      quotaUsedBytes: first.quotaTotalBytes ?? 0,
    );
    ref
        .read(zephyrSessionRepositoryProvider)
        .setActive(licenseSession: current.copyWith(plans: [modifiedPlan]));
  }

  void _simulateExpiration(WidgetRef ref) {
    final session = ref.read(zephyrSessionStateProvider);
    if (!session.hasValue || session.value?.licenseSession == null) return;
    final current = session.value!.licenseSession!;
    final first = current.plans.first;
    final modifiedPlan = first.copyWith(
      status: PlanStatus.expired,
      expiresAt: DateTime.now().subtract(const Duration(days: 1)),
    );
    ref
        .read(zephyrSessionRepositoryProvider)
        .setActive(licenseSession: current.copyWith(plans: [modifiedPlan]));
  }

  void _showChangeKeyDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) =>
          _ChangeKeyDialog(onKeySelected: (key) => _activateKey(ref, key)),
    );
  }

  Future<void> _activateKey(WidgetRef ref, String licenseKey) async {
    try {
      final service = await ref.read(licenseServiceProvider.future);
      final session = await service.activate(licenseKey);
      ref
          .read(zephyrSessionRepositoryProvider)
          .setActive(licenseSession: session);
    } catch (_) {
      // Erreur d'activation : ignorée en mode debug.
    }
  }

  void _showCoupuresInfoSheet(BuildContext context, Translations tr) {
    showModalBottomSheet(
      context: context,
      backgroundColor: ZColors.bg1,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 20),
            Text(
              tr.pages.home.infoCoupuresTitle,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: ZColors.text,
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                tr.pages.home.infoCoupuresMessage,
                style: TextStyle(
                  fontSize: 15,
                  color: ZColors.textSecondary,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _ChangeKeyDialog extends ConsumerWidget {
  const _ChangeKeyDialog({required this.onKeySelected});
  final ValueChanged<String> onKeySelected;

  static const _testKeys = <String>[
    'ACTV-TEST-0001',
    'UNLM-TEST-0005',
    'EXPR-TEST-0002',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      title: const Text('Changer de clé de test'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: _testKeys
            .map(
              (k) => ListTile(
                title: Text(k),
                onTap: () {
                  Navigator.pop(context);
                  onKeySelected(k);
                },
              ),
            )
            .toList(),
      ),
    );
  }
}
