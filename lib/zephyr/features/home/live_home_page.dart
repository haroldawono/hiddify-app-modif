import 'dart:async';
import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/features/connection/model/connection_failure.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hiddify/zephyr/core/format.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart' as zephyr;
import 'package:hiddify/zephyr/features/activation/activation_key_dialog.dart';
import 'package:hiddify/zephyr/features/home/widgets/connection_style_toggle.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_appareils_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_bottom_nav.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_quota_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_reseau_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_temps_restant_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_connection_button.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_status_chip.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

String octets(int n) {
  const units = ['o', 'Ko', 'Mo', 'Go', 'To'];
  var v = n.toDouble();
  var i = 0;
  while (v >= 1024 && i < 4) {
    v /= 1024;
    i++;
  }
  return '${v.toStringAsFixed(i < 2 ? 0 : 1).replaceAll('.', ',')} ${units[i]}';
}

const big = TextStyle(fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700);

zephyr.PlanSnapshot? _activePlan(zephyr.LicenseSession? session) {
  if (session == null) return null;
  final active = session.plans.where((p) => p.subscriptionKey == session.activeKey).firstOrNull;
  return active ?? session.plans.where((p) => p.status == zephyr.PlanStatus.active).firstOrNull;
}

class LiveHomePage extends ConsumerStatefulWidget {
  const LiveHomePage({super.key});

  @override
  ConsumerState<LiveHomePage> createState() => _LiveHomePageState();
}

class _LiveHomePageState extends ConsumerState<LiveHomePage> {
  late final Future<String> code;
  Timer? _clock;
  Timer? _refreshTimer;
  late final AppLifecycleListener _lifecycleListener;
  DateTime? _connectedAt;
  ConnectionStyle _style = ConnectionStyle.classic;
  List<Map<String, dynamic>> _notifications = const [];
  bool _notificationsLoading = false;
  String? _notificationsError;
  String? _autoDisconnectKey;

