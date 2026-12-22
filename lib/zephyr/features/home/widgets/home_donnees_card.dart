import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_ring_progress.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:material_ui/material_ui.dart';

/// Carte Données : anneau, restant au centre, sous-titre « sur X Go ».
/// Couleur accent sous 80 %, avertissement dès 80 %, erreur dès 95 %.
class HomeDonneesCard extends StatelessWidget {
  const HomeDonneesCard({
    required this.remainingText,
    required this.totalText,
    required this.progress,
    required this.isUnlimited,
    super.key,
  });

  final String remainingText;
  final String totalText;
  final double progress;
  final bool isUnlimited;

  Color _ringColor(BuildContext context, double p) {
    if (p >= 0.95) return ZColors.error;
    if (p >= 0.80) return ZColors.warning;
    return Theme.of(context).colorScheme.primary;
  }

  @override
  Widget build(BuildContext context) {
    return ZGlassCard(
      child: Row(
        children: [
          if (isUnlimited)
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.15),
                border: Border.all(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.4), width: 2),
              ),
              child: Center(
                child: Text('∞', style: TextStyle(fontSize: 26, color: Theme.of(context).colorScheme.secondary)),
              ),
            )
          else
            ZRingProgress(
              progress: progress,
              color: _ringColor(context, progress),
              size: 60,
              child: Text(
                remainingText,
                style: const TextStyle(fontFamily: 'Sora', fontSize: 15, fontWeight: FontWeight.w700, color: ZColors.text),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Données',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: ZColors.textSecondary, letterSpacing: 0.06),
                ),
                const SizedBox(height: 4),
                Text(
                  isUnlimited ? 'Illimité' : remainingText,
                  style: const TextStyle(fontFamily: 'Sora', fontSize: 22, fontWeight: FontWeight.w700, color: ZColors.text),
                ),
                const SizedBox(height: 4),
                Text(
                  isUnlimited ? '' : totalText,
                  style: const TextStyle(fontSize: 14, color: ZColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
