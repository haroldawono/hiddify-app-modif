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
  String get expiredTitle => 'Forfait expiré';
  String get expiredMessage => 'Votre forfait a expiré.';
  String get quotaTitle => 'Quota épuisé';
  String get quotaMessage => 'Votre quota de données est épuisé.';
  String get suspendedTitle => 'Accès suspendu';
  String get suspendedMessage => 'Votre accès est suspendu.';
  String get revokedTitle => 'Accès révoqué';
  String get revokedMessage => 'Votre accès a été révoqué.';
  String get deviceTitle => 'Appareil';
  String get deviceMessage => 'Problème avec cet appareil.';
  String get defaultTitle => 'Accès bloqué';
  String get defaultMessage => 'Votre accès est bloqué.';
  String get newKey => 'Nouvelle clé';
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
  String get tapToConnect => 'Appuyez pour vous connecter';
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
