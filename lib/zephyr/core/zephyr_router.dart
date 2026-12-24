import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:hiddify/zephyr/domain/zephyr_flags.dart';
import 'package:hiddify/zephyr/domain/zephyr_session.dart';
import 'package:hiddify/zephyr/features/about/about_page.dart';
import 'package:hiddify/zephyr/features/account/account_page.dart';
import 'package:hiddify/zephyr/features/activation/activation_page.dart';
import 'package:hiddify/zephyr/features/blocked/blocked_page.dart';
import 'package:hiddify/zephyr/features/business/business_portal_page.dart';
import 'package:hiddify/zephyr/features/gallery/zephyr_gallery_page.dart';
import 'package:hiddify/zephyr/features/home/connection_journal_page.dart';
import 'package:hiddify/zephyr/features/home/live_home_page.dart';
import 'package:hiddify/zephyr/features/onboarding/iphone_portal_page.dart';
import 'package:hiddify/zephyr/features/onboarding/welcome_page.dart';
import 'package:hiddify/zephyr/features/account/profiles_page.dart';
import 'package:hiddify/zephyr/features/home/devices_page.dart';
import 'package:hiddify/zephyr/features/home/purchase_page.dart';
import 'package:hiddify/zephyr/features/settings/legal_pages.dart';
import 'package:hiddify/zephyr/features/settings/settings_page.dart';
import 'package:hiddify/zephyr/features/sharing/sharing_page.dart';
import 'package:hiddify/zephyr/features/splash/splash_page.dart';
import 'package:hiddify/zephyr/features/support/support_page.dart';
import 'package:hiddify/zephyr/features/support/tools_pages.dart';

/// Redirection basée sur l'état de session Zéphyr.
/// - unknown → /splash
/// - signedOut → /activation (l'utilisateur saisit sa clé)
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
    // L'activation est une route publique : un utilisateur déconnecté doit pouvoir saisir sa clé.
    // Sans cette exception, /activation est immédiatement redirigée vers /welcome et le bouton
    // semble ne rien faire.
    if (location == '/activation' || location == '/business' || location == '/iphone') return null;
    if (RegExp('^/(account|support|sharing)').hasMatch(location) &&
        (session.status == ZephyrSessionStatus.active || session.status == ZephyrSessionStatus.blocked)) {
      return null;
    }
    switch (session.status) {
      case ZephyrSessionStatus.unknown:
      case ZephyrSessionStatus.signedOut:
        return '/activation';
      case ZephyrSessionStatus.blocked:
        return target;
      case ZephyrSessionStatus.active:
        // Les pages Zéphyr secondaires sont disponibles une fois la session active.
        if (location == '/home' ||
            location == '/profiles' ||
            location == '/devices' ||
            location == '/purchase' ||
            location == '/settings' ||
            location == '/journal' ||
            location == '/legal/terms' ||
            location == '/legal/privacy' ||
            location == '/about' ||
            location == '/business' ||
            location == '/zephyr-gallery') {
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
    GoRoute(path: '/welcome', builder: (context, state) => const WelcomePage()),
    GoRoute(path: '/activation', builder: (context, state) => const ActivationPage()),
    GoRoute(path: '/iphone', builder: (context, state) => const IphonePortalPage()),
    GoRoute(path: '/business', builder: (context, state) => const BusinessPortalPage()),
    GoRoute(path: '/home', builder: (context, state) => const LiveHomePage()),
    GoRoute(path: '/profiles', builder: (context, state) => const ProfilesPage()),
    GoRoute(path: '/devices', builder: (context, state) => const DevicesPage()),
    GoRoute(path: '/purchase', builder: (context, state) => const PurchasePage()),
    GoRoute(path: '/blocked', builder: (context, state) => const BlockedPage()),
    GoRoute(path: '/settings', builder: (context, state) => const SettingsPage()),
    GoRoute(path: '/journal', builder: (context, state) => const ConnectionJournalPage()),
    GoRoute(path: '/legal/terms', builder: (context, state) => const TermsPage()),
    GoRoute(path: '/legal/privacy', builder: (context, state) => const PrivacyPage()),
    GoRoute(path: '/account', builder: (context, state) => const AccountPage()),
    GoRoute(path: '/support', builder: (context, state) => const SupportPage()),
    GoRoute(path: '/support/diagnostic', builder: (context, state) => const DiagnosticPage()),
    GoRoute(path: '/support/usage', builder: (context, state) => const UsagePage()),
    GoRoute(path: '/sharing', builder: (context, state) => const SharingPage()),
    GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
    if (ZephyrFlags.expertMode || kDebugMode)
      GoRoute(path: '/zephyr-gallery', builder: (context, state) => const ZephyrGalleryPage()),
  ];

  static String get initialLocation => '/splash';
}
