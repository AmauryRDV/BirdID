import 'dart:io';
import 'package:birdid/ui/scan_page/scan_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/ui/notebook_page/detail_view.dart';
import 'package:birdid/core/app_colors.dart';

class NotebookPage extends StatelessWidget {
  const NotebookPage({super.key});

  // ── Date helpers ────────────────────────────────────────────────────────────

  String _formatDateLabel(String key) {
    final date = DateTime.parse(key);
    final today = DateTime.now();
    final yesterday = today.subtract(const Duration(days: 1));

    if (_sameDay(date, today)) return "Aujourd'hui";
    if (_sameDay(date, yesterday)) return 'Hier';

    const weekdays = [
      'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
    ];
    const months = [
      'janvier', 'février', 'mars', 'avril', 'mai', 'juin',
      'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'
    ];

    final day = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    final yearSuffix =
        date.year != today.year ? ' ${date.year}' : '';
    return '$day ${date.day} $month$yearSuffix';
  }

  bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  // ── Build ────────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<NotebookViewModel>();

    if (viewModel.selectedObservation != null) {
      return DetailView(observation: viewModel.selectedObservation!);
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      body: SafeArea(
        child: StreamBuilder<Map<String, List<Observation>>>(
          stream: viewModel.groupedObservationsStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary));
            }

            final grouped = snapshot.data ?? {};
            if (grouped.isEmpty) return _buildEmptyState(context);

            final allObs =
                grouped.values.expand((l) => l).toList();
            final totalObs = allObs.length;
            final uniqueSpecies =
                allObs.map((o) => o.latinBirdName).toSet().length;
            final dates = grouped.keys.toList();

            return CustomScrollView(
              slivers: [
                _buildHeader(totalObs, uniqueSpecies),
                _buildToolbar(context, viewModel),
                for (final date in dates) ...[
                  _buildDateHeader(date),
                  viewModel.isGridView
                      ? _buildGrid(context, grouped[date]!, viewModel)
                      : _buildList(context, grouped[date]!, viewModel),
                ],
                const SliverToBoxAdapter(child: SizedBox(height: 80)),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ScanPage()),
        ),
        backgroundColor: AppColors.secondary,
        shape: const CircleBorder(),
        tooltip: 'Scanner un oiseau',
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ── Header ───────────────────────────────────────────────────────────────────

  Widget _buildHeader(int totalObs, int uniqueSpecies) {
    return SliverToBoxAdapter(
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade900, Colors.blue.shade600],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Mon Carnet',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Explorez vos découvertes en pleine nature.',
                  style: TextStyle(
                      fontSize: 13, color: Colors.white.withOpacity(0.75)),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _StatPill(
                        icon: Icons.assignment_outlined,
                        label: '$totalObs observation${totalObs > 1 ? 's' : ''}'),
                    const SizedBox(width: 10),
                    _StatPill(
                        icon: Icons.flutter_dash,
                        label:
                            '$uniqueSpecies espèce${uniqueSpecies > 1 ? 's' : ''}'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Toolbar (sort + view toggle) ─────────────────────────────────────────────

  Widget _buildToolbar(BuildContext context, NotebookViewModel viewModel) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
        child: Row(
          children: [
            // Sort toggle
            Expanded(
              child: InkWell(
                onTap: viewModel.toggleSortOrder,
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 4,
                          offset: const Offset(0, 1))
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        viewModel.isAscending
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 15,
                        color: Colors.blue.shade700,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        viewModel.isAscending
                            ? 'Plus ancien'
                            : 'Plus récent',
                        style: TextStyle(
                            fontSize: 13,
                            color: Colors.blue.shade800,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Sync button (visible uniquement si connecté)
            _SyncButton(viewModel: viewModel),
            const SizedBox(width: 8),

            // View toggle
            _ViewToggleButton(
              icon: viewModel.isGridView
                  ? Icons.view_list_outlined
                  : Icons.grid_view_outlined,
              label: viewModel.isGridView ? 'Afficher en liste' : 'Afficher en grille',
              onTap: viewModel.toggleViewMode,
            ),
          ],
        ),
      ),
    );
  }

  // ── Date header ──────────────────────────────────────────────────────────────

  Widget _buildDateHeader(String key) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 22, 18, 10),
        child: Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: Colors.blue.shade700,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              _formatDateLabel(key),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Grid view ────────────────────────────────────────────────────────────────

