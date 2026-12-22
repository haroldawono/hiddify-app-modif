import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_accent_provider.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  static const _names = <String, String>{
    'feu': 'Feu', 'emeraude': 'Émeraude', 'ocean': 'Océan',
    'violet': 'Violet', 'rose': 'Rose', 'or': 'Or',
  };

  Future<void> _open(BuildContext context, String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || !uri.hasScheme) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lien non configuré.')));
      return;
    }
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir ce lien.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(zephyrAccentProvider);
    final theme = Theme.of(context);
    return SupportScaffold(title: 'Paramètres', children: [
      const SizedBox(height: 8),
      const Text('APPARENCE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: ZColors.textSecondary)),
      const SizedBox(height: 10),
      ZGlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Couleur d’accent', style: TextStyle(fontFamily: 'Sora', fontSize: 17, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        const Text('Choisis la couleur des boutons, des anneaux et des éléments actifs.', style: TextStyle(color: ZColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 16),
        Wrap(spacing: 12, runSpacing: 12, children: [
          for (final entry in ZephyrTheme.accents.entries)
            Semantics(label: _names[entry.key], selected: selected == entry.key, button: true, child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => ref.read(zephyrAccentProvider.notifier).select(entry.key),
              child: Container(width: 42, height: 42, decoration: BoxDecoration(shape: BoxShape.circle, color: entry.value, border: Border.all(color: selected == entry.key ? Colors.white : Colors.white24, width: selected == entry.key ? 3.0 : 1.0)), child: selected == entry.key ? const Icon(Icons.check, color: Colors.white, size: 20) : null),
            )),
        ]),
        const SizedBox(height: 8),
        Text('Sélection : ${_names[selected] ?? 'Océan'}', style: TextStyle(color: theme.colorScheme.secondary, fontWeight: FontWeight.w600)),
      ])),
      const SizedBox(height: 22),
      const Text('CONNEXION', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: ZColors.textSecondary)),
      const SizedBox(height: 10),
      ZGlassCard(child: Column(children: [
        navTile(Icons.receipt_long_rounded, 'Journal de connexion', () => context.push('/journal')),
        const Divider(height: 1, color: ZColors.border),
        navTile(Icons.person_outline_rounded, 'Mon compte', () => context.push('/account')),
        const Divider(height: 1, color: ZColors.border),
        navTile(Icons.support_agent_rounded, 'Service client', () => context.push('/support')),
      ])),
      const SizedBox(height: 22),
      const Text('CONTACTS ET LIENS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: ZColors.textSecondary)),
      const SizedBox(height: 10),
      ZGlassCard(child: Column(children: [
        if (ZephyrConfig.supportWhatsApp.isNotEmpty) navTile(Icons.chat_rounded, 'Contacter Zéphyr sur WhatsApp', () => _open(context, ZephyrConfig.supportWhatsAppUrl)),
        if (ZephyrConfig.supportPhone.isNotEmpty) navTile(Icons.call_rounded, 'Appeler le support', () => _open(context, 'tel:${ZephyrConfig.supportPhone}')),
        if (ZephyrConfig.whatsappGroupUrl.isNotEmpty) navTile(Icons.groups_rounded, 'Groupe WhatsApp', () => _open(context, ZephyrConfig.whatsappGroupUrl)),
        if (ZephyrConfig.telegramGroupUrl.isNotEmpty) navTile(Icons.send_rounded, 'Groupe Telegram', () => _open(context, ZephyrConfig.telegramGroupUrl)),
        if (ZephyrConfig.iphonePortalUrl.isNotEmpty) navTile(Icons.phone_iphone_rounded, 'Portail iPhone', () => _open(context, ZephyrConfig.iphonePortalUrl)),
        if (ZephyrConfig.publicWebsite.isNotEmpty) navTile(Icons.language_rounded, 'Site Zéphyr', () => _open(context, ZephyrConfig.publicWebsite)),
        if (ZephyrConfig.supportWhatsApp.isEmpty && ZephyrConfig.supportPhone.isEmpty && ZephyrConfig.whatsappGroupUrl.isEmpty && ZephyrConfig.telegramGroupUrl.isEmpty && ZephyrConfig.iphonePortalUrl.isEmpty && ZephyrConfig.publicWebsite.isEmpty)
          const Padding(padding: EdgeInsets.all(12), child: Text('Les liens de contact ne sont pas encore configurés.', style: TextStyle(color: ZColors.textSecondary))),
      ])),
      const SizedBox(height: 22),
      const Text('INFORMATIONS', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.2, color: ZColors.textSecondary)),
      const SizedBox(height: 10),
      ZGlassCard(child: Column(children: [
        navTile(Icons.info_outline_rounded, 'À propos de Zéphyr', () => context.push('/about')),
        const Divider(height: 1, color: ZColors.border),
        navTile(Icons.description_outlined, 'Conditions d’utilisation', () => context.push('/legal/terms')),
        const Divider(height: 1, color: ZColors.border),
        navTile(Icons.privacy_tip_outlined, 'Politique de confidentialité', () => context.push('/legal/privacy')),
        const Divider(height: 1, color: ZColors.border),
        navTile(Icons.privacy_tip_outlined, 'Confidentialité et licences', () => showLicensePage(context: context, applicationName: 'Zéphyr')),
      ])),
      const SizedBox(height: 24),
      Center(child: Text('Zéphyr', style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: .48), fontSize: 11))),
    ]);
  }

}
