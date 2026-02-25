import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:drift/drift.dart';
import 'package:birdid/data/services/local/app_database.dart';

class DatabaseSeeder {
  final AppDatabase database;

  DatabaseSeeder(this.database);

  Future<void> databaseSeeder() async {

    try {
      final allBirds = await database.birdsDao.getAllBirds();


      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/json/birds_list.json');
      } catch (e) {
        print("Erreur système: $e");
        return;
      }

      final List<dynamic> jsonList = json.decode(jsonString);

      await database.batch((batch) {
        for (final row in jsonList) {
          batch.insert(
            database.birds,
            BirdsCompanion(
              id: Value(row['id']),
              birdName: Value(row['french_name']),
              latinBirdName: Value(row['scientific_name']),
              rarity: Value(row['frequency']),
              habitat: Value(row['habitat']),
              funfact: Value(row['funfact']??""),
              media: const Value(null),
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });

      print("Base remplie avec succès.");

    } catch (e, stack) {
      print("Erreur lors de l'insertion: $e");
      print(stack);
    }
  }
}