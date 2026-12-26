import 'package:material_ui/material_ui.dart';

/// Couleurs de la charte visuelle Zéphyr (thème sombre par défaut).
class ZColors {
  ZColors._();

  // Fonds sombre (par défaut)
  static const Color bg0 = Color(0xFF050A18);
  static const Color bg1 = Color(0xFF0A1330);
  static const Color bg2 = Color(0xFF10204A);

  // Surface verre
  static const Color surfaceGlass = Color(0x0F000000); // blanc 6 % avec bordure blanche 10 %

  // Accents
  static const Color accent = Color(0xFF3E8BFF);
  static const Color accent2 = Color(0xFF5DE0FF);
  static const Color accentOrange = Color(0xFFFF7A1A);
  static const Color accentGold = Color(0xFFFFC14D);

  // Texte
  static const Color text = Color(0xFFEAF2FF);
  static const Color textSecondary = Color(0xFF9FB2D6);

  // États
  static const Color connected = Color(0xFF5DE0FF);
  static const Color warning = Color(0xFFFFC261);
  static const Color error = Color(0xFFFF7A7A);

  // Thème clair « givré »
  static const Color lightBg0 = Color(0xFFF2F7FF);
  static const Color lightBg2 = Color(0xFFE3EEFF);
  static const Color lightSurface = Color(0xB3FFFFFF); // blanc 70 %
  static const Color lightBorder = Color(0xFFC9DBFF);
  static const Color lightText = Color(0xFF0B1530);
  static const Color lightTextSecondary = Color(0xFF4A5F86);
}

/// Dégradé de fond vertical bg0 vers bg2 (thème sombre).
class ZGradientBackground extends StatelessWidget {
  const ZGradientBackground({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [ZColors.bg0, ZColors.bg1, ZColors.bg2],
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
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [ZColors.lightBg0, ZColors.lightBg2],
        ),
      ),
      child: child,
    );
  }
}

/// Thème Zéphyr : fournit lightTheme et darkTheme à partir de ZColors.
class ZephyrTheme {
  ZephyrTheme._();

  static ThemeData lightTheme({ColorScheme? systemColorScheme}) {
    final scheme = ColorScheme.light(
      primary: ZColors.accent,
      secondary: ZColors.accent2,
      surface: ZColors.lightSurface,
      background: ZColors.lightBg0,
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
        displayLarge: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: ZColors.lightText,
        ),
        titleLarge: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: ZColors.lightText,
        ),
        bodyLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.lightText),
        bodyMedium: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.lightTextSecondary),
        labelLarge: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ZColors.lightText),
      ),
    );
  }

  static ThemeData darkTheme({ColorScheme? systemColorScheme}) {
    final scheme = ColorScheme.dark(
      primary: ZColors.accent,
      secondary: ZColors.accent2,
      surface: ZColors.bg1,
      background: ZColors.bg0,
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
        displayLarge: const TextStyle(
          fontFamily: 'Sora',
          fontSize: 32,
          fontWeight: FontWeight.w700,
          color: ZColors.text,
        ),
        titleLarge: const TextStyle(fontFamily: 'Sora', fontSize: 20, fontWeight: FontWeight.w600, color: ZColors.text),
        bodyLarge: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.text),
        bodyMedium: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: ZColors.textSecondary),
        labelLarge: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ZColors.text),
      ),
    );
  }
}
