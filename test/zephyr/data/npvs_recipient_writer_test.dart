import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' show sha256;
import 'package:flutter_test/flutter_test.dart';
import 'package:hiddify/zephyr/data/npvs_recipient_writer.dart';
import 'package:pointycastle/export.dart';

void main() {
  group('NpvsRecipientWriter', () {
    late ECDomainParameters curve;
    late BigInt recipientPrivate;
    late Uint8List recipientPublic;
    late String recipientPublicEncoded;

    setUp(() {
      curve = ECCurve_secp256r1();
      // A synthetic test-only key pair, generated at runtime (never a
      // production key or embedded private-key fixture).
      recipientPrivate = _randomScalar(Random(20261225), curve);
      recipientPublic = (curve.G * recipientPrivate)!.getEncoded();
      recipientPublicEncoded = base64Url.encode(recipientPublic).replaceAll('=', '');
    });

    test('writes v5/mode-0 framing, one recipient, fingerprint, metadata, and valid self-signature', () {
      final bytes = NpvsRecipientWriter(random: Random(8127)).write(
        document: <String, Object?>{
          'configs': <Object?>[
            <String, Object?>{'name': 'Été', 'port': 443, 'enabled': true},
          ],
        },
        recipientPublicKey: recipientPublicEncoded,
        issuedAt: DateTime.utc(2026, 12, 25, 7),
        clientName: 'Client Zoé',
        creatorName: 'Créateur André',
        quotaGb: 8.0,
      );

      expect(ascii.decode(bytes.sublist(0, 4)), 'NPVS');
      expect(bytes[4], 5);
      final headerLength = _readU32(bytes, 5);
      const headerOffset = 9;
      final header = bytes.sublist(headerOffset, headerOffset + headerLength);
      expect(header[0], 1); // Compact header format.
      expect(header[50], 0); // Recipient mode.
      expect(_readU16(header, 51), 1);
      expect(header.length, greaterThanOrEqualTo(53 + 125 + 4 + 16));

      const recordOffset = 53;
      final recipientRecord = header.sublist(recordOffset, recordOffset + 125);
      expect(recipientRecord.length, 125);
      expect(recipientRecord.sublist(0, 32), sha256.convert(recipientPublic).bytes);
      final ephemeral = curve.curve.decodePoint(recipientRecord.sublist(32, 65));
      expect(ephemeral, isNotNull);
      expect(ephemeral!.isInfinity, isFalse);
      expect(ephemeral.getEncoded(), recipientRecord.sublist(32, 65));

      final encryptedMetadataLength = _readU32(header, 53 + 125);
      expect(encryptedMetadataLength, greaterThanOrEqualTo(16));
      expect(header.length, 53 + 125 + 4 + encryptedMetadataLength);
      final metadataNonceOffset = headerOffset + headerLength;
      final metadataNonce = bytes.sublist(metadataNonceOffset, metadataNonceOffset + 12);
      final compactAad = header.sublist(0, 53 + 125);
      final wrappedDek = recipientRecord.sublist(77, 125);
      // The recipient record wire layout is fingerprint(32), ephemeral(33),
      // wrap nonce(12), wrapped DEK(32), tag(16).
      final wrappingNonce = recipientRecord.sublist(65, 77);
      final dekCiphertextAndTag = recipientRecord.sublist(77, 125);
      expect(wrappedDek, hasLength(48));
      final sharedX = _bigIntToBytes(
        ECDHBasicAgreement()..init(ECPrivateKey(recipientPrivate, curve)),
        ECPublicKey(ephemeral, curve),
      );
      final wrappingKey = _hkdf(
        ikm: sharedX,
        salt: sha256.convert(recipientPublic).bytes,
        info: <int>[...utf8.encode('NPVS-v1-wrap'), ...header.sublist(1, 17)],
      );
      final dek = _decrypt('AES/GCM', wrappingKey, wrappingNonce, recipientRecord.sublist(0, 32), dekCiphertextAndTag);
      expect(dek, hasLength(32));

      const encryptedMetadataOffset = 53 + 125 + 4;
      final metadataKey = _hkdf(ikm: dek, salt: metadataNonce, info: utf8.encode('NPVS-v5/metadata'));
      final metadataBytes = _decrypt(
        'ChaCha20-Poly1305',
        metadataKey,
        metadataNonce,
        compactAad,
        header.sublist(encryptedMetadataOffset),
      );
      final metadata = jsonDecode(utf8.decode(metadataBytes)) as Map<String, dynamic>;
      final policy = metadata['policy'] as Map<String, dynamic>;
      expect(policy['displayMessage'], contains('Client: Client Zoé'));
      expect(policy['displayMessage'], contains('Créateur: Créateur André'));
      expect(policy['displayMessage'], contains('Quota: 8.0 Go'));
      expect(policy.keys.toSet(), {
        'onlyMobileNetwork',
        'attestationLevel',
        'expiresAt',
        'displayMessage',
        'customServerMessage',
        'configVersion',
      });

      final signatureOffset = bytes.length - 64;
      final signature = ECSignature(
        _bytesToBigInt(bytes.sublist(signatureOffset, signatureOffset + 32)),
        _bytesToBigInt(bytes.sublist(signatureOffset + 32)),
      );
      final creatorPoint = curve.curve.decodePoint(header.sublist(17, 50));
      expect(creatorPoint, isNotNull);
      final verifier = Signer('SHA-256/ECDSA')..init(false, PublicKeyParameter(ECPublicKey(creatorPoint, curve)));
      expect(verifier.verifySignature(bytes.sublist(0, signatureOffset), signature), isTrue);

      final bodyLengthOffset = metadataNonceOffset + 12;
      final bodyLength = _readU32(bytes, bodyLengthOffset);
      expect(bodyLength, greaterThan(0));
      final bodyOffset = bodyLengthOffset + 4;
      expect(ascii.decode(bytes.sublist(bodyOffset, bodyOffset + 3)), 'NPF');
      expect(bytes[bodyOffset + 3], 1);
      expect(bytes.length, bodyOffset + bodyLength + 64);
    });

    test('rejects malformed, noncanonical, and non-curve recipient keys', () {
      final writer = NpvsRecipientWriter(random: Random(1));
      final input = _validDocument();
      expect(
        () => writer.write(document: input, recipientPublicKey: 'AAAA', issuedAt: DateTime.utc(2026)),
        throwsArgumentError,
      );
      final uncompressed = curve.G.getEncoded(false);
      expect(
        () => writer.write(
          document: input,
          recipientPublicKey: base64Url.encode(uncompressed).replaceAll('=', ''),
          issuedAt: DateTime.utc(2026),
        ),
        throwsArgumentError,
      );
      final offCurve = Uint8List.fromList(<int>[2, ...List<int>.filled(32, 0xff)]);
      expect(
        () => writer.write(
          document: input,
          recipientPublicKey: base64Url.encode(offCurve).replaceAll('=', ''),
          issuedAt: DateTime.utc(2026),
        ),
        throwsArgumentError,
      );
      expect(
        () =>
            writer.write(document: input, recipientPublicKey: '$recipientPublicEncoded=', issuedAt: DateTime.utc(2026)),
        throwsArgumentError,
      );
    });

    test('rejects empty documents, non-object configs, non-JSON values, and long names', () {
      final writer = NpvsRecipientWriter(random: Random(2));
      Uint8List generate(Map<String, Object?> document) =>
          writer.write(document: document, recipientPublicKey: recipientPublicEncoded, issuedAt: DateTime.utc(2026));
      expect(() => generate(<String, Object?>{'configs': <Object?>[]}), throwsArgumentError);
      expect(
        () => generate(<String, Object?>{
          'configs': <Object?>['not an object'],
        }),
        throwsArgumentError,
      );
      expect(
        () => generate(<String, Object?>{
          'configs': <Object?>[
            <String, Object?>{'unsupported': DateTime.now()},
          ],
        }),
        throwsArgumentError,
      );
      expect(
        () => generate(<String, Object?>{
          'configs': <Object?>[
            <String, Object?>{'x' * 257: 'value'},
          ],
        }),
        throwsArgumentError,
      );
    });

    test('enforces field and metadata size limits', () {
      final writer = NpvsRecipientWriter(random: Random(3));
      expect(
        () => writer.write(
          document: <String, Object?>{
            'configs': <Object?>[
              <String, Object?>{'payload': 'x' * (1024 * 1024 + 1)},
            ],
          },
          recipientPublicKey: recipientPublicEncoded,
          issuedAt: DateTime.utc(2026),
        ),
        throwsArgumentError,
      );
      expect(
        () => writer.write(
          document: _validDocument(),
          recipientPublicKey: recipientPublicEncoded,
          issuedAt: DateTime.utc(2026),
          expiresAt: 'x' * (1024 * 1024),
        ),
        throwsArgumentError,
      );
    });

    test('enforces the decoder 4 MiB total-file limit', () {
      final oversizedDocument = <String, Object?>{
        'configs': <Object?>[
          <String, Object?>{for (var i = 0; i < 5; i++) 'field$i': 'x' * (900 * 1024)},
        ],
      };
      expect(
        () => NpvsRecipientWriter(
          random: Random(4),
        ).write(document: oversizedDocument, recipientPublicKey: recipientPublicEncoded, issuedAt: DateTime.utc(2026)),
        throwsArgumentError,
      );
    });
  });
}

