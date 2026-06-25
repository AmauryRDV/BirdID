import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/auth_page/auth_page.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _currentProfileImage = 'assets/images/profils/profil_1.png';
  int _points = 0;
  int _speciesCount = 0;
  int _rareCount = 0;

  final List<String> _availableProfileImages = [
    'assets/images/profils/profil_1.png',
    'assets/images/profils/profil_2.png',
    'assets/images/profils/profil_3.png',
    'assets/images/profils/profil_4.png',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadStats());
  }

  Future<void> _loadStats() async {
    final db = context.read<AppDatabase>();
    final user = await db.usersDao.getUser(0);
    final species = await db.observationsDao.countUniqueBirds(0);
    final rare = await db.observationsDao.countByRarity(0, 'Rare');
    final veryRare = await db.observationsDao.countByRarity(0, 'Très rare');
    if (mounted) {
      setState(() {
        _points = user?.points ?? 0;
        _speciesCount = species;
        _rareCount = rare + veryRare;
      });
    }
  }

  Future<void> _changeProfilePicture() async {
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Choisir une nouvelle photo de profil'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                for (var imagePath in _availableProfileImages)
                  ListTile(
                    leading: Image.asset(imagePath, width: 50, height: 50, fit: BoxFit.cover),
                    title: Text('Photo ${imagePath.split('/').last.split('.').first.replaceAll('profil_', '')}'),
                    onTap: () {
                      setState(() {
                        _currentProfileImage = imagePath;
                      });
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, _) {
        final isAuthenticated = authViewModel.status == AuthStatus.authenticated;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: const Text('Profil', style: TextStyle(color: Colors.white)),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () {},
              ),
            ],
            backgroundColor: Colors.blue.shade900,
          ),
          body: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(20.0),
                  decoration: BoxDecoration(color: Colors.blue.shade900),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          CircleAvatar(
                            radius: 70,
                            backgroundImage: AssetImage(_currentProfileImage),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _changeProfilePicture,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.blue.shade900, width: 2),
                                ),
                                child: const Icon(Icons.edit, color: Colors.blue, size: 28),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),
                      Text(
                        isAuthenticated ? (authViewModel.userName ?? 'Utilisateur') : 'Visiteur',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isAuthenticated ? 'Membre BirdID' : 'Mode local',
                        style: TextStyle(fontSize: 16, color: Colors.blue.shade100),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _buildStatBox(context, '$_speciesCount', 'Espèces'),
                          _buildStatBox(context, '$_points', 'pts', isCentral: true),
                          _buildStatBox(context, '$_rareCount', 'Rares'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                _buildMenuItem(
                  icon: Icons.person_outline,
                  title: 'Mon Compte',
                  onTap: () {},
                ),
                _buildMenuItem(
                  icon: Icons.info_outline,
                  title: 'À propos',
                  onTap: () {},
                ),

                const SizedBox(height: 30),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
                  child: isAuthenticated
                      ? ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                            elevation: 5,
                          ),
                          onPressed: () {
                            authViewModel.signOut();
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.logout, color: Colors.white),
                              SizedBox(width: 8),
                              Text('Se déconnecter', style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        )
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                            elevation: 5,
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const AuthPage()),
                            );
                          },
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.login, color: Colors.white),
                              SizedBox(width: 8),
                              Text('Se connecter / S\'inscrire', style: TextStyle(color: Colors.white)),
                            ],
                          ),
                        ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatBox(BuildContext context, String count, String label, {bool isCentral = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCentral ? Colors.blue.shade900 : Colors.grey.shade300,
          width: isCentral ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      width: isCentral ? 120 : 100,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count,
            style: TextStyle(
              fontSize: isCentral ? 28 : 22,
              fontWeight: FontWeight.bold,
              color: isCentral ? Colors.blue.shade900 : Colors.black87,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: isCentral ? 14 : 12,
              color: isCentral ? Colors.blue.shade700 : Colors.grey.shade600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 3,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.blue.shade700),
                  const SizedBox(width: 15),
                  Text(title, style: const TextStyle(fontSize: 16, color: Colors.black87)),
                ],
              ),
              const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
