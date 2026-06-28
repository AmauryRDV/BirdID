import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/auth_page/view_models/auth_view_model.dart';
import 'package:birdid/ui/home_page.dart';
import 'package:birdid/ui/map_page/view_models/map_view_model.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/ui/scan_page/view_models/scan_view_model.dart';
import 'package:birdid/ui/achievement_page/view_models/achievements_view_model.dart';
import 'package:birdid/data/repositories/bird_repository.dart';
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

  testWidgets('BottomNavBar affiche 5 icônes de navigation', (WidgetTester tester) async {
    await tester.pumpWidget(buildTestApp(db));
    await tester.pump();

    expect(find.byIcon(Icons.home_outlined), findsOneWidget);
    expect(find.byIcon(Icons.map_outlined), findsOneWidget);
    expect(find.byIcon(Icons.add), findsAtLeastNWidgets(1));
    expect(find.byIcon(Icons.emoji_events_outlined), findsOneWidget);
    expect(find.byIcon(Icons.person_outline), findsOneWidget);
  });
}
