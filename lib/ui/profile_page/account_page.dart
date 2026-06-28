import 'package:birdid/ui/auth_page/auth_page.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AccountPage extends StatelessWidget {
  final String profileImage;

  const AccountPage({super.key, required this.profileImage});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    final isAuthenticated = auth.status == AuthStatus.authenticated;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Mon Compte', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, auth, isAuthenticated),
            const SizedBox(height: 24),
            _buildSection('Informations', [
              _buildInfoRow(Icons.person, 'Nom d\'utilisateur',
                  isAuthenticated ? (auth.userName ?? '—') : 'Visiteur'),
              _buildInfoRow(Icons.badge_outlined, 'Identifiant',
                  isAuthenticated ? '#${auth.userId}' : '—'),
              _buildInfoRow(Icons.cloud_outlined, 'Type de compte',
                  isAuthenticated ? 'Compte en ligne' : 'Mode local'),
            ]),
            if (isAuthenticated) ...[
              const SizedBox(height: 16),
              _buildSection('Sécurité', [
                _buildActionTile(
                  context,
                  icon: Icons.lock_outline,
                  label: 'Changer le mot de passe',
                  onTap: () => _showChangePasswordDialog(context, auth),
                ),
              ]),
              const SizedBox(height: 16),
              _buildSection('Zone de danger', [
                _buildActionTile(
                  context,
                  icon: Icons.delete_forever_outlined,
                  label: 'Supprimer le compte',
                  color: Colors.red.shade700,
                  onTap: () => _showDeleteAccountDialog(context, auth),
                ),
              ]),
            ],
            if (!isAuthenticated) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AuthPage()),
                  ),
                  icon: const Icon(Icons.login, color: Colors.white),
                  label: const Text('Se connecter / S\'inscrire',
                      style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(
      BuildContext context, AuthViewModel auth, bool isAuthenticated) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(color: Colors.blue.shade900),
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundImage: AssetImage(profileImage),
          ),
          const SizedBox(height: 12),
          Text(
            isAuthenticated ? (auth.userName ?? 'Utilisateur') : 'Visiteur',
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
          const SizedBox(height: 6),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: isAuthenticated
                  ? Colors.green.shade600
                  : Colors.grey.shade500,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isAuthenticated ? 'Connecté' : 'Mode local',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 20, bottom: 8),
          child: Text(
            title.toUpperCase(),
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade500,
                letterSpacing: 1.2),
          ),
        ),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: Column(
            children: children
                .asMap()
                .entries
                .map((e) => Column(children: [
                      e.value,
                      if (e.key < children.length - 1)
                        Divider(height: 1, indent: 56, color: Colors.grey.shade100),
                    ]))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue.shade700, size: 22),
          const SizedBox(width: 14),
          Expanded(
            child: Text(label,
                style: const TextStyle(fontSize: 15, color: Colors.black87)),
          ),
          Text(value,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    final tileColor = color ?? Colors.black87;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: tileColor, size: 22),
            const SizedBox(width: 14),
            Expanded(
                child: Text(label,
                    style: TextStyle(fontSize: 15, color: tileColor))),
            Icon(Icons.arrow_forward_ios,
                size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, AuthViewModel auth) {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Changer le mot de passe'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildPasswordField(currentCtrl, 'Mot de passe actuel'),
              const SizedBox(height: 12),
              _buildPasswordField(newCtrl, 'Nouveau mot de passe'),
              const SizedBox(height: 12),
              _buildPasswordField(confirmCtrl, 'Confirmer le nouveau mot de passe'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (newCtrl.text != confirmCtrl.text) {
                        _showSnack(context,
                            'Les mots de passe ne correspondent pas.');
                        return;
                      }
                      if (newCtrl.text.length < 6) {
                        _showSnack(context,
                            'Le mot de passe doit faire au moins 6 caractères.');
                        return;
                      }
                      setDialogState(() => isLoading = true);
                      final error = await auth.changePassword(
                          currentCtrl.text, newCtrl.text);
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                      if (error == null) {
                        _showSnack(context,
                            'Mot de passe mis à jour avec succès.');
                      } else {
                        _showSnack(context, error);
                      }
                    },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Confirmer',
                      style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, AuthViewModel auth) {
    final confirmCtrl = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded,
                  color: Colors.red.shade700, size: 24),
              const SizedBox(width: 8),
              const Text('Supprimer le compte'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Cette action est irréversible. Toutes tes données en ligne seront supprimées définitivement.',
                style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
              ),
              const SizedBox(height: 16),
              _buildPasswordField(confirmCtrl, 'Confirme ton mot de passe'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: isLoading
                  ? null
                  : () async {
                      if (confirmCtrl.text.isEmpty) {
                        _showSnack(
                            context, 'Entre ton mot de passe pour confirmer.');
                        return;
                      }
                      setDialogState(() => isLoading = true);
                      final error = await auth.deleteAccount();
                      if (dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      }
                      if (error == null) {
                        if (context.mounted) {
                          Navigator.of(context).popUntil(
                              (route) => route.isFirst);
                        }
                      } else {
                        _showSnack(context, error);
                      }
                    },
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700),
              child: isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white))
                  : const Text('Supprimer',
                      style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPasswordField(TextEditingController ctrl, String hint) {
    return TextField(
      controller: ctrl,
      obscureText: true,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      ),
    );
  }

  void _showSnack(BuildContext context, String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }
}
