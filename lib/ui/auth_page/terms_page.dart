import 'package:birdid/ui/auth_page/privacy_policy_page.dart';
import 'package:birdid/ui/common_widgets/legal_section.dart';
import 'package:flutter/material.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Conditions Générales d'Utilisation",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const LegalSection(
              title: "1. Objet",
              content:
                  "Les présentes Conditions Générales d'Utilisation (ci-après « CGU ») ont pour objet de définir les modalités d'accès et d'utilisation de l'application mobile BirdId (ci-après « l'Application »).\n\nL'utilisation de l'Application implique l'acceptation pleine et entière des présentes CGU par l'utilisateur.",
            ),
            const LegalSection(
              title: "2. Éditeur",
              content:
                  "L'Application est éditée par :\n\nAmaury RICHARD DE VESVROTTE\nContact : aricharddevesvrotte@gmail.com\n\nBirdId est une application développée dans le cadre d'un projet scolaire, à des fins pédagogiques.",
            ),
            const LegalSection(
              title: "3. Description du service",
              content:
                  "BirdId est une application mobile permettant :\n\n• d'identifier des espèces d'oiseaux à partir d'une photo, grâce à une intelligence artificielle fonctionnant localement sur l'appareil ;\n• d'enregistrer ses observations dans un carnet personnel ;\n• de consulter, modifier ou supprimer ses observations ;\n• de suivre sa progression via un système de points et de collection d'espèces ;\n• de sauvegarder, de manière facultative, ses données en ligne.",
            ),
            const LegalSection(
              title: "4. Accès à l'Application",
              content:
                  "L'Application est accessible gratuitement. La création d'un compte est facultative et n'est nécessaire que pour bénéficier de la synchronisation en ligne.\n\nL'utilisateur est responsable de la confidentialité de ses identifiants de connexion. Toute action effectuée depuis son compte est réputée effectuée par lui.\n\nL'accès à l'Application nécessite un appareil compatible (Android ou iOS) et peut requérir certaines autorisations (caméra, galerie, localisation), que l'utilisateur reste libre d'accepter ou de refuser.",
            ),
            const LegalSection(
              title: "5. Utilisation du service",
              content:
                  "L'utilisateur s'engage à utiliser l'Application conformément à sa destination et à la législation en vigueur. Il s'interdit notamment :\n\n• d'utiliser l'Application à des fins illégales ou frauduleuses ;\n• de tenter de perturber, pirater ou détourner le fonctionnement de l'Application ;\n• d'importer des contenus illicites, offensants ou portant atteinte aux droits de tiers ;\n• de contourner les mesures de sécurité mises en place.",
            ),
            const LegalSection(
              title: "6. Fiabilité de l'identification",
              content:
                  "L'identification des espèces repose sur un modèle d'intelligence artificielle fournissant un résultat à titre indicatif, accompagné d'un taux de confiance et, le cas échéant, de suggestions alternatives.\n\nL'éditeur ne garantit pas l'exactitude des résultats. L'Application ne saurait se substituer à l'avis d'un expert ornithologue, notamment pour l'identification d'espèces protégées ou sensibles.",
            ),
            const LegalSection(
              title: "7. Propriété intellectuelle",
              content:
                  "7.1 Application\n\nL'ensemble des éléments composant l'Application (interface, code, design, base de données des espèces, modèle IA) est protégé par le droit de la propriété intellectuelle et reste la propriété de l'éditeur, sauf mention contraire.\n\nToute reproduction, représentation ou exploitation non autorisée est interdite.\n\n7.2 Contenus de l'utilisateur\n\nL'utilisateur reste propriétaire des photos et contenus qu'il importe dans l'Application. Ces contenus sont stockés localement, et en ligne uniquement avec son consentement, sans être consultés ni exploités par l'éditeur.",
            ),
            const LegalSection(
              title: "8. Données personnelles",
              content:
                  "Le traitement des données personnelles est décrit dans la Politique de Confidentialité, accessible au sein de l'Application, conformément au Règlement Général sur la Protection des Données (RGPD).",
            ),
            const LegalSection(
              title: "9. Disponibilité du service",
              content:
                  "L'éditeur s'efforce d'assurer la disponibilité de l'Application mais ne saurait être tenu responsable :\n\n• des interruptions liées à la maintenance, à des problèmes techniques ou aux services tiers (hébergement, synchronisation) ;\n• d'une indisponibilité des fonctionnalités nécessitant une connexion internet.\n\nCertaines fonctionnalités, comme l'identification, restent accessibles hors connexion.",
            ),
            const LegalSection(
              title: "10. Responsabilité",
              content:
                  "L'Application étant fournie dans le cadre d'un projet scolaire, elle est proposée « en l'état », sans garantie de fonctionnement ininterrompu ou exempt d'erreurs.\n\nL'éditeur ne saurait être tenu responsable :\n\n• des dommages résultant d'une mauvaise utilisation de l'Application ;\n• de la perte de données locales en cas de suppression de l'Application ou de dysfonctionnement de l'appareil ;\n• des décisions prises par l'utilisateur sur la base des résultats fournis.",
            ),
            const LegalSection(
              title: "11. Suppression du compte et des données",
              content:
                  "L'utilisateur peut à tout moment supprimer ses observations, son compte ou désinstaller l'Application. La suppression d'une observation entraîne sa suppression en ligne si la synchronisation était activée.",
            ),
            const LegalSection(
              title: "12. Modification des CGU",
              content:
                  "L'éditeur se réserve le droit de modifier les présentes CGU à tout moment. Les utilisateurs seront informés de toute modification importante au sein de l'Application. L'utilisation continue de l'Application vaut acceptation des CGU mises à jour.",
            ),
            const LegalSection(
              title: "13. Droit applicable",
              content:
                  "Les présentes CGU sont soumises au droit français. En cas de litige, et à défaut de résolution amiable, les tribunaux français seront compétents.",
            ),
            const LegalSection(
              title: "14. Contact",
              content:
                  "Pour toute question relative aux présentes CGU :\n\nAmaury RICHARD DE VESVROTTE — aricharddevesvrotte@gmail.com",
            ),
            const SizedBox(height: 4),
            const Text(
              "Dernière mise à jour : 28 juin 2026",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const PrivacyPolicyPage())),
                child: const Text('Voir la Politique de Confidentialité'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
