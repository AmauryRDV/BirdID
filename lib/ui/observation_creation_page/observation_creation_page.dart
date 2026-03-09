import 'dart:io';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:birdid/ui/observation_creation_page/view_models/observation_creation_model.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:birdid/ui/common_widgets/location_picker_field.dart';

class ObservationCreationPage extends StatelessWidget {
  final File imageFile;
  final Map<String, dynamic> birdData;

  const ObservationCreationPage({
    super.key,
    required this.imageFile,
    required this.birdData,
  });

  Future<void> _selectDate(BuildContext context, ObservationCreationViewModel viewModel) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      viewModel.setSelectedDate(picked);
    }
  }

  Future<void> _selectTime(BuildContext context, ObservationCreationViewModel viewModel) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: viewModel.selectedTime,
    );
    if (picked != null) {
      viewModel.setSelectedTime(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ObservationCreationViewModel>();
    final fb.User? currentUser = fb.FirebaseAuth.instance.currentUser;

    final dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(viewModel.selectedDate));
    final timeController = TextEditingController(text: viewModel.selectedTime.format(context));
    final locationController = TextEditingController(text: viewModel.location);
    final noteController = TextEditingController(text: viewModel.note);

    noteController.addListener(() => viewModel.setNote(noteController.text));

    Widget _buildSectionTitle(String title) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 15),
        child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F4362))),
      );
    }

    Widget _buildTextField(IconData icon, String hint, TextEditingController controller, Function(String)? onChanged, {IconData? suffixIcon}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: const Color(0xFF4A89BF)),
            suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: Colors.grey) : null,
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
      );
    }

    Widget _buildPickerField({required IconData icon, required String hint, required TextEditingController controller, required VoidCallback onTap}) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: onTap,
          child: IgnorePointer(
            child: TextField(
              controller: controller,
              readOnly: true,
              decoration: InputDecoration(
                prefixIcon: Icon(icon, color: const Color(0xFF4A89BF)),
                hintText: hint,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      );
    }

    Widget _buildChoiceChip(String label, IconData icon) {
      bool isSelected = viewModel.selectedSize == label;
      return GestureDetector(
        onTap: () => viewModel.setSelectedSize(label),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.28,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF4A89BF) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSelected ? const Color(0xFF4A89BF) : Colors.grey.shade300),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 20),
              Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F0),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF1F4362)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          currentUser == null ? "Explorateur Anonyme" : "Ma Nouvelle Observation",
          style: const TextStyle(color: Color(0xFF1F4362), fontSize: 16),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Column(
                children: [
                  Text(
                    birdData['french_name'],
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF4A89BF)),
                  ),
                  const SizedBox(height: 5),
                  if (currentUser == null)
                    const Text(
                      "(Mode Invité - Sauvegarde locale)",
                      style: TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.file(imageFile, height: 200, fit: BoxFit.cover),
            ),
            const SizedBox(height: 25),

            _buildSectionTitle("Où et quand ?"),
            _buildPickerField(icon: Icons.calendar_today, hint: "Date", controller: dateController, onTap: () => _selectDate(context, viewModel)),
            _buildPickerField(icon: Icons.access_time, hint: "Heure", controller: timeController, onTap: () => _selectTime(context, viewModel)),
            LocationPickerField(
              controller: locationController,
              onLocationSelected: (latitude, longitude, address) {
                viewModel.setLocation(address);
                viewModel.setLatitude(latitude);
                viewModel.setLongitude(longitude);
              },
            ),

            const SizedBox(height: 20),
            _buildSectionTitle("Détails & Notes"),
            _buildTextField(Icons.edit_note, "Notes (comportement, chant...)", noteController, (value) => viewModel.setNote(value)),

            const SizedBox(height: 20),
            const Text("Taille", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1F4362))),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildChoiceChip('Petit', Icons.height),
                _buildChoiceChip('Moyen', Icons.height),
                _buildChoiceChip('Grand', Icons.height),
              ],
            ),

            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () async {
                final success = await viewModel.saveObservation(
                  birdData: birdData,
                  imageFilePath: imageFile.path,
                );
                if (success) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Observation enregistrée avec succès !")),
                    );
                    Navigator.of(context).pop();
                  }
                } else {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Erreur lors de la sauvegarde de l'observation")),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4A89BF),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text("ENREGISTRER L'OBSERVATION", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}