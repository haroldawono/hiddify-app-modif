import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Stub de traductions pour le module Zéphyr.
/// En attendant la génération slang/riverpod, fournit une structure minimale
/// avec les clés utilisées par les pages Zéphyr.
class Translations {
  const Translations();

  Common get common => const Common();
  Pages get pages => const Pages();
}

class Common {
  const Common();
  String get appTitle => 'Hiddify';
}

class Pages {
  const Pages();

  About get about => const About();
  Activation get activation => const Activation();
  Blocked get blocked => const Blocked();
  Home get home => const Home();
  Settings get settings => const Settings();
}

class About {
  const About();
  String get title => 'À propos';
  String get createdBy => 'Créé par Hiddify';
  String get comingSoon => 'Bientôt disponible';
}

class Activation {
  const Activation();
  String get title => 'Activation';
  String get subtitle => 'Entrez votre clé de licence';
  String get fieldLabel => 'Clé de licence';
  String get placeholder => 'ZP-XXXX-XXXX';
  String get formatHint => 'Format : ZP-XXXX-XXXX';
  String get paste => 'Coller';
  String get clear => 'Effacer';
  String get success => 'Activé !';
  String get activateButton => 'Activer';
  String get loading => 'Activation en cours…';
  String get needKey => 'Besoin d\'une clé ?';
  String get contactUs => 'Contacter le support';
  Errors get errors => const Errors();
}

class Errors {
  const Errors();
  String get invalidKey => 'Clé invalide';
  String get expiredKey => 'Clé expirée';
  String get alreadyBoundToAnotherDevice => 'Clé déjà liée à un autre appareil';
  String get suspendedKey => 'Clé suspendue';
  String get quotaExhausted => 'Quota épuisé';
  String get network => 'Erreur réseau';
  String get server => 'Erreur serveur';
}

class Blocked {
  const Blocked();
  // Textes alignés sur assets/translations/fr.i18n.json (pages.blocked) :
  // ce stub synchrone est utilisé par les écrans home/blocked/splash/about/
  // settings/gallery, les textes doivent rester identiques aux traductions
  // officielles pour ne pas afficher deux vocabulaires différents selon
  // l'écran (activation utilise slang, ces écrans utilisent ce stub).
  String get expiredTitle => 'Ton forfait est terminé';
  String get expiredMessage => 'Renouvelle ta licence pour te reconnecter.';
  String get quotaTitle => 'Tes données sont épuisées';
  String get quotaMessage => 'Ton quota est atteint. Renouvelle ta licence pour continuer.';
  String get suspendedTitle => 'Accès suspendu';
  String get suspendedMessage => 'Ta licence est suspendue. Contacte le support.';
  String get revokedTitle => 'Licence retirée';
  String get revokedMessage => 'Cette licence n’est plus valide sur ce téléphone.';
  String get deviceTitle => 'Licence utilisée sur un autre téléphone';
  String get deviceMessage => 'Cette clé est maintenant liée à un autre téléphone.';
  String get defaultTitle => 'Accès indisponible';
  String get defaultMessage => 'Vérifie ta licence pour continuer.';
  String get newKey => 'Saisir une nouvelle clé';
  String get contactSupport => 'Contacter le support';
}

class Home {
  const Home();
  String get title => 'Accueil';
  String get connected => 'Connecté';
  String get connecting => 'Connexion…';
  String get waiting => 'Recherche du réseau…';
  String get noAvailableProxies => 'Aucun proxy disponible';
  String get hotReloading => 'Mise à jour de la connexion…';
  String get disconnecting => 'Déconnexion…';
  String get error => 'Erreur';
  String get errorRetry => 'Réessayer';
  // Aligné sur fr.i18n.json (pages.home.tapToConnect).
  String get tapToConnect => 'Touche pour te connecter';
  String get tunnelActive => 'Tunnel actif';
  String get tunnelInactive => 'Tunnel inactif';
  String get donneesIllimite => 'Illimité';
  String get donneesSur => 'sur {total}';
  String get settings => 'Paramètres';
  String get debugCoupureInvolontaire => 'Simuler coupure';
  String get debugQuota => 'Simuler quota épuisé';
  String get debugExpired => 'Simuler expiration';
  String get debugChangerCle => 'Changer de clé';
  String get infoCoupuresTitle => 'Informations coupures';
  String get infoCoupuresMessage => 'Détails sur les coupures de connexion.';
}

class Settings {
  const Settings();
  String get title => 'Paramètres';
  String get comingSoon => 'Bientôt disponible';
}

/// Provider de traductions pour Zéphyr (version synchrone, sans génération de code).
final translationsProvider = Provider<Translations>((ref) {
  return const Translations();
});
