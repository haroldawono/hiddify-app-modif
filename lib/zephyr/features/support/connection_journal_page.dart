import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/data/connection_journal_service.dart';
import 'package:hiddify/zephyr/domain/connection_journal.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Journal des événements de connexion et de forfait de la session courante.
class ConnectionJournalPage extends ConsumerWidget {
  const ConnectionJournalPage({super.key});

  static Color _kindColor(ConnectionJournalEvent kind) => switch (kind) {
    ConnectionJournalEvent.connectDemande => ZColors.warning,
    ConnectionJournalEvent.connecte => ZColors.accent2,
    ConnectionJournalEvent.deconnecte => ZColors.textSecondary,
    ConnectionJournalEvent.reseauPerdu => ZColors.warning,
    ConnectionJournalEvent.reconnecte => ZColors.accent2,
    ConnectionJournalEvent.forfaitTermine => ZColors.error,
    ConnectionJournalEvent.erreur => ZColors.error,
  };

  static IconData _kindIcon(ConnectionJournalEvent kind) => switch (kind) {
    ConnectionJournalEvent.connectDemande => Icons.schedule_outlined,
    ConnectionJournalEvent.connecte => Icons.check_circle_outline,
    ConnectionJournalEvent.deconnecte => Icons.logout_rounded,
    ConnectionJournalEvent.reseauPerdu => Icons.wifi_off_outlined,
    ConnectionJournalEvent.reconnecte => Icons.refresh_rounded,
    ConnectionJournalEvent.forfaitTermine => Icons.event_busy_outlined,
    ConnectionJournalEvent.erreur => Icons.error_outline,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(connectionJournalProvider);
    return SupportScaffold(
      title: 'Journal de connexion',
      children: [
        if (entries.isEmpty)
          ZGlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Aucun événement pour le moment.',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ZColors.text),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Le journal se remplit dès que vous vous connectez ou qu’un forfait change d’état.',
                  style: TextStyle(color: ZColors.textSecondary),
                ),
              ],
            ),
          )
        else ...[
          for (final entry in entries) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ZGlassCard(
                glowColor: _kindColor(entry.kind),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: _kindColor(entry.kind).withValues(alpha: .14),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(_kindIcon(entry.kind), color: _kindColor(entry.kind), size: 18),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  entry.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: ZColors.text,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  ConnectionJournalEntry.formatAt(entry.at),
                                  style: const TextStyle(fontSize: 11, color: ZColors.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(entry.detail, style: const TextStyle(fontSize: 13, color: ZColors.textSecondary)),
                      if (entry.duration != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Reconnecté en ${entry.duration!.inSeconds} s',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ZColors.accent2),
                        ),
                      ],
                      if (entry.planStatus != null && entry.planStatus!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Forfait : ${entry.planStatus}',
                          style: const TextStyle(fontSize: 12, color: ZColors.textSecondary),
                        ),
                      ],
                      if (entry.cause != null && entry.cause!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text('Cause : ${entry.cause}', style: const TextStyle(fontSize: 12, color: ZColors.warning)),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          ZGlassCard(
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: ZColors.textSecondary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Les 200 derniers événements sont conservés sur ce téléphone.',
                    style: TextStyle(fontSize: 11, color: ZColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
