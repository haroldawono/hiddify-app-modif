import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

const muted = ZColors.textSecondary;

class SupportScaffold extends StatelessWidget {
  const SupportScaffold({required this.title, required this.children, this.showBar = true, this.proRole, super.key});
  final String title;
  final bool showBar;
  final List<Widget> children;
  /// Rôle professionnel de l'utilisateur, si connu : 'admin' ou 'reseller'.
  /// Quand fourni, le drawer affiche l'entrée correspondante (Espace revendeur / Administration).
  final String? proRole;

  void _go(BuildContext context, String route) {
    context.go(route);
  }

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [ZColors.bg0, ZColors.bg1, ZColors.bg2],
      ),
    ),
    child: Scaffold(
      backgroundColor: Colors.transparent,
      drawer: Drawer(
        width: 310,
        backgroundColor: ZColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.horizontal(right: Radius.circular(30))),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: .14),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(Icons.air, color: Theme.of(context).colorScheme.primary, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Zéphyr',
                        style: TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      Text('Espace personnel', style: TextStyle(color: muted, fontSize: 12)),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 28),
              _drawerLabel('PRINCIPAL'),
              _drawerTile(context, Icons.home_rounded, 'Accueil', '/home'),
              _drawerTile(context, Icons.person_rounded, 'Mon profil', '/profiles'),
              _drawerTile(context, Icons.devices_rounded, 'Mes appareils', '/devices'),
              _drawerTile(context, Icons.shopping_bag_rounded, 'Acheter un forfait', '/purchase'),
              const SizedBox(height: 16),
              _drawerLabel('SERVICES'),
              _drawerTile(context, Icons.wifi_tethering_rounded, 'Partage de connexion', '/sharing'),
              _drawerTile(context, Icons.support_agent_rounded, 'Aide et diagnostic', '/support'),
              _drawerTile(context, Icons.settings_rounded, 'Paramètres', '/settings'),
              _drawerTile(context, Icons.receipt_long_rounded, 'Journal de connexion', '/journal'),
              if (proRole == 'reseller') _drawerTile(context, Icons.business_rounded, 'Espace revendeur', '/business'),
              if (proRole == 'admin') _drawerTile(context, Icons.admin_panel_settings_outlined, 'Administration', '/business'),
              if (proRole == null) _drawerTile(context, Icons.business_rounded, 'Espace professionnel', '/business'),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: ZColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ZColors.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.verified_rounded, color: Theme.of(context).colorScheme.primary, size: 20),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text('Connexion Zéphyr sécurisée', style: TextStyle(color: muted, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      appBar: showBar
          ? AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                title,
                style: const TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700),
              ),
              iconTheme: const IconThemeData(color: ZColors.text),
            )
          : null,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 104), children: children),
          ),
        ),
      ),
      bottomNavigationBar: _BottomNav(onSelect: (route) => _go(context, route)),
    ),
  );

  static Widget _drawerLabel(String label) => Padding(
    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
    child: Text(
      label,
      style: const TextStyle(color: muted, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.2),
    ),
  );
  static Widget _drawerTile(BuildContext context, IconData icon, String label, String route) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).pop();
          context.go(route);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          child: Row(
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary, size: 21),
              const SizedBox(width: 14),
              Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              const Spacer(),
              const Icon(Icons.chevron_right_rounded, color: muted, size: 19),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BottomNav extends StatelessWidget {
  const _BottomNav({required this.onSelect});
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) => Container(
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
        _item(context, Icons.home_rounded, 'Accueil', '/home'),
        _item(context, Icons.devices_rounded, 'Appareils', '/devices'),
        _item(context, Icons.shopping_bag_rounded, 'Achat', '/purchase'),
        _item(context, Icons.person_rounded, 'Profils', '/profiles'),
      ],
    ),
  );
  Widget _item(BuildContext context, IconData icon, String label, String route) => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () => onSelect(route),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary, size: 21),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(color: muted, fontSize: 10, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    ),
  );
}

class Section extends StatelessWidget {
  const Section({required this.children, this.title, super.key});
  final String? title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Text(
              title!,
              style: const TextStyle(color: muted, fontWeight: FontWeight.w700),
            ),
          ),
        Material(
          color: ZColors.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: ZColors.border),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ],
    ),
  );
}

Widget navTile(IconData icon, String label, VoidCallback onTap) => ListTile(
  minTileHeight: 60,
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  leading: Builder(builder: (context) => Icon(icon, color: Theme.of(context).colorScheme.primary)),
  title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
  trailing: const Icon(Icons.chevron_right_rounded, color: muted),
  onTap: onTap,
);
