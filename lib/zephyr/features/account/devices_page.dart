import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/format.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Écran « Mes appareils », porté depuis `feature/zephyr-business-app` et
/// adapté aux contrats réels de `dev` :
/// - le code appareil vient de `deviceCodeProvider` (même source que
///   l'activation et l'écran Compte), jamais d'un placeholder ;
/// - les forfaits viennent de la session réelle (`zephyrSessionProvider`) :
///   `PlanSnapshot` n'a ni `deviceCode` ni `vendorName` sur dev, ces champs
///   business ne sont donc pas affichés comme s'ils existaient ;
/// - le changement de téléphone reste une demande au vendeur : aucune
///   route serveur de libération n'existe, l'écran le dit clairement et
///   propose le contact WhatsApp officiel quand il est configuré.
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceCode = ref.watch(deviceCodeProvider);
    final session = ref.watch(zephyrSessionProvider);

    return SupportScaffold(
      title: 'Mes appareils',
      children: [
        _ThisDeviceCard(deviceCode),
        const SizedBox(height: 20),
        _ActivePlansCard(session),
        const SizedBox(height: 20),
        const _ChangePhoneCard(),
      ],
    );
  }
}

/// Code du téléphone actuel : chargement, erreur et copie, comme sur
/// l'écran Compte (même provider, même promesse).
class _ThisDeviceCard extends StatelessWidget {
  const _ThisDeviceCard(this.deviceCode);

  final AsyncValue<String> deviceCode;

  @override
  Widget build(BuildContext context) {
    return Section(
      title: 'Cet appareil',
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: deviceCode.when(
            loading: () => const Row(
              children: [
                SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
                SizedBox(width: 12),
                Expanded(child: Text('Récupération du code…', style: TextStyle(color: muted))),
              ],
            ),
            error: (error, _) => Row(
              children: [
                const Expanded(
                  child: Text(
                    'Impossible de lire le code de cet appareil sur ce téléphone.',
                    style: TextStyle(color: Color(0xFFFF7A7A)),
                  ),
                ),
                IconButton(icon: const Icon(Icons.refresh_rounded), tooltip: 'Réessayer', onPressed: () {}),
              ],
            ),
            data: (code) => Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        code,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: ZColors.accent2,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'C’est le code de ce téléphone. Ton vendeur l’utilise pour préparer ton forfait dessus.',
                        style: TextStyle(color: muted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.copy_rounded),
                  tooltip: 'Copier le code',
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copié')));
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Forfaits actifs de la session réelle, avec quota restant et fin.
/// État vide explicite quand aucun forfait n'est actif.
class _ActivePlansCard extends StatelessWidget {
  const _ActivePlansCard(this.session);

  final AsyncValue<ZephyrSessionState> session;

  @override
  Widget build(BuildContext context) {
    return session.when(
      loading: () => const ZGlassCard(
        child: Row(
          children: [
            SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
            SizedBox(width: 14),
            Expanded(child: Text('Vérification de ta session…', style: TextStyle(color: muted))),
          ],
        ),
      ),
      error: (error, _) => const ZGlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Session illisible',
              style: TextStyle(color: Color(0xFFFF7A7A), fontSize: 16, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 6),
            Text(
              'Impossible de lire ta session sur ce téléphone. Réessaie, ou ressaisis ta clé si le problème continue.',
              style: TextStyle(color: muted, fontSize: 14),
            ),
          ],
        ),
      ),
      data: (s) {
        final plans = s.licenseSession?.plans.where((p) => p.status == PlanStatus.active).toList() ?? const <PlanSnapshot>[];
        if (plans.isEmpty) {
          return ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Aucun forfait actif sur cet appareil',
                  style: TextStyle(color: ZColors.text, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Active une clé pour associer ce téléphone à un forfait. Le code ci-dessus est celui à transmettre à ton vendeur.',
                  style: TextStyle(color: muted, fontSize: 14),
                ),
                const SizedBox(height: 14),
                OutlinedButton(
                  onPressed: () => context.go('/activation'),
                  child: const Text('Saisir ma clé d’activation'),
                ),
              ],
            ),
          );
        }
        return Section(
          title: 'Forfaits actifs',
          children: [
            for (final (index, plan) in plans.indexed) ...[
              if (index > 0) const Divider(height: 1),
              ListTile(
                contentPadding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                leading: const Icon(Icons.devices_outlined, color: ZColors.accent2),
                title: Text(plan.planName.isEmpty ? 'Forfait actif' : plan.planName),
                subtitle: Text(_planLine(plan), style: const TextStyle(color: muted, fontSize: 13)),
                trailing: const _StatusPill(label: 'Actif', ok: true),
              ),
            ],
          ],
        );
      },
    );
  }
}

String _planLine(PlanSnapshot plan) {
  final parts = <String>[];
  if (plan.networkName.isNotEmpty) parts.add(plan.networkName);
  final total = plan.quotaTotalBytes;
  if (total == null) {
    parts.add('Sans limite de Go');
  } else {
    final remaining = (total - plan.quotaUsedBytes).clamp(0, total);
    parts.add('${formatBytes(remaining)} restants sur ${formatBytes(total)}');
  }
  parts.add(plan.expiresAt == null ? 'Démarre à l’activation' : formatExpiry(plan.expiresAt));
  return parts.join(' · ');
}

/// Changer de téléphone : demande au vendeur, honnêtement présentée.
/// Aucune route de libération automatique n'existe côté serveur.
class _ChangePhoneCard extends StatelessWidget {
  const _ChangePhoneCard();

  Future<void> _askSeller(BuildContext context) async {
    final canWhatsApp = ZephyrConfig.supportWhatsApp.isNotEmpty;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Changer de téléphone'),
        content: const Text(
          'Cette opération est faite par ton vendeur. Demande-lui de libérer ton ancien téléphone depuis son espace revendeur.\n\n'
          'Une fois libéré, tu pourras saisir ta même clé sur le nouveau téléphone : la date de fin et ta consommation sont conservées.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Fermer')),
          if (canWhatsApp)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                final uri = Uri.tryParse(ZephyrConfig.supportWhatsApp);
                if (uri != null) {
                  // ignore: unawaited_futures
                  launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: const Text('Contacter le support'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ZGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Changer de téléphone',
            style: TextStyle(color: ZColors.text, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Un forfait est lié au téléphone sur lequel la clé a été activée. Pour passer sur un nouveau téléphone, ton vendeur libère l’ancien appareil, puis tu ressaisis la même clé : ta date de fin et ta consommation sont conservées.',
            style: TextStyle(color: muted, fontSize: 14),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _askSeller(context),
            icon: const Icon(Icons.phone_android_rounded, size: 18),
            label: const Text('Demander à mon vendeur'),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.ok});

  final String label;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final color = ok ? ZColors.connected : ZColors.warning;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.16), borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
