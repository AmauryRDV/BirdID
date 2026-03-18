import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/firebase_options.dart';
import 'package:birdid/ui/auth_page/widgets/auth_view_model.dart';
import 'package:birdid/ui/home_page.dart';
import 'package:birdid/ui/map_page/view_models/map_view_model.dart';
import 'package:birdid/ui/notebook_page/view_models/notebook_view_model.dart';
import 'package:birdid/ui/scan_page/view_models/scan_view_model.dart';
import 'package:birdid/ui/achievement_page/view_models/achievements_view_model.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/bird_repository.dart';
import 'data/services/local/database_seeder.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final database = AppDatabase();

  try {
    final seeder = DatabaseSeeder(database);
    await seeder.databaseSeeder();
  } catch (e) {
    print("Erreur lors du seeding: $e");
  }

  runApp(
    Provider<AppDatabase>(
      create: (context) => database,
      dispose: (context, db) => db.close(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final database = Provider.of<AppDatabase>(context, listen: false);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthViewModel()),
        ChangeNotifierProvider(create: (_) => ScanViewModel()),
        ChangeNotifierProvider(create: (_) => NotebookViewModel(database)),
        ChangeNotifierProvider(create: (context) => MapViewModel(context.read<AppDatabase>())),
        ChangeNotifierProvider(create: (context) => AchievementsViewModel(context.read<AppDatabase>())),
        Provider<AppDatabase>(create: (context) => database),
        Provider<BirdRepository>(create: (context) => BirdRepository(database)),
      ],
      child: MaterialApp(
        title: 'BirdId',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primaryColor: const Color(0xFF4A89BF),
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<fb.User?>(
      stream: fb.FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

          return BottomNavBar();

      },
    );
  }
}
