import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import 'package:hiddify/zephyr/domain/activation_models.dart';

/// Exception levée pour toute réponse d'erreur du vrai serveur zephyr_api.py.
///
/// Le serveur répond toujours `{"error": "<code>", "message": "<texte français>",
/// "requestId": "<hex>"}` (voir Handler.dispatch côté Python) : on garde le code,
/// le message déjà traduit et le requestId pour le support, sans jamais afficher
/// de détail technique au client final.
class ZephyrApiException implements Exception {
  const ZephyrApiException({required this.statusCode, required this.code, required this.message, this.requestId});

  final int statusCode;
  final String code;
  final String message;
  final String? requestId;

  /// Vrai si le serveur dit explicitement que X-Net (le panneau VPN) est
  /// injoignable ou mal configuré (voir classe XnetUnavailable côté serveur).
  bool get isVpnUnavailable => code == 'vpn_unavailable';

  bool get isAuthError => statusCode == 401;

  @override
  String toString() => 'ZephyrApiException($statusCode, $code, $message)';
}

/// Levée uniquement quand ce client ne peut pas joindre le serveur du tout
/// (DNS, TLS, délai dépassé) — à distinguer d'une ZephyrApiException, qui
/// signifie que le serveur a répondu mais a refusé l'opération.
class ZephyrNetworkException implements Exception {
  const ZephyrNetworkException(this.message);
  final String message;
  @override
  String toString() => 'ZephyrNetworkException($message)';
}

/// Client HTTP bas niveau vers l'API Zéphyr réelle.
///
/// IMPORTANT — ce client ne parle QU'à l'API Zéphyr (ex. https://api.spectrezones.top),
/// jamais directement à X-Net ni à Sing-box : c'est le serveur qui fait cet appel
/// (voir XnetAdapter côté Python). Le téléphone ne doit jamais recevoir PANEL_URL,
/// PANEL_ADMIN_USER/PASSWORD ni l'INBOUND_ID : ce ne sont pas des informations
/// que ce client manipule ni n'expose.
class ZephyrApiClient {
  ZephyrApiClient({required String baseUrl, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 10),
              // Le serveur renvoie toujours du JSON, même sur erreur (sauf "/" qui sert panel.html) :
              // on désactive la validation de statut de dio pour décider nous-mêmes via _unwrap.
              validateStatus: (_) => true,
              headers: const {'Accept': 'application/json'},
            ),
          );

  final Dio _dio;

  String? _deviceCode;

  /// À appeler une fois au démarrage avec le code appareil local (ZP-XXXXXX).
  /// Envoyé sur chaque requête en en-tête X-Device, en plus du champ
  /// deviceCode explicite sur les routes qui l'attendent dans le corps
  /// (le serveur accepte les deux, voir body.get("deviceCode") or headers.get("X-Device")).
  void setDeviceCode(String code) => _deviceCode = code;

  Future<Map<String, dynamic>> get(String path, {String? bearer, Map<String, dynamic>? query}) {
    return _send('GET', path, bearer: bearer, query: query);
  }

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? body, String? bearer}) {
    return _send('POST', path, body: body, bearer: bearer);
  }

  Future<List<dynamic>> getList(String path, {String? bearer, Map<String, dynamic>? query}) async {
    final result = await _sendRaw('GET', path, bearer: bearer, query: query);
    if (result is List) return result;
    throw const ZephyrNetworkException('Réponse inattendue du serveur (liste attendue).');
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? bearer,
    Map<String, dynamic>? query,
  }) async {
    final result = await _sendRaw(method, path, body: body, bearer: bearer, query: query);
    if (result is Map<String, dynamic>) return result;
    throw const ZephyrNetworkException('Réponse inattendue du serveur (objet attendu).');
  }

  Future<dynamic> _sendRaw(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? bearer,
    Map<String, dynamic>? query,
  }) async {
    final headers = <String, dynamic>{
      if (bearer != null) 'Authorization': 'Bearer $bearer',
      if (_deviceCode != null) 'X-Device': _deviceCode,
    };
    late final Response<dynamic> response;
    try {
      response = await _dio.request<dynamic>(
        path,
        data: body == null ? const <String, dynamic>{} : jsonEncode(body),
        queryParameters: query,
        options: Options(method: method, headers: headers, contentType: body != null ? 'application/json' : null),
      );
    } on DioException catch (e) {
      // Pas de réponse HTTP du tout : DNS, TLS, délai dépassé, pas de réseau...
      throw ZephyrNetworkException(_describeDioError(e));
    }

    final status = response.statusCode ?? 0;
    final data = response.data;
    if (status >= 200 && status < 300) {
      return data;
    }

    // Le serveur (ApiError -> Handler.dispatch) renvoie toujours ce format sur erreur.
    if (data is Map<String, dynamic>) {
      throw ZephyrApiException(
        statusCode: status,
        code: (data['error'] as String?) ?? 'unknown_error',
        message: (data['message'] as String?) ?? 'Erreur inconnue du serveur.',
        requestId: data['requestId'] as String?,
      );
    }
    throw ZephyrApiException(
      statusCode: status,
      code: 'unknown_error',
      message: 'Le serveur a répondu de façon inattendue (HTTP $status).',
    );
  }

  String _describeDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Le serveur Zéphyr met trop de temps à répondre.';
      case DioExceptionType.connectionError:
        return 'Impossible de joindre le serveur Zéphyr (réseau).';
      case DioExceptionType.badCertificate:
        return 'Le certificat du serveur Zéphyr est invalide — connexion refusée.';
      default:
        return 'Erreur réseau inattendue.';
    }
  }
}

