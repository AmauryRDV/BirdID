class ObservationModel {
  final int? id;
  final int birdId;
  final String birdName;
  final String date;
  final String time;
  final String? note;
  final int size;
  final String gender;
  final int userId;

  ObservationModel({
    this.id,
    required this.birdId,
    required this.birdName,
    required this.date,
    required this.time,
    this.note,
    required this.size,
    required this.gender,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'birdid': birdId,
      'birdname': birdName,
      'date': date,
      'time': time,
      if (note != null) 'note': note,
      'size': size,
      'gender': gender,
    };
  }
}
