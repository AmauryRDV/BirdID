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
      birdName: json['french_name'],
      latinBirdName: json['scientific_name'],
      media: json['media'],
      funfact: json['funfact'],
      rarity: json['frequency'],
      habitat: json['habitat'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'french_name': birdName,
      'scientific_name': latinBirdName,
      'media': media,
      'funfact': funfact,
      'frequency': rarity,
      'habitat': habitat,
    };
  }
}
