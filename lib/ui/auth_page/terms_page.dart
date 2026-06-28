import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Conditions d'utilisation",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Section(
              title: "1. Présentation",
              content:
                  "BirdID est une application mobile gratuite permettant d'identifier des oiseaux par photo, de consigner des observations ornithologiques et de suivre sa progression via un système de points et de succès.",
            ),
            _Section(
              title: "2. Accès et compte utilisateur",
              content:
                  "L'application est utilisable sans compte, en mode local. La création d'un compte en ligne est optionnelle et permet de sauvegarder vos données à distance.\n\nVous êtes responsable de la confidentialité de vos identifiants. Tout accès à votre compte depuis vos identifiants est présumé vous être imputable.",
            ),
            _Section(
              title: "3. Utilisation acceptable",
              content:
                  "Vous vous engagez à utiliser BirdID de manière loyale et à ne pas :\n\n• Soumettre des contenus faux, trompeurs ou illicites.\n• Tenter de perturber ou d'altérer le fonctionnement de l'application ou de son API.\n• Utiliser l'application à des fins commerciales sans autorisation préalable.",
            ),
            _Section(
              title: "4. Données personnelles",
              content:
                  "Les données collectées (adresse e-mail, nom d'utilisateur, observations) sont utilisées uniquement pour le fonctionnement de l'application.\n\nVos observations et photos sont stockées localement sur votre appareil. Si vous disposez d'un compte en ligne, elles peuvent être synchronisées sur nos serveurs.\n\nVous pouvez supprimer votre compte à tout moment depuis la section « Mon Compte », ce qui entraîne la suppression de vos données en ligne.",
            ),
            _Section(
              title: "5. Propriété intellectuelle",
              content:
                  "Le contenu de l'application (modèle d'identification, design, textes) est protégé par les droits d'auteur et appartient à l'équipe BirdID. Les photos et observations que vous publiez restent votre propriété.",
            ),
            _Section(
              title: "6. Limitation de responsabilité",
              content:
                  "BirdID fournit des identifications à titre indicatif. Les résultats produits par le modèle d'intelligence artificielle peuvent être inexacts. Nous déclinons toute responsabilité en cas de mauvaise identification ou d'utilisation des données ornithologiques.\n\nL'application est fournie « en l'état », sans garantie de disponibilité permanente.",
            ),
            _Section(
              title: "7. Modifications",
              content:
                  "Nous nous réservons le droit de modifier ces conditions à tout moment. Les changements majeurs vous seront notifiés via l'application.",
            ),
            _Section(
              title: "8. Contact",
              content:
                  "Pour toute question relative à ces conditions, vous pouvez nous contacter à l'adresse : contact@birdid.app",
            ),
            SizedBox(height: 12),
            Text(
              "Dernière mise à jour : juin 2026",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String content;

  const _Section({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F4362))),
          const SizedBox(height: 8),
          Text(content,
              style: const TextStyle(
                  fontSize: 14, color: Colors.black87, height: 1.6)),
        ],
      ),
    );
  }
}
