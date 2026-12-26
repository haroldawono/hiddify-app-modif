import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_ring_progress.dart';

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

  Color _ringColor(double p) {
    if (p >= 0.95) return ZColors.error;
    if (p >= 0.80) return ZColors.warning;
    return ZColors.accent;
  }

  @override
  Widget build(BuildContext context) {
    return ZGlassCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (isUnlimited)
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ZColors.accent.withValues(alpha: 0.15),
                border: Border.all(color: ZColors.accent.withValues(alpha: 0.4), width: 2),
              ),
              child: const Center(
                child: Text('∞', style: TextStyle(fontSize: 26, color: ZColors.accent2)),
              ),
            )
          else
            ZRingProgress(
              progress: progress,
              color: _ringColor(progress),
              size: 60,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  remainingText,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: ZColors.text,
                  ),
                ),
              ),
            ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Données',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: ZColors.textSecondary,
                    letterSpacing: 0.06,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isUnlimited ? 'Illimité' : remainingText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: ZColors.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isUnlimited ? '' : '$totalText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, color: ZColors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