  Widget _buildGrid(BuildContext context, List<Observation> observations,
      NotebookViewModel viewModel) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 8,
          mainAxisSpacing: 8,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) =>
              _GridCard(obs: observations[index], viewModel: viewModel),
          childCount: observations.length,
        ),
      ),
    );
  }

  // ── List view ────────────────────────────────────────────────────────────────

  Widget _buildList(BuildContext context, List<Observation> observations,
      NotebookViewModel viewModel) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ListCard(obs: observations[index], viewModel: viewModel),
          ),
          childCount: observations.length,
        ),
      ),
    );
  }

  // ── Empty state ──────────────────────────────────────────────────────────────

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.camera_alt_outlined,
                size: 44, color: Colors.blue.shade300),
          ),
          const SizedBox(height: 20),
          Text(
            'Aucune observation',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.blue.shade900),
          ),
          const SizedBox(height: 6),
          Text(
            'Partez observer et identifiez\nvos premiers oiseaux !',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
          ),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ScanPage()),
            ),
            icon: const Icon(Icons.camera_alt, color: Colors.white, size: 18),
            label: const Text('Scanner un oiseau',
                style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              padding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Grid card ─────────────────────────────────────────────────────────────────

class _GridCard extends StatelessWidget {
  final Observation obs;
  final NotebookViewModel viewModel;

  const _GridCard({required this.obs, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Observation : ${obs.birdName}',
      hint: 'Double-tap pour voir le détail',
      button: true,
      child: GestureDetector(
      onTap: () => viewModel.selectObservation(obs),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Photo ou placeholder
            obs.media != null
                ? Image.file(
                    File(obs.media!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _GridPlaceholder(),
                  )
                : _GridPlaceholder(),

            // Gradient + nom en bas
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding:
                    const EdgeInsets.fromLTRB(6, 16, 6, 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.65),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Text(
                  obs.birdName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    shadows: [
                      Shadow(color: Colors.black45, blurRadius: 4)
                    ],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }
}

class _GridPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blue.shade50,
      child: Icon(Icons.flutter_dash,
          size: 32, color: Colors.blue.shade200),
    );
  }
}

// ── List card ─────────────────────────────────────────────────────────────────

class _ListCard extends StatelessWidget {
  final Observation obs;
  final NotebookViewModel viewModel;

  const _ListCard({required this.obs, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final timeStr =
        '${obs.hour.hour.toString().padLeft(2, '0')}:${obs.hour.minute.toString().padLeft(2, '0')}';

    return Semantics(
      label: 'Observation : ${obs.birdName}, ${obs.latinBirdName}, à $timeStr',
      hint: 'Double-tap pour voir le détail',
      button: true,
      child: GestureDetector(
      onTap: () => viewModel.selectObservation(obs),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            ClipRRect(
              borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(14)),
              child: SizedBox(
                width: 80,
                height: 80,
                child: obs.media != null
                    ? Image.file(
                        File(obs.media!),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _ListPlaceholder(),
                      )
                    : _ListPlaceholder(),
              ),
            ),

            // Infos
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      obs.birdName,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade900),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      obs.latinBirdName,
                      style: const TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.access_time_outlined,
                            size: 12,
                            color: Colors.grey.shade400),
                        const SizedBox(width: 3),
                        Text(timeStr,
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500)),
                        if (obs.coordinate.isNotEmpty) ...[
                          const SizedBox(width: 10),
                          Icon(Icons.place_outlined,
                              size: 12,
                              color: Colors.grey.shade400),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Text(
                              obs.coordinate,
                              style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right,
                  color: Colors.grey.shade300, size: 20),
            ),
          ],
        ),
      ),
    ),
  );
  }
}

class _ListPlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.blue.shade50,
      child: Icon(Icons.flutter_dash,
          size: 32, color: Colors.blue.shade200),
    );
  }
}

// ── Helpers widgets ───────────────────────────────────────────────────────────

class _StatPill extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatPill({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: Colors.white.withOpacity(0.25), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: Colors.white, size: 13),
          const SizedBox(width: 5),
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _ViewToggleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final String label;

  const _ViewToggleButton({required this.icon, required this.onTap, required this.label});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 4,
                offset: const Offset(0, 1))
          ],
        ),
        child: Icon(icon, size: 20, color: Colors.blue.shade700),
      ),
    ),
  );
  }
}

// ── Sync button ───────────────────────────────────────────────────────────────

class _SyncButton extends StatelessWidget {
  final NotebookViewModel viewModel;

  const _SyncButton({required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    if (auth.status != AuthStatus.authenticated || auth.token == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<int>(
      stream: viewModel.unsyncedCountStream,
      builder: (context, snapshot) {
        final unsyncedCount = snapshot.data ?? 0;
        final isSyncing = viewModel.syncStatus == SyncStatus.syncing;
        final isSuccess = viewModel.syncStatus == SyncStatus.success;
        final isError = viewModel.syncStatus == SyncStatus.error;

        Color iconColor;
        IconData icon;
        if (isSuccess) {
          iconColor = Colors.green.shade600;
          icon = Icons.cloud_done_outlined;
        } else if (isError) {
          iconColor = Colors.red.shade600;
          icon = Icons.cloud_off_outlined;
        } else if (unsyncedCount > 0) {
          iconColor = Colors.blue.shade700;
          icon = Icons.cloud_upload_outlined;
        } else {
          iconColor = Colors.grey.shade400;
          icon = Icons.cloud_done_outlined;
        }

        final syncLabel = isSyncing
            ? 'Synchronisation en cours'
            : isSuccess
                ? 'Synchronisation réussie'
                : isError
                    ? 'Erreur de synchronisation, appuyer pour réessayer'
                    : unsyncedCount > 0
                        ? 'Synchroniser $unsyncedCount observation${unsyncedCount > 1 ? 's' : ''}'
                        : 'Tout est synchronisé';

        return Semantics(
          label: syncLabel,
          button: !isSyncing,
          child: GestureDetector(
          onTap: isSyncing
              ? null
              : () async {
                  await viewModel.sync(auth.token!, auth.userId!);
                  if (!context.mounted) return;
                  final result = viewModel.lastSyncResult;
                  if (result == null) return;
                  final msg = result.failed == 0
                      ? '${result.succeeded} observation(s) synchronisée(s) ✓'
                      : '${result.succeeded} synchronisée(s), ${result.failed} erreur(s)';
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(msg),
                      backgroundColor: result.failed == 0
                          ? Colors.green.shade700
                          : Colors.orange.shade700,
                      duration: const Duration(seconds: 3),
                    ),
                  );
                },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 4,
                        offset: const Offset(0, 1))
                  ],
                ),
                child: isSyncing
                    ? Padding(
                        padding: const EdgeInsets.all(10),
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.blue.shade600,
                        ),
                      )
                    : Icon(icon, size: 20, color: iconColor),
              ),
              if (unsyncedCount > 0 && !isSyncing && !isSuccess)
                Positioned(
                  right: -4,
                  top: -4,
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        unsyncedCount > 9 ? '9+' : '$unsyncedCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ));
      },
    );
  }
}
