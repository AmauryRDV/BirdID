import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:birdid/domain/models/bird.dart';
import 'package:birdid/ui/identification_page/identification_page.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

List<Object?> _processImageForInference(Uint8List bytes) {
  final image = img.decodeImage(bytes);
  if (image == null) return [null, null, null];

  double? lat, lng;
  try {
    final gps = image.exif.gpsIfd;
    if (!gps.isEmpty) {
      final latTag = gps[2];
      final lngTag = gps[4];
      if (latTag != null && lngTag != null) {
        final latRef = gps[1]?.toString() ?? 'N';
        final lngRef = gps[3]?.toString() ?? 'E';
        double toDeg(dynamic v) {
          final list = v.toList() as List;
          if (list.length < 3) return 0;
          return (list[0] as dynamic).toDouble() +
              (list[1] as dynamic).toDouble() / 60 +
              (list[2] as dynamic).toDouble() / 3600;
        }
        var la = toDeg(latTag);
        var lo = toDeg(lngTag);
        if (latRef.contains('S')) la = -la;
        if (lngRef.contains('W')) lo = -lo;
        if (la.abs() >= 0.001 || lo.abs() >= 0.001) {
          lat = la;
          lng = lo;
        }
      }
    }
  } catch (_) {}

  final resized = img.copyResize(image, width: 300, height: 300);
  final input = List.generate(1, (_) =>
    List.generate(300, (y) =>
      List.generate(300, (x) {
        final pixel = resized.getPixel(x, y);
        return [pixel.r.toDouble(), pixel.g.toDouble(), pixel.b.toDouble()];
      })
    )
  );

  return [input, lat, lng];
}

class ScanViewModel extends ChangeNotifier {
  Interpreter? _interpreter;
  List<BirdModel>? _birds;
  List<String>? _labels;
  bool _isModelLoaded = false;
  (double, double)? _lastGps;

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
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1920,
      imageQuality: 85,
    );

    if (pickedFile == null) {
      return;
    }

    File imageFile = File(pickedFile.path);
    _lastGps = null;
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
                gpsLat: _lastGps?.$1,
                gpsLng: _lastGps?.$2,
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
      final imageData = await imageFile.readAsBytes();
      final processed = await compute(_processImageForInference, imageData);

      final input = processed[0];
      if (input == null) {
        debugPrint("❌ Impossible de décoder l'image");
        return null;
      }

      _lastGps = (processed[1] != null && processed[2] != null)
          ? (processed[1] as double, processed[2] as double)
          : null;

      debugPrint("🔍 Input shape généré: [1, 300, 300, 3]");

      var outputShape = _interpreter!.getOutputTensor(0).shape;
      var outputBuffer =
      List.filled(outputShape.reduce((a, b) => a * b), 0.0)
          .reshape(outputShape);

      _interpreter!.run(input, outputBuffer);

      List<double> probabilities = List<double>.from(outputBuffer[0]);

      debugPrint("📊 Probabilities length: ${probabilities.length}");
      debugPrint("📊 Labels length: ${_labels!.length}");

      List<Map<String, dynamic>> finalResults = [];

      for (int i = 0; i < probabilities.length; i++) {
        if (i >= _labels!.length) break;

        final sciName = _labels![i].trim();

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

      debugPrint("🏆 TOP 3:");
      for (int i = 0; i < finalResults.take(3).length; i++) {
        final res = finalResults[i];
        debugPrint(
            "   ${i + 1}. ${res['bird'].birdName} "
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
