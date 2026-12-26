import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_translations.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Paramètres Zéphyr : accès directs vers les écrans réels (compte, support,
/// partage, à propos). Aucune option n'est présentée comme fonctionnelle
/// tant qu'elle n'est pas branchée.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(translationsProvider);
    final s = t.pages.settings;
    return SupportScaffold(
      title: s.title,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
          child: Text(s.intro, style: const TextStyle(color: muted, fontSize: 15)),
        ),
        Section(
          title: s.accountTitle,
          children: [navTile(Icons.person_rounded, s.accountSubtitle, () => context.push('/account'))],
        ),
        Section(
          title: s.supportTitle,
          children: [navTile(Icons.support_agent_rounded, s.supportSubtitle, () => context.push('/support'))],
        ),
        Section(
          title: s.sharingTitle,
          children: [navTile(Icons.wifi_tethering_rounded, s.sharingSubtitle, () => context.push('/sharing'))],
        ),
        Section(
          title: s.aboutTitle,
          children: [navTile(Icons.info_rounded, s.aboutSubtitle, () => context.push('/about'))],
        ),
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
