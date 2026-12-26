import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hiddify/zephyr/domain/activation_services.dart';

const _deviceCodePreferenceKey = 'zephyr_device_code_v1';

/// Alphabet du code appareil, choisi pour correspondre à la regex serveur
/// `ZP-[A-Z2-9]{6}` (valid_device() côté Python) tout en évitant les
/// caractères ambigus à la lecture/saisie manuelle (0 vs O, 1 vs I).
/// Remarque : c'est un sous-ensemble strict de ce que le serveur accepte,
/// donc tout code généré ici est garanti valide côté serveur.
const _deviceCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Identité d'appareil réelle.
///
/// IMPORTANT, découvert en lisant zephyr_api.py (lot 2) : il n'existe AUCUNE
/// route d'enregistrement d'appareil côté serveur. Le code ZP-XXXXXX n'est
/// créé en base que lorsqu'un revendeur ou l'administrateur crée un forfait
/// avec ce code dans `/v1/reseller/customers` (POST) — voir _create_plan().
/// Le rôle de cette classe est donc seulement de générer et conserver
/// LOCALEMENT un code stable pour CET appareil, que l'utilisateur recopie
/// ou partage à son vendeur (voir prompt B : écran de bienvenue). Tant
/// qu'aucun vendeur n'a créé de forfait avec ce code exact, /v1/device/status
/// renvoie {"status":"pending","plans":[]} — ce n'est pas une erreur.
///
/// signChallenge() n'a actuellement AUCUN endpoint serveur qui la consomme
/// (pas de défi cryptographique dans ce lot d'API) : elle est gardée pour
/// respecter l'interface DeviceIdentity et pour le jour où le serveur
/// ajoutera une vérification d'appareil forte. Ne pas l'appeler pour
/// l'instant côté réseau : elle ne sert qu'en local.
class RealDeviceIdentity implements DeviceIdentity {
  RealDeviceIdentity(this._preferences, {Random? random}) : _random = random ?? Random.secure();

  final SharedPreferences _preferences;
  final Random _random;

  @override
  Future<String> deviceId() async {
    final saved = _preferences.getString(_deviceCodePreferenceKey);
    if (saved != null && saved.isNotEmpty) return saved;

    final generated = _generateCode();
    await _preferences.setString(_deviceCodePreferenceKey, generated);
    return generated;
  }

  @override
  Future<String> signChallenge(String challenge) async {
    final id = await deviceId();
    return Hmac(sha256, utf8.encode(id)).convert(utf8.encode(challenge)).toString();
  }

  String _generateCode() {
    final buffer = StringBuffer('ZP-');
    for (var i = 0; i < 6; i++) {
      buffer.write(_deviceCodeAlphabet[_random.nextInt(_deviceCodeAlphabet.length)]);
    }
    return buffer.toString();
  }
}
