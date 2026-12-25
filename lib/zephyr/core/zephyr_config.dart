/// Configuration publique de l’application Zéphyr.
class ZephyrConfig {
  ZephyrConfig._();

  /// URL WhatsApp du support officiel Zéphyr (+237 697 85 11 40).
  static const String supportWhatsApp = 'https://wa.me/237697851140';

  /// Base de l'API Zéphyr réelle (zephyr_api.py, lot 2).
  ///
  /// À REMPLACER avant la première activation réelle : c'est l'adresse
  /// publique servie par Caddy devant le service zephyr-api (127.0.0.1:8190
  /// en interne sur le VPS). Ne JAMAIS mettre une adresse http:// en
  /// production, ni l'IP brute du VPS : le téléphone doit valider un
  /// certificat TLS sur un vrai nom de domaine.
  ///
  /// Valeur actuelle : 'https://zephyr.spectrezones.top'
  static const String apiBaseUrl = String.fromEnvironment(
    'ZEPHYR_API_BASE_URL',
    defaultValue: 'https://zephyr.spectrezones.top',
  );

  /// Portail web iPhone servi par le même serveur que l'API
  /// (route GET /iphone de zephyr_api.py). Dérivé de [apiBaseUrl] pour
  /// ne jamais pointer vers un domaine différent de celui de l'API.
  static String get iphonePortalUrl => '${apiBaseUrl.replaceAll(RegExp(r'/+$'), '')}/iphone';
}
