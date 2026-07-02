import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import '../../../data/services/AuthStorageService.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, loading, error }

class AuthViewModel extends ChangeNotifier {
  final AuthStorageService _storageService = AuthStorageService();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://birdid-api.onrender.com',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    validateStatus: (status) => status! < 500,
  ));

  AuthStatus _status = AuthStatus.unauthenticated;
  AuthStatus get status => _status;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  String? _token;
  String? get token => _token;

  int? _userId;
  int? get userId => _userId;

  String? _userName;
  String? get userName => _userName;

  bool _justLoggedIn = false;
  bool get justLoggedIn => _justLoggedIn;
  void consumeJustLoggedIn() => _justLoggedIn = false;

  AuthViewModel() {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    final token = await _storageService.getAccessToken();
    if (token != null) {
      _token = token;
      _userName = await _storageService.getUserName();
      final rawId = await _storageService.getUserId();
      _userId = rawId != null ? int.tryParse(rawId) : null;
      _status = AuthStatus.authenticated;
      // Déclenche le même rechargement (observations/points/succès) que lors d'un
      // login explicite : voir ProfilePage._runSync, sûr grâce au merge par max().
      _justLoggedIn = true;
      notifyListeners();
      developer.log('Session restaurée: $_userName (id: $_userId)');
      await refreshAccessToken();
    }
  }

  Future<bool> refreshAccessToken() async {
    final refreshToken = await _storageService.getRefreshToken();
    if (refreshToken == null) return false;
    try {
      final response = await _dio.post('/refresh', data: {'refreshToken': refreshToken});
      if (response.statusCode == 200) {
        final data = response.data;
        final newToken = data['token']?.toString();
        final newRefreshToken = data['refreshToken']?.toString();
        if (newToken != null && newRefreshToken != null) {
          _token = newToken;
          await _storageService.updateTokens(newToken, newRefreshToken);
          notifyListeners();
          developer.log('Token rafraîchi');
          return true;
        }
      }
      // Refresh token expired → déconnexion
      await signOut();
      return false;
    } catch (e) {
      developer.log('Erreur refresh token: $e');
      return false;
    }
  }

  Future<void> signIn(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _dio.post('/login', data: {
        'email': email,
        'password': password,
      });

      if (response.statusCode == 200) {
        final data = response.data;

        _token = data['token']?.toString();
        final refreshToken = data['refreshToken']?.toString();
        final rawId = data['id']?.toString() ?? "";
        _userName = (data['userName'] ?? data['username'])?.toString() ?? "";
        _userId = int.tryParse(rawId);

        if (_token != null && refreshToken != null) {
          await _storageService.saveAuthData(
            token: _token!,
            refreshToken: refreshToken,
            userId: rawId,
            userName: _userName!,
          );
        }

        _status = AuthStatus.authenticated;
        _justLoggedIn = true;
        developer.log('Connexion réussie et tokens sauvegardés');
      } else {
        _status = AuthStatus.error;
        _errorMessage = _extractErrorMessage(response);
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = _extractNetworkError(e);
      developer.log('Erreur signIn: $e');
    }
    notifyListeners();
  }

  Future<void> signUp(String userName, String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _dio.post('/register', data: {
        'userName': userName,
        'email': email,
        'password': password,
      });

      if (response.statusCode == 201) {
        await signIn(email, password);
      } else {
        _status = AuthStatus.error;
        _errorMessage = _extractErrorMessage(response);
        notifyListeners();
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = _extractNetworkError(e);
      developer.log('Erreur signUp: $e');
      notifyListeners();
    }
  }

  Future<String?> changePassword(String currentPassword, String newPassword) async {
    try {
      final response = await _dio.put(
        '/users/$_userId/password',
        data: {'oldPassword': currentPassword, 'newPassword': newPassword},
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );
      if (response.statusCode == 200) return null;
      return _extractErrorMessage(response);
    } catch (e) {
      return _extractNetworkError(e);
    }
  }

  Future<String?> deleteAccount() async {
    try {
      final response = await _dio.delete(
        '/users/$_userId',
        options: Options(headers: {'Authorization': 'Bearer $_token'}),
      );
      if (response.statusCode == 200 || response.statusCode == 204) {
        await signOut();
        return null;
      }
      return _extractErrorMessage(response);
    } catch (e) {
      return _extractNetworkError(e);
    }
  }

  Future<void> signOut() async {
    await _storageService.clearAll();
    _token = null;
    _userId = null;
    _userName = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
    developer.log('Utilisateur déconnecté et stockage vidé');
  }

  String _extractErrorMessage(Response response) {
    if (response.data is Map) {
      return response.data['error']?.toString() ??
          response.data['message']?.toString() ??
          'Erreur inconnue';
    }
    return 'Erreur serveur (${response.statusCode})';
  }

  String _extractNetworkError(Object e) {
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return 'Le serveur met trop de temps à répondre. Réessaie dans quelques secondes.';
        case DioExceptionType.connectionError:
          return 'Impossible de joindre le serveur. Vérifie ta connexion internet.';
        case DioExceptionType.badResponse:
          return _extractErrorMessage(e.response!);
        default:
          return 'Erreur réseau : ${e.message}';
      }
    }
    return 'Erreur inattendue : $e';
  }
}
