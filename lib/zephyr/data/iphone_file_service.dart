import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:hiddify/zephyr/data/zephyr_api_client.dart';

/// Fichier verrouillé et informations d'activation renvoyés par l'API Zéphyr.
/// Le serveur est seul autorisé à appeler NPV Tunnel Creator et à détenir sa clé.
class IphoneFileArtifact {
  const IphoneFileArtifact({
    required this.bytes,
    required this.activationKey,
    required this.deviceCode,
    this.activationUrl,
    this.displayMessage,
  });

  final Uint8List bytes;
  final String activationKey;
  final String deviceCode;
  final String? activationUrl;

  /// Message automatique intégré au fichier par le serveur (réseau, client,
  /// solde, expiration — une information par ligne). Null si le serveur ne
  /// le renvoie pas.
  final String? displayMessage;

  factory IphoneFileArtifact.fromJson(Map<String, dynamic> json) {
    final encoded = _encodedFile(json);
    if (encoded == null || encoded.isEmpty) {
      throw const FormatException('Le serveur n’a pas renvoyé le fichier NPVS.');
    }

    late final Uint8List bytes;
    try {
      bytes = Uint8List.fromList(base64Url.decode(base64Url.normalize(encoded)));
    } on FormatException {
      throw const FormatException('Le fichier NPVS renvoyé par le serveur est illisible.');
    }

    final declaredVersion = _wireVersion(json);
    final isNpvsV6 =
        bytes.length >= 5 &&
        ascii.decode(bytes.sublist(0, 4), allowInvalid: true) == 'NPVS' &&
        bytes[4] == 6 &&
        (declaredVersion == null || declaredVersion == 6);
    if (!isNpvsV6) {
      throw const FormatException('Le serveur n’a pas renvoyé un fichier NPVS v6 verrouillé.');
    }

    final activationKey = _nonEmptyString(json['activationKey']);
    final deviceCode = _nonEmptyString(json['deviceCode']);
    if (activationKey == null || deviceCode == null) {
      throw const FormatException('Les informations d’activation sont absentes de la réponse serveur.');
    }

    return IphoneFileArtifact(
      bytes: bytes,
      activationKey: activationKey,
      deviceCode: deviceCode,
      activationUrl: _nonEmptyString(json['activationUrl']),
      displayMessage: _nonEmptyString(json['displayMessage']),
    );
  }

  static String? _encodedFile(Map<String, dynamic> json) {
    Object? candidate = json['npvsFile'] ?? json['file'];
    if (candidate is Map) {
      candidate = candidate['contentBase64Url'] ?? candidate['base64Url'] ?? candidate['file'];
    }
    if (candidate is String) return candidate;

    final configs = json['configs'];
    if (configs is List && configs.isNotEmpty && configs.first is Map) {
      final config = configs.first as Map;
      final file = config['file'];
      if (file is String) return file;
    }
    return null;
  }

  static int? _wireVersion(Map<String, dynamic> json) {
    final value = json['wireVersion'] ?? json['version'];
    if (value is int) return value;
    if (value is num) return value.toInt();
    final configs = json['configs'];
    if (configs is List && configs.isNotEmpty && configs.first is Map) {
      final item = configs.first as Map;
      final nested = item['wireVersion'] ?? item['version'];
      if (nested is int) return nested;
      if (nested is num) return nested.toInt();
    }
    return null;
  }

  static String? _nonEmptyString(Object? value) {
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

/// Orchestration client-side de la route vendeur; aucun appel direct au Creator API.
class IphoneFileService {
  const IphoneFileService({required this.api});

  final ZephyrApiClient api;

  static String _newIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(24, (_) => random.nextInt(256));
    return base64Url.encode(bytes).replaceAll('=', '');
  }

  Future<IphoneFileArtifact> create({
    required String token,
    required String clientName,
    required String recipientPublicKey,
    required double quotaGb,
    required int durationDays,
  }) async {
    final response = await api.post(
      '/v1/reseller/iphone-file',
      bearer: token,
      body: {
        'idempotencyKey': _newIdempotencyKey(),
        'customerName': clientName,
        'planName':
            'iPhone · ${quotaGb.toStringAsFixed(quotaGb.truncateToDouble() == quotaGb ? 0 : 2)} Go · $durationDays jours',
        'gigabytes': quotaGb,
        'days': durationDays,
        'recipientPublicKey': recipientPublicKey,
        'activationMode': 'deferred',
      },
    );
    return IphoneFileArtifact.fromJson(response);
  }
}
