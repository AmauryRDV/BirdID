import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'view_models/map_view_model.dart';
import '../../data/services/local/app_database.dart';

class MapPage extends StatefulWidget {
  final bool isSelecting;
  final LatLng? initialPosition;

  const MapPage({super.key, this.isSelecting = false, this.initialPosition});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final viewModel = context.read<MapViewModel>();
      if (widget.isSelecting) {
        if (widget.initialPosition != null) {
          viewModel.setSelectionMarker(widget.initialPosition!);
        } else {
          _moveToUserLocation();
        }
      } else {
        viewModel.loadObservations();
      }
    });
  }

  Future<void> _moveToUserLocation() async {
    try {
      final viewModel = context.read<MapViewModel>();
      final pos = await viewModel.getCurrentLocation();
      _mapController.move(LatLng(pos.latitude, pos.longitude), 15.0);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();

    return Scaffold(
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: widget.initialPosition ?? const LatLng(48.8566, 2.3522),
          initialZoom: 13.0,
          onTap: (tapPosition, point) {
            if (widget.isSelecting) {
              viewModel.setSelectionMarker(point);
            }
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
            userAgentPackageName: 'com.example.birdid',
          ),
          MarkerLayer(markers: viewModel.markers),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _moveToUserLocation,
        child: const Icon(Icons.my_location),
      ),
    );
  }
}