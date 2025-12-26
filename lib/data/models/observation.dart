class Observation {
  final int id;
  final int birdId;
  final int userId;
  final String birdName;
  final String latinBirdName;
  final String? media;
  final String? mediaAudio;
  final String? note;
  final DateTime date;
  final DateTime hour;
  final String coordinate;
  final String? size;
  final String? gender;
  final bool localisationConfidentiality;
  final bool photoConfidentiality;

  Observation({
    required this.id,
    required this.birdId,
    required this.userId,
    required this.birdName,
    required this.latinBirdName,
    this.media,
    this.mediaAudio,
    this.note,
    required this.date,
    required this.hour,
    required this.coordinate,
    this.size,
    this.gender,
    required this.localisationConfidentiality,
    required this.photoConfidentiality,
  });
}
