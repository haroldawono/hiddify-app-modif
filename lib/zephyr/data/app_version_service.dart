import 'package:hiddify/zephyr/data/zephyr_api_client.dart';

/// Décision de mise à jour renvoyée par le serveur Zéphyr
/// (`GET /v1/app-version`, voir zephyr_api.py).
class AppVersionInfo {
  const AppVersionInfo({
    required this.minVersionCode,
    required this.latestVersionCode,
    required this.forceUpdate,
    required this.url,
    required this.message,
  });

  factory AppVersionInfo.fromJson(Map<String, dynamic> json) {
    int code(Object? value) => value is num ? value.toInt() : int.tryParse('$value') ?? 0;
    return AppVersionInfo(
      minVersionCode: code(json['minVersionCode']),
      latestVersionCode: code(json['latestVersionCode']),
      forceUpdate: json['forceUpdate'] == true,
      url: '${json['url'] ?? ''}'.trim(),
      message: '${json['message'] ?? ''}'.trim(),
    );
  }

  final int minVersionCode;
  final int latestVersionCode;
  final bool forceUpdate;
  final String url;
  final String message;

  /// Aucune consigne serveur exploitable : on ne bloque jamais l'utilisateur.
  bool get isEmpty => minVersionCode <= 0 && latestVersionCode <= 0 && !forceUpdate;
}

/// Résultat du contrôle au démarrage pour un code de version donné.
enum AppUpdateDecision {
  /// Rien à signaler : version à jour, ou serveur muet.
  upToDate,

  /// Une version plus récente existe, sans obligation pour l'instant.
  notify,

  /// L'utilisateur a refusé 5 fois : l'application est bloquée
  /// tant qu'elle n'est pas mise à jour. C'est le super-administrateur
  /// qui décide, côté serveur, quelle version devient obligatoire.
  blocked,
}

/// Règle pure, testable sans réseau :
/// - notification dès que `latest > current` ou `current < min` ;
/// - blocage uniquement si une version minimale est imposée par le serveur
///   (`minVersionCode > 0` ou `forceUpdate`) ET que l'utilisateur a
///   explicitement refusé la mise à jour 5 fois pour cette même version.
AppUpdateDecision decideAppUpdate({
  required int currentVersionCode,
  required AppVersionInfo info,
  required int refusalsForMinVersion,
}) {
  if (info.isEmpty) return AppUpdateDecision.upToDate;
  final hasNewer = info.latestVersionCode > currentVersionCode;
  final belowMin = info.minVersionCode > 0 && currentVersionCode < info.minVersionCode;
  if (!hasNewer && !belowMin) return AppUpdateDecision.upToDate;
  final mandatory = info.forceUpdate || belowMin;
  if (mandatory && refusalsForMinVersion >= AppVersionService.maxRefusals) {
    return AppUpdateDecision.blocked;
  }
  return AppUpdateDecision.notify;
}

/// Contrôle de version au démarrage contre `/v1/app-version`.
///
/// Le compteur de refus est persisté par l'appelant (SharedPreferences) :
/// il n'augmente que sur un refus explicite de l'utilisateur, jamais sur
/// une simple fermeture ou un échec réseau.
class AppVersionService {
  AppVersionService(this._api);

  final ZephyrApiClient _api;

  static const maxRefusals = 5;

  Future<AppVersionInfo> fetch() async {
    final json = await _api.get('/v1/app-version');
    return AppVersionInfo.fromJson(json);
  }

  AppUpdateDecision decide({
    required int currentVersionCode,
    required AppVersionInfo info,
    required int refusalsForMinVersion,
  }) => decideAppUpdate(
    currentVersionCode: currentVersionCode,
    info: info,
    refusalsForMinVersion: refusalsForMinVersion,
  );
}
