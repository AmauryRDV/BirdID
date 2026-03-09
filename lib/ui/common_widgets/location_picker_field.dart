import 'package:birdid/ui/common_widgets/map_picker_page.dart';
import 'package:flutter/material.dart';

class LocationPickerField extends StatelessWidget {
  final TextEditingController controller;
  final Function(double latitude, double longitude, String address) onLocationSelected;

  const LocationPickerField({
    super.key,
    required this.controller,
    required this.onLocationSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () async {
          final result = await Navigator.of(context).push<Map<String, dynamic>>(
            MaterialPageRoute(builder: (context) => const MapPickerPage()),
          );
          if (result != null) {
            final latitude = result['latitude'];
            final longitude = result['longitude'];
            final address = result['address'];
            controller.text = address;
            onLocationSelected(latitude, longitude, address);
          }
        },
        child: IgnorePointer(
          child: TextField(
            controller: controller,
            readOnly: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.location_on, color: Color(0xFF4A89BF)),
              hintText: "Lieu de l'observation",
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              suffixIcon: const Icon(Icons.map, color: Colors.grey),
            ),
          ),
        ),
      ),
    );
  }
}