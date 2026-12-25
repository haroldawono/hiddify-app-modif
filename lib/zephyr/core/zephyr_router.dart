import 'package:hiddify/zephyr/features/seller/seller_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/domain/zephyr_flags.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/activation/activation_page.dart';
import 'package:hiddify/zephyr/features/blocked/blocked_page.dart';
import 'package:hiddify/zephyr/features/about/about_page.dart';
import 'package:hiddify/zephyr/features/home/home_page.dart';
import 'package:hiddify/zephyr/features/settings/settings_page.dart';
import 'package:hiddify/zephyr/features/settings/legal_pages.dart';
import 'package:hiddify/zephyr/features/onboarding/iphone_portal_page.dart';

import 'package:hiddify/zephyr/features/account/account_page.dart';
import 'package:hiddify/zephyr/features/account/devices_page.dart';
import 'package:hiddify/zephyr/features/account/profiles_page.dart';
import 'package:hiddify/zephyr/features/support/connection_journal_page.dart';
import 'package:hiddify/zephyr/features/support/support_page.dart';
import 'package:hiddify/zephyr/features/support/tools_pages.dart';
import 'package:hiddify/zephyr/features/sharing/sharing_page.dart';
import 'package:hiddify/zephyr/features/splash/splash_page.dart';
import 'package:hiddify/zephyr/features/gallery/zephyr_gallery_page.dart';

/// Redirection basée sur l'état de session Zéphyr.
/// - unknown → /splash
/// - signedOut → /activation (sauf si déjà sur /splash : le SplashPage gère la redirection après l'animation)
/// - active → /home
/// - blocked → /blocked
class ZephyrRedirect {
  static String? redirect(BuildContext context, GoRouterState state, ZephyrSession session) {
    return redirectForLocation(state.uri.path, session);
  }

  static String? redirectForLocation(String location, ZephyrSession session) {
    final target = _targetForSession(session);
    if (location == target) return null;
    // Laisse le splash s'afficher jusqu'au bout : le SplashPage redirige après son animation de 600 ms.
    if (location == '/splash') return null;
    // L'espace vendeur a sa propre connexion, contrôlée par le serveur.
    // Le portail iPhone est une page web externe : il doit aussi rester
    // accessible depuis l'écran d'activation, avant toute session.
    if (location == '/seller' || location == '/iphone') return null;
    if (RegExp('^/(account|support|sharing|about)').hasMatch(location) &&
        (session.status == ZephyrSessionStatus.active || session.status == ZephyrSessionStatus.blocked)) {
      return null;
    }
    switch (session.status) {
      case ZephyrSessionStatus.unknown:
      case ZephyrSessionStatus.signedOut:
      case ZephyrSessionStatus.blocked:
        return target;
      case ZephyrSessionStatus.active:
        // Les pages Zéphyr secondaires sont disponibles une fois la session active.
        if (location == '/home' || location == '/settings' || location == '/about' || location == '/zephyr-gallery') {
          return null;
        }
        return target;
    }
  }

  static String _targetForSession(ZephyrSession session) {
    switch (session.status) {
      case ZephyrSessionStatus.unknown:
        return '/splash';
      case ZephyrSessionStatus.signedOut:
        return '/activation';
      case ZephyrSessionStatus.active:
        return '/home';
      case ZephyrSessionStatus.blocked:
        return '/blocked';
    }
  }
}

/// Configuration des routes Zéphyr.
/// Quand ZephyrFlags.expertMode est false, les routes Hiddify sont masquées.
class ZephyrRouter {
  static final List<GoRoute> zephyrRoutes = <GoRoute>[
    GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
    GoRoute(path: '/activation', builder: (context, state) => const ActivationPage()),
    GoRoute(path: '/home', builder: (context, state) => const HomePage()),
    GoRoute(path: '/blocked', builder: (context, state) => const BlockedPage()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
    GoRoute(path: '/account', builder: (context, state) => const AccountPage()),
    GoRoute(path: '/account/devices', builder: (context, state) => const DevicesPage()),
    GoRoute(path: '/account/profiles', builder: (context, state) => const ProfilesPage()),
    GoRoute(path: '/support', builder: (context, state) => const SupportPage()),
    GoRoute(path: '/support/diagnostic', builder: (context, state) => const DiagnosticPage()),
    GoRoute(path: '/support/usage', builder: (context, state) => const UsagePage()),
    GoRoute(path: '/support/journal', builder: (context, state) => const ConnectionJournalPage()),
    GoRoute(path: '/sharing', builder: (context, state) => const SharingPage()),
    GoRoute(path: '/seller', builder: (context, state) => const SellerPage()),
    GoRoute(path: '/iphone', builder: (context, state) => const IphonePortalPage()),
    GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
    GoRoute(path: '/about/terms', builder: (context, state) => const TermsPage()),
    GoRoute(path: '/about/privacy', builder: (context, state) => const PrivacyPage()),
    if (ZephyrFlags.expertMode || kDebugMode)
      GoRoute(path: '/zephyr-gallery', builder: (context, state) => const ZephyrGalleryPage()),
  ];

  static String get initialLocation => '/splash';
}
