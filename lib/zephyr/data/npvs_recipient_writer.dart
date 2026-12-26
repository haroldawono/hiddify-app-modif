import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:pointycastle/export.dart';

/// Builds a recipient-locked NPVS v5 file entirely on-device.
///
/// The creator key is generated per file and only makes the envelope
/// self-consistent. It is not a certified publisher/NPV identity. Private
/// keys and content keys remain in memory and are never logged or persisted.
class NpvsRecipientWriter {
  NpvsRecipientWriter({Random? random}) : _random = random ?? Random.secure();

  static const int maxFileBytes = 4 * 1024 * 1024;
  static const int maxMetadataBytes = 1024 * 1024;
  static const int maxFieldBytes = 1024 * 1024;
  static const int maxFields = 65534;
  static const int maxNameBytes = 256;
  static const int maxDisplayMessageBytes = 4096;

  static final ECDomainParameters _curve = ECCurve_secp256r1();
  static const List<int> _fieldKeyLabel = <int>[
    ...[78, 80, 86, 45, 102, 105, 101, 108, 100, 115, 45, 118, 49, 47, 102, 105, 101, 108, 100, 47],
  ];
  static const List<int> _recordAadLabel = <int>[
    78,
    80,
    86,
    45,
    102,
    105,
    101,
    108,
    100,
    115,
    45,
    118,
    49,
    47,
    114,
    101,
    99,
    111,
    114,
    100,
    47,
  ];
  static const List<int> _inventoryLabel = <int>[
    78,
    80,
    86,
    45,
    102,
    105,
    101,
    108,
    100,
    115,
    45,
    118,
    49,
    47,
    105,
    110,
    118,
    101,
    110,
    116,
    111,
    114,
    121,
    47,
  ];

  final Random _random;

