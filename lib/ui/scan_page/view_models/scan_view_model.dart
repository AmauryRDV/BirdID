import 'dart:convert';
import 'dart:io';
import 'package:birdid/domain/models/bird.dart';
import 'package:birdid/ui/identification_page/identification_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

class ScanViewModel extends ChangeNotifier {
  Interpreter? _interpreter;
  List<BirdModel>? _birds;
  List<String>? _labels;
  bool _isModelLoaded = false;

  bool get isModelLoaded => _isModelLoaded;

  ScanViewModel() {
    _init();
  }

  Future<void> _init() async {
    await _loadModel();
    await _loadData();
    await _loadLabels();
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/bird_model_V0-8.tflite');

      // 🔍 DEBUG : affiche la shape du modèle
      final inputShape = _interpreter!.getInputTensor(0).shape;
      debugPrint("✅ Modèle chargé. Input shape: $inputShape");

      _isModelLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur chargement modèle: $e");
    }
  }

  Future<void> _loadData() async {
    try {
      final String response = await rootBundle.loadString('assets/json/birds_list.json');
      final List<dynamic> data = json.decode(response);
      _birds = data.map((json) => BirdModel.fromJson(json)).toList();
      debugPrint("✅ ${_birds!.length} espèces chargées du JSON");
    } catch (e) {
      debugPrint("❌ Erreur chargement JSON: $e");
    }
  }

  Future<void> _loadLabels() async {
    try {
      final raw = await rootBundle.loadString('assets/models/labels.txt');
      _labels = raw.trim().split('\n').map((e) => e.trim()).toList();
      debugPrint("✅ ${_labels!.length} labels chargés (ordre Keras)");
      debugPrint("   Aperçu: ${_labels!.take(3).toList()}");
    } catch (e) {
      debugPrint("❌ Erreur chargement labels: $e");
      _labels = [];
    }
  }

  Future<void> pickAndScanImage(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile == null) {
      return;
    }

    File imageFile = File(pickedFile.path);
    _showLoading(context);

    try {
      final results = await _runInference(imageFile);

      if (context.mounted) {
        Navigator.of(context).pop();
      }

      if (results != null && results.isNotEmpty) {
        if (context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => IdentificationPage(
                imageFile: imageFile,
                results: results,
              ),
            ),
          );
        }
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Could not identify the bird. Please try again.'),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error during pickAndScanImage: $e");
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('An error occurred. Please try again.')),
        );
      }
    }
  }

  void _showLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  Future<List<Map<String, dynamic>>?> _runInference(File imageFile) async {
    if (_interpreter == null || _birds == null || _labels == null) {
      debugPrint("❌ Modèle, données ou labels non chargés");
      return null;
    }

    try {
      final imageData = imageFile.readAsBytesSync();
      img.Image? originalImage = img.decodeImage(imageData);

      if (originalImage == null) {
        debugPrint("❌ Impossible de décoder l'image");
        return null;
      }

      // ✅ Resize en 300×300 (EfficientNet-B3)
      img.Image resizedImage = img.copyResize(
        originalImage,
        width: 300,
        height: 300,
      );

      // ✅ Pixels BRUTS [0,255] — PAS de division par 255
      // (preprocess_input d'EfficientNet est quasi identité, normalisation interne)
      var input = List.generate(1, (i) =>
          List.generate(300, (y) =>
              List.generate(300, (x) {
                final pixel = resizedImage.getPixel(x, y);
                return [
                  pixel.r.toDouble(),
                  pixel.g.toDouble(),
                  pixel.b.toDouble(),
                ];
              })
          )
      );

      debugPrint("🔍 Input shape généré: [1, 300, 300, 3]");

      var outputShape = _interpreter!.getOutputTensor(0).shape;
      var outputBuffer =
      List.filled(outputShape.reduce((a, b) => a * b), 0.0)
          .reshape(outputShape);

      _interpreter!.run(input, outputBuffer);

      List<double> probabilities = List<double>.from(outputBuffer[0]);

      debugPrint("📊 Probabilities length: ${probabilities.length}");
      debugPrint("📊 Labels length: ${_labels!.length}");

      // ✅ Mapping par NOM SCIENTIFIQUE (ordre des labels = ordre Keras)
      List<Map<String, dynamic>> finalResults = [];

      for (int i = 0; i < probabilities.length; i++) {
        if (i >= _labels!.length) break;

        final sciName = _labels![i].trim();

        // Cherche l'oiseau par nom scientifique
        final bird = _birds!.firstWhere(
              (b) => b.latinBirdName.toLowerCase() == sciName.toLowerCase(),
          orElse: () {
            debugPrint("⚠️  Espèce non trouvée pour: $sciName");
            return _birds!.first;
          },
        );

        finalResults.add({
          'bird': bird,
          'prob': probabilities[i],
        });
      }

      finalResults.sort((a, b) => b['prob'].compareTo(a['prob']));

      // Debug : affiche le top 3
      debugPrint("🏆 TOP 3:");
      for (int i = 0; i < finalResults.take(3).length; i++) {
        final res = finalResults[i];
        debugPrint(
            "   ${i + 1}. ${res['bird'].birdName} " // <-- Corrigé ici
                "(${res['bird'].latinBirdName}) - ${(res['prob'] * 100).toStringAsFixed(1)}%"
        );

      }

      return finalResults.take(3).toList();
    } catch (e) {
      debugPrint("❌ Erreur lors de l'inférence: $e");
      return null;
    }
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }
}
