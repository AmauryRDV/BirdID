import 'dart:io';
import 'package:dio/dio.dart';

abstract class INaturalistRemoteDataSource {
  Future<Map<String, dynamic>> identifyFromImage(File image);

}

class INaturalistRemoteDataSourceImpl implements INaturalistRemoteDataSource {
  final Dio dio;

  static const String _baseUrl = 'https://api.inaturalist.org/v1';

  INaturalistRemoteDataSourceImpl({required this.dio});


  @override
  void init() {

    const accessToken = 'VOTRE_TOKEN_D_ACCES';
    dio.options.headers['Authorization'] = accessToken;
  }

  @override
  Future<Map<String, dynamic>> identifyFromImage(File image) async {
    const endpoint = '$_baseUrl/computervision/score_image';

    try {
      String fileName = image.path.split('/').last;
      FormData formData = FormData.fromMap({
        'image': await MultipartFile.fromFile(image.path, filename: fileName),
      });

      final response = await dio.post(endpoint, data: formData);

      if (response.statusCode == 200 && response.data != null) {
        return response.data;
      } else {
        throw Exception(
            'Échec de l\'identification depuis iNaturalist: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Erreur réseau en contactant iNaturalist: $e');
    } catch (e) {
      throw Exception('Une erreur inattendue est survenue: $e');
    }
  }
}
