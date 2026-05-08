import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:drift/drift.dart';
import 'package:birdid/data/services/local/app_database.dart';
import '../../../domain/achievements_list.dart';

class DatabaseSeeder {
  final AppDatabase database;

  DatabaseSeeder(this.database);

  Future<void> databaseSeeder() async {
    try {
      final defaultUser = await (database.select(database.users)..where((u) => u.id.equals(0))).getSingleOrNull();
      if (defaultUser == null) {
        await database.into(database.users).insert(
          UsersCompanion.insert(
            id: const Value(0),
            userName: 'Utilisateur',
          ),
          mode: InsertMode.insertOrReplace,
        );
        print("Utilisateur par défaut créé avec l'ID 0");
      }

      String jsonString;
      try {
        jsonString = await rootBundle.loadString('assets/json/birds_list.json');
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
        print("Oiseaux synchronisés.");
      } catch (e) {
        print("Erreur lors du chargement des oiseaux: $e");
      }

      await database.batch((batch) {
        for (final ach in initialAchievements) {
          batch.insert(
            database.achievements,
            AchievementsCompanion.insert(
              id: Value(ach.id),
              name: ach.name,
              description: ach.description,
              type: ach.type,
              target: ach.target,
              rewardPoints: ach.rewardPoints,
            ),
            mode: InsertMode.insertOrReplace,
          );
        }
      });
      print("Catalogue des succès synchronisé (${initialAchievements.length} succès).");

      await database.batch((batch) {
        for (final ach in initialAchievements) {
          batch.insert(
            database.userAchievements,
            UserAchievementsCompanion.insert(
              userId: 0,
              achievementId: ach.id,
              currentProgress: const Value(0),
              unlocked: const Value(false),
            ),
            mode: InsertMode.insertOrIgnore,
          );
        }
      });

    } catch (e, stack) {
      print("Erreur lors du seeding: $e");
      print(stack);
    }
  }
}
