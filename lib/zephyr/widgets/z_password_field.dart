import 'package:hiddify/zephyr/core/zephyr_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Champ de mot de passe avec bouton œil pour afficher/masquer la saisie.
///
/// Utilisé partout où un mot de passe est demandé (espace vendeur,
/// création de revendeur…) afin que l’utilisateur puisse vérifier ce
/// qu’il tape avant de valider. Le mot de passe reste masqué par défaut.
class ZPasswordField extends StatefulWidget {
  const ZPasswordField({
    super.key,
    required this.controller,
    this.labelText,
    this.hintText,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String? labelText;
  final String? hintText;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  State<ZPasswordField> createState() => _ZPasswordFieldState();
}

class _ZPasswordFieldState extends State<ZPasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      obscureText: !_visible,
      autocorrect: false,
      enableSuggestions: false,
      autofocus: widget.autofocus,
      onSubmitted: widget.onSubmitted,
      decoration: InputDecoration(
        labelText: widget.labelText,
        hintText: widget.hintText,
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          tooltip: _visible ? 'Masquer le mot de passe' : 'Afficher le mot de passe',
          icon: Icon(_visible ? Icons.visibility_off_outlined : Icons.visibility_outlined),
          color: _visible ? ZColors.accent2 : null,
          onPressed: () => setState(() => _visible = !_visible),
        ),
      ),
    );
  }
}
