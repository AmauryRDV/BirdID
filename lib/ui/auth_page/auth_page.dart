import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:birdid/ui/auth_page/terms_page.dart';
import 'package:birdid/ui/auth_page/privacy_policy_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
    if (_isLogin) {
      await authViewModel.signIn(
        _emailController.text,
        _passwordController.text,
      );
    } else {
      if (_passwordController.text == _confirmPasswordController.text) {
        await authViewModel.signUp(
          _usernameController.text.trim(),
          _emailController.text.trim(),
          _passwordController.text,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Les mots de passe ne correspondent pas.')),
        );
      }
    }

    if (!mounted) return;

    if (authViewModel.status == AuthStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authViewModel.errorMessage ?? 'Une erreur est survenue.')),
      );
    } else if (authViewModel.status == AuthStatus.authenticated) {
      Navigator.of(context).pop();
    }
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

    return Scaffold(
      body: Consumer<AuthViewModel>(
        builder: (context, authViewModel, _) {
          return Column(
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
                    if (Navigator.canPop(context))
                      Positioned(
                        top: MediaQuery.of(context).padding.top + 8,
                        left: 8,
                        child: Material(
                          color: Colors.transparent,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).pop(),
                            icon: const Icon(Icons.arrow_back, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black38,
                              shape: const CircleBorder(),
                            ),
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
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const PrivacyPolicyPage()),
                          ),
                          child: const Text(
                            'Politique de confidentialité',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const TermsPage()),
                          ),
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
            );
        },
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
