import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:provider/provider.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/domain/models/bird.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../data/repositories/bird_repository.dart';
import '../common_widgets/location_picker_field.dart';
import 'package:birdid/core/app_colors.dart';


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

  @override
  void initState() {
    super.initState();
    _birdFuture = context.read<BirdRepository>().getBirdByLatinName(widget.observation.latinBirdName);
    _noteController = TextEditingController(text: widget.observation.note);
    _locationController = TextEditingController(text: widget.observation.coordinate);
  }

  @override
  void dispose() {
    _noteController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context, NotebookViewModel viewModel) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text("Supprimer l'observation"),
          content: const Text("Êtes-vous sûr de vouloir supprimer cette observation ?"),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text("ANNULER")),
            TextButton(
              onPressed: () async {
                await viewModel.deleteObservation(widget.observation.id);
                if (mounted) Navigator.of(context).pop();
              },
              child: const Text("SUPPRIMER", style: TextStyle(color: AppColors.secondaryDark)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final notebookViewModel = context.watch<NotebookViewModel>();
    final isEditing = notebookViewModel.isEditing;
    final currentObs = notebookViewModel.selectedObservation ?? widget.observation;
    
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('HH:mm');

    LatLng initialPos = const LatLng(48.8566, 2.3522);
    if (currentObs.latitude != null && currentObs.longitude != null) {
      initialPos = LatLng(currentObs.latitude!, currentObs.longitude!);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<BirdModel?>(
          future: _birdFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final bird = snapshot.data;
            var points = 0;
            if (bird != null) {
              if (bird.rarity == 'common') points = 5;
              else if (bird.rarity == 'rare') points = 15;
              else if (bird.rarity == 'very rare') points = 30;
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    children: [
                      currentObs.media != null
                          ? Image.file(File(currentObs.media!), height: MediaQuery.of(context).size.height * 0.45, width: double.infinity, fit: BoxFit.cover)
                          : Container(height: MediaQuery.of(context).size.height * 0.45, color: Colors.grey[200], child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey)),
                      Container(
                        height: MediaQuery.of(context).size.height * 0.45,
                        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black26, Colors.transparent, Colors.white])),
                      ),
                      Positioned(
                        top: 50, left: 20, right: 20,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildHeaderButton(Icons.chevron_left, notebookViewModel.clearSelectedObservation),
                            Row(
                              children: [
                                if (isEditing) _buildHeaderButton(Icons.close, () => notebookViewModel.setEditing(false)),
                                if (isEditing) const SizedBox(width: 12),
                                _buildHeaderButton(
                                  isEditing ? Icons.check : Icons.edit, 
                                  () async {
                                    if (isEditing) {
                                      notebookViewModel.setEditNote(_noteController.text);
                                      final success = await notebookViewModel.updateObservation();
                                      if (!success && mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Erreur lors de la sauvegarde")));
                                      }
                                    } else {
                                      notebookViewModel.setEditing(true);
                                      _noteController.text = currentObs.note ?? "";
                                      _locationController.text = currentObs.coordinate;
                                    }
                                  },
                                  color: isEditing ? AppColors.tertiary : null,
                                ),
                              ],
                            )
                          ],
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(currentObs.birdName, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.primaryDark)),
                                Text(currentObs.latinBirdName, style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: AppColors.neutralDark)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: AppColors.neutral, borderRadius: BorderRadius.circular(16)),
                              child: Column(
                                children: [
                                  Text('$points', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.tertiary)),
                                  const Text('POINTS', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.tertiaryDark)),
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 32),
                        GridView.count(
                          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 2.2,
                          children: [
                            _buildDetailBox("Date", dateFormat.format(currentObs.date), Icons.calendar_today),
                            _buildDetailBox("Heure", timeFormat.format(currentObs.hour), Icons.access_time),
                            _buildEditableDetailBox("Sexe", currentObs.gender ?? 'Inconnu', Icons.person_outline, isEditing, ['Mâle', 'Femelle', 'Inconnu'], notebookViewModel.editGender, (val) => notebookViewModel.setEditGender(val!)),
                            _buildEditableDetailBox("Taille", currentObs.size ?? 'Moyen', Icons.straighten, isEditing, ['Petit', 'Moyen', 'Grand'], notebookViewModel.editSize, (val) => notebookViewModel.setEditSize(val!)),
                          ],
                        ),
                        const SizedBox(height: 32),
                        const Row(
                          children: [
                            Icon(Icons.notes, color: AppColors.tertiary, size: 18),
                            SizedBox(width: 8),
                            Text("NOTES", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.tertiaryDark, letterSpacing: 1.2)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        isEditing 
                          ? TextField(
                              controller: _noteController,
                              maxLines: 3,
                              decoration: InputDecoration(
                                filled: true, fillColor: AppColors.neutral,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                              ),
                            )
                          : Text(currentObs.note ?? "Aucune note", style: const TextStyle(fontSize: 14, color: AppColors.neutralDark)),
                        const SizedBox(height: 32),
                        const Row(
                          children: [
                            Icon(Icons.location_on, color: AppColors.tertiary, size: 18),
                            SizedBox(width: 8),
                            Text("LIEU D'OBSERVATION", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.tertiaryDark, letterSpacing: 1.2)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        isEditing 
                          ? LocationPickerField(
                              controller: _locationController,
                              onLocationSelected: (lat, lng, address) {
                                notebookViewModel.setEditCoordinate(address);
                                notebookViewModel.setEditLatitude(lat);
                                notebookViewModel.setEditLongitude(lng);
                              },
                            )
                          : Text(currentObs.coordinate, style: const TextStyle(fontSize: 14, color: AppColors.neutralDark)),
                        const SizedBox(height: 16),
                        Container(
                          height: 200,
                          width: double.infinity,
                          decoration: BoxDecoration(color: AppColors.neutral, borderRadius: BorderRadius.circular(32)),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(32),
                            child: FlutterMap(
                              options: MapOptions(
                                initialCenter: initialPos,
                                initialZoom: 15,
                                interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                              ),
                              children: [
                                TileLayer(
                                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                  userAgentPackageName: 'com.example.birdid',
                                ),
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: initialPos,
                                      width: 40,
                                      height: 40,
                                      child: const Icon(Icons.location_on, color: AppColors.secondaryDark, size: 40),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        if (!isEditing)
                          Center(
                            child: TextButton.icon(
                              onPressed: () => _showDeleteDialog(context, notebookViewModel),
                              icon: const Icon(Icons.delete_outline, color: AppColors.secondaryDark, size: 18),
                              label: const Text("SUPPRIMER L'OBSERVATION", style: TextStyle(color: AppColors.secondaryDark, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                            ),
                          ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  )
                ],
              ),
            );
          }),
    );
  }

  Widget _buildHeaderButton(IconData icon, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color?.withOpacity(0.8) ?? AppColors.neutralDark, borderRadius: BorderRadius.circular(16)),
        child: Icon(icon, color: Colors.white, size: 24),
      ),
    );
  }

  Widget _buildDetailBox(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF9F8F4), borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 16, color: AppColors.tertiaryDark),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title.toUpperCase(), style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Colors.grey)),
              Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildEditableDetailBox(String title, String value, IconData icon, bool isEditing, List<String> options, String currentValue, Function(String?) onChanged) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: const Color(0xFFF9F8F4), borderRadius: BorderRadius.circular(24)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 16, color: AppColors.tertiary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title.toUpperCase(), style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900, color: Colors.grey)),
                isEditing 
                  ? DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: currentValue, isDense: true,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
                        items: options.map((String val) => DropdownMenuItem(value: val, child: Text(val))).toList(),
                        onChanged: onChanged,
                      ),
                    )
                  : Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
              ],
            ),
          )
        ],
      ),
    );
  }
}
