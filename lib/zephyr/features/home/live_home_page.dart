import 'package:hooks_riverpod/legacy.dart';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/data/mock_account_service.dart';
import 'package:hiddify/zephyr/data/connection_controller_providers.dart';
import 'package:hiddify/zephyr/domain/zephyr_flags.dart';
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

/// État de connexion simplifié pour Zéphyr.
enum _ZConnectionStatus { disconnected, connecting, connected, disconnecting, error }

/// Provider de l'état de connexion Zéphyr.
final _zephyrConnectionStatusProvider = StateProvider<_ZConnectionStatus>((ref) => _ZConnectionStatus.disconnected);

class LiveHomePage extends ConsumerStatefulWidget {
  const LiveHomePage({super.key});
  @override
  ConsumerState<LiveHomePage> createState() => _LiveHomePageState();
}

class _LiveHomePageState extends ConsumerState<LiveHomePage> {
  final code = MockAccountService.instance.code();

  void say(String m) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final connectionStatus = ref.watch(_zephyrConnectionStatusProvider);
    final connected = connectionStatus == _ZConnectionStatus.connected;
    final busy =
        connectionStatus == _ZConnectionStatus.connecting || connectionStatus == _ZConnectionStatus.disconnecting;
    final failed = connectionStatus == _ZConnectionStatus.error;
    final color = failed
        ? const Color(0xFFFF7A7A)
        : connected
        ? const Color(0xFF2ECC71)
        : const Color(0xFF3EA6FF);
    final label = failed
        ? 'Échec. Touche pour réessayer'
        : busy
        ? 'Patiente…'
        : connected
        ? 'CONNECTÉ'
        : 'Touche pour te connecter';
    final size = math.min(172.0, MediaQuery.sizeOf(context).width * .46);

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
            PopupMenuButton<String>(
              icon: const Icon(Icons.menu),
              tooltip: 'Menu',
              onSelected: (route) => context.push(route),
              itemBuilder: (_) => const [
                PopupMenuItem(value: '/account', child: Text('Mon compte')),
                PopupMenuItem(value: '/sharing', child: Text('Partage de connexion')),
                PopupMenuItem(value: '/support', child: Text('Service client')),
                PopupMenuItem(value: '/settings', child: Text('Paramètres')),
              ],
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
              onTap: () => ref.read(_zephyrConnectionStatusProvider.notifier).state = connected
                  ? _ZConnectionStatus.disconnected
                  : _ZConnectionStatus.connected,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF10121C),
                  border: Border.all(color: color, width: 3),
                ),
                child: busy
                    ? Padding(
                        padding: EdgeInsets.all(size * .3),
                        child: CircularProgressIndicator(color: color),
                      )
                    : Icon(Icons.power_settings_new, size: size * .34, color: color),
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
            Row(children: [traffic('↓ Réception', 0, 0), traffic('↑ Envoi', 0, 0)]),
          ],
        ),
      ],
    );
  }
}
