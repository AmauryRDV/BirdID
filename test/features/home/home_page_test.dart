import 'package:curved_labeled_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:birdid/features/home/home_page.dart';

void main() {
  group('BottomNavBar Widget Tests', () {

    testWidgets("devrait afficher la page d'accueil (index 0) au démarrage", (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: BottomNavBar()));
      //Il doit trouver la page d'accueil
      expect(find.text('Page Accueil'), findsOneWidget);
      //Il ne doit pas trouver les autres pages
      expect(find.text('Page Carte'), findsNothing);
      expect(find.text('Page Profil'), findsNothing);
    });

    testWidgets("devrait naviguer vers la page Profil lorsqu'on appuie sur l'icône de profil", (WidgetTester tester) async {
      await tester.pumpWidget(MaterialApp(home: BottomNavBar()));
      final profileIcon = find.byIcon(Icons.person_outline);
      await tester.tap(profileIcon);
      await tester.pumpAndSettle();

      // La page d'accueil ne doit plus être visible.
      expect(find.text('Page Accueil'), findsNothing);

      // La page de profil doit être affichée
      expect(find.text('Page Profil'), findsOneWidget);
    });

  })
  ;
}
