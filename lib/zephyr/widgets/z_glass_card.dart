import 'dart:ui';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Carte vitrée Zéphyr : fond translucide, flou doux et bordure fine.
class ZGlassCard extends StatelessWidget {
  const ZGlassCard({super.key, required this.child, this.padding = const EdgeInsets.all(20), this.glowColor});

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? glowColor;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: radius,
            border: Border.all(color: ZColors.border),
            boxShadow: [if (glowColor != null) BoxShadow(color: glowColor!.withValues(alpha: 0.14), blurRadius: 60)],
          ),
          child: child,
        ),
      ),
    );
  }
}
