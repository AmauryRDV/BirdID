import 'dart:io';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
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

  // Dio séparé pour Supabase Storage : pas d'auth header (le token API n'est pas un token Supabase),
  // timeout plus long pour les fichiers image.
  static final Dio _storageDio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 120),
    validateStatus: (status) => status != null && status < 500,
  ));

  ObservationSyncService(this._database, String token)
      : _dio = Dio(BaseOptions(
          baseUrl: _baseUrl,
          headers: {'Authorization': 'Bearer $token'},
          connectTimeout: const Duration(seconds: 60), // Render cold start peut prendre 30-60s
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
      await _syncAchievements(remoteUserId);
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

      final body = <String, dynamic>{'points': localUser.points};
      if (localUser.note != null && localUser.note!.isNotEmpty) {
        body['note'] = localUser.note;
      }
      if (localUser.avatar != null && localUser.avatar!.isNotEmpty) {
        body['avatar'] = localUser.avatar;
      }

      final response = await _dio.put('/users/$remoteUserId', data: body);
      if (response.statusCode != null && response.statusCode! < 300) {
        debugPrint('Sync: profil (${localUser.points} pts) envoyé pour user $remoteUserId ✓');
      } else {
        debugPrint('Sync: profil → HTTP ${response.statusCode} – ${response.data}');
      }
    } catch (e) {
      debugPrint('Sync: erreur envoi profil: $e');
    }
  }

  // Progression calculée localement par AchievementService : l'API se contente de la
  // stocker telle quelle, sans recalcul serveur (même logique que _syncPoints).
  Future<void> _syncAchievements(int remoteUserId) async {
    try {
      final achievements = await _database.userAchievementsDao.getUserAchievementsWithDefinitions(0);

      for (final item in achievements) {
        final userAch = item.userAchievement;
        if (userAch.currentProgress == 0 && !userAch.unlocked) continue;

        final response = await _dio.put(
          '/users/$remoteUserId/achievements/${userAch.achievementId}',
          data: {
            'current_progress': userAch.currentProgress,
            'unlocked': userAch.unlocked,
          },
        );

        if (response.statusCode != null && response.statusCode! < 300) {
          debugPrint('Sync: succès "${item.achievement.name}" (${userAch.currentProgress}/${item.achievement.target}) ✓');
        } else {
          debugPrint('Sync: succès "${item.achievement.name}" → HTTP ${response.statusCode}');
        }
      }
    } catch (e) {
      debugPrint('Sync: erreur envoi succès: $e');
    }
  }

  Future<void> pullAll(int remoteUserId) async {
    await _pullProfile(remoteUserId);
    await _pullObservations(remoteUserId);
    await _pullAchievements(remoteUserId);
  }

  Future<void> _pullAchievements(int remoteUserId) async {
    try {
      final response = await _dio.get('/users/$remoteUserId/achievements');
      if (response.statusCode != 200 || response.data is! List) return;

      final items = response.data as List<dynamic>;
      for (final dynamic item in items) {
        final achievementId = int.tryParse(item['achievement_id'].toString());
        if (achievementId == null) continue;

        final progress = int.tryParse(item['current_progress'].toString()) ?? 0;
        final unlocked = item['unlocked'] == true;
        final unlockDateStr = item['unlock_date']?.toString();
        final unlockDate = unlockDateStr != null ? DateTime.tryParse(unlockDateStr) : null;

        await _database.userAchievementsDao.mergeFromRemote(
          0,
          achievementId,
          remoteProgress: progress,
          remoteUnlocked: unlocked,
          remoteUnlockDate: unlockDate,
        );
      }
      debugPrint('Pull: succès récupérés (${items.length}) ✓');
    } catch (e) {
      debugPrint('Pull: erreur succès: $e');
    }
  }

  Future<void> _pullProfile(int remoteUserId) async {
    try {
      final response = await _dio.get('/users/$remoteUserId');
      if (response.statusCode == 200 && response.data is Map) {
        final d = response.data as Map<String, dynamic>;
        await _database.usersDao.updateFromRemote(
          0,
          // points est un bigint côté Postgres : pg le sérialise en string ("95"), pas en
          // number JSON. Un cast direct `as num?` plante sur cette string (avalé par le
          // catch englobant), donc les points locaux n'étaient jamais mis à jour.
          points: d['points'] != null ? int.tryParse(d['points'].toString()) : null,
          note: d['notes']?.toString(),
          avatar: d['avatar']?.toString(),
        );
        debugPrint('Pull: profil user $remoteUserId récupéré ✓');
      }
    } catch (e) {
      debugPrint('Pull: erreur profil: $e');
    }
  }

  Future<void> _pullObservations(int remoteUserId) async {
    try {
      int page = 1;
      const int limit = 50;
      bool hasMore = true;

      while (hasMore) {
        final response = await _dio.get(
          '/users/$remoteUserId/observations',
          queryParameters: {'page': page, 'limit': limit},
        );

        if (response.statusCode != 200) break;

        final raw = response.data;
        final List<dynamic> items = raw is List
            ? raw
            : ((raw as Map<String, dynamic>)['observations'] ??
               raw['data'] ??
               <dynamic>[]);

        if (items.isEmpty) break;
        hasMore = items.length >= limit;

        for (final dynamic item in items) {
          final remoteId = int.tryParse(item['id'].toString());
          if (remoteId == null) continue;

          final dateStr = item['date']?.toString();
          if (dateStr == null) continue;
          final date = DateTime.tryParse(dateStr);
          if (date == null) continue;

          DateTime hour = date;
          final timeStr = item['time']?.toString();
          if (timeStr != null) {
            final parts = timeStr.split(':');
            if (parts.length >= 2) {
              hour = DateTime(
                date.year, date.month, date.day,
                int.tryParse(parts[0]) ?? 0,
                int.tryParse(parts[1]) ?? 0,
              );
            }
          }

          final lat = double.tryParse(item['latitude']?.toString() ?? '');
          final lng = double.tryParse(item['longitude']?.toString() ?? '');
          final coordinate = (lat != null && lng != null) ? '$lat,$lng' : '';

          final imageUrl = item['imagepath']?.toString();
          final localImagePath = (imageUrl != null && imageUrl.isNotEmpty)
              ? await _downloadImage(imageUrl, remoteId)
              : null;

          final companion = ObservationsCompanion(
            birdId: Value(int.tryParse(item['birdid'].toString()) ?? 0),
            userId: const Value(0),
            birdName: Value(item['birdname']?.toString() ?? ''),
            latinBirdName: const Value(''),
            date: Value(date),
            hour: Value(hour),
            note: Value(item['note']?.toString()),
            size: Value(_reverseMapSize(item['size']?.toString())),
            gender: Value(_reverseMapGender(item['gender']?.toString())),
            media: Value(localImagePath),
            coordinate: Value(coordinate),
            latitude: Value(lat),
            longitude: Value(lng),
            clientId: Value(item['client_id']?.toString()),
            remoteId: Value(remoteId),
            isSynced: const Value(true),
          );

          await _database.observationsDao.insertIfAbsent(companion);
        }

        page++;
      }

      debugPrint('Pull: observations récupérées (${page - 1} page(s)) ✓');
    } catch (e) {
      debugPrint('Pull: erreur observations: $e');
    }
  }

  Future<String?> _downloadImage(String imageUrl, int remoteId) async {
    try {
      // Utilise _storageDio (sans Authorization) car le token API n'est pas valide pour Supabase
      final response = await _storageDio.get<dynamic>(
        imageUrl,
        options: Options(responseType: ResponseType.bytes),
      );
      if (response.statusCode != 200 || response.data == null) {
        debugPrint('Pull: image obs $remoteId → HTTP ${response.statusCode}');
        return null;
      }

      final dir = await getApplicationDocumentsDirectory();
      final rawExt = imageUrl.split('.').last.split('?').first;
      final ext = rawExt.length <= 5 ? rawExt : 'jpg';
      final file = File(p.join(dir.path, 'obs_$remoteId.$ext'));
      await file.writeAsBytes(response.data as List<int>);
      debugPrint('Pull: image obs $remoteId téléchargée → ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Pull: échec téléchargement image obs $remoteId: $e');
      return null;
    }
  }

  static String? _reverseMapSize(String? size) {
    switch (size) {
      case '1': return 'Petit';
      case '3': return 'Grand';
      default: return 'Moyen';
    }
  }

  static String? _reverseMapGender(String? gender) {
    switch (gender) {
      case 'male': return 'Mâle';
      case 'female': return 'Femelle';
      default: return 'Inconnu';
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
