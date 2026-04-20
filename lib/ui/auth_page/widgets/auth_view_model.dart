import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'dart:developer' as developer;
import '../../../data/services/AuthStorageService.dart';

enum AuthStatus { unauthenticated, authenticated, loading, error }

class AuthViewModel extends ChangeNotifier {
  final AuthStorageService _storageService = AuthStorageService();

  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://birdid-api.onrender.com',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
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

  // Constructeur : on vérifie si l'utilisateur est déjà connecté au démarrage
  AuthViewModel() {
    checkAuthStatus();
  }

  /// Tente de restaurer la session depuis le stockage sécurisé
  Future<void> checkAuthStatus() async {
    final token = await _storageService.getAccessToken();
    if (token != null) {
      // Optionnel : tu pourrais ici appeler une route /me pour valider le token
      _token = token;
      _status = AuthStatus.authenticated;
      notifyListeners();
      developer.log('Session restaurée pour le token: ${token.substring(0, 10)}...');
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

        // 1. Extraction des données
        _token = data['token']?.toString();
        final refreshToken = data['refreshToken']?.toString();
        final rawId = data['id']?.toString() ?? "";
        _userName = (data['userName'] ?? data['username'])?.toString() ?? "";
        _userId = int.tryParse(rawId);

        // 2. SAUVEGARDE PROPRE dans le Secure Storage
        if (_token != null && refreshToken != null) {
          await _storageService.saveAuthData(
            token: _token!,
            refreshToken: refreshToken,
            userId: rawId,
            userName: _userName!,
          );
        }

        _status = AuthStatus.authenticated;
        developer.log('Connexion réussie et tokens sauvegardés');
      } else {
        _status = AuthStatus.error;
        _errorMessage = _extractErrorMessage(response);
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Erreur de connexion réseau';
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
        // Après inscription, on lance le signIn qui gérera la sauvegarde des tokens
        await signIn(email, password);
      } else {
        _status = AuthStatus.error;
        _errorMessage = _extractErrorMessage(response);
        notifyListeners();
      }
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = 'Erreur de connexion au serveur';
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    // 1. Effacer les tokens du stockage sécurisé
    await _storageService.clearAll();

    // 2. Réinitialiser l'état local
    _token = null;
    _userId = null;
    _userName = null;
    _status = AuthStatus.unauthenticated;

    notifyListeners();
    developer.log('Utilisateur déconnecté et stockage vidé');
  }

  String _extractErrorMessage(Response response) {
    if (response.data is Map) {
      return response.data['error']?.toString() ?? 'Erreur inconnue';
    }
    return 'Erreur serveur (${response.statusCode})';
  }
}