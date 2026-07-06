import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/data/services/local/database_seeder.dart';
import 'package:birdid/domain/models/bird.dart';
import 'package:birdid/ui/identification_page/identification_page.dart';
import 'package:birdid/ui/observation_creation_page/observation_creation_page.dart';
import 'package:birdid/ui/observation_creation_page/view_models/observation_creation_model.dart';
import 'package:birdid/data/repositories/observation_repository.dart';
import 'package:birdid/data/services/local/achievement_service.dart';
import 'package:birdid/ui/common_widgets/map_picker_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final database = AppDatabase();
  await DatabaseSeeder(database).databaseSeeder();

  final byteData = await rootBundle.load('assets/images/kingfisher.jpg');
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/preview.jpg');
  await file.writeAsBytes(byteData.buffer.asUint8List());

  final bird1 = BirdModel(
      id: 1,
      birdName: 'Pie bavarde',
      latinBirdName: 'Pica pica',
      rarity: 'Rare',
      habitat: 'Ville, jardins');
  final bird2 = BirdModel(
      id: 2,
      birdName: 'Chardonneret élégant',
      latinBirdName: 'Carduelis carduelis',
      rarity: 'common',
      habitat: 'Prairies');

  runApp(
    Provider<AppDatabase>(
      create: (_) => database,
      child: MaterialApp(
        home: _DebugMenu(imageFile: file, bird1: bird1, bird2: bird2),
      ),
    ),
  );
}

class _DebugMenu extends StatelessWidget {
  final File imageFile;
  final BirdModel bird1;
  final BirdModel bird2;

  const _DebugMenu(
      {required this.imageFile, required this.bird1, required this.bird2});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => IdentificationPage(imageFile: imageFile, results: [
                  {'bird': bird1, 'prob': 0.94},
                  {'bird': bird2, 'prob': 0.05},
                ]),
              )),
              child: const Text('Identification'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (navigatorContext) => ChangeNotifierProvider(
                  create: (vmContext) {
                    final db = Provider.of<AppDatabase>(navigatorContext,
                        listen: false);
                    return ObservationCreationViewModel(
                        ObservationRepository(db), AchievementService(db));
                  },
                  child: ObservationCreationPage(
                      imageFile: imageFile, birdData: bird1.toJson()),
                ),
              )),
              child: const Text('Observation Creation'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MapPickerPage())),
              child: const Text('Map Picker'),
            ),
          ],
        ),
      ),
    );
  }
}
