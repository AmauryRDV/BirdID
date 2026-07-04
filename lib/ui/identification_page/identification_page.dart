import 'dart:io';
import 'package:birdid/data/repositories/observation_repository.dart';
import 'package:birdid/data/services/local/achievement_service.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/domain/models/bird.dart';
import 'package:birdid/ui/common_widgets/bird_photo_placeholder.dart';
import 'package:birdid/ui/common_widgets/card_section_header.dart';
import 'package:birdid/ui/common_widgets/circular_header_button.dart';
import 'package:birdid/ui/observation_creation_page/observation_creation_page.dart';
import 'package:birdid/ui/observation_creation_page/view_models/observation_creation_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class IdentificationPage extends StatelessWidget {
  final File imageFile;
  final List<Map<String, dynamic>> results;

  const IdentificationPage({
    super.key,
    required this.imageFile,
    required this.results,
  });

  @override
  Widget build(BuildContext context) {
    final BirdModel mainBird = results[0]['bird'];
    final mainConfidence = (results[0]['prob'] * 100).toStringAsFixed(1);

    String frequencyNote;
    switch (mainBird.rarity) {
      case 'Très rare':
        frequencyNote = "Cette espèce est considérée comme très rare.";
        break;
      case 'Rare':
        frequencyNote = "Cette espèce est considérée comme rare.";
        break;
      case 'Peu commun':
        frequencyNote = "Cette espèce est considérée comme peu commune.";
        break;
      default:
        frequencyNote = "Cette espèce est considérée comme commune.";
    }

    final photoHeight = MediaQuery.of(context).size.height * 0.38;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPhotoHeader(context, photoHeight),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              mainBird.birdName,
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: Colors.blue.shade900,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              mainBird.latinBirdName,
                              style: TextStyle(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.grey.shade500),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(left: 12),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: Colors.blue.shade200, width: 1),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '$mainConfidence%',
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.blue.shade800),
                            ),
                            Text(
                              'confiance',
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue.shade700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const CardSectionHeader(
                      icon: Icons.place_outlined, label: 'Habitat'),
                  const SizedBox(height: 10),
                  _InfoCard(
                    icon: Icons.location_on_outlined,
                    text: mainBird.habitat ?? 'Inconnu',
                  ),
                  const SizedBox(height: 24),
                  const CardSectionHeader(
                      icon: Icons.info_outline, label: 'Fréquence'),
                  const SizedBox(height: 10),
                  _InfoCard(
                    icon: Icons.flutter_dash,
                    text: frequencyNote,
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (navigatorContext) =>
                                    ChangeNotifierProvider(
                                  create: (BuildContext vmContext) {
                                    final appDatabase =
                                        Provider.of<AppDatabase>(
                                            navigatorContext,
                                            listen: false);
                                    final observationRepository =
                                        ObservationRepository(appDatabase);
                                    final achievementService =
                                        AchievementService(appDatabase);
                                    return ObservationCreationViewModel(
                                        observationRepository,
                                        achievementService);
                                  },
                                  child: ObservationCreationPage(
                                    imageFile: imageFile,
                                    birdData: mainBird.toJson(),
                                  ),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text("Noter dans mon carnet",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              vertical: 16, horizontal: 20),
                          side: BorderSide(color: Colors.grey.shade300),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text("Retour",
                            style: TextStyle(color: Colors.grey.shade700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  if (results.length > 1) ...[
                    const CardSectionHeader(
                        icon: Icons.list_alt_outlined,
                        label: 'Autres espèces potentielles'),
                    const SizedBox(height: 10),
                    ...results.skip(1).map((res) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _SpeciesRow(result: res),
                        )),
                  ],
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoHeader(BuildContext context, double photoHeight) {
    final mq = MediaQuery.of(context);
    final cachePixelWidth = (mq.size.width * mq.devicePixelRatio).round();
    final cachePixelHeight = (photoHeight * mq.devicePixelRatio).round();

    return Stack(
      children: [
        SizedBox(
          height: photoHeight,
          width: double.infinity,
          child: Image.file(
            imageFile,
            fit: BoxFit.cover,
            cacheWidth: cachePixelWidth,
            cacheHeight: cachePixelHeight,
            errorBuilder: (_, __, ___) => BirdPhotoPlaceholder(
              height: photoHeight,
              iconSize: 60,
              background: Colors.blue.shade50,
              iconColor: Colors.blue.shade200,
              centered: true,
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.transparent,
                  const Color(0xFFF2F4F8),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          ),
        ),
        Positioned(
          top: MediaQuery.of(context).padding.top + 12,
          left: 16,
          child: CircularHeaderButton(
            icon: Icons.close,
            onTap: () => Navigator.of(context).pop(),
          ),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoCard({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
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
            child: Icon(icon, size: 15, color: Colors.blue.shade700),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeciesRow extends StatelessWidget {
  final Map<String, dynamic> result;

  const _SpeciesRow({required this.result});

  @override
  Widget build(BuildContext context) {
    final BirdModel bird = result['bird'];
    final confidence = (result['prob'] * 100).toStringAsFixed(1);

    return Container(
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
      padding: const EdgeInsets.all(10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.flutter_dash, color: Colors.blue.shade700),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(bird.birdName,
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900)),
                Text('$confidence %',
                    style: TextStyle(
                        fontSize: 12, color: Colors.grey.shade500)),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.blue.shade200),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: Text("Choisir",
                style: TextStyle(color: Colors.blue.shade700)),
          ),
        ],
      ),
    );
  }
}
