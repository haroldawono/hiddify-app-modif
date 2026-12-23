import 'package:flutter/services.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:material_ui/material_ui.dart';

/// Carte Appareils : code appareil copiable, vendeur et nombre d'appareils.
class HomeAppareilsCard extends StatelessWidget {
  const HomeAppareilsCard({
    required this.deviceCode,
    this.vendorName,
    this.deviceCount = 1,
    this.tint = ZColors.rose,
    super.key,
  });

  final String? deviceCode;
  final String? vendorName;
  final int deviceCount;
  final Color tint;

  Future<void> _copy(BuildContext context) async {
    final code = deviceCode;
    if (code == null || code.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: code));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code appareil copié')));
  }

  @override
  Widget build(BuildContext context) {
    final code = deviceCode ?? 'ZP-······';
    return ZGlassCard(
      glowColor: tint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Appareils',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: ZColors.textSecondary,
                  letterSpacing: 0.06,
                ),
              ),
              const Spacer(),
              Icon(Icons.devices_outlined, size: 18, color: tint),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$deviceCount appareil${deviceCount > 1 ? 's' : ''}',
                  style: const TextStyle(
                    fontFamily: 'Sora',
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: ZColors.text,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Copier le code appareil',
                onPressed: deviceCode == null ? null : () => _copy(context),
                icon: const Icon(Icons.copy_rounded, size: 18, color: ZColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            code,
            style: const TextStyle(
              fontFamily: 'Sora',
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: ZColors.text,
              letterSpacing: 1,
            ),
          ),
          if (vendorName != null && vendorName!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              'Vendeur : $vendorName',
              style: const TextStyle(fontSize: 12, color: ZColors.textSecondary),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}
