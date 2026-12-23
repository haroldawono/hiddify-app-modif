import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:hiddify/zephyr/features/support/support_ui.dart';
import 'package:hiddify/zephyr/widgets/z_glass_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Écran d'achat de forfait : sélection d'une offre, preuve de paiement,
/// validation par le vendeur. Les endpoints d'offre, de preuve et de vente
/// n'existent pas encore dans l'API Zéphyr : l'écran est un squelette UI
/// à brancher une fois l'API définie (voir docs/zephyr/QUESTIONS.md).
class PurchasePage extends ConsumerStatefulWidget {
  const PurchasePage({super.key});

  @override
  ConsumerState<PurchasePage> createState() => _PurchasePageState();
}

class _PurchasePageState extends ConsumerState<PurchasePage> {
  String? _selectedOffer;
  final _proofController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _proofController.dispose();
    super.dispose();
  }

  Future<void> _requestPurchase() async {
    if (_selectedOffer == null || _proofController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Sélectionne une offre et ajoute une preuve.')));
      return;
    }
    setState(() => _busy = true);
    try {
      // L'endpoint d'achat/preuve n'existe pas encore dans l'API Zéphyr.
      await Future<void>.delayed(const Duration(seconds: 2));
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Demande envoyée au vendeur. Tu seras notifié à la validation.')));
      _proofController.clear();
      setState(() => _selectedOffer = null);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Impossible d\'envoyer la demande.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SupportScaffold(
      title: 'Acheter un forfait',
      children: [
        ZGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choisis ton offre',
                style: TextStyle(fontFamily: 'Sora', fontSize: 18, fontWeight: FontWeight.w700, color: ZColors.text),
              ),
              const SizedBox(height: 12),
              const Text(
                'Les offres et les prix sont définis par ton vendeur et l’administrateur Zéphyr.',
                style: TextStyle(color: ZColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _offerChip('Pack 30 jours', '30 Go · 30 jours', 'MTN'),
                  _offerChip('Pack 7 jours', '7 Go · 7 jours', 'Orange'),
                  _offerChip('Illimité 30 jours', 'Sans quota · 30 jours', 'MTN'),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Preuve de paiement',
                style: TextStyle(fontFamily: 'Sora', fontSize: 16, fontWeight: FontWeight.w700, color: ZColors.text),
              ),
              const SizedBox(height: 8),
              const Text(
                'Numéro de transaction Mobile Money, reçu ou capture d’écran.',
                style: TextStyle(color: ZColors.textSecondary, fontSize: 13),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _proofController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Ex: 0123456789 ou référence de paiement',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy || _selectedOffer == null || _proofController.text.trim().isEmpty
                      ? null
                      : _requestPurchase,
                  child: _busy
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Demander l’activation'),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Cette fonction dépend de l’API Zéphyr (offres, preuve de paiement, validation vendeur) qui n’est pas encore implémentée.',
                style: TextStyle(fontSize: 12, color: ZColors.warning, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _offerChip(String name, String subtitle, String network) {
    final selected = _selectedOffer == name;
    return FilterChip(
      selected: selected,
      label: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: TextStyle(fontWeight: FontWeight.w600, color: selected ? ZColors.accent2 : ZColors.text),
          ),
          Text('$subtitle · $network', style: const TextStyle(fontSize: 11, color: ZColors.textSecondary)),
        ],
      ),
      onSelected: (v) => setState(() => _selectedOffer = v ? name : null),
      backgroundColor: Colors.white.withValues(alpha: 0.06),
      selectedColor: ZColors.accent.withValues(alpha: 0.18),
      checkmarkColor: ZColors.accent2,
      side: BorderSide(color: selected ? ZColors.accent : ZColors.border),
    );
  }
}
