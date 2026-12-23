import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/zephyr/core/format.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/features/activation/activation_key_dialog.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class ProfilesPage extends ConsumerStatefulWidget {
  const ProfilesPage({super.key});

  @override
  ConsumerState<ProfilesPage> createState() => _ProfilesPageState();
}

class _ProfilesPageState extends ConsumerState<ProfilesPage> {
  bool _busy = false;

  String _statusLabel(PlanStatus status) => switch (status) {
    PlanStatus.active => 'Actif',
    PlanStatus.available => 'Disponible',
    PlanStatus.selected => 'Sélectionné',
    PlanStatus.expired => 'Expiré',
    PlanStatus.quotaExhausted => 'Quota épuisé',
    PlanStatus.suspended => 'Suspendu',
    PlanStatus.revoked => 'Révoqué',
  };

  String _reason(PlanStatus status) => switch (status) {
    PlanStatus.expired => 'Le forfait est terminé.',
    PlanStatus.quotaExhausted => 'Les Go de ce forfait sont épuisés.',
    PlanStatus.suspended => 'L’accès au forfait est suspendu.',
    PlanStatus.revoked => 'Le forfait a été révoqué.',
    _ => '',
  };

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final service = await ref.read(licenseServiceProvider.future);
      final refreshed = await service.refresh();
      if (refreshed != null) {
        await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: refreshed);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Impossible de recharger le forfait.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _select(PlanSnapshot plan) async {
    if (_busy ||
        plan.status == PlanStatus.expired ||
        plan.status == PlanStatus.quotaExhausted ||
        plan.status == PlanStatus.suspended ||
        plan.status == PlanStatus.revoked) {
      return;
    }
    final connected = ref.read(connectionNotifierProvider).value is vpn.Connected;
    setState(() => _busy = true);
    try {
      if (connected) await ref.read(connectionNotifierProvider.notifier).abortConnection();
      final service = await ref.read(licenseServiceProvider.future);
      final session = await service.selectPlan(plan.subscriptionKey);
      await ref.read(zephyrSessionRepositoryProvider).setActive(licenseSession: session);
      if (connected) await ref.read(connectionNotifierProvider.notifier).toggleConnection();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Forfait sélectionné : ${plan.planName}')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Impossible de sélectionner ce forfait.')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _remaining(PlanSnapshot plan) {
    final total = plan.quotaTotalBytes;
    if (total == null) return 'Illimité';
    return formatBytes((total - plan.quotaUsedBytes).clamp(0, total));
  }

  double _progress(PlanSnapshot plan) {
    final total = plan.quotaTotalBytes;
    if (total == null || total <= 0) return 0;
    return (plan.quotaUsedBytes / total).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(zephyrSessionProvider).asData?.value.licenseSession;
    final plans = session?.plans ?? const <PlanSnapshot>[];
    final active = plans.where((p) => p.status == PlanStatus.active).toList();
    final others = plans.where((p) => p.status != PlanStatus.active).toList();
    final ordered = [...active, ...others];

    return SupportScaffold(
      title: 'Profils',
      children: [
        if (plans.isEmpty)
          ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aucun forfait',
                  style: TextStyle(fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700, color: ZColors.text),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Saisis la clé fournie par ton vendeur pour ajouter ton forfait.',
                  style: TextStyle(color: ZColors.textSecondary),
                ),
                const SizedBox(height: 12),
                ZPrimaryButton(
                  label: 'Ajouter une clé',
                  onPressed: _busy ? null : () => showActivationKeyDialog(context, ref),
                ),
              ],
            ),
          )
        else ...[
          for (final plan in ordered)
            GestureDetector(
              onTap: _busy ? null : () => _select(plan),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ZGlassCard(
                  glowColor: plan.status == PlanStatus.active ? ZColors.accent : null,
                  child: Opacity(
                    opacity:
                        plan.status == PlanStatus.active ||
                            plan.status == PlanStatus.available ||
                            plan.status == PlanStatus.selected
                        ? 1
                        : 0.45,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                plan.planName,
                                style: const TextStyle(
                                  fontFamily: 'Sora',
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: ZColors.text,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: plan.status == PlanStatus.active
                                    ? ZColors.accent.withValues(alpha: .18)
                                    : Colors.white.withValues(alpha: .06),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: plan.status == PlanStatus.active ? ZColors.accent : ZColors.border,
                                ),
                              ),
                              child: Text(
                                _statusLabel(plan.status),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: plan.status == PlanStatus.active ? ZColors.accent2 : ZColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            const Text('Go restants', style: TextStyle(fontSize: 12, color: ZColors.textSecondary)),
                            const Spacer(),
                            Text(
                              _remaining(plan),
                              style: const TextStyle(
                                fontFamily: 'Sora',
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: ZColors.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: _progress(plan),
                            minHeight: 7,
                            backgroundColor: Colors.white.withValues(alpha: 0.12),
                            valueColor: const AlwaysStoppedAnimation<Color>(ZColors.accent2),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          plan.expiresAt == null
                              ? 'Sans expiration'
                              : 'Expire le ${formatExpiry(plan.expiresAt)} · ${formatRemaining(plan.expiresAt)}',
                          style: const TextStyle(fontSize: 12, color: ZColors.textSecondary),
                        ),
                        if (_reason(plan.status).isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(_reason(plan.status), style: const TextStyle(fontSize: 12, color: ZColors.warning)),
                        ],
                        if (plan.vendorName != null && plan.vendorName!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Vendeur : ${plan.vendorName}',
                            style: const TextStyle(fontSize: 11, color: ZColors.textSecondary),
                          ),
                        ],
                        if (plan.status == PlanStatus.expired ||
                            plan.status == PlanStatus.quotaExhausted ||
                            plan.status == PlanStatus.suspended ||
                            plan.status == PlanStatus.revoked) ...[
                          const SizedBox(height: 8),
                          TextButton.icon(
                            onPressed: _busy ? null : _refresh,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Recharger'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          ZPrimaryButton(
            label: 'Ajouter une clé',
            onPressed: _busy ? null : () => showActivationKeyDialog(context, ref),
          ),
        ],
      ],
    );
  }
}
