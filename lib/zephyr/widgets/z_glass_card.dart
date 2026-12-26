import 'package:flutter/material.dart';

/// Carte vitrée Zephyr utilisée pour regrouper les informations importantes.
class ZGlassCard extends StatelessWidget {
  const ZGlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.glowColor});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? glowColor;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      boxShadow: [if (glowColor != null) BoxShadow(color: glowColor!.withValues(alpha: 0.14), blurRadius: 60)],
    ),
    child: child,
  );
}