  /// Creates an NPVS v5 file for one canonical compressed P-256 recipient key.
  ///
  /// [document] must have the shape `{'configs': [...]}` and non-empty config
  /// objects. Optional client/creator/quota values are only included in the
  /// human-readable `displayMessage`; they are not verified identities and
  /// the format does not enforce the quota.
  Uint8List write({
    required Map<String, Object?> document,
    required String recipientPublicKey,
    required DateTime issuedAt,
    Object? expiresAt,
    String? displayMessage,
    String? clientName,
    String? creatorName,
    num? quotaGb,
  }) {
    final recipient = _decodeRecipient(recipientPublicKey);
    final issuedAtString = issuedAt.toUtc().toIso8601String();
    final policy = <String, Object?>{
      'onlyMobileNetwork': false,
      'attestationLevel': '',
      'expiresAt': expiresAt,
      'displayMessage': _makeDisplayMessage(
        displayMessage: displayMessage,
        clientName: clientName,
        creatorName: creatorName,
        quotaGb: quotaGb,
      ),
      'customServerMessage': '',
      'configVersion': 2,
    };

    _validateStringBytes(issuedAtString, 128, 'issuedAt');
    _validateJsonValue(policy, 'policy');
    final metadata = <String, Object?>{'issuedAt': issuedAtString, 'policy': policy};
    final metadataBytes = _canonicalJsonBytes(metadata);
    if (metadataBytes.length > maxMetadataBytes) {
      throw ArgumentError.value(metadataBytes.length, 'metadata', 'Metadata exceeds the 1 MiB limit');
    }

    final configValues = document['configs'];
    if (configValues is! List || configValues.isEmpty) {
      throw ArgumentError.value(configValues, 'document', 'configs must be a non-empty list');
    }
    if (document.keys.any((key) => key != 'configs')) {
      throw ArgumentError.value(document.keys, 'document', 'Only the configs top-level member is supported');
    }
    for (var i = 0; i < configValues.length; i++) {
      if (configValues[i] is! Map) {
        throw ArgumentError.value(configValues[i], 'document', 'Each config must be an object');
      }
    }
    _validateJsonValue(document, 'document');

    final leaves = <Object?>[];
    final layout = _layoutNode(document, leaves);
    if (leaves.isEmpty) {
      throw ArgumentError.value(document, 'document', 'The document must contain at least one scalar leaf');
    }
    if (leaves.length > maxFields) {
      throw ArgumentError.value(leaves.length, 'document', 'Too many scalar fields');
    }
    final scalarBytes = <Uint8List>[];
    for (final leaf in leaves) {
      final bytes = _canonicalJsonBytes(leaf);
      if (bytes.length > maxFieldBytes) {
        throw ArgumentError.value(bytes.length, 'document', 'A field exceeds the 1 MiB limit');
      }
      scalarBytes.add(bytes);
    }
    final layoutBytes = _canonicalJsonBytes(layout);
    if (layoutBytes.length > maxFieldBytes) {
      throw ArgumentError.value(layoutBytes.length, 'document', 'The layout exceeds the 1 MiB limit');
    }

    final configId = _randomBytes(16);
    // The decoder recomputes the field context from the metadata nonce
    // stored after the header, so both must be the same nonce.
    final metadataNonce = _randomBytes(12);
    final creatorScalar = _randomScalar();
    final creatorPublicPoint = _curve.G * creatorScalar;
    final creatorPublic = creatorPublicPoint!.getEncoded();
    final creatorFingerprint = _digest(creatorPublic);
    final sourceHeader = <String, Object?>{
      'v': 5,
      'configId': _base64Url(configId),
      'issuedAt': issuedAtString,
      'creator': <String, Object?>{'fp': _base64Url(creatorFingerprint), 'pk': _base64Url(creatorPublic)},
      'policy': policy,
      'recipients': null,
    };
    final sourceContext = _digest(
      _concat(<List<int>>[utf8.encode('NPVS-v5/source-fields-v1/'), _canonicalJsonBytes(sourceHeader), metadataNonce]),
    );

    final dek = _randomBytes(32);
    final inventoryBody = _makeInventoryBody(
      dek: dek,
      context: sourceContext,
      scalarBytes: scalarBytes,
      layoutBytes: layoutBytes,
    );

    final wrappingNonce = _randomBytes(12);
    var ephemeralScalar = _randomScalar();
    while (ephemeralScalar == creatorScalar) {
      ephemeralScalar = _randomScalar();
    }
    final ephemeralPublic = (_curve.G * ephemeralScalar)!.getEncoded();
    final ecdh = ECDHBasicAgreement()..init(ECPrivateKey(ephemeralScalar, _curve));
    final sharedX = _bigIntToBytes(ecdh.calculateAgreement(recipient), 32);
    final recipientFingerprint = _digest(recipient.Q!.getEncoded());
    final wrappingKey = _hkdf(
      ikm: sharedX,
      salt: recipientFingerprint,
      info: _concat(<List<int>>[utf8.encode('NPVS-v1-wrap'), configId]),
      length: 32,
    );
    final wrappedDek = _aeadEncrypt(
      algorithm: 'AES/GCM',
      key: wrappingKey,
      nonce: wrappingNonce,
      aad: recipientFingerprint,
      plaintext: dek,
      macBits: 128,
    );
    if (wrappedDek.length != 48) {
      throw StateError('AES-GCM returned an invalid wrapped content key');
    }
    final recipientRecord = _concat(<List<int>>[
      recipientFingerprint,
      ephemeralPublic,
      wrappingNonce,
      wrappedDek.sublist(0, 32),
      wrappedDek.sublist(32),
    ]);
    if (recipientRecord.length != 125) {
      throw StateError('Invalid recipient record length');
    }

    final metadataKey = _hkdf(ikm: dek, salt: metadataNonce, info: utf8.encode('NPVS-v5/metadata'), length: 32);
    final compactPrefix = _concat(<List<int>>[
      <int>[1],
      configId,
      creatorPublic,
      <int>[0],
      _u16(1),
      recipientRecord,
    ]);
    final metadataCiphertext = _aeadEncrypt(
      algorithm: 'ChaCha20-Poly1305',
      key: metadataKey,
      nonce: metadataNonce,
      aad: compactPrefix,
      plaintext: metadataBytes,
      macBits: 128,
    );
    final header = _concat(<List<int>>[compactPrefix, _u32(metadataCiphertext.length), metadataCiphertext]);

    final unsignedFile = _concat(<List<int>>[
      ascii.encode('NPVS'),
      <int>[5],
      _u32(header.length),
      header,
      metadataNonce,
      _u32(inventoryBody.length),
      inventoryBody,
    ]);
    if (unsignedFile.length + 64 > maxFileBytes) {
      throw ArgumentError.value(unsignedFile.length + 64, 'document', 'NPVS file exceeds the 4 MiB decoder limit');
    }

    final signingRandom = FortunaRandom()..seed(KeyParameter(_randomBytes(32)));
    final signer = Signer('SHA-256/ECDSA')
      ..init(true, ParametersWithRandom(PrivateKeyParameter(ECPrivateKey(creatorScalar, _curve)), signingRandom));
    final signature = signer.generateSignature(Uint8List.fromList(unsignedFile)) as ECSignature;
    final encodedSignature = _concat(<List<int>>[_bigIntToBytes(signature.r, 32), _bigIntToBytes(signature.s, 32)]);
    final result = Uint8List.fromList(_concat(<List<int>>[unsignedFile, encodedSignature]));
    if (result.length > maxFileBytes) {
      throw ArgumentError.value(result.length, 'document', 'NPVS file exceeds the 4 MiB decoder limit');
    }
    return result;
  }

