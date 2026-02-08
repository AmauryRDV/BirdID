import 'dart:io';
import 'package:birdid/data/services/local/app_database.dart';
import 'package:drift/drift.dart' as drift;
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class ObservationCreationPage extends StatefulWidget {
  final File imageFile;
  final Map<String, dynamic> birdData;

  const ObservationCreationPage({
    super.key,
    required this.imageFile,
    required this.birdData,
  });

  @override
  State<ObservationCreationPage> createState() => _ObservationCreationPageState();
}

class _ObservationCreationPageState extends State<ObservationCreationPage> {
  final _dateController = TextEditingController();
  final _timeController = TextEditingController();
  final _locationController = TextEditingController();
  final _noteController = TextEditingController();

  String _selectedSize = 'Moyen';
  String _selectedGender = 'Inconnu';
  
  final fb.User? _currentUser = fb.FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _dateController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    _timeController.text = DateFormat('HH:mm').format(DateTime.now());
  }

  Future<void> _saveObservation() async {
    final database = Provider.of<AppDatabase>(context, listen: false);

    try {
      final companion = ObservationsCompanion(
        birdId: drift.Value(widget.birdData['id']),
        userId: drift.Value(0),
        birdName: drift.Value(widget.birdData['french_name']),
        latinBirdName: drift.Value(widget.birdData['scientific_name']),
        media: drift.Value(widget.imageFile.path),
        note: drift.Value(_noteController.text),
        date: drift.Value(DateTime.parse(_dateController.text)),
        hour: drift.Value(DateTime.now()),
        coordinate: drift.Value(_locationController.text),
        size: drift.Value(_selectedSize),
        gender: drift.Value(_selectedGender),
      );

      await database.observationsDao.insertObservation(companion);

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Observation enregistrée avec succès !")),
        );
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (e) {
      debugPrint("Erreur lors de la sauvegarde: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors de la sauvegarde : $e")),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      setState(() => _dateController.text = DateFormat('yyyy-MM-dd').format(picked));
    }
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _timeController.text = picked.format(context));
    }
  }

  @override
  Widget build(BuildContext context) {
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
          _currentUser == null ? "Explorateur Anonyme" : "Ma Nouvelle Observation",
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
                    widget.birdData['french_name'],
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF4A89BF)),
                  ),
                  const SizedBox(height: 5),
                  if (_currentUser == null)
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
              child: Image.file(widget.imageFile, height: 200, fit: BoxFit.cover),
            ),
            const SizedBox(height: 25),

            _buildSectionTitle("Où et quand ?"),
            _buildPickerField(icon: Icons.calendar_today, hint: "Date", controller: _dateController, onTap: () => _selectDate(context)),
            _buildPickerField(icon: Icons.access_time, hint: "Heure", controller: _timeController, onTap: () => _selectTime(context)),
            _buildTextField(Icons.location_on, "Lieu de l'observation", _locationController, suffixIcon: Icons.my_location),

            const SizedBox(height: 20),
            _buildSectionTitle("Détails & Notes"),
            _buildTextField(Icons.edit_note, "Notes (comportement, chant...)", _noteController),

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
              onPressed: _saveObservation,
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

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F4362))),
    );
  }

  Widget _buildTextField(IconData icon, String hint, TextEditingController controller, {IconData? suffixIcon}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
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
    bool isSelected = _selectedSize == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedSize = label),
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
}
