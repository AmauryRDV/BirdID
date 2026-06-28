class BirdModel {
  final int id;
  final String birdName;
  final String latinBirdName;
  final String? media;
  final String? funfact;
  final String? rarity;
  final String? habitat;

  BirdModel({
    required this.id,
    required this.birdName,
    required this.latinBirdName,
    this.media,
    this.funfact,
    this.rarity,
    this.habitat,
  });


  factory BirdModel.fromJson(Map<String, dynamic> json) {
    return BirdModel(
      id: json['id'],
      birdName: json['birdname'],
      latinBirdName: json['latinbirdname'],
      media: json['media'],
      funfact: json['funfact'],
      rarity: json['rarity'],
      habitat: json['habitat'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'birdname': birdName,
      'latinbirdname': latinBirdName,
      'media': media,
      'funfact': funfact,
      'rarity': rarity,
      'habitat': habitat,
    };
  }
}
