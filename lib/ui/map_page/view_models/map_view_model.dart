import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:birdid/data/services/local/app_database.dart';

class MapViewModel extends ChangeNotifier {
  final AppDatabase _database;

  MapViewModel(this._database);

  List<Marker> _markers = [];
  List<Marker> get markers => _markers;

  LatLng? _selectedPosition;
  LatLng? get selectedPosition => _selectedPosition;

  static const LatLng _defaultLocation = LatLng(48.8566, 2.3522);

  Future<void> loadObservations(Function(Observation, LatLng) onMarkerTap) async {
    final observations = await _database.observationsDao.getAllObservations();
    _markers = observations.map((obs) {
      final pos = _parseCoordinates(obs.coordinate);
      return Marker(
        point: pos,
        width: 45,
        height: 45,
        key: ValueKey('obs_${obs.id}'),
        child: GestureDetector(
          onTap: () => onMarkerTap(obs, pos),
          child: const Icon(Icons.location_on, color: Colors.green, size: 45),
        ),
      );
    }).toList();
    notifyListeners();
  }

  void setSelectionMarker(LatLng point) {
    _selectedPosition = point;
    _markers = [
      Marker(
        point: point,
        width: 45,
        height: 45,
        child: const Icon(Icons.location_on, color: Colors.red, size: 45),
      ),
    ];
    notifyListeners();
  }

  LatLng _parseCoordinates(String coord) {
    try {
      final split = coord.split(',');
      return LatLng(double.parse(split[0]), double.parse(split[1]));
    } catch (e) {
      return _defaultLocation;
    }
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return Future.error('Location services are disabled.');

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return Future.error('Location permissions are denied');
    }
    
    return await Geolocator.getCurrentPosition();
  }
}
