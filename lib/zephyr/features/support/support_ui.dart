import 'package:hiddify/zephyr/core/zephyr_responsive.dart';
import 'package:material_ui/material_ui.dart';

const muted = Color(0xFF9FB2D6);

/// Cadre commun : fond Zéphyr, colonne centrée et limitée sur grand écran.
class SupportScaffold extends StatelessWidget {
  const SupportScaffold({required this.title, required this.children, this.showBar = true, super.key});
  final String title;
  final bool showBar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF020309), Color(0xFF0A1330)],
      ),
    ),
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: !showBar
          ? null
          : AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                title,
                style: const TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: ZephyrResponsive.maxContentWidth),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                ZephyrResponsive.horizontalPadding(context),
                8,
                ZephyrResponsive.horizontalPadding(context),
                32,
              ),
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

/// Titre de section suivi d'une surface arrondie.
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
              style: const TextStyle(color: muted, fontWeight: FontWeight.w600),
            ),
          ),
        Material(
          color: const Color(0xFF10121C),
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0x14FFFFFF)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ],
    ),
  );
}

Widget navTile(IconData icon, String label, VoidCallback onTap) => ListTile(
  minTileHeight: 56,
  leading: Icon(icon, color: const Color(0xFF3EA6FF)),
  title: Text(label),
  trailing: const Icon(Icons.chevron_right, color: muted),
  onTap: onTap,
);