  String _makeDisplayMessage({
    required String? displayMessage,
    required String? clientName,
    required String? creatorName,
    required num? quotaGb,
  }) {
    for (final entry in <String, String?>{
      'clientName': clientName,
      'creatorName': creatorName,
      'displayMessage': displayMessage,
    }.entries) {
      if (entry.value != null) _validateStringBytes(entry.value!, maxDisplayMessageBytes, entry.key);
    }
    if (quotaGb != null && (!quotaGb.isFinite || quotaGb < 0)) {
      throw ArgumentError.value(quotaGb, 'quotaGb', 'Quota must be a finite non-negative number');
    }
    final parts = <String>[];
    if (displayMessage != null && displayMessage.isNotEmpty) parts.add(displayMessage);
    if (clientName != null && clientName.isNotEmpty) parts.add('Client: $clientName');
    if (creatorName != null && creatorName.isNotEmpty) parts.add('Créateur: $creatorName');
    if (quotaGb != null) parts.add('Quota: $quotaGb Go');
    final message = parts.join(' · ');
    _validateStringBytes(message, maxDisplayMessageBytes, 'displayMessage');
    return message;
  }

  ECPublicKey _decodeRecipient(String encoded) {
    if (!RegExp(r'^[A-Za-z0-9_-]{44}$').hasMatch(encoded)) {
      throw ArgumentError.value(
        encoded,
        'recipientPublicKey',
        'Expected canonical unpadded base64url for a 33-byte compressed P-256 point',
      );
    }
    late Uint8List bytes;
    try {
      bytes = Uint8List.fromList(base64Url.decode(base64Url.normalize(encoded)));
    } on FormatException {
      throw ArgumentError.value(encoded, 'recipientPublicKey', 'Invalid base64url key');
    }
    if (bytes.length != 33 || _base64Url(bytes) != encoded || (bytes[0] != 2 && bytes[0] != 3)) {
      throw ArgumentError.value(encoded, 'recipientPublicKey', 'Recipient key is not canonical compressed P-256 SEC1');
    }
    ECPoint? point;
    try {
      point = _curve.curve.decodePoint(bytes);
    } on Object {
      throw ArgumentError.value(encoded, 'recipientPublicKey', 'Recipient key is not a valid P-256 point');
    }
    if (point == null || point.isInfinity || !_bytesEqual(point.getEncoded(), bytes)) {
      throw ArgumentError.value(encoded, 'recipientPublicKey', 'Recipient key is not a valid canonical P-256 point');
    }
    return ECPublicKey(point, _curve);
  }

  Uint8List _makeInventoryBody({
    required Uint8List dek,
    required Uint8List context,
    required List<Uint8List> scalarBytes,
    required Uint8List layoutBytes,
  }) {
    final count = scalarBytes.length + 1;
    if (count > 0xffff) throw ArgumentError.value(count, 'document', 'Too many inventory records');
    final records = <List<int>>[];
    for (var i = 0; i < scalarBytes.length; i++) {
      records.add(_makeFieldRecord(fieldId: i + 1, plaintext: scalarBytes[i], dek: dek, context: context));
    }
    records.add(_makeFieldRecord(fieldId: 65535, plaintext: layoutBytes, dek: dek, context: context));
    final bodyWithoutHmac = _concat(<List<int>>[
      ascii.encode('NPF'),
      <int>[1],
      context,
      _u16(count),
      ...records,
    ]);
    final inventoryKey = _hkdf(
      ikm: dek,
      salt: context,
      info: _concat(<List<int>>[
        _inventoryLabel,
        <int>[0, 0],
      ]),
      length: 32,
    );
    final mac = HMac(SHA256Digest(), 64)..init(KeyParameter(inventoryKey));
    mac.update(bodyWithoutHmac, 0, bodyWithoutHmac.length);
    final hmac = Uint8List(32);
    mac.doFinal(hmac, 0);
    return Uint8List.fromList(_concat(<List<int>>[bodyWithoutHmac, hmac]));
  }

