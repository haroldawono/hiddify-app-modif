import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  Widget navTile(IconData icon, String label, VoidCallback onTap) => ListTile(
    leading: Icon(icon, color: ZColors.textSecondary),
    title: Text(label, style: const TextStyle(color: ZColors.text)),
    trailing: const Icon(Icons.chevron_right, color: ZColors.textSecondary),
    onTap: onTap,
  );

  Future<void> _open(BuildContext context, String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir ce lien.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: ZGradientBackground(child: SafeArea(child: FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final version = snapshot.data == null ? 'Version en cours de lecture…' : 'Version ${snapshot.data!.version} (${snapshot.data!.buildNumber})';
        return ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 28), const Center(child: ZLogoMark(size: 96)), const SizedBox(height: 18),
          const Text('Zéphyr', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Sora', fontSize: 26, fontWeight: FontWeight.w700, color: ZColors.text)),
          const SizedBox(height: 8), Text(version, textAlign: TextAlign.center, style: const TextStyle(color: ZColors.textSecondary)),
          const SizedBox(height: 12), const Text('Créé par Spectre.', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary)),
          const SizedBox(height: 24),
          const ZGlassCard(child: Text('Zéphyr s’appuie sur des logiciels libres, notamment Hiddify et sing-box. Ce logiciel est distribué sous licence GNU GPL v3.0.', textAlign: TextAlign.center, style: TextStyle(height: 1.5))),
          const SizedBox(height: 18),
          navTile(Icons.description_outlined, 'Conditions d’utilisation', () => context.push('/legal/terms')),
          navTile(Icons.privacy_tip_outlined, 'Politique de confidentialité', () => context.push('/legal/privacy')),
          navTile(Icons.menu_book_outlined, 'Licences open source', () => showLicensePage(context: context, applicationName: 'Zéphyr', applicationVersion: snapshot.data?.version ?? '')) ,
          if (ZephyrConfig.sourceCodeUrl.isNotEmpty) navTile(Icons.code_rounded, 'Code source Zéphyr', () => _open(context, ZephyrConfig.sourceCodeUrl)),
          navTile(Icons.open_in_new_rounded, 'Projet Hiddify', () => _open(context, ZephyrConfig.hiddifyRepoUrl)),
          if (kDebugMode) const Padding(padding: EdgeInsets.only(top: 18), child: Text('Build de développement', textAlign: TextAlign.center, style: TextStyle(color: ZColors.textSecondary, fontSize: 11))),
        ]);
      },
    ))),
  );
}
