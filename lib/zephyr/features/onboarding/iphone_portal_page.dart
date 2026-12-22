import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class IphonePortalPage extends StatelessWidget {
  const IphonePortalPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: ZGradientBackground(child: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
      IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back), alignment: Alignment.centerLeft),
      const SizedBox(height: 26), const Center(child: ZLogoMark(size: 82)), const SizedBox(height: 18),
      Text('Espace iPhone Zéphyr', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontFamily: 'Sora', fontWeight: FontWeight.w700)),
      const SizedBox(height: 10), const Text('Les utilisateurs iPhone accèdent à leur espace dédié depuis le portail Zéphyr. Les revendeurs et administrateurs peuvent également y retrouver les fonctions autorisées par leur compte.', textAlign: TextAlign.center),
      const SizedBox(height: 24),
      ZGlassCard(padding: const EdgeInsets.all(18), child: Column(children: [
        Text(ZephyrConfig.iphonePortalUrl, style: TextStyle(color: Theme.of(context).colorScheme.secondary)), const SizedBox(height: 12),
        Column(children: [ElevatedButton.icon(onPressed: () async { final uri = Uri.parse(ZephyrConfig.iphonePortalUrl); await launchUrl(uri, mode: LaunchMode.externalApplication); }, icon: const Icon(Icons.open_in_browser), label: const Text('Ouvrir le portail iPhone')), const SizedBox(height: 8), TextButton.icon(onPressed: () => Clipboard.setData(const ClipboardData(text: ZephyrConfig.iphonePortalUrl)), icon: const Icon(Icons.copy), label: const Text('Copier le lien du portail'))]),
      ])),
    ]))),
  );
}
