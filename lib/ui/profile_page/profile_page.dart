import 'package:birdid/ui/auth_page/widgets/auth_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _currentProfileImage = 'assets/images/profile_user.jpg'; // Image par défaut

  // Liste des chemins des photos de profil disponibles
  final List<String> _availableProfileImages = [
    'assets/images/profils/profil_1.png',
    'assets/images/profils/profil_2.png',
    'assets/images/profils/profil_3.png',
    'assets/images/profils/profil_4.png',
  ];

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
                      Navigator.of(context).pop(); // Fermer le dialogue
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
    const String userName = "Marc-Antoine";
    const String userTitle = "Gardien des Cieux";
    const int speciesCount = 50;
    const int points = 1250;
    const int rareCount = 12;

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
            onPressed: () {
              // TODO: Implement settings action
            },
          ),
        ],
        backgroundColor: Colors.blue.shade900,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20.0),
              decoration: BoxDecoration(
                color: Colors.blue.shade900,
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      CircleAvatar(
                        radius: 70,
                        backgroundImage: AssetImage(_currentProfileImage), // Utilise l'image sélectionnée
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                           onTap: _changeProfilePicture, // Appel de la fonction pour changer la photo
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.blue.shade900, width: 2),
                            ),
                            child: const Icon(
                              Icons.edit, // Icône pour éditer
                              color: Colors.blue,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    userName,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    userTitle,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.blue.shade100,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatBox(context, '$speciesCount', 'Espèces'),
                      _buildStatBox(context, '$points', 'pts', isCentral: true),
                      _buildStatBox(context, '$rareCount', 'Rares'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Menu Items
            _buildMenuItem(
              icon: Icons.person_outline,
              title: 'Mon Compte',
              onTap: () {  },
            ),
            _buildMenuItem(
              icon: Icons.notifications_none,
              title: 'Notifications',
              onTap: () {  },
            ),
            _buildMenuItem(
              icon: Icons.search,
              title: 'Préférences de recherche',
              onTap: () {  },
            ),
            _buildMenuItem(
              icon: Icons.info_outline,
              title: 'À propos',
              onTap: () { },
            ),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade700,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 5,
                ),
                onPressed: () {
                  Provider.of<AuthViewModel>(context, listen: false).signOut();
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.logout, color: Colors.white),
                    const SizedBox(width: 8),
                    const Text('Se déconnecter', style: TextStyle(color: Colors.white)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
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
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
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
