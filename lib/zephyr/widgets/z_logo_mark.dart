import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Logo de Zéphyr : une patte dans un cercle (la griffe).
/// Animation : rotation courte avec fondu et zoom léger à l’ouverture.
class ZLogoMark extends StatefulWidget {
  const ZLogoMark({super.key, this.size = 80.0, this.onAnimationComplete});

  final double size;
  final VoidCallback? onAnimationComplete;

  @override
  State<ZLogoMark> createState() => _ZLogoMarkState();
}

class _ZLogoMarkState extends State<ZLogoMark> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _opacity;
  late final Animation<double> _rotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scale = Tween<double>(
      begin: 0.8,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _opacity = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _rotation = Tween<double>(begin: -0.18, end: 0.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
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
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.rotate(angle: _rotation.value, child: Transform.scale(scale: _scale.value, child: child)),
      ),
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: ZColors.accent.withValues(alpha: 0.4), blurRadius: 12, spreadRadius: 2)],
        ),
        child: ExcludeSemantics(
          child: Image.asset(
            'assets/images/zephyr_logo.png',
            width: widget.size,
            height: widget.size,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }
}
