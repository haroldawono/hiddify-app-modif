import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';

/// Barre fixe en bas : compteur de coupures involontaires + icône d'info.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({required this.count, required this.onInfoPressed, super.key});

  final int count;
  final VoidCallback onInfoPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      decoration: BoxDecoration(
        color: ZColors.bg1.withValues(alpha: 0.6),
        border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.08))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Coupures involontaires : $count',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'Sora',
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: ZColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: onInfoPressed,
            borderRadius: BorderRadius.circular(24),
            child: const Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.info_outline, size: 20, color: ZColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
