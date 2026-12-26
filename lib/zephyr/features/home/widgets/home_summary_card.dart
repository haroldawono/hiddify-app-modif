import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';

/// Résumé compact du forfait : une seule carte, sans hauteur imposée,
/// donc sans débordement quand la police du téléphone est agrandie.
class HomeSummaryCard extends StatelessWidget {
  const HomeSummaryCard({
    required this.planName,
    required this.networkName,
    required this.remainingText,
    required this.totalText,
    required this.progress,
    required this.isUnlimited,
    required this.remainingTimeText,
    required this.expiryText,
    required this.timeWarning,
    super.key,
  });

  final String planName;
  final String networkName;
  final String remainingText;
  final String totalText;
  final double progress;
  final bool isUnlimited;
  final String remainingTimeText;
  final String expiryText;
  final bool timeWarning;

  static const _label = TextStyle(fontSize: 12, color: ZColors.textSecondary);
  static const _value = TextStyle(fontFamily: 'Sora', fontSize: 17, fontWeight: FontWeight.w700, color: ZColors.text);

  @override
  Widget build(BuildContext context) {
    final barColor = progress >= 0.95
        ? ZColors.error
        : progress >= 0.80
        ? ZColors.warning
        : ZColors.accent;
    return ZGlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(planName, style: _value, maxLines: 2, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 12),
              Text(networkName, style: _label),
            ],
          ),
          const SizedBox(height: 12),
          if (!isUnlimited) ...[
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 6,
              color: barColor,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(999),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _block('Données restantes', remainingText, totalText, ZColors.text)),
              const SizedBox(width: 12),
              Expanded(
                child: _block(
                  'Temps restant',
                  remainingTimeText,
                  expiryText,
                  timeWarning ? ZColors.warning : ZColors.text,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _block(String title, String value, String detail, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _label),
        const SizedBox(height: 2),
        FittedBox(fit: BoxFit.scaleDown, child: Text(value, style: _value.copyWith(color: color))),
        if (detail.isNotEmpty) Text(detail, style: _label),
      ],
    );
  }
}
