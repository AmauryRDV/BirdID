import 'package:birdid/ui/common_widgets/legal_section.dart';
import 'package:flutter/material.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Politique de Confidentialité",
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
              title: "1. Préambule",
              content:
                  "La présente politique de confidentialité décrit la manière dont l'application mobile BirdId collecte, utilise et protège vos données personnelles.\n\nBirdId est une application développée dans le cadre d'un projet scolaire permettant d'identifier des oiseaux à partir de photos grâce à une intelligence artificielle, et de tenir un carnet d'observations personnel.\n\nÉditeur de l'application :\nAmaury RICHARD DE VESVROTTE\nContact : aricharddevesvrotte@gmail.com",
            ),
            const LegalSection(
              title: "2. Données que nous collectons",
              content:
                  "2.1 Données de compte (facultatif)\n\nLa création d'un compte n'est pas obligatoire pour utiliser l'application. Si vous choisissez d'en créer un, nous collectons :\n\n• un nom d'utilisateur (username)\n• une adresse email\n• un mot de passe (stocké de manière sécurisée/chiffrée)\n• une note personnelle éventuelle\n\n2.2 Photos d'oiseaux\n\nLes photos prises ou importées sont analysées localement sur votre appareil par un modèle d'intelligence artificielle (TensorFlow Lite). Aucune photo n'est transmise à un serveur pour l'analyse.\n\nLes photos sont stockées uniquement en local sur votre appareil, sauf si vous choisissez explicitement de les sauvegarder sur le cloud.\n\nSi vous activez la sauvegarde cloud, vos photos sont stockées sur Supabase. L'éditeur ne consulte ni n'utilise vos photos.\n\nSi vous supprimez une observation en local, la suppression est répercutée en ligne automatiquement.\n\n2.3 Données de localisation (facultatif)\n\nSi vous souhaitez enregistrer le lieu d'une observation, vous pouvez :\n\n• soit autoriser l'accès à votre position GPS,\n• soit indiquer manuellement un point géographique.\n\nCette donnée est facultative et n'est collectée qu'avec votre action volontaire.\n\n2.4 Carnet d'observations\n\nVos observations (espèces, informations saisies, points, etc.) sont stockées en local, et synchronisées en ligne uniquement si vous activez cette option.",
            ),
            const LegalSection(
              title: "3. Finalités du traitement",
              content:
                  "Vos données sont utilisées uniquement pour :\n\n• permettre l'identification des oiseaux (traitement local) ;\n• vous permettre de tenir et consulter votre carnet d'observations ;\n• assurer, le cas échéant, la sauvegarde et la synchronisation de vos données sur le cloud ;\n• gérer votre compte utilisateur si vous en avez créé un.\n\nAucune donnée n'est utilisée à des fins commerciales, publicitaires ou de profilage.",
            ),
            const LegalSection(
              title: "4. Base légale (RGPD)",
              content:
                  "Le traitement de vos données repose sur :\n\n• votre consentement (création de compte, sauvegarde cloud, géolocalisation) ;\n• l'exécution du service que vous demandez (identification, carnet).",
            ),
            const LegalSection(
              title: "5. Hébergement et sous-traitants",
              content:
                  "Lorsque la synchronisation en ligne est activée, vos données peuvent être hébergées par :\n\n• Render (hébergement de l'API)\n• Supabase (base de données et stockage des photos)\n\nCes prestataires agissent en tant que sous-traitants et sont tenus de garantir la sécurité des données.",
            ),
            const LegalSection(
              title: "6. Durée de conservation",
              content:
                  "• Les données stockées en local sont conservées tant que vous ne les supprimez pas ou ne désinstallez pas l'application.\n• Les données synchronisées en ligne sont conservées tant que votre compte est actif. Leur suppression (locale ou du compte) entraîne leur suppression en ligne.",
            ),
            const LegalSection(
              title: "7. Vos droits",
              content:
                  "Conformément au RGPD, vous disposez des droits suivants :\n\n• droit d'accès à vos données ;\n• droit de rectification ;\n• droit à l'effacement (suppression de vos observations ou de votre compte) ;\n• droit à la portabilité ;\n• droit d'opposition et de retrait du consentement.\n\nVous pouvez exercer ces droits directement dans l'application (suppression des observations / du compte) ou en contactant : aricharddevesvrotte@gmail.com.",
            ),
            const LegalSection(
              title: "8. Sécurité",
              content:
                  "Nous mettons en œuvre des mesures de sécurité adaptées :\n\n• mots de passe stockés de manière sécurisée ;\n• minimisation des données collectées ;\n• traitement des photos en local (non transmises pour l'analyse) ;\n• communication sécurisée avec les services en ligne.",
            ),
            const LegalSection(
              title: "9. Données des mineurs",
              content:
                  "L'application étant accessible à un large public, si vous avez moins de 15 ans, l'utilisation de l'application et la création d'un compte doivent se faire avec l'accord d'un titulaire de l'autorité parentale.",
            ),
            const LegalSection(
              title: "10. Modifications",
              content:
                  "Cette politique de confidentialité peut être mise à jour. Toute modification importante vous sera signalée au sein de l'application.",
            ),
            const LegalSection(
              title: "11. Contact",
              content:
                  "Pour toute question relative à vos données personnelles :\n\nAmaury RICHARD DE VESVROTTE — aricharddevesvrotte@gmail.com",
            ),
            const SizedBox(height: 4),
            const Text(
              "Dernière mise à jour : 28 juin 2026",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
