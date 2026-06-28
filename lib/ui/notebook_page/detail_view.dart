import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:provider/provider.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/domain/models/bird.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../data/repositories/bird_repository.dart';
import '../common_widgets/location_picker_field.dart';

class DetailView extends StatefulWidget {
  final Observation observation;

  const DetailView({super.key, required this.observation});

  @override
  State<DetailView> createState() => _DetailViewState();
}

class _DetailViewState extends State<DetailView> {
  late Future<BirdModel?> _birdFuture;
  late TextEditingController _noteController;
  late TextEditingController _locationController;

  static const _bg = Color(0xFFF2F4F8);
  static const _blue900 = Color(0xFF0D47A1);

  @override
  void initState() {
    super.initState();
    _birdFuture = context
        .read<BirdRepository>()
        .getBirdByLatinName(widget.observation.latinBirdName);
    _noteController =
        TextEditingController(text: widget.observation.note);
    _locationController =
        TextEditingController(text: widget.observation.coordinate);
  }

  @override
  void dispose() {
    _noteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(
      BuildContext context, NotebookViewModel viewModel) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer l'observation"),
        content: const Text(
            "Êtes-vous sûr de vouloir supprimer cette observation ?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text("ANNULER")),
          TextButton(
            onPressed: () async {
              final auth = context.read<AuthViewModel>();
              final token = auth.status == AuthStatus.authenticated
                  ? auth.token
                  : null;
              final remoteId = widget.observation.remoteId;

              Navigator.of(ctx).pop();

              final ok = await viewModel.deleteObservation(
                widget.observation.id,
                token: token,
                remoteId: remoteId,
              );

              if (!ok && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                        "Impossible de supprimer l'observation en ligne. Réessayez."),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text("SUPPRIMER",
                style: TextStyle(color: Colors.red.shade700)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notebookViewModel = context.watch<NotebookViewModel>();
    final isEditing = notebookViewModel.isEditing;
    final obs =
        notebookViewModel.selectedObservation ?? widget.observation;

    final dateStr = DateFormat('d MMM yyyy').format(obs.date);
    final timeStr = DateFormat('HH:mm').format(obs.hour);

    final hasCoords =
        obs.latitude != null && obs.longitude != null;
    final mapPos = hasCoords
        ? LatLng(obs.latitude!, obs.longitude!)
        : const LatLng(48.8566, 2.3522);

    return Scaffold(
      backgroundColor: _bg,
      body: FutureBuilder<BirdModel?>(
        future: _birdFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final bird = snapshot.data;
          final points = _rarityPoints(bird?.rarity);

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Photo header ──────────────────────────────────────
                _buildPhotoHeader(context, obs, isEditing, notebookViewModel),

                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Nom + points ───────────────────────────────
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  obs.birdName,
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.blue.shade900,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  obs.latinBirdName,
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontStyle: FontStyle.italic,
                                      color: Colors.grey.shade500),
                                ),
                              ],
                            ),
                          ),
                          if (points > 0)
                            Container(
                              margin: const EdgeInsets.only(left: 12),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: Colors.amber.shade200,
                                    width: 1),
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    '+$points',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.amber.shade800),
                                  ),
                                  Text(
                                    'pts',
                                    style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.amber.shade700),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ── Infos (date/heure/sexe/taille) ─────────────
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10,
                        crossAxisSpacing: 10,
                        childAspectRatio: 2.4,
                        children: [
                          _InfoBox(
                              label: 'Date',
                              value: dateStr,
                              icon: Icons.calendar_today_outlined),
                          _InfoBox(
                              label: 'Heure',
                              value: timeStr,
                              icon: Icons.access_time_outlined),
                          _EditableInfoBox(
                            label: 'Sexe',
                            value: obs.gender ?? 'Inconnu',
                            icon: Icons.person_outline,
                            isEditing: isEditing,
                            options: const ['Mâle', 'Femelle', 'Inconnu'],
                            currentValue: notebookViewModel.editGender,
                            onChanged: (v) =>
                                notebookViewModel.setEditGender(v!),
                          ),
                          _EditableInfoBox(
                            label: 'Taille',
                            value: obs.size ?? 'Moyen',
                            icon: Icons.straighten_outlined,
                            isEditing: isEditing,
                            options: const ['Petit', 'Moyen', 'Grand'],
                            currentValue: notebookViewModel.editSize,
                            onChanged: (v) =>
                                notebookViewModel.setEditSize(v!),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ── Notes ──────────────────────────────────────
                      _SectionHeader(
                          icon: Icons.notes_outlined, label: 'Notes'),
                      const SizedBox(height: 10),
                      isEditing
                          ? TextField(
                              controller: _noteController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                hintText: 'Ajouter une note…',
                                hintStyle: TextStyle(
                                    color: Colors.grey.shade400),
                              ),
                            )
                          : Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                      color:
                                          Colors.black.withOpacity(0.04),
                                      blurRadius: 4,
                                      offset: const Offset(0, 1)),
                                ],
                              ),
                              child: Text(
                                obs.note?.isNotEmpty == true
                                    ? obs.note!
                                    : 'Aucune note',
                                style: TextStyle(
                                    fontSize: 14,
                                    color: obs.note?.isNotEmpty == true
                                        ? Colors.black87
                                        : Colors.grey.shade400),
                              ),
                            ),

                      const SizedBox(height: 24),

                      // ── Lieu ───────────────────────────────────────
                      _SectionHeader(
                          icon: Icons.place_outlined,
                          label: "Lieu d'observation"),
                      const SizedBox(height: 10),
                      isEditing
                          ? LocationPickerField(
                              controller: _locationController,
                              onLocationSelected: (lat, lng, address) {
                                notebookViewModel
                                    .setEditCoordinate(address);
                                notebookViewModel.setEditLatitude(lat);
                                notebookViewModel.setEditLongitude(lng);
                              },
                            )
                          : obs.coordinate.isNotEmpty
                              ? Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    children: [
                                      Icon(Icons.place_outlined,
                                          size: 14,
                                          color: Colors.grey.shade400),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          obs.coordinate,
                                          style: TextStyle(
                                              fontSize: 13,
                                              color:
                                                  Colors.grey.shade600),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 8),
                                  child: Text('Lieu non renseigné',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: Colors.grey.shade400)),
                                ),

                      // Carte
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: SizedBox(
                          height: 180,
                          child: FlutterMap(
                            options: MapOptions(
                              initialCenter: mapPos,
                              initialZoom: 15,
                              interactionOptions:
                                  const InteractionOptions(
                                      flags: InteractiveFlag.none),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName:
                                    'com.example.birdid',
                              ),
                              if (hasCoords)
                                MarkerLayer(markers: [
                                  Marker(
                                    point: mapPos,
                                    width: 38,
                                    height: 44,
                                    child:
                                        const _MapPinMarker(),
                                  ),
                                ]),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 32),

                      // ── Supprimer ──────────────────────────────────
                      if (!isEditing)
                        Center(
                          child: TextButton.icon(
                            onPressed: () => _showDeleteDialog(
                                context, notebookViewModel),
                            icon: Icon(Icons.delete_outline,
                                color: Colors.red.shade400, size: 18),
                            label: Text(
                              "Supprimer l'observation",
                              style: TextStyle(
                                  color: Colors.red.shade400,
                                  fontSize: 13),
                            ),
                          ),
                        ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhotoHeader(BuildContext context, Observation obs,
      bool isEditing, NotebookViewModel viewModel) {
    final photoHeight = MediaQuery.of(context).size.height * 0.42;

    return Stack(
      children: [
        // Photo
        SizedBox(
          height: photoHeight,
          width: double.infinity,
          child: obs.media != null
              ? Image.file(
                  File(obs.media!),
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                      _PhotoPlaceholder(height: photoHeight),
                )
              : _PhotoPlaceholder(height: photoHeight),
        ),

        // Gradient bas → fond _bg
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.transparent,
                  _bg,
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),

        // Boutons navigation
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          right: 16,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _HeaderButton(
                icon: Icons.chevron_left,
                onTap: viewModel.clearSelectedObservation,
              ),
              Row(
                children: [
                  if (isEditing) ...[
                    _HeaderButton(
                      icon: Icons.close,
                      onTap: () => viewModel.setEditing(false),
                    ),
                    const SizedBox(width: 10),
                  ],
                  _HeaderButton(
                    icon: isEditing ? Icons.check : Icons.edit_outlined,
                    onTap: () async {
                      if (isEditing) {
                        viewModel.setEditNote(_noteController.text);
                        final auth = context.read<AuthViewModel>();
                        final token = auth.status == AuthStatus.authenticated
                            ? auth.token
                            : null;
                        final ok = await viewModel.updateObservation(token: token);
                        if (!ok && mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text("Erreur lors de la sauvegarde")),
                          );
                        }
                      } else {
                        viewModel.setEditing(true);
                        _noteController.text = obs.note ?? '';
                        _locationController.text = obs.coordinate;
                      }
                    },
                    highlighted: isEditing,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  int _rarityPoints(String? rarity) {
    switch (rarity) {
      case 'Très rare':
        return 50;
      case 'Rare':
        return 25;
      case 'Peu commun':
        return 10;
      default:
        return 5;
    }
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _HeaderButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool highlighted;

  const _HeaderButton({
    required this.icon,
    required this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: highlighted
              ? Colors.blue.shade700
              : Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 6,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Icon(
          icon,
          color: highlighted ? Colors.white : Colors.blue.shade900,
          size: 22,
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;

  const _SectionHeader({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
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
        Icon(icon, size: 16, color: Colors.blue.shade700),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade900),
        ),
      ],
    );
  }
}

class _InfoBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoBox(
      {required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                Icon(icon, size: 15, color: Colors.blue.shade700),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey.shade400,
                      letterSpacing: 0.5)),
              Text(value,
                  style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }
}

class _EditableInfoBox extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final bool isEditing;
  final List<String> options;
  final String currentValue;
  final Function(String?) onChanged;

  const _EditableInfoBox({
    required this.label,
    required this.value,
    required this.icon,
    required this.isEditing,
    required this.options,
    required this.currentValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isEditing
            ? Border.all(color: Colors.blue.shade300, width: 1.5)
            : null,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 1)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: isEditing
                  ? Colors.blue.shade100
                  : Colors.blue.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child:
                Icon(icon, size: 15, color: Colors.blue.shade700),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.grey.shade400,
                        letterSpacing: 0.5)),
                isEditing
                    ? DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: currentValue,
                          isDense: true,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900),
                          items: options
                              .map((v) => DropdownMenuItem(
                                  value: v, child: Text(v)))
                              .toList(),
                          onChanged: onChanged,
                        ),
                      )
                    : Text(value,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapPinMarker extends StatelessWidget {
  const _MapPinMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.blue.shade800,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 4,
                  offset: const Offset(0, 2)),
            ],
          ),
          child: const Icon(Icons.flutter_dash,
              color: Colors.white, size: 17),
        ),
        CustomPaint(
          size: const Size(10, 6),
          painter: _TipPainter(color: Colors.blue.shade800),
        ),
      ],
    );
  }
}

class _TipPainter extends CustomPainter {
  final Color color;
  _TipPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = ui.Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_TipPainter old) => old.color != color;
}

class _PhotoPlaceholder extends StatelessWidget {
  final double height;
  const _PhotoPlaceholder({required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      color: Colors.blue.shade50,
      child: Center(
        child: Icon(Icons.flutter_dash,
            size: 60, color: Colors.blue.shade200),
      ),
    );
  }
}