  List<int> _makeFieldRecord({
    required int fieldId,
    required Uint8List plaintext,
    required Uint8List dek,
    required Uint8List context,
  }) {
    if (plaintext.length > maxFieldBytes) throw ArgumentError('Inventory scalar/layout is too large');
    final encodedId = _u16(fieldId);
    final key = _hkdf(ikm: dek, salt: context, info: _concat(<List<int>>[_fieldKeyLabel, encodedId]), length: 32);
    final length = _u32(plaintext.length);
    final aad = _concat(<List<int>>[_recordAadLabel, context, encodedId, length]);
    final encrypted = _aeadEncrypt(
      algorithm: 'ChaCha20-Poly1305',
      key: key,
      nonce: Uint8List(12),
      aad: aad,
      plaintext: plaintext,
      macBits: 128,
    );
    return _concat(<List<int>>[encodedId, _u32(encrypted.length), encrypted]);
  }

  Object? _layoutNode(Object? value, List<Object?> leaves) {
    if (value is Map) {
      final result = <String, Object?>{};
      for (final entry in value.entries) {
        if (entry.key is! String) throw ArgumentError('JSON object keys must be strings');
        final key = entry.key as String;
        _validateStringBytes(key, maxNameBytes, 'field name');
        result[key] = _layoutNode(entry.value, leaves);
      }
      return result;
    }
    if (value is List) return value.map<Object?>((entry) => _layoutNode(entry, leaves)).toList(growable: false);
    if (leaves.length >= maxFields) throw ArgumentError('Too many scalar fields');
    final id = leaves.length + 1;
    leaves.add(value);
    return id;
  }

  Uint8List _canonicalJsonBytes(Object? value) => Uint8List.fromList(utf8.encode(jsonEncode(_canonicalize(value))));

  Object? _canonicalize(Object? value) {
    if (value == null || value is String || value is bool || value is int) return value;
    if (value is double) {
      if (!value.isFinite) throw ArgumentError('Non-finite JSON numbers are not supported');
      return value;
    }
    if (value is List) return value.map<Object?>((entry) => _canonicalize(entry)).toList(growable: false);
    if (value is Map) {
      final keys = <String>[];
      for (final key in value.keys) {
        if (key is! String) throw ArgumentError('JSON object keys must be strings');
        _validateStringBytes(key, maxNameBytes, 'field name');
        keys.add(key);
      }
      keys.sort(_compareUnicodeScalars);
      return <String, Object?>{for (final key in keys) key: _canonicalize(value[key])};
    }
    throw ArgumentError('Unsupported JSON value type: ${value.runtimeType}');
  }

  void _validateJsonValue(Object? value, String name) {
    // Canonicalization validates nested types, names, and finite numeric values.
    try {
      _canonicalJsonBytes(value);
    } on Object catch (error) {
      throw ArgumentError.value(value, name, 'Value is not serializable as canonical JSON: $error');
    }
  }

  void _validateStringBytes(String value, int limit, String name) {
    if (utf8.encode(value).length > limit) {
      throw ArgumentError.value(value, name, 'UTF-8 value exceeds the $limit-byte limit');
    }
  }

  Uint8List _randomBytes(int length) =>
      Uint8List.fromList(List<int>.generate(length, (_) => _random.nextInt(256), growable: false));

  BigInt _randomScalar() {
    while (true) {
      final bytes = _randomBytes(32);
      final scalar = _bytesToBigInt(bytes);
      if (scalar > BigInt.zero && scalar < _curve.n) return scalar;
    }
  }

  Uint8List _hkdf({required List<int> ikm, required List<int> salt, required List<int> info, required int length}) {
    final derivator = HKDFKeyDerivator(SHA256Digest())
      ..init(HkdfParameters(Uint8List.fromList(ikm), length, Uint8List.fromList(salt), Uint8List.fromList(info)));
    return derivator.process(Uint8List(0));
  }

