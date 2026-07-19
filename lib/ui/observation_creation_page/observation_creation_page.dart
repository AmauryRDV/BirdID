import 'dart:io';
import 'package:birdid/ui/observation_creation_page/view_models/observation_creation_model.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:birdid/ui/common_widgets/location_picker_field.dart';
import 'package:birdid/ui/common_widgets/card_section_header.dart';

class ObservationCreationPage extends StatefulWidget {
  final File imageFile;
  final Map<String, dynamic> birdData;
  final double? initialLatitude;
  final double? initialLongitude;

  const ObservationCreationPage({
    super.key,
    required this.imageFile,
    required this.birdData,
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  State<ObservationCreationPage> createState() => _ObservationCreationPageState();
}

class _ObservationCreationPageState extends State<ObservationCreationPage> {
  late final TextEditingController dateController;
  late final TextEditingController timeController;
  late final TextEditingController locationController;
  late final TextEditingController noteController;

  bool _timeControllerInitialized = false;

  @override
  void initState() {
    super.initState();
    final viewModel = context.read<ObservationCreationViewModel>();
    dateController = TextEditingController(text: DateFormat('yyyy-MM-dd').format(viewModel.selectedDate));
    timeController = TextEditingController();

    if (widget.initialLatitude != null && widget.initialLongitude != null) {
      final locStr =
          "${widget.initialLatitude!.toStringAsFixed(4)}, ${widget.initialLongitude!.toStringAsFixed(4)}";
      viewModel.setLatitude(widget.initialLatitude);
      viewModel.setLongitude(widget.initialLongitude);
      viewModel.setLocation(locStr);
      locationController = TextEditingController(text: locStr);
    } else {
      locationController = TextEditingController(text: viewModel.location);
    }

    noteController = TextEditingController(text: viewModel.note)
      ..addListener(() => viewModel.setNote(noteController.text));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_timeControllerInitialized) {
      final viewModel = context.read<ObservationCreationViewModel>();
      timeController.text = viewModel.selectedTime.format(context);
      _timeControllerInitialized = true;
    }
  }

  @override
  void dispose() {
    dateController.dispose();
    timeController.dispose();
    locationController.dispose();
    noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, ObservationCreationViewModel viewModel) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: viewModel.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null) {
      viewModel.setSelectedDate(picked);
      dateController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  Future<void> _selectTime(BuildContext context, ObservationCreationViewModel viewModel) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: viewModel.selectedTime,
    );
    if (picked != null) {
      viewModel.setSelectedTime(picked);
      if (context.mounted) timeController.text = picked.format(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ObservationCreationViewModel>();
    final imageFile = widget.imageFile;
    final birdData = widget.birdData;

    Widget buildFieldCard(List<Widget> children) => Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 4,
                  offset: const Offset(0, 1)),
            ],
          ),
          child: Column(children: children),
        );

    Widget buildTextField(IconData icon, String hint,
            TextEditingController controller, Function(String)? onChanged) =>
        TextField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.blue.shade700),
            hintText: hint,
            filled: true,
            fillColor: const Color(0xFFF2F4F8),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
          ),
        );

    Widget buildPickerField(
            {required IconData icon,
            required String hint,
            required TextEditingController controller,
            required VoidCallback onTap}) =>
        InkWell(
          onTap: onTap,
          child: IgnorePointer(
            child: TextField(
              controller: controller,
              readOnly: true,
              decoration: InputDecoration(
                prefixIcon: Icon(icon, color: Colors.blue.shade700),
                hintText: hint,
                filled: true,
                fillColor: const Color(0xFFF2F4F8),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ),
        );

    Widget buildChoiceChip(String label, IconData icon) {
      final isSelected = viewModel.selectedSize == label;
      return GestureDetector(
        onTap: () => viewModel.setSelectedSize(label),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.28,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.shade700 : const Color(0xFFF2F4F8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: isSelected
                    ? Colors.blue.shade700
                    : Colors.grey.shade300),
          ),
          child: Column(children: [
            Icon(icon,
                color: isSelected ? Colors.white : Colors.grey.shade600,
                size: 20),
            Text(label,
                style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                    fontSize: 12)),
          ]),
        ),
      );
    }

    Widget buildGenderChip(String label, IconData icon) {
      final isSelected = viewModel.selectedGender == label;
      return GestureDetector(
        onTap: () => viewModel.setSelectedGender(label),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.28,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.blue.shade700 : const Color(0xFFF2F4F8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: isSelected
                    ? Colors.blue.shade700
                    : Colors.grey.shade300),
          ),
          child: Column(children: [
            Icon(icon,
                color: isSelected ? Colors.white : Colors.grey.shade600,
                size: 20),
            Text(label,
                style: TextStyle(
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                    fontSize: 12)),
          ]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F8),
      appBar: AppBar(
        title: const Text("Nouvelle observation",
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.blue.shade900,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Text(
                birdData['birdname'],
                style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: Colors.blue.shade900),
              ),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(imageFile,
                  height: 200, fit: BoxFit.cover, cacheHeight: 600),
            ),
            const SizedBox(height: 24),

            const CardSectionHeader(
                icon: Icons.calendar_today_outlined, label: "Où et quand ?"),
            const SizedBox(height: 10),
            buildFieldCard([
              buildPickerField(
                  icon: Icons.calendar_today,
                  hint: "Date",
                  controller: dateController,
                  onTap: () => _selectDate(context, viewModel)),
              const SizedBox(height: 12),
              buildPickerField(
                  icon: Icons.access_time,
                  hint: "Heure",
                  controller: timeController,
                  onTap: () => _selectTime(context, viewModel)),
              const SizedBox(height: 12),
              LocationPickerField(
                controller: locationController,
                onLocationSelected: (latitude, longitude, address) {
                  viewModel.setLocation(address);
                  viewModel.setLatitude(latitude);
                  viewModel.setLongitude(longitude);
                },
              ),
            ]),

            const SizedBox(height: 20),
            const CardSectionHeader(
                icon: Icons.edit_note, label: "Détails & Notes"),
            const SizedBox(height: 10),
            buildFieldCard([
              buildTextField(
                  Icons.edit_note,
                  "Notes (comportement, chant...)",
                  noteController,
                  (value) => viewModel.setNote(value)),
            ]),

            const SizedBox(height: 20),
            const CardSectionHeader(
                icon: Icons.straighten_outlined, label: "Taille"),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildChoiceChip('Petit', Icons.height),
                buildChoiceChip('Moyen', Icons.height),
                buildChoiceChip('Grand', Icons.height),
              ],
            ),

            const SizedBox(height: 20),
            const CardSectionHeader(
                icon: Icons.person_outline, label: "Sexe"),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                buildGenderChip('Mâle', Icons.male),
                buildGenderChip('Femelle', Icons.female),
                buildGenderChip('Inconnu', Icons.question_mark),
              ],
            ),

            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () async {
                final success = await viewModel.saveObservation(
                  birdData: birdData,
                  imageFilePath: imageFile.path,
                );
                if (!context.mounted) return;
                if (success) {
                  final newRank = viewModel.rankUp;
                  if (newRank != null) {
                    await showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => _RankUpDialog(rankName: newRank),
                    );
                    if (context.mounted) {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content:
                              Text("Observation enregistrée avec succès !")),
                    );
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            "Erreur lors de la sauvegarde de l'observation")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text("ENREGISTRER L'OBSERVATION",
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}

class _RankUpDialog extends StatelessWidget {
  final String rankName;
  const _RankUpDialog({required this.rankName});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 32, 28, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.amber.shade400, Colors.orange.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.emoji_events,
                  color: Colors.white, size: 38),
            ),
            const SizedBox(height: 20),
            const Text(
              'NOUVEAU RANG',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey,
                  letterSpacing: 2),
            ),
            const SizedBox(height: 8),
            Text(
              rankName,
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade900),
            ),
            const SizedBox(height: 10),
            Text(
              'Tu as atteint un nouveau palier.\nContinue à observer !',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade800,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Super !',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
