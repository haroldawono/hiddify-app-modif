import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:material_ui/material_ui.dart';

/// Carte Quota : Go restants/utilisés, barre 80 % ambre / 95 % rouge,
/// forfait, date de fin, vendeur et appareil.
class HomeQuotaCard extends StatelessWidget {
  const HomeQuotaCard({
    required this.planName,
    required this.remainingText,
    required this.usedText,
    required this.progress,
    required this.expiryText,
    this.vendorName,
    this.deviceCode,
    this.unlimited = false,
    this.tint = ZColors.accent,
    super.key,
  });

  final String planName;
  final String remainingText;
  final String usedText;
  final double progress;
  final String expiryText;
  final String? vendorName;
  final String? deviceCode;
  final bool unlimited;
  final Color tint;

  Color _barColor(double p) {
    if (p >= 0.95) return ZColors.error;
    if (p >= 0.80) return ZColors.warning;
    return tint;
  }

  @override
  Widget build(BuildContext context) {
    return ZGlassCard(
      glowColor: tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Quota',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ZColors.textSecondary,
                  letterSpacing: 0.06,
                ),
              ),
              const Spacer(),
              if (unlimited)
                const Text(
                  'Illimité',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ZColors.success),
                )
              else
                Text(
                  '${(progress * 100).toStringAsFixed(0)} % utilisé',
                  style: const TextStyle(fontSize: 12, color: ZColors.textSecondary),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  unlimited ? 'Illimité' : remainingText,
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: ZColors.text,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(unlimited ? '' : usedText, style: const TextStyle(fontSize: 12, color: ZColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: unlimited ? null : progress.clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(_barColor(progress)),
            ),
          ),
          const SizedBox(height: 10),
          Text(expiryText, style: const TextStyle(fontSize: 12, color: ZColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            [planName, if (vendorName != null && vendorName!.isNotEmpty) vendorName!].join(' · '),
            style: const TextStyle(fontSize: 12, color: ZColors.text),
            overflow: TextOverflow.ellipsis,
          ),
          if (deviceCode != null && deviceCode!.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              'Appareil $deviceCode',
              style: const TextStyle(fontSize: 11, color: ZColors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
