import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/data/services/remote/observation_sync_service.dart';
import 'package:birdid/ui/auth_page/auth_page.dart';
import 'package:birdid/ui/auth_page/terms_page.dart';
import 'package:birdid/ui/auth_page/privacy_policy_page.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:birdid/ui/bird_catalog_page/bird_catalog_page.dart';
import 'package:birdid/ui/bird_catalog_page/view_models/bird_catalog_view_model.dart';
import 'package:birdid/ui/profile_page/account_page.dart';
import 'package:birdid/utils/rank_utils.dart';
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
  bool _isSyncing = false;
  bool? _lastSyncSuccess;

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
        if (user?.avatar != null && user!.avatar!.isNotEmpty) {
          _currentProfileImage = user.avatar!;
        }
      });
    }
  }

  Future<void> _changeProfilePicture() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Choisir une photo de profil'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _availableProfileImages
                .map((path) => ListTile(
                      leading: CircleAvatar(
                          backgroundImage: AssetImage(path), radius: 24),
                      title: Text(
                          'Avatar ${path.split('/').last.split('.').first.replaceAll('profil_', '')}'),
                      onTap: () async {
                        setState(() => _currentProfileImage = path);
                        Navigator.of(ctx).pop();
                        final db = context.read<AppDatabase>();
                        await db.usersDao.updateAvatar(0, path);
                      },
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }

  Future<void> _runSync(AuthViewModel authViewModel) async {
    if (_isSyncing) return;
    final token = authViewModel.token;
    final userId = authViewModel.userId;
    if (token == null || userId == null) return;

    setState(() => _isSyncing = true);
    final db = context.read<AppDatabase>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      final syncService = ObservationSyncService(db, token);
      await syncService.pullAll(userId);
      await syncService.syncAll(remoteUserId: userId);
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _lastSyncSuccess = true;
        });
        await _loadStats();
        await context.read<BirdCatalogViewModel>().load();
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Synchronisation terminée'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSyncing = false;
          _lastSyncSuccess = false;
        });
        messenger.showSnackBar(
          SnackBar(
            content: Text('Erreur de synchronisation : $e'),
            duration: const Duration(seconds: 4),
            backgroundColor: Colors.red.shade700,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthViewModel>(
      builder: (context, authViewModel, _) {
        final isAuthenticated =
            authViewModel.status == AuthStatus.authenticated;

        if (authViewModel.justLoggedIn) {
          authViewModel.consumeJustLoggedIn();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _runSync(authViewModel);
          });
        }

        return Scaffold(
          backgroundColor: const Color(0xFFF2F4F8),
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(isAuthenticated, authViewModel),
                const SizedBox(height: 24),
                _buildMenuSection(context, isAuthenticated, authViewModel),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(bool isAuthenticated, AuthViewModel authViewModel) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade900, Colors.blue.shade600],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            children: [
              GestureDetector(
                onTap: _changeProfilePicture,
                child: Stack(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 52,
                        backgroundImage: AssetImage(_currentProfileImage),
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.blue.shade900, width: 1.5),
                        ),
                        child: Icon(Icons.camera_alt,
                            color: Colors.blue.shade900, size: 16),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              Text(
                isAuthenticated
                    ? (authViewModel.userName ?? 'Utilisateur')
                    : 'Visiteur',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 6),

              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: Colors.white.withOpacity(0.3), width: 1),
                ),
                child: Text(
                  isAuthenticated ? 'Membre BirdID' : 'Mode local',
                  style: const TextStyle(
                      fontSize: 13, color: Colors.white),
                ),
              ),
              const SizedBox(height: 24),

              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildStat(_speciesCount, 'Espèces',
                        Icons.flutter_dash_outlined),
                    _buildStatDivider(),
                    _buildStat(_points, 'Points', Icons.star_outline),
                    _buildStatDivider(),
                    _buildStat(_rareCount, 'Rares', Icons.diamond_outlined),
                  ],
                ),
              ),
            ],
          ),
        ),
            if (isAuthenticated)
              Positioned(
                top: 4,
                right: 4,
                child: IconButton(
                  tooltip: 'Synchroniser',
                  onPressed: _isSyncing ? null : () => _runSync(authViewModel),
                  icon: _isSyncing
                      ? SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        )
                      : Icon(
                          _lastSyncSuccess == true
                              ? Icons.cloud_done_outlined
                              : Icons.cloud_sync_outlined,
                          color: Colors.white.withOpacity(0.65),
                          size: 22,
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(int value, String label, IconData icon) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.85), size: 20),
          const SizedBox(height: 6),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOut,
            builder: (_, v, __) => Text(
              '$v',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.75)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withOpacity(0.2),
    );
  }

  Widget _buildMenuSection(
      BuildContext context, bool isAuthenticated, AuthViewModel authViewModel) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          _buildCard([
            _buildTile(
              icon: Icons.person_outline,
              iconColor: Colors.blue.shade700,
              title: 'Mon Compte',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    AccountPage(profileImage: _currentProfileImage),
              )),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.flutter_dash,
              iconColor: Colors.teal.shade600,
              title: 'Oiseaux vus / à découvrir',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const BirdCatalogPage())),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.description_outlined,
              iconColor: Colors.indigo.shade400,
              title: 'Conditions d\'utilisation',
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TermsPage())),
            ),
            _buildDivider(),
            _buildTile(
              icon: Icons.privacy_tip_outlined,
              iconColor: Colors.purple.shade400,
              title: 'Politique de confidentialité',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const PrivacyPolicyPage())),
            ),
          ]),

          const SizedBox(height: 16),
          _buildLevelCard(),
          const SizedBox(height: 16),

          if (isAuthenticated)
            _buildCard([
              _buildTile(
                icon: Icons.logout,
                iconColor: Colors.orange.shade700,
                title: 'Se déconnecter',
                titleColor: Colors.orange.shade700,
                onTap: () => authViewModel.signOut(),
                showArrow: false,
              ),
            ])
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AuthPage())),
                icon: const Icon(Icons.login, color: Colors.white),
                label: const Text('Se connecter / S\'inscrire',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 2,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required VoidCallback onTap,
    Color? titleColor,
    bool showArrow = true,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  color: titleColor ?? Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (showArrow)
              Icon(Icons.arrow_forward_ios,
                  size: 14, color: Colors.grey.shade400),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard() {
    final rankName = RankUtils.getRankName(_points);
    final next = RankUtils.getNextThreshold(_points);
    final prev = RankUtils.getPrevThreshold(_points);
    final progress = next != null
        ? ((_points - prev) / (next - prev)).clamp(0.0, 1.0)
        : 1.0;

    return _buildCard([
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.amber.shade600.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.emoji_events_outlined,
                  color: Colors.amber.shade700, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(rankName,
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87)),
                      Text(
                        next != null ? '$_points / $next pts' : '$_points pts',
                        style:
                            TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: progress),
                      duration: const Duration(milliseconds: 1000),
                      curve: Curves.easeOut,
                      builder: (_, v, __) => LinearProgressIndicator(
                        value: v,
                        minHeight: 5,
                        backgroundColor: Colors.grey.shade100,
                        valueColor:
                            AlwaysStoppedAnimation(Colors.blue.shade600),
                      ),
                    ),
                  ),
                  if (next != null) ...[
                    const SizedBox(height: 5),
                    Text(
                      'Encore ${next - _points} pts pour ${RankUtils.getNextRankName(_points) ?? ''}',
                      style:
                          TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ] else ...[
                    const SizedBox(height: 5),
                    Text('Niveau maximum atteint !',
                        style: TextStyle(
                            fontSize: 11, color: Colors.amber.shade700)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    ]);
  }

  Widget _buildDivider() {
    return Divider(
        height: 1, indent: 66, endIndent: 16, color: Colors.grey.shade100);
  }
}
