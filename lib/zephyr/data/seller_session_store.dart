import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// Le jeton, le rôle et le nom du compte sont persistés dans le coffre sécurisé.
/// Aucun mot de passe n'est inclus dans ce modèle ou dans ce store.
class SellerSession {
  const SellerSession({required this.token, required this.role, required this.accountName});

  final String token;
  final String role;
  final String accountName;

  bool get isAdmin => role == 'admin';
}

/// Interface séparée du plugin pour pouvoir injecter un faux store dans les tests.
abstract interface class SellerSessionStore {
  Future<SellerSession?> read();
  Future<void> save(SellerSession session);
  Future<void> clear();
}

class FlutterSecureSellerSessionStore implements SellerSessionStore {
  FlutterSecureSellerSessionStore(this._storage);

  static const _tokenKey = 'seller_session_token';
  static const _roleKey = 'seller_session_role';
  static const _accountNameKey = 'seller_session_account_name';

  final FlutterSecureStorage _storage;

  @override
  Future<SellerSession?> read() async {
    final values = await Future.wait([
      _storage.read(key: _tokenKey),
      _storage.read(key: _roleKey),
      _storage.read(key: _accountNameKey),
    ]);
    final token = values[0];
    final role = values[1];
    final accountName = values[2];
    if (token == null ||
        token.isEmpty ||
        role == null ||
        (role != 'admin' && role != 'reseller') ||
        accountName == null) {
      return null;
    }
    return SellerSession(token: token, role: role, accountName: accountName);
  }

  @override
  Future<void> save(SellerSession session) async {
    await _storage.write(key: _tokenKey, value: session.token);
    await _storage.write(key: _roleKey, value: session.role);
    await _storage.write(key: _accountNameKey, value: session.accountName);
  }

  @override
  Future<void> clear() async {
    await Future.wait([
      _storage.delete(key: _tokenKey),
      _storage.delete(key: _roleKey),
      _storage.delete(key: _accountNameKey),
    ]);
  }
}

final sellerSessionStoreProvider = Provider<SellerSessionStore>((ref) {
  return FlutterSecureSellerSessionStore(const FlutterSecureStorage());
});
