import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Barre fixe en bas : compteur de coupures involontaires + icône d'info.
class HomeBottomBar extends StatelessWidget {
  const HomeBottomBar({
    required this.count,
    required this.onInfoPressed,
    super.key,
  });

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
          Text(
            'Coupures involontaires : $count',
            style: const TextStyle(fontFamily: 'Sora', fontSize: 14, fontWeight: FontWeight.w600, color: ZColors.textSecondary),
          ),
          const Spacer(),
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
