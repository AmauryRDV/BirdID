import 'package:birdid/ui/scan_page/view_models/scan_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // ScanViewModel dépend de tflite_flutter (bibliothèque native) et de
  // rootBundle : sa surface publique testable sans device réel se limite à
  // isModelLoaded. L'inférence elle-même est couverte par le cahier de
  // recettes (RF-03, exécuté sur un appareil réel).
  TestWidgetsFlutterBinding.ensureInitialized();

  test('isModelLoaded est false tant que le modèle TFLite n\'a pas fini de charger', () {
    final vm = ScanViewModel();

    expect(vm.isModelLoaded, false);
  });
}
