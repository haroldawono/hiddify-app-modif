import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_config.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Tarifs Zéphyr : mêmes valeurs que PACKS et RESELLER_PACKS dans
/// serveur/zephyr_api.py. Deux colonnes colorées, pour que ce ne soit plus
/// seulement une liste bleue.
class OffersPage extends ConsumerWidget {
  const OffersPage({super.key});

  static const _giga = [
    ('5 Go', '10 jours', 500),
    ('10 Go', '20 jours', 1000),
    ('20 Go', '30 jours', 1500),
    ('25 Go', '30 jours', 2000),
    ('35 Go', '30 jours', 2500),
    ('55 Go', '30 jours', 4000),
    ('75 Go', '30 jours', 5000),
    ('90 Go', '30 jours', 6500),
  ];
  static const _illimite = [('1 semaine', 2000), ('2 semaines', 4000), ('1 mois', 7000)];
  static const _reseller = [
    ('150 Go', 5000),
    ('250 Go', 8000),
    ('350 Go', 11000),
    ('500 Go', 15000),
    ('750 Go', 21000),
    ('1 To', 28000),
  ];

  Future<void> _contact(BuildContext context, String message) async {
    final uri = Uri.parse('${ZephyrConfig.supportWhatsApp}?text=${Uri.encodeComponent(message)}');
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d’ouvrir WhatsApp.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: ZColors.bg0,
      appBar: AppBar(backgroundColor: Colors.transparent, title: const Text('Tarifs')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            _section(
              title: 'Forfaits Giga',
              color: ZColors.accentOrange,
              icon: Icons.wifi,
              children: [for (final (name, duree, prix) in _giga) _row('$name · $duree', prix, ZColors.accentOrange)],
            ),
            const SizedBox(height: 16),
            _section(
              title: 'Forfaits illimités',
              color: ZColors.accent2,
              icon: Icons.all_inclusive,
              children: [for (final (duree, prix) in _illimite) _row(duree, prix, ZColors.accent2)],
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(backgroundColor: ZColors.accentOrange),
              onPressed: () => _contact(context, 'Bonjour, je veux payer un forfait Zéphyr.'),
              icon: const Icon(Icons.shopping_bag_outlined),
              label: const Text('Commander sur WhatsApp'),
            ),
            const SizedBox(height: 28),
            Row(
              children: const [
                Icon(Icons.storefront_outlined, color: ZColors.accentGold, size: 18),
                SizedBox(width: 8),
                Text('Espace revendeur', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              ],
            ),
            const SizedBox(height: 10),
            _section(
              title: 'Stock revendeur',
              color: ZColors.accentGold,
              icon: Icons.storefront,
              children: [for (final (name, prix) in _reseller) _row(name, prix, ZColors.accentGold)],
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => context.push('/seller'),
              icon: const Icon(Icons.login),
              label: const Text('Me connecter à ma zone de revente'),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () => _contact(context, 'Bonjour, je veux devenir revendeur Zéphyr.'),
              icon: const Icon(Icons.chat_outlined),
              label: const Text('Devenir revendeur (WhatsApp)'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section({
    required String title,
    required Color color,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF111A33),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ],
          ),
          const Divider(height: 18, color: Color(0x14FFFFFF)),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, int priceFcfa, Color color) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
          decoration: BoxDecoration(color: color.withValues(alpha: .15), borderRadius: BorderRadius.circular(20)),
          child: Text(
            '$priceFcfa FCFA',
            style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
      ],
    ),
  );
}
