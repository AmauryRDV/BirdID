import 'package:flutter/material.dart';

enum AuthStatus { unauthenticated, authenticated, loading, error }

class AuthViewModel extends ChangeNotifier {
  AuthStatus _status = AuthStatus.authenticated; // Par défaut authentifié pour le mode local
  AuthStatus get status => _status;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  Future<void> signIn(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    // Simulation d'une connexion locale
    await Future.delayed(const Duration(seconds: 1));
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> signUp(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  Future<void> signOut() async {
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
