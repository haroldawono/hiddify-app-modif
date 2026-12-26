import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';

/// Puce d'état avec point de couleur.
class ZStatusChip extends StatelessWidget {
  const ZStatusChip({required this.label, required this.active, super.key});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = active ? ZColors.accent2 : ZColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        border: Border.all(color: color.withValues(alpha: active ? 0.35 : 0.12)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}