  @override
  void initState() {
    super.initState();
    code = ref.read(deviceActivationServiceProvider.future).then((service) => service.deviceCode());
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshPlan());
    _lifecycleListener = AppLifecycleListener(onResume: _refreshAll);
  }

  @override
  void dispose() {
    _clock?.cancel();
    _refreshTimer?.cancel();
    _lifecycleListener.dispose();
    super.dispose();
  }

  void say(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _refreshPlan() async {
    try {
      final service = await ref.read(licenseServiceProvider.future);
      final updated = await service.refresh();
      if (updated != null) {
        await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: updated);
        _maybeAutoDisconnect(updated);
      }
    } catch (_) {
      // Le dernier état connu reste affiché si le serveur ne répond pas.
    }
    await _refreshNotifications();
  }

  Future<void> _refreshAll() async {
    await _refreshPlan();
  }

  void _maybeAutoDisconnect(zephyr.LicenseSession session) {
    if (!mounted) return;
    final plan = _activePlan(session);
    if (plan == null || plan.status == zephyr.PlanStatus.active) {
      _autoDisconnectKey = null;
      return;
    }
    final key = '${plan.subscriptionKey}:${plan.status.name}';
    if (_autoDisconnectKey == key) return;
    final connected = ref.read(connectionNotifierProvider).value is vpn.Connected;
    if (!connected) return;
    _autoDisconnectKey = key;
    say('Connexion coupée : forfait ${_statusLabel(plan.status)}.');
    ref.read(connectionNotifierProvider.notifier).abortConnection();
  }

  Future<void> _refreshNotifications() async {
    final ticket = ref.read(zephyrSessionRepositoryProvider).session.ticket;
    if (ticket == null || ticket.isEmpty) {
      if (mounted) setState(() => _notifications = const []);
      return;
    }
    if (mounted) setState(() => _notificationsLoading = true);
    try {
      final response = await Dio().get<List<dynamic>>(
        '${ZephyrConfig.apiBaseUrl}/v1/events',
        options: Options(headers: {'Authorization': 'Bearer $ticket'}),
      );
      final raw = response.data ?? const [];
      if (!mounted) return;
      setState(() {
        _notifications = [
          for (final item in raw)
            if (item is Map) Map<String, dynamic>.from(item),
        ];
        _notificationsError = null;
      });
    } catch (_) {
      if (mounted) setState(() => _notificationsError = 'Les notifications ne sont pas accessibles.');
    } finally {
      if (mounted) setState(() => _notificationsLoading = false);
    }
  }

  Future<void> _copy(String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (mounted) say('Code copié.');
  }

  String _failureTextForStatus(vpn.ConnectionStatus status) {
    if (status is vpn.Disconnected && status.connectionFailure != null) {
      return _failureTextForFailure(status.connectionFailure!);
    }
    return 'Connexion impossible. Vérifie ta connexion puis réessaie.';
  }

  String _failureTextForFailure(ConnectionFailure failure) {
    if (failure is MissingVpnPermission) return 'Autorisation VPN refusée. Autorise Zéphyr puis réessaie.';
    if (failure is ServiceLost) return 'Le service VPN a été interrompu. Réessaie.';
    if (failure is InvalidConfig) return 'La configuration VPN est invalide. Vérifie ton forfait.';
    if (failure is UnexpectedConnectionFailure) return 'Une erreur technique a interrompu la connexion.';
    return 'Connexion impossible. Vérifie ta connexion puis réessaie.';
  }

  String _statusLabel(zephyr.PlanStatus status) => switch (status) {
    zephyr.PlanStatus.active => 'actif',
    zephyr.PlanStatus.available => 'disponible',
    zephyr.PlanStatus.selected => 'sélectionné',
    zephyr.PlanStatus.expired => 'expiré',
    zephyr.PlanStatus.quotaExhausted => 'quota épuisé',
    zephyr.PlanStatus.suspended => 'suspendu',
    zephyr.PlanStatus.revoked => 'révoqué',
  };

  void _selectTab(HomeTab tab) {
    switch (tab) {
      case HomeTab.home:
        _refreshPlan();
      case HomeTab.journal:
        context.push('/journal');
      case HomeTab.profiles:
        context.push('/profiles');
    }
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Ouvrir le menu',
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.menu_rounded),
          ),
          const Expanded(
            child: Center(
              child: Text(
                'Zéphyr',
                style: TextStyle(fontFamily: 'Sora', fontSize: 21, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          _notificationButton(),
        ],
      ),
    );
  }

  Widget _notificationButton() {
    final count = _notifications.length;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: _notificationsLoading ? null : _showNotifications,
          icon: const Icon(Icons.notifications_outlined),
        ),
        if (count > 0)
          Positioned(
            right: 6,
            top: 4,
            child: Container(
              constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              decoration: BoxDecoration(color: ZColors.error, borderRadius: BorderRadius.circular(10)),
              child: Text(
                count > 99 ? '99+' : '$count',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: ZColors.text),
              ),
            ),
          ),
      ],
    );
  }

  void _showNotifications() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: ZColors.bg1,
      builder: (context) => SizedBox(
        height: math.min(440, MediaQuery.sizeOf(context).height * 0.62),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(
                  'Notifications',
                  style: TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700, color: ZColors.text),
                ),
              ),
              if (_notificationsLoading) const LinearProgressIndicator(),
              if (_notificationsError != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Text(_notificationsError!, style: const TextStyle(color: ZColors.warning)),
                ),
              Expanded(
                child: _notifications.isEmpty
                    ? const Center(
                        child: Text(
                          'Aucune notification pour le moment.',
                          style: TextStyle(color: ZColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _notifications.length,
                        separatorBuilder: (_, _) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final event = _notifications[index];
                          final title = event['title']?.toString() ?? 'Événement';
                          final message = event['message']?.toString() ?? '';
                          final createdAt = event['createdAt']?.toString() ?? '';
                          return ListTile(
                            leading: const Icon(Icons.notifications_active_outlined, color: ZColors.accent2),
                            title: Text(title),
                            subtitle: Text(message.isEmpty ? createdAt : '$message\n$createdAt'),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileStrip(zephyr.PlanSnapshot? plan, String remaining, String expiryText) {
    if (plan == null) {
      return ZGlassCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.card_membership_outlined, color: ZColors.accent2),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Aucun forfait actif. Saisis ta clé pour l’activer.',
                style: TextStyle(color: ZColors.textSecondary),
              ),
            ),
            TextButton(onPressed: () => showActivationKeyDialog(context, ref), child: const Text('Saisir une clé')),
          ],
        ),
      );
    }
    return ZGlassCard(
      padding: const EdgeInsets.all(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => context.push('/profiles'),
        child: Row(
          children: [
            const Icon(Icons.verified_rounded, color: ZColors.success),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.planName,
                    style: const TextStyle(
                      fontFamily: 'Sora',
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: ZColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text('$remaining · $expiryText', style: const TextStyle(fontSize: 12, color: ZColors.textSecondary)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: ZColors.textSecondary),
          ],
        ),
      ),
    );
  }

  Widget _cardsGrid(List<Widget> cards) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 360;
        if (narrow) {
          return Column(
            children: [for (final card in cards) Padding(padding: const EdgeInsets.only(bottom: 12), child: card)],
          );
        }
        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.12,
          children: cards,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(connectionNotifierProvider);
    final status = state.asData?.value;
    final profile = ref.watch(activeProfileProvider).asData?.value;
    final session = ref.watch(zephyrSessionProvider).asData?.value;
    final plan = _activePlan(session?.licenseSession);
    final connected = status is vpn.Connected;
    final connecting = status is vpn.Connecting || status is vpn.Waiting || status is vpn.HotReloading;
    final disconnecting = status is vpn.Disconnecting;
    final failed =
        state.hasError ||
        status is vpn.NoAvailableProxies ||
        (status is vpn.Disconnected && status.connectionFailure != null);
    final zStatus = failed
        ? zephyr.ConnectionStatus.error
        : connected
        ? zephyr.ConnectionStatus.connected
        : connecting
        ? zephyr.ConnectionStatus.connecting
        : disconnecting
        ? zephyr.ConnectionStatus.disconnecting
        : zephyr.ConnectionStatus.disconnected;

    ref.listen(connectionNotifierProvider, (previous, next) {
      final wasConnected = previous?.value is vpn.Connected;
      final isConnected = next.value is vpn.Connected;
      if (!wasConnected && isConnected) _connectedAt = DateTime.now();
      if (wasConnected && !isConnected) {
        _connectedAt = null;
      }
    });
    if (connected && _connectedAt == null) _connectedAt = DateTime.now();
    if (!connected && !connecting && !disconnecting) _connectedAt = null;

    final autoKey = plan == null ? null : '${plan.subscriptionKey}:${plan.status.name}';
    if (connected && plan != null && plan.status != zephyr.PlanStatus.active && _autoDisconnectKey != autoKey) {
      _autoDisconnectKey = autoKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(connectionNotifierProvider.notifier).abortConnection();
        say('Connexion coupée : forfait ${_statusLabel(plan.status)}.');
      });
    }

    final planName = plan?.planName ?? profile?.name ?? 'Aucun forfait';
    final networkName = plan?.networkName ?? '—';
    final quotaTotal = plan?.quotaTotalBytes;
    final quotaUsed = plan?.quotaUsedBytes ?? 0;
    final remaining = quotaTotal == null ? 'Illimité' : formatBytes(math.max(0, quotaTotal - quotaUsed));
    final progress = quotaTotal == null || quotaTotal <= 0 ? 0.0 : (quotaUsed / quotaTotal).clamp(0.0, 1.0);
    final expiry = plan?.expiresAt;
    final expiryText = expiry == null ? 'Sans expiration' : formatExpiry(expiry);
    final duration = connected && _connectedAt != null ? DateTime.now().difference(_connectedAt!) : Duration.zero;
    final durationText =
        '${duration.inHours.toString().padLeft(2, '0')}:${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}';
    final stats = connected ? ref.watch(statsNotifierProvider).asData?.value : null;
    final size = math.min(220.0, MediaQuery.sizeOf(context).width * .62);
    final liveThroughput = stats == null
        ? null
        : '↓ ${octets(stats.downlink.toInt())}/s · ↑ ${octets(stats.uplink.toInt())}/s';
    final serviceLabel = failed
        ? 'Service injoignable'
        : (connecting || disconnecting)
        ? 'Service perturbé'
        : 'Service stable';
    final failureText = status == null
        ? 'Connexion impossible. Vérifie ta connexion puis réessaie.'
        : _failureTextForStatus(status);

    return Scaffold(
      backgroundColor: Colors.transparent,
      drawer: _drawer(),
      body: ZGradientBackground(
        child: SafeArea(
          child: Column(
            children: [
              _header(),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _refreshAll,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 140),
                    children: [
                      _profileStrip(plan, remaining, expiryText),
                      const SizedBox(height: 16),
                      Center(
                        child: ZConnectionButton(
                          status: zStatus,
                          style: _style,
                          liveThroughput: _style == ConnectionStyle.flamme ? liveThroughput : null,
                          size: size,
                          connectedDuration: duration,
                          text: connected
                              ? 'Se déconnecter'
                              : connecting
                              ? 'Connexion en cours'
                              : 'Se connecter',
                          subtext: connected
                              ? durationText
                              : failed
                              ? '$failureText\nTouche pour réessayer.'
                              : disconnecting
                              ? 'Déconnexion…'
                              : connecting
                              ? 'Connexion…'
                              : 'Touche pour te connecter',
                          onPressed: () {
                            final hasActivePlan = plan != null && plan.status == zephyr.PlanStatus.active;
                            if (!hasActivePlan) {
                              showActivationKeyDialog(context, ref);
                              return;
                            }
                            ref.read(connectionNotifierProvider.notifier).toggleConnection();
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('Style', style: TextStyle(fontSize: 12, color: ZColors.textSecondary)),
                          const SizedBox(width: 8),
                          ConnectionStyleToggle(value: _style, onChanged: (value) => setState(() => _style = value)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ZStatusChip(
                              label: connected
                                  ? 'Tunnel actif'
                                  : connecting
                                  ? 'Connexion en cours'
                                  : 'Tunnel inactif',
                              active: connected,
                            ),
                            const SizedBox(width: 8),
                            ZStatusChip(label: serviceLabel, active: !failed),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: FutureBuilder<String>(
                          future: code,
                          builder: (context, snapshot) => ActionChip(
                            avatar: const Icon(Icons.copy_rounded, size: 16),
                            label: Text(snapshot.data ?? 'ZP-······'),
                            onPressed: snapshot.data == null ? null : () => _copy(snapshot.data!),
                          ),
                        ),
                      ),
                      if (state.hasError) ...[
                        const SizedBox(height: 12),
                        const ZGlassCard(
                          child: Text(
                            'Le service VPN n’a pas répondu. Vérifie ton réseau puis réessaie.',
                            style: TextStyle(color: ZColors.warning),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      _cardsGrid([
                        HomeQuotaCard(
                          planName: planName,
                          remainingText: quotaTotal == null ? 'Illimité' : remaining,
                          usedText: quotaTotal == null ? '' : '${formatBytes(quotaUsed)} utilisés',
                          progress: progress,
                          expiryText: expiryText,
                          vendorName: plan?.vendorName,
                          deviceCode: plan?.deviceCode,
                          unlimited: quotaTotal == null,
                        ),
                        HomeTempsRestantCard(
                          remainingText: expiry == null ? 'Illimité' : formatRemaining(expiry),
                          expiryText: expiryText,
                          warning:
                              expiry != null &&
                              expiry.isAfter(DateTime.now()) &&
                              expiry.difference(DateTime.now()) < const Duration(days: 3),
                          error: expiry != null && expiry.isBefore(DateTime.now()),
                        ),
                        HomeReseauCard(networkName: networkName, subtitle: 'Réseau attribué'),
                        HomeAppareilsCard(
                          deviceCode: plan?.deviceCode,
                          vendorName: plan?.vendorName,
                          deviceCount: plan?.deviceCode != null ? 1 : 0,
                        ),
                      ]),
                      if (stats != null) ...[
                        const SizedBox(height: 8),
                        const Section(title: 'TRAFIC EN DIRECT', children: []),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                          child: ZGlassCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('↓ Réception', style: TextStyle(color: ZColors.textSecondary)),
                                      Text('${octets(stats.downlink.toInt())}/s', style: big),
                                      Text(
                                        'Reçu ${octets(stats.downlinkTotal.toInt())}',
                                        style: const TextStyle(color: ZColors.textSecondary, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                                const VerticalDivider(width: 24),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('↑ Envoi', style: TextStyle(color: ZColors.textSecondary)),
                                      Text('${octets(stats.uplink.toInt())}/s', style: big),
                                      Text(
                                        'Envoyé ${octets(stats.uplinkTotal.toInt())}',
                                        style: const TextStyle(color: ZColors.textSecondary, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      navTile(
                        Icons.receipt_long_rounded,
                        'Voir le journal de connexion',
                        () => context.push('/journal'),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
              HomeBottomNav(selected: HomeTab.home, onSelect: _selectTab),
            ],
          ),
        ),
      ),
    );
  }

  Drawer _drawer() {
    return Drawer(
      width: 310,
      backgroundColor: ZColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(30))),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: ZColors.accent.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.air, color: ZColors.accent, size: 28),
                ),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Zéphyr',
                      style: TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700),
                    ),
                    Text('Espace personnel', style: TextStyle(color: ZColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            _drawerTile(Icons.home_rounded, 'Accueil', '/home'),
            _drawerTile(Icons.receipt_long_rounded, 'Journal', '/journal'),
            _drawerTile(Icons.person_rounded, 'Profils', '/profiles'),
            const SizedBox(height: 12),
            _drawerTile(Icons.settings_rounded, 'Paramètres', '/settings'),
            _drawerTile(Icons.support_agent_rounded, 'Aide et diagnostic', '/support'),
            _drawerTile(Icons.account_circle_rounded, 'Mon compte', '/account'),
          ],
        ),
      ),
    );
  }

  Widget _drawerTile(IconData icon, String label, String route) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).pop();
          context.go(route);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(
            children: [
              Icon(icon, color: ZColors.accent, size: 21),
              const SizedBox(width: 14),
              Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded, color: ZColors.textSecondary, size: 19),
            ],
          ),
        ),
      ),
    ),
  );
}
