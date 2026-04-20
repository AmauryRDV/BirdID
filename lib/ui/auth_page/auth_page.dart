import 'package:birdid/ui/auth_page/widgets/auth_view_model.dart';
import 'package:birdid/ui/home_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:developer' as developer;

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLogin = true;

  void _toggleForm() {
    setState(() {
      _isLogin = !_isLogin;
    });
  }

  Future<void> _submitForm(AuthViewModel authViewModel) async {
    final email = _emailController.text.trim();
    final password = _passwordController.text; // Ne pas utiliser .trim() pour les mots de passe
    final username = _usernameController.text.trim();

    developer.log('Tentative de ${_isLogin ? 'connexion' : 'inscription'} pour: $email');

    if (_isLogin) {
      if (email.isEmpty || password.isEmpty) {
        _showSnackBar('Veuillez remplir tous les champs.');
        return;
      }
      await authViewModel.signIn(email, password);
    } else {
      final confirmPassword = _confirmPasswordController.text;
      if (email.isEmpty || password.isEmpty || username.isEmpty) {
        _showSnackBar('Veuillez remplir tous les champs.');
        return;
      }
      if (password != confirmPassword) {
        _showSnackBar('Les mots de passe ne correspondent pas.');
        return;
      }
      await authViewModel.signUp(username, email, password);
    }

    developer.log('Statut Auth après soumission: ${authViewModel.status}');

    if (authViewModel.status == AuthStatus.error) {
      developer.log('Erreur d\'authentification: ${authViewModel.errorMessage}', error: authViewModel.errorMessage);
      _showSnackBar(authViewModel.errorMessage ?? 'Une erreur est survenue.');
    } else if (authViewModel.status == AuthStatus.authenticated) {
      developer.log('Authentification réussie ! Redirection vers BottomNavBar.');
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => BottomNavBar()),
        );
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _usernameController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scaffoldBackgroundColor = Theme.of(context).scaffoldBackgroundColor;
    final authViewModel = Provider.of<AuthViewModel>(context);

    return Scaffold(
      body: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 200,
                decoration: const BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage('assets/images/profile_background_1.jpg'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      scaffoldBackgroundColor,
                    ],
                    stops: const [0.5, 1.0],
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: _isLogin ? _buildLoginForm(authViewModel) : _buildRegisterForm(authViewModel),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: SafeArea(
              top: false,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Politique de confidentialité',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: const Text(
                      'Conditions d\'utilisations',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm(AuthViewModel authViewModel) {
    return Column(
      key: const ValueKey('login'),
      children: [
        const Text(
          'Bon retour !',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email :'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Mot de passe :'),
        ),
        const SizedBox(height: 30),
        if (authViewModel.status == AuthStatus.loading)
          const CircularProgressIndicator()
        else
          ElevatedButton(
            onPressed: () => _submitForm(authViewModel),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF008CBA),
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            ),
            child: const Text('Se connecter', style: TextStyle(color: Colors.white)),
          ),
        TextButton(
          onPressed: _toggleForm,
          child: const Text('Créer un compte'),
        ),
      ],
    );
  }

  Widget _buildRegisterForm(AuthViewModel authViewModel) {
    return Column(
      key: const ValueKey('register'),
      children: [
        const Text(
          'Bienvenue !',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email :'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _usernameController,
          decoration: const InputDecoration(labelText: 'Nom d\'utilisateur :'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _passwordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Mot de passe :'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _confirmPasswordController,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Retaper votre mot de passe :'),
        ),
        const SizedBox(height: 30),
        if (authViewModel.status == AuthStatus.loading)
          const CircularProgressIndicator()
        else
          ElevatedButton(
            onPressed: () => _submitForm(authViewModel),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF008CBA),
              padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
            ),
            child: const Text('Créer un compte', style: TextStyle(color: Colors.white)),
          ),
        TextButton(
          onPressed: _toggleForm,
          child: const Text('Se connecter'),
        ),
      ],
    );
  }
}
