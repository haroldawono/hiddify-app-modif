import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Onglets d'application : Accueil, Journal, Profils.
enum HomeTab { home, journal, profiles }

class HomeBottomNav extends StatelessWidget {
  const HomeBottomNav({required this.selected, required this.onSelect, super.key});

  final HomeTab selected;
  final ValueChanged<HomeTab> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      decoration: BoxDecoration(
        color: ZColors.surface.withValues(alpha: .97),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ZColors.border),
        boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 22, offset: Offset(0, 8))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _item(context, HomeTab.home, Icons.home_rounded, 'Accueil'),
          _item(context, HomeTab.journal, Icons.receipt_long_rounded, 'Journal'),
          _item(context, HomeTab.profiles, Icons.person_rounded, 'Profils'),
        ],
      ),
    );
  }

  Widget _item(BuildContext context, HomeTab tab, IconData icon, String label) {
    final active = tab == selected;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => onSelect(tab),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: active ? Theme.of(context).colorScheme.primary : ZColors.textSecondary, size: 21),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: active ? Theme.of(context).colorScheme.primary : ZColors.textSecondary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
