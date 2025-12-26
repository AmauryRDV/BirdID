class Bird {
  final int id;
  final String birdName;
  final String latinBirdName;
  final String? media;
  final String? funfact;
  final String? rarity;
  final String? habitat;

  Bird({
    required this.id,
    required this.birdName,
    required this.latinBirdName,
    this.media,
    this.funfact,
    this.rarity,
    this.habitat,
  });
}
