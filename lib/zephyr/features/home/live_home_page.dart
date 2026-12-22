import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/features/connection/model/connection_status.dart';
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/features/profile/model/profile_entity.dart';
import 'package:hiddify/features/profile/notifier/active_profile_notifier.dart';
import 'package:hiddify/features/stats/notifier/stats_notifier.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

String octets(int n) {
  const units = ['o', 'Ko', 'Mo', 'Go', 'To'];
  var v = n.toDouble(), i = 0;
  while (v >= 1024 && i < 4) {
    v /= 1024;
    i++;
  }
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

  @override
  void initState() {
    super.initState();
    code = ref.read(deviceActivationServiceProvider.future).then((service) => service.deviceCode());
  }

  void say(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(connectionNotifierProvider);
    final status = state.asData?.value;
    final profile = ref.watch(activeProfileProvider).asData?.value;
    final session = ref.watch(zephyrSessionProvider).asData?.value;
    final license = session?.licenseSession;
    final hasPlan = profile != null || (license?.plans.isNotEmpty ?? false);
    final connected = status is Connected;
    final busy = status is Connecting || status is Disconnecting || status is Waiting || status is HotReloading;
    final failed =
        state.hasError || status is NoAvailableProxies || (status is Disconnected && status.connectionFailure != null);
    final color = failed
        ? const Color(0xFFFF7A7A)
        : connected
        ? const Color(0xFF2ECC71)
        : const Color(0xFF3EA6FF);
    final label = !hasPlan
        ? 'En attente de ton forfait'
        : failed
        ? 'Échec. Touche pour réessayer'
        : busy
        ? 'Patiente…'
        : connected
        ? 'CONNECTÉ'
        : 'Touche pour te connecter';
    final size = math.min(172.0, MediaQuery.sizeOf(context).width * .46);
    final info = connected ? ref.watch(statsNotifierProvider).asData?.value : null;

    Widget traffic(String title, int rate, int total) => Expanded(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: muted)),
            FittedBox(child: Text('${octets(rate)}/s', style: big)),
            Text(octets(total), style: const TextStyle(color: muted, fontSize: 12)),
          ],
        ),
      ),
    );

    return SupportScaffold(
      showBar: false,
      title: 'Zéphyr',
      children: [
        Row(
          children: [
            const ZLogoMark(size: 32),
            const SizedBox(width: 10),
            const Expanded(child: Text('Zéphyr', style: big)),
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.menu_rounded),
                tooltip: 'Ouvrir le menu',
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Center(
          child: FutureBuilder<String>(
            future: code,
            builder: (context, s) => ActionChip(
              avatar: const Icon(Icons.copy, size: 16),
              label: Text(s.data ?? 'ZP-······'),
              onPressed: () async {
                if (s.data == null) return;
                await Clipboard.setData(ClipboardData(text: s.data!));
                if (mounted) say('Code copié');
              },
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Semantics(
            button: true,
            label: connected ? 'Se déconnecter' : 'Se connecter',
            child: InkResponse(
              radius: size / 2,
              onTap: profile == null ? null : () => ref.read(connectionNotifierProvider.notifier).toggleConnection(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF10121C),
                  border: Border.all(color: profile == null ? muted : color, width: 3),
                ),
                child: busy
                    ? Padding(
                        padding: EdgeInsets.all(size * .3),
                        child: CircularProgressIndicator(color: color),
                      )
                    : Icon(Icons.power_settings_new, size: size * .34, color: profile == null ? muted : color),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        Section(
          children: [
            Row(
              children: [
                traffic('↓ Réception', info?.downlink.toInt() ?? 0, info?.downlinkTotal.toInt() ?? 0),
                traffic('↑ Envoi', info?.uplink.toInt() ?? 0, info?.uplinkTotal.toInt() ?? 0),
              ],
            ),
          ],
        ),
        _Plan(profile, license),
      ],
    );
  }
}

/// Forfait lu dans l'abonnement : aucune valeur inventée.
class _Plan extends StatelessWidget {
  const _Plan(this.profile, this.license);
  final ProfileEntity? profile;
  final LicenseSession? license;

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final session = license;
    final remotePlan = session == null
        ? null
        : session.plans.where((plan) => plan.subscriptionKey == session.activeKey).firstOrNull;
    if (remotePlan != null) {
      final limited = remotePlan.quotaTotalBytes != null;
      final remaining = limited ? math.max(0, remotePlan.quotaTotalBytes! - remotePlan.quotaUsedBytes) : 0;
      final expiry = remotePlan.expiresAt;
      final left = expiry == null
          ? 'Sans limite de durée'
          : expiry.isBefore(DateTime.now())
          ? 'Expiré'
          : '${expiry.difference(DateTime.now()).inDays} j restants';
      return Section(
        title: 'MON FORFAIT',
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Text(
                  limited ? octets(remaining) : 'Illimité',
                  style: big.copyWith(fontSize: 30, color: ZColors.accent2),
                ),
                if (limited) ...[
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (remotePlan.quotaUsedBytes / remotePlan.quotaTotalBytes!).clamp(0, 1).toDouble(),
                    minHeight: 8,
                    color: ZColors.accent,
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  '${remotePlan.planName} · $left',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: muted),
                ),
                if (remotePlan.networkName.isNotEmpty)
                  Text(remotePlan.networkName, style: const TextStyle(color: muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      );
    }
    final sub = p is RemoteProfileEntity ? p.subInfo : null;
    if (p == null) {
      return const Section(
        children: [
          ListTile(
            title: Text('Aucun forfait pour l’instant'),
            subtitle: Text('Envoie ton code à ton vendeur.', style: TextStyle(color: muted)),
          ),
        ],
      );
    }
    if (sub == null)
      return Section(
        children: [ListTile(title: Text(p.name), subtitle: const Text('Forfait local en cours de synchronisation.'))],
      );
    final used = sub.upload + sub.download;
    final limited = sub.total > 0 && sub.total < 1 << 50;
    final days = sub.expire.difference(DateTime.now()).inDays;
    final left = sub.expire.isBefore(DateTime.now())
        ? 'Expiré'
        : days > 3650
        ? 'Sans limite de durée'
        : '$days j restants';
    return Section(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(limited ? octets(math.max(0, sub.total - used)) : 'Illimité', style: big.copyWith(fontSize: 30)),
              if (limited) ...[
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: (used / sub.total).clamp(0, 1).toDouble(),
                  minHeight: 8,
                  color: used >= sub.total * .95
                      ? const Color(0xFFFF7A7A)
                      : used >= sub.total * .8
                      ? const Color(0xFFFFC261)
                      : null,
                ),
              ],
              const SizedBox(height: 12),
              Text(
                '${p.name} · $left',
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
