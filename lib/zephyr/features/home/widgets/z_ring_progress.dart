import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';

/// Anneau de progression circulaire avec contenu centré.
class ZRingProgress extends StatelessWidget {
  const ZRingProgress({required this.progress, this.color = ZColors.accent2, this.size = 60.0, this.child, super.key});

  /// Progression de 0.0 à 1.0.
  final double progress;
  final Color color;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final strokeWidth = 6.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              strokeWidth: strokeWidth,
              strokeCap: StrokeCap.round,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              backgroundColor: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          if (child != null) child!,
        ],
      ),
    );
  }
}
