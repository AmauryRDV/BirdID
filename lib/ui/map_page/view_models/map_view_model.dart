import 'dart:ui' as ui;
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

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _observationCount = 0;
  int get observationCount => _observationCount;

  LatLng? _selectedPosition;
  LatLng? get selectedPosition => _selectedPosition;

  static const LatLng _defaultLocation = LatLng(48.8566, 2.3522);

  Future<void> loadObservations(
      Function(Observation, LatLng) onMarkerTap) async {
    _isLoading = true;
    notifyListeners();

    final observations = await _database.observationsDao.getAllObservations();

    final markers = <Marker>[];
    for (final obs in observations) {
      final lat = obs.latitude;
      final lng = obs.longitude;
      if (lat == null || lng == null) continue;

      final pos = LatLng(lat, lng);
      markers.add(Marker(
        point: pos,
        width: 44,
        height: 52,
        key: ValueKey('obs_${obs.id}'),
        child: GestureDetector(
          onTap: () => onMarkerTap(obs, pos),
          child: _ObservationMarker(),
        ),
      ));
    }

    _markers = markers;
    _observationCount = markers.length;
    _isLoading = false;
    notifyListeners();
  }

  void setSelectionMarker(LatLng point) {
    _selectedPosition = point;
    _markers = [
      Marker(
        point: point,
        width: 44,
        height: 52,
        child: _SelectionMarker(),
      ),
    ];
    notifyListeners();
  }

  Future<Position> getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Les services de localisation sont désactivés.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permission de localisation refusée.');
      }
    }

    return Geolocator.getCurrentPosition();
  }
}

class _ObservationMarker extends StatelessWidget {
  const _ObservationMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.blue.shade800,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(Icons.flutter_dash, color: Colors.white, size: 20),
        ),
        CustomPaint(
          size: const Size(12, 7),
          painter: _PinTipPainter(color: Colors.blue.shade800),
        ),
      ],
    );
  }
}

class _SelectionMarker extends StatelessWidget {
  const _SelectionMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.orange.shade700,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(Icons.add_location_alt, color: Colors.white, size: 20),
        ),
        CustomPaint(
          size: const Size(12, 7),
          painter: _PinTipPainter(color: Colors.orange.shade700),
        ),
      ],
    );
  }
}

class _PinTipPainter extends CustomPainter {
  final Color color;
  _PinTipPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = ui.Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PinTipPainter old) => old.color != color;
}