Map<String, Object?> _validDocument() => <String, Object?>{
  'configs': <Object?>[
    <String, Object?>{'name': 'synthetic', 'enabled': true},
  ],
};

BigInt _randomScalar(Random random, ECDomainParameters curve) {
  while (true) {
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    final scalar = _bytesToBigInt(bytes);
    if (scalar > BigInt.zero && scalar < curve.n) return scalar;
  }
}

Uint8List _bigIntToBytes(ECDHBasicAgreement agreement, ECPublicKey publicKey) {
  return _toFixedBytes(agreement.calculateAgreement(publicKey), 32);
}

Uint8List _toFixedBytes(BigInt value, int length) {
  final hex = value.toRadixString(16).padLeft(length * 2, '0');
  return Uint8List.fromList(<int>[
    for (var index = 0; index < hex.length; index += 2) int.parse(hex.substring(index, index + 2), radix: 16),
  ]);
}

BigInt _bytesToBigInt(List<int> bytes) =>
    BigInt.parse(bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join(), radix: 16);

int _readU16(List<int> bytes, int offset) => (bytes[offset] << 8) | bytes[offset + 1];

int _readU32(List<int> bytes, int offset) =>
    (bytes[offset] << 24) | (bytes[offset + 1] << 16) | (bytes[offset + 2] << 8) | bytes[offset + 3];

