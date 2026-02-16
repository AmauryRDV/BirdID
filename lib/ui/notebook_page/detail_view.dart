import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:path/path.dart';
import 'package:provider/provider.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/domain/models/bird.dart';

import '../../data/repositories/bird_repository.dart';

class DetailView extends StatelessWidget {
  final Observation observation;

  const DetailView({super.key, required this.observation});

  @override
  Widget build(BuildContext context) {
    final database = context.read<AppDatabase>();
    final birdRepository = context.read<BirdRepository>();
    final viewModel = context.read<NotebookViewModel>();
    final dateFormat = DateFormat('dd MMM yyyy');
    final timeFormat = DateFormat('HH:mm');

    print('Looking for bird with latin name: ${observation.latinBirdName}');

    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<BirdModel?>(
          future: birdRepository.getBirdByLatinName(observation.latinBirdName),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.data == null) {
              return Center(child: Text('Bird not found for latin name: ${observation.latinBirdName}.'));
            }

            final bird = snapshot.data!;
            var points = 0;

            if (bird.rarity == 'common') {
              points = 5;
            } else if (bird.rarity == 'rare') {
              points = 15;
            } else if (bird.rarity == 'very rare') {
              points = 30;
            }

            return SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    children: [
                      observation.media != null
                          ? Image.file(File(observation.media!), height: MediaQuery.of(context).size.height * 0.45, width: double.infinity, fit: BoxFit.cover)
                          : Container(
                              height: MediaQuery.of(context).size.height * 0.45,
                              width: double.infinity,
                              color: Colors.grey[200],
                              child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                            ),
                      Container(
                        height: MediaQuery.of(context).size.height * 0.45,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.black26, Colors.transparent, Colors.white]),
                        ),
                      ),
                      Positioned(
                        top: 50,
                        left: 20,
                        right: 20,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildHeaderButton(Icons.chevron_left, viewModel.clearSelectedObservation),
                            Row(
                              children: [
                                _buildHeaderButton(Icons.share, () {}),
                                const SizedBox(width: 12),
                                _buildHeaderButton(Icons.edit, () {}),
                              ],
                            )
                          ],
                        ),
                      ),
                      Positioned(
                        bottom: 24,
                        left: 24,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: const Color(0xFF1B4332), borderRadius: BorderRadius.circular(20)),
                          child: const Row(
                            children: [
                              Icon(Icons.star, color: Colors.yellow, size: 14),
                              SizedBox(width: 8),
                              Text('ESPÈCE COMMUNE', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                            ],
                          ),
                        ),
                      )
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
                                Text(observation.birdName, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF0E2F22))),
                                Text(observation.latinBirdName, style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.grey)),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(16)),
                              child: Column(
                                children: [
                                  Text('$points', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF40916C))),
                                  const Text('POINTS', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Color(0xFF40916C))),
                                ],
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 32),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 2.2,
                          children: [
                            _buildDetailBox("Date", dateFormat.format(observation.date), Icons.calendar_today),
                            _buildDetailBox("Heure", timeFormat.format(observation.hour), Icons.access_time),
                            _buildDetailBox("Sexe", observation.gender ?? 'N/A', Icons.person_outline),
                            _buildDetailBox("Taille", observation.size ?? 'N/A', Icons.straighten),
                          ],
                        ),
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            const Icon(Icons.location_on, color: Color(0xFF40916C), size: 18),
                            const SizedBox(width: 8),
                            const Text("LIEU D'OBSERVATION", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF0E2F22), letterSpacing: 1.2)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(observation.coordinate, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                        const SizedBox(height: 16),
                        Container(
                          height: 160,
                          width: double.infinity,
                          decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(32)),
                          child: const Center(child: Icon(Icons.map, size: 40, color: Colors.grey)),
                        ),
                        const SizedBox(height: 40),
                        Center(
                          child: TextButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                            label: const Text("SUPPRIMER L'OBSERVATION", style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  )
                ],
              ),);
            }),
          );
        }

  Widget _buildHeaderButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(16)),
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
            child: Icon(icon, size: 16, color: const Color(0xFF40916C)),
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
}