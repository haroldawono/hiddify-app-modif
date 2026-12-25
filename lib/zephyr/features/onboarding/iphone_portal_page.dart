import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Écran « Espace iPhone », porté depuis `feature/zephyr-business-app` et
/// adapté aux contrats réels de `dev` :
/// - le lien vient de `ZephyrConfig.iphonePortalUrl`, dérivé de la base
///   API réelle (route GET /iphone du serveur) — aucune URL inventée ;
/// - le portail web demande la clé **et** le code appareil préparé par le
///   vendeur, car `/v1/iphone` l'exige (contrat serveur vérifié) ;
/// - ouvrir dans le navigateur externe et copier le lien sont explicites,
///   avec confirmation visible après copie.
class IphonePortalPage extends StatelessWidget {
  const IphonePortalPage({super.key});

  Future<void> _openPortal(BuildContext context) async {
    final uri = Uri.tryParse(ZephyrConfig.iphonePortalUrl);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir le portail iPhone sur ce téléphone. Copie le lien ci-dessus.')));
    }
  }

  Future<void> _copyPortal(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: ZephyrConfig.iphonePortalUrl));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lien du portail iPhone copié')));
  }

  @override
  Widget build(BuildContext context) {
    final portalUrl = ZephyrConfig.iphonePortalUrl;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ZGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 28),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () => context.pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Retour',
                ),
              ),
              const SizedBox(height: 10),
              const Center(child: ZLogoMark(size: 82)),
              const SizedBox(height: 18),
              Text(
                'Espace iPhone Zéphyr',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontFamily: 'Sora',
                  fontWeight: FontWeight.w700,
                  color: ZColors.text,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Tu as un iPhone ? Ouvre le portail dédié, saisis ta clé et le code appareil préparé par ton vendeur, puis ajoute le lien reçu à ton application VPN compatible.',
                textAlign: TextAlign.center,
                style: TextStyle(color: ZColors.textSecondary, height: 1.5),
              ),
              const SizedBox(height: 24),
              ZGlassCard(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Lien du portail iPhone',
                      style: TextStyle(color: ZColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    SelectableText(
                      portalUrl,
                      style: const TextStyle(color: ZColors.accent2, fontSize: 15),
                    ),
                    const SizedBox(height: 16),
                    ZPrimaryButton(
                      label: 'Ouvrir le portail iPhone',
                      onPressed: () => _openPortal(context),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () => _copyPortal(context),
                      icon: const Icon(Icons.copy_rounded, size: 18),
                      label: const Text('Copier le lien du portail'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const ZGlassCard(
                padding: EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Avant de commencer',
                      style: TextStyle(fontFamily: 'Sora', fontSize: 16, fontWeight: FontWeight.w700, color: ZColors.text),
                    ),
                    SizedBox(height: 10),
                    Text(
                      '1. Récupère ta clé complète auprès de ton vendeur.\n'
                      '2. Récupère aussi le code appareil ZP-XXXXXX préparé pour ce forfait.\n'
                      '3. Sur le portail, le lien reçu se colle dans ton application VPN iPhone.',
                      style: TextStyle(color: ZColors.textSecondary, height: 1.55),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
