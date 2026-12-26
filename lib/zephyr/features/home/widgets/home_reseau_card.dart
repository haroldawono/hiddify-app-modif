import 'package:flutter/material.dart';

import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';

/// Carte Réseau : nom du réseau en texte, sans logo d'opérateur.
class HomeReseauCard extends StatelessWidget {
  const HomeReseauCard({required this.networkName, required this.subtitle, super.key});

  final String networkName;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ZGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Réseau',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: ZColors.textSecondary,
              letterSpacing: 0.06,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            networkName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Sora', fontSize: 28, fontWeight: FontWeight.w700, color: ZColors.text),
          ),
          const SizedBox(height: 6),
          Text(subtitle, style: TextStyle(fontSize: 14, color: ZColors.textSecondary)),
        ],
      ),
    );
  }
}
