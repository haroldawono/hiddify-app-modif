import 'package:material_ui/material_ui.dart';

/// Couleurs de la charte visuelle Zéphyr (thème sombre par défaut).
class ZColors {
  ZColors._();

  // Fonds Zéphyr : bleu nuit, ardoise et profondeur violette très discrète.
  static const Color bg0 = Color(0xFF050A18);
  static const Color bg1 = Color(0xFF0A1330);
  static const Color bg2 = Color(0xFF10204A);

  // Surface verre
  static const Color surfaceGlass = Color(0x0FFFFFFF); // blanc 6 % avec bordure blanche 10 %

  // Accents
  static const Color accent = Color(0xFF3E8BFF);
  static const Color accent2 = Color(0xFF5DE0FF);
  static const Color accentBlue = Color(0xFF3E8BFF);
  static const Color champagne = Color(0xFFD7C18A);
  static const Color surface = Color(0xFF10121C);
  static const Color surfaceRaised = Color(0xFF10121C);
  static const Color border = Color(0x1AFFFFFF);

  // Texte
  static const Color text = Color(0xFFEAF2FF);
  static const Color textSecondary = Color(0xFF9FB2D6);

  // États
  static const Color connected = Color(0xFF5DE0FF);
  static const Color success = Color(0xFF35D07F);
  static const Color warning = Color(0xFFFFC261);
  static const Color error = Color(0xFFFF7A7A);
  static const Color flamme1 = Color(0xFFFF7A1A);
  static const Color flamme2 = Color(0xFFFF5C9A);
  static const Color flamme3 = Color(0xFFFFC23D);
  static const Color violet = Color(0xFFA78BFA);
  static const Color rose = Color(0xFFFF5C9A);

  // Thème clair « givré »
  static const Color lightBg0 = Color(0xFFF4F7FF);
  static const Color lightBg2 = Color(0xFFE7EEFF);
  static const Color lightSurface = Color(0xB3FFFFFF); // blanc 70 %
  static const Color lightBorder = Color(0xFFC8D7F4);
  static const Color lightText = Color(0xFF0C1630);
  static const Color lightTextSecondary = Color(0xFF53678F);
}

/// Dégradé de fond vertical bg0 vers bg2 (thème sombre).
class ZGradientBackground extends StatelessWidget {
  const ZGradientBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ZColors.bg0, ZColors.bg1, ZColors.bg2],
        ),
      ),
      child: child,
    );
  }
}

/// Dégradé de fond clair « givré ».
class ZLightGradientBackground extends StatelessWidget {
  const ZLightGradientBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [ZColors.lightBg0, ZColors.lightBg2],
        ),
      ),
      child: child,
    );
  }
}

/// Thème Zéphyr : fournit lightTheme et darkTheme à partir de ZColors.
class ZephyrTheme {
  ZephyrTheme._();

  static const Map<String, Color> accents = {
    'feu': Color(0xFFFF7A1A),
    'emeraude': Color(0xFF00E5A8),
    'ocean': Color(0xFF3E8BFF),
    'violet': Color(0xFFA78BFA),
    'rose': Color(0xFFFF5C9A),
    'or': Color(0xFFFFC23D),
  };

  static Color accentFor(String name) => accents[name] ?? accents['ocean']!;
  static Color accentHighlight(Color color) =>
      HSLColor.fromColor(color).withLightness((HSLColor.fromColor(color).lightness + 0.18).clamp(0.0, 0.92)).toColor();

  static ThemeData lightTheme({ColorScheme? systemColorScheme, Color? accent}) {
    final primary = accent ?? ZColors.accent;
    final secondary = accentHighlight(primary);
    final scheme = ColorScheme.light(
      primary: primary,
      secondary: secondary,
      surface: ZColors.lightSurface,
      error: ZColors.error,
      onPrimary: ZColors.lightText,
      onSecondary: ZColors.lightText,
      onSurface: ZColors.lightText,
      onError: ZColors.lightText,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ZColors.lightBg0,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontFamily: 'Sora',
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: ZColors.lightText,
        ),
        titleLarge: TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w600, color: ZColors.lightText),
        bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.lightText),
        bodyMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.lightTextSecondary),
        labelLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ZColors.lightText),
      ),
    );
  }

  static ThemeData darkTheme({ColorScheme? systemColorScheme, Color? accent}) {
    final primary = accent ?? ZColors.accent;
    final secondary = accentHighlight(primary);
    final scheme = ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: ZColors.bg1,
      error: ZColors.error,
      onPrimary: ZColors.text,
      onSecondary: ZColors.text,
      onSurface: ZColors.text,
      onError: ZColors.text,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: ZColors.bg0,
      fontFamily: 'Plus Jakarta Sans',
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontFamily: 'Sora', fontSize: 32, fontWeight: FontWeight.w700, color: ZColors.text),
        titleLarge: TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w600, color: ZColors.text),
        bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.text),
        bodyMedium: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.textSecondary),
        labelLarge: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ZColors.text),
      ),
    );
  }
}
