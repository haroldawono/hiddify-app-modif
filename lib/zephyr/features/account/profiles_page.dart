import 'package:hiddify/features/connection/model/connection_status.dart' as vpn;
import 'package:hiddify/features/connection/notifier/connection_notifier.dart';
import 'package:hiddify/zephyr/core/format.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/activation_services.dart';
import 'package:hiddify/zephyr/features/activation/activation_key_dialog.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Écran « Profils » (tes forfaits), porté depuis
/// `feature/zephyr-business-app` et adapté aux contrats réels de `dev` :
/// - forfaits lus depuis la session réelle (`zephyrSessionProvider`) ;
///   `PlanSnapshot` n'a pas de `vendorName` sur dev, il n'est donc pas
///   affiché comme s'il existait ;
/// - sélection via `LicenseService.selectPlan` → POST /v1/plans/select
///   (contrat serveur vérifié) : le serveur désactive l'ancien forfait,
///   active le nouveau et renvoie une session complète avec le nouveau
///   profil VPN, installé par le service réel ;
/// - si le VPN est connecté, il est coupé avant le changement puis
///   relancé après, pour ne jamais naviguer avec l'ancien profil ;
///   en cas d'échec serveur, la session actuelle est conservée telle
///   quelle et l'erreur est dite clairement ;
/// - ajout d'une clé via le dialogue d'activation réel.
class ProfilesPage extends ConsumerStatefulWidget {
  const ProfilesPage({super.key});

  @override
  ConsumerState<ProfilesPage> createState() => _ProfilesPageState();
}

class _ProfilesPageState extends ConsumerState<ProfilesPage> {
  bool _busy = false;

  bool _isSelectable(PlanStatus status) => status == PlanStatus.available || status == PlanStatus.selected;

  String _statusLabel(PlanStatus status) => switch (status) {
    PlanStatus.active => 'Actif',
    PlanStatus.available => 'Prêt à activer',
    PlanStatus.selected => 'Sélectionné',
    PlanStatus.expired => 'Expiré',
    PlanStatus.quotaExhausted => 'Quota épuisé',
    PlanStatus.suspended => 'Suspendu',
    PlanStatus.revoked => 'Révoqué',
    PlanStatus.legacyUnverified => 'À vérifier',
  };

  String _reason(PlanStatus status) => switch (status) {
    PlanStatus.expired => 'Le forfait est terminé.',
    PlanStatus.quotaExhausted => 'Les Go de ce forfait sont épuisés.',
    PlanStatus.suspended => 'L’accès au forfait est suspendu.',
    PlanStatus.revoked => 'Le forfait a été révoqué.',
    PlanStatus.legacyUnverified =>
      'Ce forfait n’a jamais été lié à un vrai client : demande une nouvelle clé à ton vendeur.',
    _ => '',
  };

  Future<void> _refresh() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final service = await ref.read(licenseServiceProvider.future);
      await service.refresh();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Forfaits rechargés depuis le serveur.')));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de recharger les forfaits. Vérifie ta connexion, puis réessaie.')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _select(PlanSnapshot plan) async {
    if (_busy || !_isSelectable(plan.status)) return;
    final connected = ref.read(connectionNotifierProvider).value is vpn.Connected;
    setState(() => _busy = true);
    try {
      if (connected) await ref.read(connectionNotifierProvider.notifier).abortConnection();
      final service = await ref.read(licenseServiceProvider.future);
      await service.selectPlan(plan.subscriptionKey);
      if (connected) await ref.read(connectionNotifierProvider.notifier).toggleConnection();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Forfait sélectionné : ${plan.planName.isEmpty ? 'ton forfait' : plan.planName}')),
        );
      }
    } catch (error) {
      // Le serveur n'a rien changé en cas d'échec : on relance le VPN sur
      // l'ancien profil si on l'avait coupé, et on garde la session locale.
      if (connected && error is! LicenseSessionInvalidException) {
        await ref.read(connectionNotifierProvider.notifier).toggleConnection();
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de sélectionner ce forfait. Ton forfait actuel est conservé.')),
        );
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
    final sessionAsync = ref.watch(zephyrSessionProvider);
    final plans = sessionAsync.asData?.value.licenseSession?.plans ?? const <PlanSnapshot>[];
    final active = plans.where((p) => p.status == PlanStatus.active).toList();
    final others = plans.where((p) => p.status != PlanStatus.active).toList();
    final ordered = [...active, ...others];

    return SupportScaffold(
      title: 'Mes forfaits',
      children: [
        if (sessionAsync.isLoading)
          const ZGlassCard(
            child: Row(
              children: [
                SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
                SizedBox(width: 14),
                Expanded(
                  child: Text('Chargement de tes forfaits…', style: TextStyle(color: muted)),
                ),
              ],
            ),
          )
        else if (sessionAsync.hasError)
          ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Session illisible',
                  style: TextStyle(color: Color(0xFFFF7A7A), fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Impossible de lire tes forfaits sur ce téléphone. Réessaie, ou ressaisis ta clé si le problème continue.',
                  style: TextStyle(color: muted, fontSize: 14),
                ),
                const SizedBox(height: 12),
                OutlinedButton(onPressed: _busy ? null : _refresh, child: const Text('Réessayer')),
              ],
            ),
          )
        else if (plans.isEmpty)
          ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
          for (final plan in ordered) _planCard(plan),
          const SizedBox(height: 8),
          ZPrimaryButton(
            label: 'Ajouter une clé',
            onPressed: _busy ? null : () => showActivationKeyDialog(context, ref),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _busy ? null : _refresh,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Recharger mes forfaits'),
          ),
        ],
      ],
    );
  }

  Widget _planCard(PlanSnapshot plan) {
    final selectable = _isSelectable(plan.status);
    final dimmed = !(plan.status == PlanStatus.active || selectable);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: _busy || !selectable ? null : () => _select(plan),
        child: ZGlassCard(
          glowColor: plan.status == PlanStatus.active ? ZColors.accent : null,
          child: Opacity(
            opacity: dimmed ? 0.55 : 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        plan.planName.isEmpty ? 'Forfait' : plan.planName,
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
                          color: plan.status == PlanStatus.active ? ZColors.accent : const Color(0x14FFFFFF),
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
                      ? 'Démarre à l’activation'
                      : 'Expire le ${formatExpiry(plan.expiresAt)} · ${formatRemaining(plan.expiresAt)}',
                  style: const TextStyle(fontSize: 12, color: ZColors.textSecondary),
                ),
                if (plan.networkName.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Réseau : ${plan.networkName}',
                    style: const TextStyle(fontSize: 11, color: ZColors.textSecondary),
                  ),
                ],
                if (_reason(plan.status).isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(_reason(plan.status), style: const TextStyle(fontSize: 12, color: ZColors.warning)),
                ],
                if (selectable) ...[
                  const SizedBox(height: 10),
                  Text(
                    'Touche ce forfait pour l’utiliser à la place de l’actuel.',
                    style: const TextStyle(fontSize: 12, color: ZColors.accent2),
                  ),
                ],
                if (dimmed) ...[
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
    );
  }
}
