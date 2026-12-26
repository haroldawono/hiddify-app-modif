import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_logo_mark.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// À propos de Zéphyr : présentation du service, de l'activation et accès
/// direct au support. Aucun numéro de version n'est inventé : l'écran ne
/// prétend pas connaître la version du build.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationsProvider);
    final a = t.pages.about;
    return SupportScaffold(
      title: a.title,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 20),
          child: Column(
            children: [
              Center(child: ZLogoMark(size: ZephyrResponsive.badgeSize(context, desired: 96, min: 72))),
              const SizedBox(height: 16),
              Text(
                'Zéphyr',
                style: Theme.of(
                  context,
                ).textTheme.displayMedium?.copyWith(color: ZColors.text, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 6),
              Text(
                a.tagline,
                textAlign: TextAlign.center,
                style: const TextStyle(color: muted, fontSize: 15),
              ),
            ],
          ),
        ),
        ZGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(a.description, style: const TextStyle(color: ZColors.text, fontSize: 15, height: 1.5)),
              const SizedBox(height: 14),
              Text(a.createdBy, style: const TextStyle(color: muted, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ZGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                a.supportTitle,
                style: const TextStyle(color: ZColors.text, fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(a.supportMessage, style: const TextStyle(color: muted, fontSize: 14, height: 1.45)),
              const SizedBox(height: 16),
              ZPrimaryButton(label: a.openSupport, onPressed: () => context.push('/support')),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Section(
          title: 'Informations légales',
          children: [
            navTile(Icons.description_outlined, 'Conditions d’utilisation', () => context.push('/about/terms')),
            navTile(Icons.privacy_tip_outlined, 'Politique de confidentialité', () => context.push('/about/privacy')),
          ],
        ),
      ],
    );
  }
}