/// Mappe une ligne de forfait renvoyée par le serveur (voir _public_plan côté
/// Python) vers le modèle PlanSnapshot de l'application.
///
/// Champs du serveur, EXACTEMENT comme vus dans zephyr_api.py::_public_plan :
///   id, subscriptionKey, keyTail, status, customerName, planName, deviceCode,
///   quotaBytes, usedBytes, remainingBytes, expiresAt, network, createdAt, startsAt
///
/// Deux écarts volontairement comblés ici plutôt que côté serveur :
///  - le serveur n'envoie jamais de limite de débit (`speedLimitKbps`) : X-Net ne
///    l'expose pas dans ce lot. On met donc toujours `null` ; si une limite de
///    débit par forfait est ajoutée côté serveur plus tard, décoder ici le champ
///    qu'il ajoutera (ne jamais inventer une valeur).
///  - `network` (serveur) correspond à `networkName` (app) : simple renommage.
PlanSnapshot planSnapshotFromJson(Map<String, dynamic> json) {
  return PlanSnapshot(
    subscriptionKey: json['subscriptionKey'] as String? ?? json['id'].toString(),
    planName: json['planName'] as String? ?? '',
    networkName: json['network'] as String? ?? '',
    status: _planStatusFromJson(json['status'] as String?),
    quotaTotalBytes: (json['quotaBytes'] as num?)?.toInt(),
    quotaUsedBytes: (json['usedBytes'] as num?)?.toInt() ?? 0,
    expiresAt: _parseServerDate(json['expiresAt'] as String?),
    speedLimitKbps: null, // Non fourni par le serveur dans ce lot — voir note ci-dessus.
  );
}

PlanStatus _planStatusFromJson(String? value) {
  switch (value) {
    case 'active':
      return PlanStatus.active;
    case 'expired':
      return PlanStatus.expired;
    case 'quotaExhausted':
      return PlanStatus.quotaExhausted;
    case 'suspended':
      return PlanStatus.suspended;
    case 'revoked':
      return PlanStatus.revoked;
    case 'available':
      return PlanStatus.available;
    case 'selected':
      return PlanStatus.selected;
    case 'legacy_unverified':
      return PlanStatus.legacyUnverified;
    default:
      // Un état serveur inconnu ne doit jamais planter l'app ni être interprété
      // comme "actif" : on le traite comme suspendu (le plus sûr : bloque l'usage
      // sans prétendre à tort qu'il est révoqué/expiré).
      return PlanStatus.suspended;
  }
}

/// Le serveur formate ses dates en ISO-8601 UTC se terminant par "Z"
/// (voir fonction iso() côté Python) : DateTime.parse les gère nativement.
DateTime? _parseServerDate(String? value) {
  if (value == null || value.isEmpty) return null;
  try {
    return DateTime.parse(value);
  } on FormatException {
    return null;
  }
}
