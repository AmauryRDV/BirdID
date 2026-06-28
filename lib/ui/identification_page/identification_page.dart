import 'dart:io';
import 'package:birdid/data/repositories/observation_repository.dart';
import 'package:birdid/data/services/local/achievement_service.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/domain/models/bird.dart';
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
        frequencyNote = "Note : Cette espèce est considérée comme très rare.";
        break;
      case 'Rare':
        frequencyNote = "Note : Cette espèce est considérée comme rare.";
        break;
      case 'Peu commun':
        frequencyNote = "Note : Cette espèce est considérée comme peu commune.";
        break;
      default:
        frequencyNote = "Note : Cette espèce est considérée comme commune.";
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 30),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),

              Text(
                mainBird.birdName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF006699),
                  decoration: TextDecoration.underline,
                ),
              ),
              Text(
                mainBird.latinBirdName,
                style: const TextStyle(
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF334477),
                ),
              ),
              Text(
                "Confiance : $mainConfidence %", 
                style: const TextStyle(color: Color(0xFF334477), fontWeight: FontWeight.w500)
              ),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  border: Border.all(color: Colors.orange.shade200, width: 3),
                  image: DecorationImage(
                    image: FileImage(imageFile),
                    fit: BoxFit.cover,
                  ),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, offset: Offset(4, 4), blurRadius: 4)
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Habitat : ${mainBird.habitat ?? 'Inconnu'}", 
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334477))
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.location_on, color: Colors.green),
                ],
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5EEDC),
                  border: Border.all(color: Colors.orange.shade100),
                ),
                child: Text(
                  frequencyNote,
                  style: const TextStyle(fontSize: 12),
                ),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (navigatorContext) => ChangeNotifierProvider(
                            create: (BuildContext vmContext) {
                              final appDatabase = Provider.of<AppDatabase>(navigatorContext, listen: false);
                              final observationRepository = ObservationRepository(appDatabase);
                              final achievementService = AchievementService(appDatabase);
                              return ObservationCreationViewModel(observationRepository, achievementService);
                            },
                            child: ObservationCreationPage(
                              imageFile: imageFile,
                              birdData: mainBird.toJson(),
                            ),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0088AA)),
                    child: const Text("Noter dans mon carnet", style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300]),
                    child: const Text("Retour", style: TextStyle(color: Colors.black)),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              if (results.length > 1)
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Autres espèces potentielles",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF334477)),
                      ),
                      const SizedBox(height: 15),
                      ...results.skip(1).map((res) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _buildSpeciesRow(context, res),
                      )).toList(),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeciesRow(BuildContext context, Map<String, dynamic> res) {
    final BirdModel bird = res['bird'];
    final confidence = (res['prob'] * 100).toStringAsFixed(1);

    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFE0F7F4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.teal.shade100),
          ),
          child: const Icon(Icons.info_outline, color: Colors.teal),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(bird.birdName, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334477))),
              Text("$confidence %", style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: () {
          },
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF3C66B)),
          child: const Text("Choisir", style: TextStyle(color: Colors.black)),
        ),
      ],
    );
  }
}
