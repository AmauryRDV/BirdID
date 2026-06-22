import 'dart:io';

class ObservationModel {
  final String? id;
  final int birdId;
  final String birdName;
  final String date;
  final String time;
  final String location;
  final String note;
  final String size;
  final String gender;
  final String imagePath;
  final String userId;

  ObservationModel({
    this.id,
    required this.birdId,
    required this.birdName,
    required this.date,
    required this.time,
    required this.location,
    required this.note,
    required this.size,
    required this.gender,
    required this.imagePath,
    required this.userId,
  });

  Map<String, dynamic> toMap() {
    return {
      'birdId': birdId,
      'birdName': birdName,
      'date': date,
      'time': time,
      'location': location,
      'note': note,
      'size': size,
      'gender': gender,
      'imagePath': imagePath,
      'userId': userId,
    };
  }
}