Uint8List _hkdf({required List<int> ikm, required List<int> salt, required List<int> info}) {
  final derivator = HKDFKeyDerivator(SHA256Digest())
    ..init(HkdfParameters(Uint8List.fromList(ikm), 32, Uint8List.fromList(salt), Uint8List.fromList(info)));
  return derivator.process(Uint8List(0));
}

Uint8List _decrypt(String algorithm, List<int> key, List<int> nonce, List<int> aad, List<int> input) {
  final params = AEADParameters<KeyParameter>(
    KeyParameter(Uint8List.fromList(key)),
    128,
    Uint8List.fromList(nonce),
    Uint8List.fromList(aad),
  );
  if (algorithm == 'AES/GCM') return _decryptBlock(GCMBlockCipher(AESEngine()), params, input);
  if (algorithm == 'ChaCha20-Poly1305') {
    return _decryptStream(ChaCha20Poly1305(ChaCha7539Engine(), Poly1305()), params, input);
  }
  throw ArgumentError.value(algorithm);
}

Uint8List _decryptBlock(AEADBlockCipher cipher, AEADParameters<KeyParameter> params, List<int> input) {
  cipher.init(false, params);
  return _decryptBytes(cipher.processBytes, cipher.doFinal, input);
}

Uint8List _decryptStream(AEADCipher cipher, AEADParameters<KeyParameter> params, List<int> input) {
  cipher.init(false, params);
  return _decryptBytes(cipher.processBytes, cipher.doFinal, input);
}

Uint8List _decryptBytes(
  int Function(Uint8List, int, int, Uint8List, int) processBytes,
  int Function(Uint8List, int) doFinal,
  List<int> inputBytes,
) {
  if (inputBytes.length < 16) throw ArgumentError('AEAD input is shorter than its tag');
  final input = Uint8List.fromList(inputBytes);
  final output = Uint8List(input.length - 16);
  var length = processBytes(input, 0, input.length, output, 0);
  length += doFinal(output, length);
  if (length != output.length) throw StateError('AEAD returned an unexpected output length');
  return output;
}
