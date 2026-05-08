import '../../domain/models/bird.dart';
import '../services/local/app_database.dart';

class BirdRepository {
  final AppDatabase _db;

  BirdRepository(this._db);

  Future<BirdModel?> getBirdById(int id) async {
    final birdData = await _db.birdsDao.getBird(id);

    if (birdData == null) {
      return null;
    }

    return BirdModel(
      id: birdData.id,
      birdName: birdData.birdName,
      latinBirdName: birdData.latinBirdName,
      media: birdData.media,
      funfact: birdData.funfact,
      rarity: birdData.rarity,
    );
  }

  Future<BirdModel?> getBirdByLatinName(String latinName) async {
    final birdData = await _db.birdsDao.getBirdByLatinName(latinName);
    if (birdData == null) {
      return null;
    }
    return BirdModel(
      id: birdData.id,
      birdName: birdData.birdName,
      latinBirdName: birdData.latinBirdName,
      media: birdData.media,
      funfact: birdData.funfact,
      rarity: birdData.rarity,
    );

}
}