import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:material_ui/material_ui.dart';

/// Carte Temps restant : formatRemaining + avertissement sous 3 jours +
/// sous-titre formatExpiry.
class HomeTempsRestantCard extends StatelessWidget {
  const HomeTempsRestantCard({
    required this.remainingText,
    required this.expiryText,
    required this.warning,
    this.error = false,
    super.key,
  });

  final String remainingText;
  final String expiryText;
  final bool warning;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error ? ZColors.error : warning ? ZColors.warning : ZColors.text;
    return ZGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Temps restant',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: ZColors.textSecondary, letterSpacing: 0.06),
          ),
          const SizedBox(height: 6),
          Text(
            remainingText,
            style: TextStyle(fontFamily: 'Sora', fontSize: 26, fontWeight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 6),
          Text(expiryText, style: const TextStyle(fontSize: 13, color: ZColors.textSecondary)),
        ],
      ),
    );
  }
}
