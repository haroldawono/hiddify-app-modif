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
  // Marque produit Zéphyr : ne pas remettre « Hiddify » (ancien nom du socle).
  String get appTitle => 'Zéphyr';
}

class Pages {
  const Pages();

  About get about => const About();
  Activation get activation => const Activation();
  Blocked get blocked => const Blocked();
  Home get home => const Home();
  Settings get settings => const Settings();
  Splash get splash => const Splash();
}

class Splash {
  const Splash();
  String get tagline => 'Ton accès internet, simplement.';
  String get loading => 'Vérification de ta session…';
  String get errorTitle => 'Impossible de vérifier ta session';
  String get errorMessage => 'Quelque chose n’a pas fonctionné au démarrage. Vérifie ta connexion, puis réessaie.';
  String get retry => 'Réessayer';
}

class About {
  const About();
  String get title => 'À propos';
  String get tagline => 'Ton accès internet, simplement.';
  String get createdBy => 'Conçu et exploité par l’équipe Zéphyr (Spectre Zones).';
  String get description =>
      'Zéphyr connecte ton téléphone au réseau VPN Spectre Zones. Ta clé active ton forfait ; '
      'le quota et la durée démarrent à la première activation sur ton appareil.';
  String get supportTitle => 'Besoin d’aide ?';
  String get supportMessage => 'Un problème de connexion, de quota ou de clé ? Le support te répond directement.';
  String get openSupport => 'Ouvrir le support';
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
  String get intro => 'Retrouve ici ton compte, ton appareil et les informations utiles de ton forfait.';
  String get accountTitle => 'Mon compte';
  String get accountSubtitle => 'Forfait, quota, appareils liés';
  String get supportTitle => 'Aide et diagnostic';
  String get supportSubtitle => 'Guides, diagnostic de connexion et usage';
  String get sharingTitle => 'Partage de connexion';
  String get sharingSubtitle => 'Partager ton accès avec un autre appareil';
  String get aboutTitle => 'À propos de Zéphyr';
  String get aboutSubtitle => 'Version et informations sur l’application';
}

/// Provider de traductions pour Zéphyr (version synchrone, sans génération de code).
final translationsProvider = Provider<Translations>((ref) {
  return const Translations();
});
