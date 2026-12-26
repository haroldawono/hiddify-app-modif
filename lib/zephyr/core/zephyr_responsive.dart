import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Aide à la mise en page adaptative commune à tous les écrans Zéphyr.
///
/// Un seul endroit définit les seuils et les tailles bornées : les écrans ne
/// doivent plus coder en dur des largeurs fixes qui débordent sur les petits
/// téléphones ni s'étaler indéfiniment sur les grands écrans.
abstract final class ZephyrResponsive {
  /// En dessous de cette largeur, une seule colonne et des marges réduites.
  static const double compactWidth = 360;

  /// Au-dessus de cette largeur, le contenu est centré et plafonné.
  static const double maxContentWidth = 560;

  /// Largeur de contenu utilisable pour [context] (marges latérales incluses).
  static double contentWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final padding = horizontalPadding(context);
    return math.max(0, width - padding * 2);
  }

  /// Marge latérale : réduite sur très petit écran, confortable sinon.
  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width < compactWidth ? 16 : 24;
  }

  /// Largeur plafonnée du contenu, centrée sur grand écran.
  static double cappedWidth(BuildContext context, {double maxWidth = maxContentWidth}) {
    return math.min(contentWidth(context), maxWidth);
  }

  /// Taille du bouton circulaire de connexion : jamais plus large que
  /// l'écran, jamais plus petite que le geste tactile confortable.
  static double connectionButtonSize(BuildContext context) {
    final available = contentWidth(context);
    final byWidth = available * 0.62;
    return byWidth.clamp(168.0, 220.0).toDouble();
  }

  /// Taille d'un badge circulaire décoratif, bornée par l'écran disponible.
  static double badgeSize(BuildContext context, {double desired = 156, double min = 112}) {
    final available = contentWidth(context) - 48;
    return math.min(desired, math.max(min, available)).clamp(min, desired).toDouble();
  }

  /// Nombre de colonnes pour une grille de cartes selon la largeur.
  static int gridColumns(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < compactWidth) return 1;
    if (width < 600) return 2;
    return 2;
  }
}
