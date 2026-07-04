import 'package:birdid/data/services/AuthStorageService.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthStorageService extends AuthStorageService {
  final Map<String, String> _store = {};

  @override
  Future<void> saveAuthData({
    required String token,
    required String refreshToken,
    required String userId,
    required String userName,
  }) async {
    _store['access_token'] = token;
    _store['refresh_token'] = refreshToken;
    _store['user_id'] = userId;
    _store['user_name'] = userName;
  }

  @override
  Future<void> updateTokens(String token, String refreshToken) async {
    _store['access_token'] = token;
    _store['refresh_token'] = refreshToken;
  }

  @override
  Future<String?> getAccessToken() async => _store['access_token'];

  @override
  Future<String?> getRefreshToken() async => _store['refresh_token'];

  @override
  Future<String?> getUserId() async => _store['user_id'];

  @override
  Future<String?> getUserName() async => _store['user_name'];

  @override
  Future<void> clearAll() async => _store.clear();
}

/// Dio qui ne fait jamais de vrai appel réseau : chaque requête est résolue
/// immédiatement par les fonctions fournies, en fonction du chemin appelé.
Dio _fakeDio({
  required int Function(RequestOptions options) statusCodeFor,
  required dynamic Function(RequestOptions options) dataFor,
}) {
  final dio = Dio(BaseOptions(validateStatus: (_) => true));
  dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
    handler.resolve(Response(
      requestOptions: options,
      statusCode: statusCodeFor(options),
      data: dataFor(options),
    ));
  }));
  return dio;
}

