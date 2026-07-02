import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'view_models/map_view_model.dart';
import '../notebook_page/detail_view.dart';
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
        viewModel.loadObservations((obs, pos) {
          _mapController.move(pos, 15.0);
          _showObservationPopup(obs);
        });
      }
    });
  }

  void _showObservationPopup(Observation obs) {
    final pageContext = context;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),

              // Photo
              if (obs.media != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      File(obs.media!),
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _ImagePlaceholder(),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: _ImagePlaceholder(),
                ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nom
                    Text(
                      obs.birdName,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                    ),
                    Text(
                      obs.latinBirdName,
                      style: const TextStyle(
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey),
                    ),
                    const SizedBox(height: 12),

                    // Infos
                    _InfoRow(
                      icon: Icons.calendar_today_outlined,
                      text: DateFormat('d MMM yyyy').format(obs.date),
                    ),
                    if (obs.coordinate.isNotEmpty)
                      _InfoRow(
                        icon: Icons.place_outlined,
                        text: obs.coordinate,
                        maxLines: 2,
                      ),
                    if (obs.size != null || obs.gender != null)
                      _InfoRow(
                        icon: Icons.info_outline,
                        text: [obs.size, obs.gender]
                            .whereType<String>()
                            .join('  ·  '),
                      ),

                    const SizedBox(height: 16),

                    // Bouton
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          Navigator.of(pageContext).push(
                            MaterialPageRoute(
                              builder: (_) => DetailView(observation: obs),
                            ),
                          );
                        },
                        icon: const Icon(Icons.open_in_new,
                            color: Colors.white, size: 18),
                        label: const Text(
                          "Voir l'observation",
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade800,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _moveToUserLocation() async {
    try {
      final viewModel = context.read<MapViewModel>();
      final pos = await viewModel.getCurrentLocation();
      _mapController.move(LatLng(pos.latitude, pos.longitude), 15.0);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<MapViewModel>();

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialPosition ??
                  const LatLng(48.8566, 2.3522),
              initialZoom: 13.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
              onTap: (tapPosition, point) {
                if (widget.isSelecting) {
                  viewModel.setSelectionMarker(point);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.example.birdid',
              ),
              MarkerLayer(markers: viewModel.markers),
              RichAttributionWidget(
                alignment: AttributionAlignment.bottomLeft,
                attributions: [
                  TextSourceAttribution('OpenStreetMap contributors'),
                  TextSourceAttribution('CARTO'),
                ],
              ),
            ],
          ),

          // Badge compteur en haut
          if (!widget.isSelecting)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 0,
              right: 0,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: viewModel.isLoading
                      ? _MapChip(
                          key: const ValueKey('loading'),
                          icon: Icons.hourglass_empty,
                          label: 'Chargement…',
                        )
                      : viewModel.observationCount == 0
                          ? _MapChip(
                              key: const ValueKey('empty'),
                              icon: Icons.info_outline,
                              label: 'Aucune observation géolocalisée',
                            )
                          : _MapChip(
                              key: ValueKey(viewModel.observationCount),
                              icon: Icons.flutter_dash,
                              label:
                                  '${viewModel.observationCount} observation${viewModel.observationCount > 1 ? 's' : ''}',
                            ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _moveToUserLocation,
        backgroundColor: Colors.blue.shade800,
        shape: const CircleBorder(),
        child: const Icon(Icons.my_location, color: Colors.white),
      ),
    );
  }
}

// ── Widgets helpers ───────────────────────────────────────────────────────────

class _MapChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MapChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.blue.shade800),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.blue.shade900),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final int maxLines;

  const _InfoRow(
      {required this.icon, required this.text, this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: Colors.grey.shade500),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported_outlined,
              size: 36, color: Colors.grey.shade400),
          const SizedBox(height: 6),
          Text('Aucune photo',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400)),
        ],
      ),
    );
  }
}
