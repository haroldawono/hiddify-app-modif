import 'dart:io';
import 'package:flutter/services.dart';
import 'package:hiddify/features/settings/data/config_option_repository.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

class SharingPage extends ConsumerStatefulWidget {
  const SharingPage({super.key});
  @override
  ConsumerState<SharingPage> createState() => _SharingPageState();
}

class _SharingPageState extends ConsumerState<SharingPage> {
  late Future<List<String>> addresses = find();

  Future<List<String>> find() async => [
    for (final i in await NetworkInterface.list(type: InternetAddressType.IPv4))
      if (RegExp('wlan|ap|swlan').hasMatch(i.name)) ...i.addresses.map((a) => a.address),
  ];

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(ConfigOptions.allowConnectionFromLan);
    final port = ref.watch(ConfigOptions.mixedPort);
    return SupportScaffold(
      title: 'Partage de connexion',
      children: [
        Section(
          children: [
            SwitchListTile(
              value: active,
              title: const Text('Autoriser le partage'),
              subtitle: const Text(
                'Reconnecte-toi pour appliquer. Sans mot de passe : garde ton point d’accès protégé.',
              ),
              onChanged: (v) async {
                await ref.read(ConfigOptions.allowConnectionFromLan.notifier).update(v);
                setState(() => addresses = find());
              },
            ),
          ],
        ),
        const Section(
          title: 'Comment faire',
          children: [
            ListTile(title: Text('1. Connecte Zéphyr sur ce téléphone.')),
            ListTile(title: Text('2. Active le point d’accès dans Android.')),
            ListTile(title: Text('3. Sur l’autre appareil, règle le proxy ci-dessous.')),
          ],
        ),
        if (active)
          FutureBuilder<List<String>>(
            future: addresses,
            builder: (context, snapshot) {
              final list = snapshot.data ?? [];
              if (list.isEmpty) {
                return OutlinedButton(
                  onPressed: () => setState(() => addresses = find()),
                  child: const Text('Point d’accès non détecté : réessayer'),
                );
              }
              final proxy = '${list.first}:$port';
              return Section(
                title: 'Proxy',
                children: [
                  ListTile(
                    title: Text(proxy, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: const Icon(Icons.copy),
                    onTap: () => Clipboard.setData(ClipboardData(text: proxy)),
                  ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.6),
                        child: QrImageView(data: 'http://$proxy', size: 180, backgroundColor: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
      ],
    );
  }
}
