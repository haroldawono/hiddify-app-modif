import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Logo de Zéphyr : une patte dans un cercle (la griffe).
/// Rendered as a placeholder graphic since no SVG asset is available yet.
/// Animation : fondu et zoom léger sur 600 ms.
class ZLogoMark extends StatefulWidget {
  const ZLogoMark({super.key, this.size = 80.0, this.onAnimationComplete});

  final double size;
  final VoidCallback? onAnimationComplete;

  @override
  State<ZLogoMark> createState() => _ZLogoMarkState();
}

class _ZLogoMarkState extends State<ZLogoMark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scale = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _controller.forward().then((_) {
      widget.onAnimationComplete?.call();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Transform.scale(
            scale: _scale.value,
            child: child,
          ),
        );
      },
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: ZColors.accent, width: 3),
          boxShadow: [
            BoxShadow(
              color: ZColors.accent.withValues(alpha: 0.4),
              blurRadius: 12,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Center(
          child: Container(
            width: widget.size * 0.45,
            height: widget.size * 0.45,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ZColors.accent,
            ),
            child: const Center(
              child: Text(
                'Z',
                style: TextStyle(
                  color: ZColors.bg0,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
