import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';
import '../local/app_database.dart';

class SyncResult {
  final int succeeded;
  final int failed;
  final int skipped;

  const SyncResult({
    required this.succeeded,
    required this.failed,
    required this.skipped,
  });

  bool get hasErrors => failed > 0;
  int get total => succeeded + failed + skipped;
}

class ObservationSyncService {
  final AppDatabase _database;
  final Dio _dio;

  static const _baseUrl = 'https://birdid-api.onrender.com';

  ObservationSyncService(this._database, String token)
      : _dio = Dio(BaseOptions(
          baseUrl: _baseUrl,
          headers: {'Authorization': 'Bearer $token'},
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 60),
          validateStatus: (status) => status != null && status < 500,
        ));

  Future<SyncResult> syncAll({int? remoteUserId}) async {
    final unsynced = await _database.observationsDao.getUnsyncedObservations();

    int succeeded = 0;
    int failed = 0;
    int skipped = 0;

    for (final obs in unsynced) {
      if (obs.media == null || !File(obs.media!).existsSync()) {
        debugPrint('Sync: observation ${obs.id} ignorée (photo introuvable)');
        skipped++;
        continue;
      }

      // Génère et persiste le clientId avant l'envoi pour garantir l'idempotence
      final clientId = obs.clientId ?? const Uuid().v4();
      if (obs.clientId == null) {
        await _database.observationsDao.saveClientId(obs.id, clientId);
      }

      try {
        final imageFile = File(obs.media!);
        final formData = FormData.fromMap({
          'birdid': obs.birdId.toString(),
          'birdname': obs.birdName,
          'date': DateFormat('yyyy-MM-dd').format(obs.date),
          'time': DateFormat('HH:mm:ss').format(obs.hour),
          'size': _mapSize(obs.size),
          'gender': _mapGender(obs.gender),
          'client_id': clientId,
          if (obs.note != null && obs.note!.isNotEmpty) 'note': obs.note,
          if (obs.latitude != null) 'latitude': obs.latitude.toString(),
          if (obs.longitude != null) 'longitude': obs.longitude.toString(),
          'image': await MultipartFile.fromFile(
            imageFile.path,
            filename: p.basename(imageFile.path),
          ),
        });

        final response = await _dio.post('/observations', data: formData);

        if (response.statusCode == 201 || response.statusCode == 200) {
          final remoteId = int.tryParse(response.data['id'].toString());
          if (remoteId != null) {
            await _database.observationsDao.markAsSynced(obs.id, remoteId, clientId);
          }
          succeeded++;
          debugPrint('Sync: observation ${obs.id} → remoteId $remoteId ✓');
        } else {
          debugPrint('Sync: observation ${obs.id} → HTTP ${response.statusCode}');
          failed++;
        }
      } on DioException catch (e) {
        debugPrint('Sync: observation ${obs.id} → erreur réseau: ${e.message}');
        failed++;
      } catch (e) {
        debugPrint('Sync: observation ${obs.id} → erreur: $e');
        failed++;
      }
    }

    if (remoteUserId != null) {
      await _syncPoints(remoteUserId);
    }

    return SyncResult(succeeded: succeeded, failed: failed, skipped: skipped);
  }

  Future<bool> updateRemote(
    int remoteId, {
    String? note,
    String? size,
    String? gender,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final formData = FormData.fromMap({
        if (note != null && note.isNotEmpty) 'note': note,
        if (size != null) 'size': _mapSize(size),
        if (gender != null) 'gender': _mapGender(gender),
        if (latitude != null) 'latitude': latitude.toString(),
        if (longitude != null) 'longitude': longitude.toString(),
      });
      final response = await _dio.put('/observations/$remoteId', data: formData);
      return response.statusCode != null && response.statusCode! < 300;
    } on DioException catch (e) {
      debugPrint('Sync: erreur update distante $remoteId: ${e.message}');
      return false;
    }
  }

  Future<bool> deleteRemote(int remoteId) async {
    try {
      final response = await _dio.delete('/observations/$remoteId');
      return response.statusCode != null && response.statusCode! < 300;
    } on DioException catch (e) {
      debugPrint('Sync: erreur suppression distante $remoteId: ${e.message}');
      return false;
    }
  }

  Future<void> _syncPoints(int remoteUserId) async {
    try {
      final localUser = await _database.usersDao.getUser(0);
      if (localUser == null) return;

      final response = await _dio.put(
        '/users/$remoteUserId',
        data: {'points': localUser.points},
      );
      if (response.statusCode != null && response.statusCode! < 300) {
        debugPrint('Sync: points (${localUser.points}) envoyés pour user $remoteUserId ✓');
      } else {
        debugPrint('Sync: points → HTTP ${response.statusCode} – ${response.data}');
      }
    } catch (e) {
      debugPrint('Sync: erreur envoi points: $e');
    }
  }

  static String _mapSize(String? size) {
    switch (size) {
      case 'Petit':
        return '1';
      case 'Grand':
        return '3';
      default:
        return '2';
    }
  }

  static String _mapGender(String? gender) {
    switch (gender?.toLowerCase()) {
      case 'mâle':
      case 'male':
        return 'male';
      case 'femelle':
      case 'female':
        return 'female';
      default:
        return 'unknown';
    }
  }
}
