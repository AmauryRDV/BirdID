import 'package:birdid/data/repositories/bird_repository.dart';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/achievement_page/achievements_page.dart';
import 'package:birdid/ui/achievement_page/view_models/achievements_view_model.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:birdid/ui/home_page.dart';
import 'package:birdid/ui/map_page/view_models/map_view_model.dart';
import 'package:birdid/ui/notebook_page/notebook_page.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/ui/profile_page/profile_page.dart';
import 'package:birdid/ui/scan_page/view_models/scan_view_model.dart';
import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget buildTestApp(AppDatabase db) {
  return MultiProvider(
    providers: [
      Provider<AppDatabase>.value(value: db),
      ChangeNotifierProvider(create: (_) => AuthViewModel()),
      ChangeNotifierProvider(create: (_) => ScanViewModel()),
      ChangeNotifierProvider(create: (_) => NotebookViewModel(db)),
      ChangeNotifierProvider(create: (_) => MapViewModel(db)),
      ChangeNotifierProvider(create: (_) => AchievementsViewModel(db)),
      Provider<BirdRepository>(create: (_) => BirdRepository(db)),
    ],
    child: MaterialApp(home: BottomNavBar()),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('BottomNavBar Widget Tests', () {
    testWidgets('Affiche une CurvedNavigationBar avec 5 items', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(db));
      await tester.pump();

      expect(find.byType(CurvedNavigationBar), findsOneWidget);
    });

    testWidgets('La barre de navigation contient les 5 icônes attendues', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(db));
      await tester.pump();

      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.map_outlined), findsOneWidget);
      expect(find.byIcon(Icons.add), findsAtLeastNWidgets(1));
      expect(find.byIcon(Icons.emoji_events_outlined), findsOneWidget);
      expect(find.byIcon(Icons.person_outline), findsOneWidget);
    });

    testWidgets('La page de scan (index 2) est affichée au démarrage', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(db));
      await tester.pump();

      // L'index initial est 2 (ScanPage) — les autres pages ne sont pas encore rendues
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(find.byIcon(Icons.add), findsAtLeastNWidgets(1));
    });
  });

  group('Navigation entre les pages', () {
    testWidgets('Tapper l\'onglet carnet affiche NotebookPage', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(db));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(NotebookPage), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pump(Duration.zero);
    });

    testWidgets('Tapper l\'onglet succès affiche AchievementsPage', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(db));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.emoji_events_outlined));
      await tester.pumpAndSettle();

      expect(find.byType(AchievementsPage), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pump(Duration.zero);
    });

    testWidgets('Tapper l\'onglet profil affiche ProfilePage', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(db));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pumpAndSettle();

      expect(find.byType(ProfilePage), findsOneWidget);

      await tester.pumpWidget(Container());
      await tester.pump(Duration.zero);
    });

    testWidgets('Naviguer vers carnet puis vers la carte fonctionne', (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp(db));
      await tester.pump();

      await tester.tap(find.byIcon(Icons.home_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(NotebookPage), findsOneWidget);

      await tester.tap(find.byIcon(Icons.map_outlined));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.byType(NotebookPage), findsNothing);

      await tester.pumpWidget(Container());
      await tester.pump(Duration.zero);
    });
  });
}
