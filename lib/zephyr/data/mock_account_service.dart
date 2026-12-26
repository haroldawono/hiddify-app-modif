import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

/// Règles simulées des appareils, du clonage et du parrainage.
class MockAccountService {
  MockAccountService({DateTime Function()? now}) : now = now ?? DateTime.now;
  static final instance = MockAccountService();
  static const maxDevices = 10, extraPrice = 500, validity = Duration(minutes: 15);
  final DateTime Function() now;
  String? cloneCode;
  DateTime? cloneEnd;

  Future<SharedPreferences> get _p => SharedPreferences.getInstance();

  String _random(int n) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(n, (_) => chars[r.nextInt(chars.length)]).join();
  }

  Future<String> code() async {
    final p = await _p;
    var c = p.getString('zephyr_device_code');
    if (c == null) await p.setString('zephyr_device_code', c = 'ZP-${_random(6)}');
    return c;
  }

  /// Appareils liés, hors téléphone principal. Format : « nom|date ».
  Future<List<String>> devices() async => (await _p).getStringList('zephyr_devices') ?? [];

  Future<bool> addDevice(String name, {bool paid = false}) async {
    final list = await devices();
    if (list.length + 1 >= maxDevices || (list.isNotEmpty && !paid)) return false;
    await (await _p).setStringList('zephyr_devices', [...list, '$name|${now().toIso8601String()}']);
    return true;
  }

  Future<void> remove(String entry) async =>
      (await _p).setStringList('zephyr_devices', (await devices())..remove(entry));

  String newClone() {
    cloneEnd = now().add(validity);
    return cloneCode = 'CL-${_random(4)}-${_random(4)}';
  }

  /// null : cloné ; sinon message d'erreur. Le code ne sert qu'une fois.
  Future<String?> useClone(String input) async {
    final c = input.trim().toUpperCase();
    if (c != cloneCode || !now().isBefore(cloneEnd!)) return 'Code de clonage invalide, expiré ou déjà utilisé.';
    if (!await addDevice('Téléphone cloné')) return 'Appareil non ajouté : paiement requis ou maximum atteint.';
    cloneCode = null;
    return null;
  }

  Future<String?> referral(String input) async {
    final c = input.trim().toUpperCase();
    if (c == await code()) return 'Tu ne peux pas utiliser ton propre code.';
    return c == 'ZP-AM2345' ? null : 'Code de parrainage inconnu.';
  }
}
