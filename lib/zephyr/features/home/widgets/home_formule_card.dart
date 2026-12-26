import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hiddify/zephyr/features/home/widgets/z_status_chip.dart';

/// Carte Formule : nom du plan + chip de statut.
class HomeFormuleCard extends StatelessWidget {
  const HomeFormuleCard({required this.planName, required this.statusLabel, required this.isActive, super.key});

  final String planName;
  final String statusLabel;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return ZGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Formule',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: ZColors.textSecondary,
              letterSpacing: 0.06,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            planName,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Sora', fontSize: 19, fontWeight: FontWeight.w600, color: ZColors.text),
          ),
          const SizedBox(height: 10),
          ZStatusChip(label: statusLabel, active: isActive),
        ],
      ),
    );
  }
}
