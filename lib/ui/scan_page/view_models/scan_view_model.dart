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
  bool _isModelLoaded = false;

  bool get isModelLoaded => _isModelLoaded;

  ScanViewModel() {
    _init();
  }

  Future<void> _init() async {
    await _loadModel();
    await _loadData();
  }

  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/models/bird_model_V0-4.tflite');
      _isModelLoaded = true;
      notifyListeners();
    } catch (e) {
      debugPrint("Erreur chargement modèle: $e");
    }
  }

  Future<void> _loadData() async {
    try {
      final String response = await rootBundle.loadString('assets/json/birds_list.json');
      final List<dynamic> data = json.decode(response);
      _birds = data.map((json) => BirdModel.fromJson(json)).toList();
    } catch (e) {
      debugPrint("Erreur chargement JSON: $e");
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
            const SnackBar(content: Text('Could not identify the bird. Please try again.')),
          );
        }
      }
    } catch (e) {
      debugPrint("Error during pickAndScanImage: $e");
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
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );
  }

  Future<List<Map<String, dynamic>>?> _runInference(File imageFile) async {
    if (_interpreter == null || _birds == null) return null;

    try {
      final imageData = imageFile.readAsBytesSync();
      img.Image? originalImage = img.decodeImage(imageData);
      if (originalImage == null) return null;

      img.Image resizedImage = img.copyResize(originalImage, width: 224, height: 224);

      var input = List.generate(1, (i) => 
        List.generate(224, (y) => 
          List.generate(224, (x) {
            final pixel = resizedImage.getPixel(x, y);
            return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
          })
        )
      );

      var outputShape = _interpreter!.getOutputTensor(0).shape;
      var outputBuffer = List.filled(outputShape.reduce((a, b) => a * b), 0.0).reshape(outputShape);

      _interpreter!.run(input, outputBuffer);

      List<double> probabilities = List<double>.from(outputBuffer[0]);

      List<Map<String, dynamic>> finalResults = [];
      for (int i = 0; i < probabilities.length; i++) {
        if (i < _birds!.length) {
          finalResults.add({
            'bird': _birds![i],
            'prob': probabilities[i],
          });
        }
      }
      
      finalResults.sort((a, b) => b['prob'].compareTo(a['prob']));
      return finalResults.take(3).toList();

    } catch (e) {
      debugPrint("Erreur lors de l'inférence: $e");
      return null;
    }
  }

  @override
  void dispose() {
    _interpreter?.close();
    super.dispose();
  }
}
