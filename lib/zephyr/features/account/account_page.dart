import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/activation_service_providers.dart';
import 'package:hiddify/zephyr/data/zephyr_session_repository.dart';
import 'package:hiddify/zephyr/domain/activation_models.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/widgets/z_primary_button.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

Future<bool> confirm(BuildContext context, String question, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action, style: const TextStyle(color: Color(0xFFFF7A7A))),
          ),
        ],
      ),
    ) ??
    false;

/// Écran « Mon compte » branché sur les données réelles :
/// - code appareil réel (même source que l'activation, `deviceCodeProvider`) ;
/// - forfait actif et liste des forfaits de la session restaurée ;
/// - aucun clonage, parrainage ou appareil supplémentaire simulé : ces
///   fonctions n'existent pas côté serveur dans ce lot et ne sont donc pas
///   présentées comme disponibles.
class AccountPage extends ConsumerWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deviceCode = ref.watch(deviceCodeProvider);
    final session = ref.watch(zephyrSessionProvider);

    return SupportScaffold(
      title: 'Mon compte',
      children: [
        _DeviceCodeCard(deviceCode),
        const SizedBox(height: 20),
        _ActivePlanCard(session),
        const SizedBox(height: 20),
        _AllPlansCard(session),
        const SizedBox(height: 20),
        Section(
          title: 'Appareils',
          children: [
            navTile(Icons.devices_outlined, 'Mes appareils', () => context.push('/account/devices')),
            navTile(Icons.phone_iphone_rounded, 'Zéphyr sur iPhone', () => context.push('/iphone')),
          ],
        ),
        const SizedBox(height: 20),
        Section(
          title: 'Forfaits',
          children: [
            navTile(Icons.account_balance_wallet_outlined, 'Mes forfaits', () => context.push('/account/profiles')),
          ],
        ),
        const SizedBox(height: 24),
        ZPrimaryButton(
          label: 'Changer de clé',
          onPressed: () async {
            if (!await confirm(context, 'Changer de clé ? Tu devras ressaisir un nouveau code.', 'Changer')) {
              return;
            }
            if (!context.mounted) return;
            await ref.read(zephyrSessionRepositoryProvider).signOut();
            if (context.mounted) context.go('/activation');
          },
        ),
      ],
    );
  }
}

class _DeviceCodeCard extends StatelessWidget {
  const _DeviceCodeCard(this.deviceCode);

  final AsyncValue<String> deviceCode;

  @override
  Widget build(BuildContext context) {
    return Section(
      title: 'Code de cet appareil',
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: deviceCode.when(
            loading: () => const Row(
              children: [
                SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
                SizedBox(width: 12),
                Expanded(
                  child: Text('Récupération du code…', style: TextStyle(color: muted)),
                ),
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
                        'Transmets ce code à ton vendeur pour préparer ton forfait sur ce téléphone.',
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

class _ActivePlanCard extends StatelessWidget {
  const _ActivePlanCard(this.session);

  final AsyncValue<ZephyrSessionState> session;

  @override
  Widget build(BuildContext context) {
    return session.when(
      loading: () => const ZGlassCard(
        child: Row(
          children: [
            SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2.5)),
            SizedBox(width: 14),
            Expanded(
              child: Text('Vérification de ta session…', style: TextStyle(color: muted)),
            ),
          ],
        ),
      ),
      error: (error, _) => ZGlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Session illisible',
              style: TextStyle(color: Color(0xFFFF7A7A), fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Impossible de lire ta session sur ce téléphone. Réessaie, ou ressaisis ta clé si le problème continue.',
              style: TextStyle(color: muted, fontSize: 14),
            ),
          ],
        ),
      ),
      data: (s) {
        final license = s.licenseSession;
        final active = license?.plans.where((p) => p.status == PlanStatus.active).firstOrNull;
        if (s.status != ZephyrSessionStatus.active || license == null || active == null) {
          return ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Aucun forfait actif',
                  style: TextStyle(color: ZColors.text, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Active une clé pour voir ton forfait, ton quota restant et ta date de fin ici.',
                  style: TextStyle(color: muted, fontSize: 14),
                ),
                const SizedBox(height: 14),
                ZPrimaryButton(label: 'Activer une clé', onPressed: () => context.go('/activation')),
              ],
            ),
          );
        }
        return ZGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      active.planName.isEmpty ? 'Forfait actif' : active.planName,
                      style: const TextStyle(color: ZColors.text, fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const _StatusPill(label: 'Actif', ok: true),
                ],
              ),
              const SizedBox(height: 12),
              _planFacts(active),
            ],
          ),
        );
      },
    );
  }
}

class _AllPlansCard extends StatelessWidget {
  const _AllPlansCard(this.session);

  final AsyncValue<ZephyrSessionState> session;

  @override
  Widget build(BuildContext context) {
    return session.when(
      loading: () => const SizedBox.shrink(),
      error: (error, _) => const SizedBox.shrink(),
      data: (s) {
        final plans = s.licenseSession?.plans ?? const <PlanSnapshot>[];
        if (plans.isEmpty) return const SizedBox.shrink();
        return Section(
          title: 'Tous tes forfaits',
          children: [
            for (final (index, plan) in plans.indexed) ...[
              if (index > 0) const Divider(height: 1),
              ListTile(
                title: Text(
                  plan.planName.isEmpty ? 'Forfait' : plan.planName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(_planSubtitle(plan)),
                trailing: _StatusPill(label: _planStatusLabel(plan.status), ok: plan.status == PlanStatus.active),
              ),
            ],
          ],
        );
      },
    );
  }
}

Widget _planFacts(PlanSnapshot plan) {
  final total = plan.quotaTotalBytes;
  final used = plan.quotaUsedBytes;
  final remaining = total == null ? null : (total - used).clamp(0, total);
  final lines = <String>[];
  if (plan.networkName.isNotEmpty) lines.add('Réseau : ${plan.networkName}');
  if (total != null) {
    lines.add('Quota : ${_formatGo(used)} utilisés sur ${_formatGo(total)}');
    if (remaining != null) lines.add('Restant : ${_formatGo(remaining)}');
  }
  lines.add(plan.expiresAt == null ? 'Fin : démarre à l’activation' : 'Fin le ${_formatDate(plan.expiresAt!)}');
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final line in lines)
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(line, style: const TextStyle(color: muted, fontSize: 14)),
        ),
    ],
  );
}

String _planSubtitle(PlanSnapshot plan) {
  final total = plan.quotaTotalBytes;
  if (total == null) return plan.networkName;
  final restant = _formatGo((total - plan.quotaUsedBytes).clamp(0, total));
  final fin = plan.expiresAt == null ? 'démarre à l’activation' : 'fin le ${_formatDate(plan.expiresAt!)}';
  return '$restant restants · $fin';
}

String _formatGo(int bytes) {
  final go = bytes / 1073741824;
  return '${go.toStringAsFixed(2).replaceAll('.', ',')} Go';
}

String _formatDate(DateTime date) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  return '$day/$month/${local.year}';
}

String _planStatusLabel(PlanStatus status) {
  switch (status) {
    case PlanStatus.active:
      return 'Actif';
    case PlanStatus.available:
      return 'Prêt à activer';
    case PlanStatus.selected:
      return 'Sélectionné';
    case PlanStatus.suspended:
      return 'Suspendu';
    case PlanStatus.revoked:
      return 'Révoqué';
    case PlanStatus.expired:
      return 'Expiré';
    case PlanStatus.quotaExhausted:
      return 'Quota épuisé';
    case PlanStatus.legacyUnverified:
      return 'À vérifier';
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
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );
  }
}
