import 'package:material_ui/material_ui.dart';

/// Logo de Zéphyr : une patte dans un cercle (la griffe).
/// Animation : rotation continue du logo pendant l'écran de démarrage.
class ZLogoMark extends StatefulWidget {
  const ZLogoMark({super.key, this.size = 80.0, this.onAnimationComplete});

  final double size;
  final VoidCallback? onAnimationComplete;

  @override
  State<ZLogoMark> createState() => _ZLogoMarkState();
}

class _ZLogoMarkState extends State<ZLogoMark> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    if (widget.onAnimationComplete != null) {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) widget.onAnimationComplete?.call();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Image.asset(
        'assets/images/zephyr_logo.png',
        width: widget.size,
        height: widget.size,
        fit: BoxFit.contain,
      ),
    );
  }
}
