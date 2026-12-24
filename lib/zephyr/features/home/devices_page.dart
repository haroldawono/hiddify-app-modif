import 'package:flutter/services.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Écran dédié « Mes appareils » : liste le code appareil associé au forfait actif,
/// le vendeur, le statut et permet de copier le code.
class DevicesPage extends ConsumerWidget {
  const DevicesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(zephyrSessionProvider).asData?.value.licenseSession;
    final plans = session?.plans ?? const <PlanSnapshot>[];
    final active = plans.where((p) => p.status == PlanStatus.active).toList();

    return SupportScaffold(
      title: 'Mes appareils',
      children: [
        if (active.isEmpty)
          ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aucun appareil associé',
                  style: TextStyle(fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700, color: ZColors.text),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Active un forfait pour associer cet appareil.',
                  style: TextStyle(color: ZColors.textSecondary),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Ton appareil actuel :',
                  style: TextStyle(fontSize: 13, color: ZColors.textSecondary, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                SelectableText(
                  'ZP-······',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: ZColors.text,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          )
        else ...[
          for (final plan in active) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ZGlassCard(
                glowColor: ZColors.accent,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.devices_outlined, color: ZColors.accent2, size: 24),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Appareil ${plan.deviceCode ?? '—'}',
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: ZColors.text,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: ZColors.accent.withValues(alpha: .18),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: ZColors.accent),
                            ),
                            child: const Text(
                              'Actif',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ZColors.accent2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (plan.planName.isNotEmpty) ...[
                        const Text(
                          'Forfait',
                          style: TextStyle(fontSize: 12, color: ZColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(plan.planName, style: const TextStyle(fontSize: 15, color: ZColors.text)),
                        const SizedBox(height: 8),
                      ],
                      if (plan.vendorName != null && plan.vendorName!.isNotEmpty) ...[
                        const Text(
                          'Vendeur',
                          style: TextStyle(fontSize: 12, color: ZColors.textSecondary, fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(height: 4),
                        Text(plan.vendorName!, style: const TextStyle(fontSize: 15, color: ZColors.text)),
                        const SizedBox(height: 8),
                      ],
                      const Text(
                        'Statut',
                        style: TextStyle(fontSize: 12, color: ZColors.textSecondary, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        plan.status == PlanStatus.active ? 'Connectable' : _planStatusLabel(plan.status),
                        style: TextStyle(
                          fontSize: 15,
                          color: plan.status == PlanStatus.active ? ZColors.success : ZColors.warning,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: plan.deviceCode == null ? null : () => _copy(context, plan.deviceCode!),
                              icon: const Icon(Icons.copy_rounded, size: 18),
                              label: const Text('Copier le code appareil'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _askSellerToRelease,
                              icon: const Icon(Icons.phone_android_rounded, size: 18),
                              label: const Text('Changer de téléphone'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Changer de téléphone',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ZColors.text),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Cette opération est demandée auprès de ton vendeur. Elle transfère le forfait sur un nouveau code appareil.',
                  style: TextStyle(color: ZColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Cette fonction dépend de l’API Zéphyr et n’est pas encore opérationnelle.',
                  style: TextStyle(fontSize: 12, color: ZColors.warning, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _planStatusLabel(PlanStatus status) => switch (status) {
    PlanStatus.active => 'Actif',
    PlanStatus.available => 'Disponible',
    PlanStatus.selected => 'Sélectionné',
    PlanStatus.expired => 'Expiré',
    PlanStatus.quotaExhausted => 'Quota épuisé',
    PlanStatus.suspended => 'Suspendu',
    PlanStatus.revoked => 'Révoqué',
  };

  Future<void> _copy(BuildContext context, String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code appareil copié')));
  }

  Future<void> _askSellerToRelease() async {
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
          if (ZephyrConfig.supportWhatsApp.isNotEmpty)
            TextButton(
              onPressed: () async {
                Navigator.pop(dialogContext);
                final number = ZephyrConfig.supportWhatsApp.startsWith('http')
                    ? ZephyrConfig.supportWhatsApp
                    : 'https://wa.me/${ZephyrConfig.supportWhatsApp.replaceAll(RegExp('[^0-9]'), '')}';
                final uri = Uri.tryParse(number);
                if (uri != null) {
                  // ignore: unawaited_futures
                  launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: const Text('Contacter mon vendeur'),
            ),
        ],
      ),
    );
  }
}
