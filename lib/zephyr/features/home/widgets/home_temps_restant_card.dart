import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';

/// Carte Temps restant : formatRemaining + avertissement sous 3 jours +
/// sous-titre formatExpiry.
class HomeTempsRestantCard extends StatelessWidget {
  const HomeTempsRestantCard({required this.remainingText, required this.expiryText, required this.warning, super.key});

  final String remainingText;
  final String expiryText;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final color = warning ? ZColors.warning : ZColors.text;
    return ZGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Temps restant',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: ZColors.textSecondary,
              letterSpacing: 0.06,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            remainingText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontFamily: 'Sora', fontSize: 26, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            expiryText,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13, color: ZColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