  Uint8List _aeadEncrypt({
    required String algorithm,
    required List<int> key,
    required List<int> nonce,
    required List<int> aad,
    required List<int> plaintext,
    required int macBits,
  }) {
    final params = AEADParameters<KeyParameter>(
      KeyParameter(Uint8List.fromList(key)),
      macBits,
      Uint8List.fromList(nonce),
      Uint8List.fromList(aad),
    );
    if (algorithm == 'AES/GCM') {
      return _processAeadBlock(GCMBlockCipher(AESEngine()), params, plaintext, encrypt: true);
    }
    if (algorithm == 'ChaCha20-Poly1305') {
      return _processAeadStream(ChaCha20Poly1305(ChaCha7539Engine(), Poly1305()), params, plaintext, encrypt: true);
    }
    throw ArgumentError.value(algorithm, 'algorithm', 'Unsupported NPVS AEAD algorithm');
  }

  Uint8List _processAeadBlock(
    AEADBlockCipher cipher,
    AEADParameters<KeyParameter> params,
    List<int> inputBytes, {
    required bool encrypt,
  }) {
    cipher.init(encrypt, params);
    return _processAeadBytes(cipher.processBytes, cipher.doFinal, inputBytes, encrypt: encrypt);
  }

  Uint8List _processAeadStream(
    AEADCipher cipher,
    AEADParameters<KeyParameter> params,
    List<int> inputBytes, {
    required bool encrypt,
  }) {
    cipher.init(encrypt, params);
    return _processAeadBytes(cipher.processBytes, cipher.doFinal, inputBytes, encrypt: encrypt);
  }

  Uint8List _processAeadBytes(
    int Function(Uint8List, int, int, Uint8List, int) processBytes,
    int Function(Uint8List, int) doFinal,
    List<int> inputBytes, {
    required bool encrypt,
  }) {
    const tagBytes = 16;
    if (!encrypt && inputBytes.length < tagBytes) throw ArgumentError('AEAD input is shorter than its tag');
    final input = Uint8List.fromList(inputBytes);
    final outputLength = input.length + (encrypt ? tagBytes : -tagBytes);
    final output = Uint8List(outputLength);
    var length = processBytes(input, 0, input.length, output, 0);
    length += doFinal(output, length);
    if (length != output.length) throw StateError('AEAD returned an unexpected output length');
    return output;
  }

  Uint8List _digest(List<int> bytes) => Uint8List.fromList(sha256.convert(bytes).bytes);

  String _base64Url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

  Uint8List _u16(int value) => Uint8List.fromList(<int>[(value >> 8) & 0xff, value & 0xff]);

  Uint8List _u32(int value) =>
      Uint8List.fromList(<int>[(value >> 24) & 0xff, (value >> 16) & 0xff, (value >> 8) & 0xff, value & 0xff]);

  Uint8List _bigIntToBytes(BigInt value, int length) {
    final encoded = value.toUnsigned(length * 8).toRadixString(16).padLeft(length * 2, '0');
    if (encoded.length > length * 2) throw StateError('Integer does not fit the requested encoding width');
    return Uint8List.fromList(
      List<int>.generate(length, (index) {
        final offset = index * 2;
        return int.parse(encoded.substring(offset, offset + 2), radix: 16);
      }, growable: false),
    );
  }

  BigInt _bytesToBigInt(List<int> bytes) =>
      BigInt.parse(bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join(), radix: 16);

  Uint8List _concat(List<List<int>> parts) {
    final totalLength = parts.fold<int>(0, (total, part) => total + part.length);
    final result = Uint8List(totalLength);
    var offset = 0;
    for (final part in parts) {
      result.setRange(offset, offset + part.length, part);
      offset += part.length;
    }
    return result;
  }

  bool _bytesEqual(List<int> left, List<int> right) {
    if (left.length != right.length) return false;
    var difference = 0;
    for (var i = 0; i < left.length; i++) {
      difference |= left[i] ^ right[i];
    }
    return difference == 0;
  }
}

int _compareUnicodeScalars(String left, String right) {
  final leftRunes = left.runes.iterator;
  final rightRunes = right.runes.iterator;
  while (true) {
    final hasLeft = leftRunes.moveNext();
    final hasRight = rightRunes.moveNext();
    if (!hasLeft || !hasRight) {
      if (hasLeft == hasRight) return 0;
      return hasLeft ? 1 : -1;
    }
    final comparison = leftRunes.current.compareTo(rightRunes.current);
    if (comparison != 0) return comparison;
  }
}