void main() {
  group('AuthViewModel – état initial', () {
    test('status est unauthenticated si aucun token stocké', () async {
      final vm = AuthViewModel(
        storageService: _FakeAuthStorageService(),
        dio: _fakeDio(statusCodeFor: (_) => 200, dataFor: (_) => {}),
      );

      expect(vm.status, AuthStatus.unauthenticated);
      expect(vm.token, isNull);
      expect(vm.justLoggedIn, false);
    });

    test('consumeJustLoggedIn remet justLoggedIn à false', () async {
      final vm = AuthViewModel(
        storageService: _FakeAuthStorageService(),
        dio: _fakeDio(statusCodeFor: (_) => 200, dataFor: (_) => {}),
      );
      final dioSuccess = _fakeDio(
        statusCodeFor: (_) => 200,
        dataFor: (_) => {
          'token': 't',
          'refreshToken': 'r',
          'id': '1',
          'userName': 'Amaury',
        },
      );
      final vm2 = AuthViewModel(storageService: _FakeAuthStorageService(), dio: dioSuccess);
      await vm2.signIn('test@test.com', 'password123');
      expect(vm2.justLoggedIn, true);

      vm2.consumeJustLoggedIn();

      expect(vm2.justLoggedIn, false);
      // vm (sans connexion) reste inchangé, juste pour vérifier l'isolation des instances.
      expect(vm.justLoggedIn, false);
    });
  });

  group('AuthViewModel – signIn', () {
    test('signIn réussi passe en authenticated et sauvegarde les données', () async {
      final storage = _FakeAuthStorageService();
      final dio = _fakeDio(
        statusCodeFor: (_) => 200,
        dataFor: (_) => {
          'token': 'abc123',
          'refreshToken': 'refresh456',
          'id': '7',
          'userName': 'Amaury',
        },
      );
      final vm = AuthViewModel(storageService: storage, dio: dio);

      await vm.signIn('test@test.com', 'password123');

      expect(vm.status, AuthStatus.authenticated);
      expect(vm.token, 'abc123');
      expect(vm.userId, 7);
      expect(vm.userName, 'Amaury');
      expect(vm.justLoggedIn, true);
      expect(await storage.getAccessToken(), 'abc123');
      expect(await storage.getRefreshToken(), 'refresh456');
    });

    test('signIn échoué (401) passe en error avec le message du serveur', () async {
      final dio = _fakeDio(
        statusCodeFor: (_) => 401,
        dataFor: (_) => {'error': 'Email ou mot de passe incorrect'},
      );
      final vm = AuthViewModel(storageService: _FakeAuthStorageService(), dio: dio);

      await vm.signIn('test@test.com', 'wrong');

      expect(vm.status, AuthStatus.error);
      expect(vm.errorMessage, 'Email ou mot de passe incorrect');
      expect(vm.token, isNull);
    });

    test('signIn en erreur réseau renseigne un message compréhensible', () async {
      final dio = Dio(BaseOptions(validateStatus: (_) => true));
      dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) {
        handler.reject(DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ));
      }));
      final vm = AuthViewModel(storageService: _FakeAuthStorageService(), dio: dio);

      await vm.signIn('test@test.com', 'password123');

      expect(vm.status, AuthStatus.error);
      expect(vm.errorMessage, contains('Impossible de joindre le serveur'));
    });
  });

  group('AuthViewModel – signUp', () {
    test('signUp réussi (201) enchaîne sur signIn et authentifie', () async {
      final dio = _fakeDio(
        statusCodeFor: (options) => options.path == '/login' ? 200 : 201,
        dataFor: (options) => options.path == '/login'
            ? {'token': 't1', 'refreshToken': 'r1', 'id': '2', 'userName': 'Bob'}
            : {},
      );
      final vm = AuthViewModel(storageService: _FakeAuthStorageService(), dio: dio);

      await vm.signUp('Bob', 'bob@test.com', 'password123');

      expect(vm.status, AuthStatus.authenticated);
      expect(vm.userName, 'Bob');
    });

    test('signUp échoué renseigne le message d\'erreur et ne connecte pas', () async {
      final dio = _fakeDio(
        statusCodeFor: (_) => 409,
        dataFor: (_) => {'error': 'Email déjà utilisé'},
      );
      final vm = AuthViewModel(storageService: _FakeAuthStorageService(), dio: dio);

      await vm.signUp('Bob', 'bob@test.com', 'password123');

      expect(vm.status, AuthStatus.error);
      expect(vm.errorMessage, 'Email déjà utilisé');
    });
  });

  group('AuthViewModel – signOut', () {
    test('signOut réinitialise le status et vide le stockage', () async {
      final storage = _FakeAuthStorageService();
      final dio = _fakeDio(
        statusCodeFor: (_) => 200,
        dataFor: (_) => {'token': 't', 'refreshToken': 'r', 'id': '1', 'userName': 'U'},
      );
      final vm = AuthViewModel(storageService: storage, dio: dio);
      await vm.signIn('test@test.com', 'password123');
      expect(vm.status, AuthStatus.authenticated);

      await vm.signOut();

      expect(vm.status, AuthStatus.unauthenticated);
      expect(vm.token, isNull);
      expect(vm.userId, isNull);
      expect(await storage.getAccessToken(), isNull);
    });
  });

  group('AuthViewModel – checkAuthStatus (restauration de session)', () {
    test('restaure la session si un token est stocké et rafraîchit l\'accès', () async {
      final storage = _FakeAuthStorageService();
      final vmEmpty = AuthViewModel(
        storageService: storage,
        dio: _fakeDio(statusCodeFor: (_) => 200, dataFor: (_) => {}),
      );
      expect(vmEmpty.status, AuthStatus.unauthenticated);

      await storage.saveAuthData(
          token: 'old', refreshToken: 'refresh-old', userId: '3', userName: 'Bob');

      final dio = _fakeDio(
        statusCodeFor: (_) => 200,
        dataFor: (options) => options.path == '/refresh'
            ? {'token': 'new-token', 'refreshToken': 'new-refresh'}
            : {},
      );
      final vm = AuthViewModel(storageService: storage, dio: dio);
      await vm.checkAuthStatus();

      expect(vm.status, AuthStatus.authenticated);
      expect(vm.userName, 'Bob');
      expect(vm.userId, 3);
      expect(vm.token, 'new-token');
    });

    test('refreshAccessToken retourne false sans refresh token stocké', () async {
      final vm = AuthViewModel(
        storageService: _FakeAuthStorageService(),
        dio: _fakeDio(statusCodeFor: (_) => 200, dataFor: (_) => {}),
      );

      final result = await vm.refreshAccessToken();

      expect(result, false);
    });
  });
}
