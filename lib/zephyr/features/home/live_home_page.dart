import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hiddify/zephyr/core/format.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart' as zephyr;
import 'package:hiddify/zephyr/features/home/widgets/home_bottom_bar.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_donnees_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_formule_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_reseau_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/home_temps_restant_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_connection_button.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_status_chip.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

String octets(int n) {
  const units = ['o', 'Ko', 'Mo', 'Go', 'To'];
  var v = n.toDouble();
  var i = 0;
  while (v >= 1024 && i < 4) { v /= 1024; i++; }
  return '${v.toStringAsFixed(i < 2 ? 0 : 1).replaceAll('.', ',')} ${units[i]}';
}

const big = TextStyle(fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700);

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
  int _disconnectCount = 0;

  @override
  void initState() {
    super.initState();
    code = ref.read(deviceActivationServiceProvider.future).then((service) => service.deviceCode());
    _clock = Timer.periodic(const Duration(seconds: 1), (_) { if (mounted) setState(() {}); });
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshPlan());
    _lifecycleListener = AppLifecycleListener(onResume: _refreshPlan);
  }

  @override
  void dispose() { _clock?.cancel(); _refreshTimer?.cancel(); _lifecycleListener.dispose(); super.dispose(); }

  void say(String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  Future<void> _refreshPlan() async {
    try {
      final service = await ref.read(licenseServiceProvider.future);
      final updated = await service.refresh();
      if (updated != null) await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: updated);
    } catch (_) {
      // En cas de réseau indisponible, le dernier état connu reste affiché.
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(connectionNotifierProvider);
    final status = state.asData?.value;
    final profile = ref.watch(activeProfileProvider).asData?.value;
    final session = ref.watch(zephyrSessionProvider).asData?.value;
    final license = session?.licenseSession;
    final remotePlan = license?.plans.where((p) => p.subscriptionKey == license.activeKey).firstOrNull;
    final connected = status is vpn.Connected;
    final connecting = status is vpn.Connecting || status is vpn.Waiting || status is vpn.HotReloading;
    final disconnecting = status is vpn.Disconnecting;
    final failed = state.hasError || status is vpn.NoAvailableProxies || (status is vpn.Disconnected && status.connectionFailure != null);
    final zStatus = failed ? zephyr.ConnectionStatus.error : connected ? zephyr.ConnectionStatus.connected : connecting ? zephyr.ConnectionStatus.connecting : disconnecting ? zephyr.ConnectionStatus.disconnecting : zephyr.ConnectionStatus.disconnected;

    ref.listen(connectionNotifierProvider, (previous, next) {
      final wasConnected = previous?.value is vpn.Connected;
      final isConnected = next.value is vpn.Connected;
      if (!wasConnected && isConnected) _connectedAt = DateTime.now();
      if (wasConnected && !isConnected) {
        _connectedAt = null;
        if (next.value is vpn.Disconnected && (next.value! as vpn.Disconnected).connectionFailure != null) _disconnectCount++;
      }
    });
    if (connected && _connectedAt == null) _connectedAt = DateTime.now();
    if (!connected && !connecting && !disconnecting) _connectedAt = null;

    final planName = remotePlan?.planName ?? profile?.name ?? 'Aucun forfait';
    final networkName = remotePlan?.networkName ?? '—';
    final quotaTotal = remotePlan?.quotaTotalBytes;
    final quotaUsed = remotePlan?.quotaUsedBytes ?? 0;
    final remaining = quotaTotal == null ? 'Illimité' : formatBytes(math.max(0, quotaTotal - quotaUsed));
    final progress = quotaTotal == null || quotaTotal <= 0 ? 0.0 : (quotaUsed / quotaTotal).clamp(0.0, 1.0);
    final expiry = remotePlan?.expiresAt;
    final active = remotePlan?.status == zephyr.PlanStatus.active || (remotePlan == null && profile != null);
    final duration = connected && _connectedAt != null ? DateTime.now().difference(_connectedAt!) : Duration.zero;
    final durationText = '${duration.inHours.toString().padLeft(2, '0')}:${duration.inMinutes.remainder(60).toString().padLeft(2, '0')}:${duration.inSeconds.remainder(60).toString().padLeft(2, '0')}';
    final stats = connected ? ref.watch(statsNotifierProvider).asData?.value : null;
    final size = math.min(220.0, MediaQuery.sizeOf(context).width * .62);

    return SupportScaffold(showBar: false, title: 'Zéphyr', children: [
      Row(children: [
        Builder(builder: (context) => IconButton(tooltip: 'Ouvrir le menu', onPressed: () => Scaffold.of(context).openDrawer(), icon: const Icon(Icons.menu_rounded))),
        const ZLogoMark(size: 34),
        const SizedBox(width: 10),
        const Expanded(child: Text('Zéphyr', style: TextStyle(fontFamily: 'Sora', fontSize: 21, fontWeight: FontWeight.w700))),
        IconButton(tooltip: 'Actualiser le forfait', onPressed: _refreshPlan, icon: const Icon(Icons.refresh_rounded)),
        IconButton(tooltip: 'Journal de connexion', onPressed: () => context.push('/journal'), icon: const Icon(Icons.receipt_long_rounded)),
        IconButton(tooltip: 'Paramètres', onPressed: () => context.push('/settings'), icon: const Icon(Icons.tune_rounded)),
      ]),
      const SizedBox(height: 4),
      Center(child: FutureBuilder<String>(future: code, builder: (context, snapshot) => ActionChip(
        avatar: const Icon(Icons.copy_rounded, size: 16), label: Text(snapshot.data ?? 'ZP-······'),
        onPressed: snapshot.data == null ? null : () async { await Clipboard.setData(ClipboardData(text: snapshot.data!)); if (mounted) say('Code copié'); },
      ))),
      const SizedBox(height: 18),
      Center(child: ZConnectionButton(
        status: zStatus, size: size,
        connectedDuration: duration,
        text: connected ? 'Se déconnecter' : connecting ? 'Connexion en cours' : 'Se connecter',
        subtext: connected ? durationText : failed ? 'Échec de connexion · Réessayer' : disconnecting ? 'Déconnexion…' : connecting ? 'Connexion…' : 'Touche pour te connecter',
        onPressed: () {
          if (profile == null) { say('Ton forfait est en cours de synchronisation. Réessaie dans un instant.'); return; }
          ref.read(connectionNotifierProvider.notifier).toggleConnection();
        },
      )),
      const SizedBox(height: 14),
      Center(child: ZStatusChip(label: connected ? 'Tunnel actif' : connecting ? 'Connexion en cours' : 'Tunnel inactif', active: connected)),
      if (state.hasError) ...[
        const SizedBox(height: 12),
        const ZGlassCard(child: Text('Le service VPN n’a pas répondu. Vérifie ton réseau puis réessaie.', style: TextStyle(color: ZColors.warning))),
      ],
      const SizedBox(height: 20),
      LayoutBuilder(builder: (context, constraints) {
        final narrow = constraints.maxWidth < 360;
        final cards = <Widget>[
          HomeFormuleCard(planName: planName, statusLabel: active ? 'Forfait actif' : 'En attente', isActive: active),
          HomeReseauCard(networkName: networkName, subtitle: 'Réseau attribué'),
          HomeDonneesCard(remainingText: remaining, totalText: quotaTotal == null ? '' : 'sur ${formatBytes(quotaTotal)}', progress: progress, isUnlimited: quotaTotal == null),
          HomeTempsRestantCard(remainingText: formatRemaining(expiry), expiryText: formatExpiry(expiry), warning: expiry != null && expiry.isAfter(DateTime.now()) && expiry.difference(DateTime.now()) < const Duration(days: 3), error: expiry != null && expiry.isBefore(DateTime.now())),
        ];
        return narrow ? Column(children: [for (final card in cards) Padding(padding: const EdgeInsets.only(bottom: 12), child: card)]) : GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.15, children: cards);
      }),
      if (stats != null) ...[
        const SizedBox(height: 8),
        Section(title: 'TRAFIC EN DIRECT', children: [Padding(padding: const EdgeInsets.all(14), child: Row(children: [
          Expanded(child: Column(children: [const Text('↓ Réception', style: TextStyle(color: ZColors.textSecondary)), Text('${octets(stats.downlink.toInt())}/s', style: big), Text('Reçu ${octets(stats.downlinkTotal.toInt())}', style: const TextStyle(color: ZColors.textSecondary, fontSize: 12))])),
          Expanded(child: Column(children: [const Text('↑ Envoi', style: TextStyle(color: ZColors.textSecondary)), Text('${octets(stats.uplink.toInt())}/s', style: big), Text('Envoyé ${octets(stats.uplinkTotal.toInt())}', style: const TextStyle(color: ZColors.textSecondary, fontSize: 12))])),
        ]))]),
      ],
      const SizedBox(height: 8),
      navTile(Icons.receipt_long_rounded, 'Voir le journal de connexion', () => context.push('/journal')),
      HomeBottomBar(count: _disconnectCount, onInfoPressed: () => showModalBottomSheet<void>(context: context, backgroundColor: ZColors.bg1, builder: (context) => const SafeArea(child: Padding(padding: EdgeInsets.all(22), child: Text('Ce compteur augmente lorsqu’une connexion active s’interrompt sans demande de déconnexion de ta part.', style: TextStyle(color: ZColors.text))))))
    ]);
  }
}
