import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthStorageService {
  // Instance unique du stockage sécurisé
  final _storage = const FlutterSecureStorage();

  // Clés de stockage
  static const _keyToken = 'access_token';
  static const _keyRefreshToken = 'refresh_token';
  static const _keyUserId = 'user_id';
  static const _keyUserName = 'user_name';

  /// Sauvegarde tout le paquet après un login
  Future<void> saveAuthData({
    required String token,
    required String refreshToken,
    required String userId,
    required String userName,
  }) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
    await _storage.write(key: _keyUserId, value: userId);
    await _storage.write(key: _keyUserName, value: userName);
  }

  /// Met à jour uniquement les tokens (utile après un /refresh)
  Future<void> updateTokens(String token, String refreshToken) async {
    await _storage.write(key: _keyToken, value: token);
    await _storage.write(key: _keyRefreshToken, value: refreshToken);
  }

  /// Récupère le token d'accès pour les requêtes API
  Future<String?> getAccessToken() => _storage.read(key: _keyToken);

  /// Récupère le refresh token pour la route /refresh
  Future<String?> getRefreshToken() => _storage.read(key: _keyRefreshToken);

  /// Nettoyage lors de la déconnexion
  Future<void> clearAll() => _storage.deleteAll();
}
