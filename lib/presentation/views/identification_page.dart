import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: SpeciesResultPage()));

class SpeciesResultPage extends StatelessWidget {
  const SpeciesResultPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDF7F0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.close, size: 30),
                  onPressed: () {},
                ),
              ),

              const Text(
                "Nom Espèce en Français",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF006699),
                  decoration: TextDecoration.underline,
                ),
              ),
              const Text(
                "Nom scientifique",
                style: TextStyle(
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  fontFamily: 'Serif',
                  color: Color(0xFF334477),
                ),
              ),
              const Text("Pourcentage %", style: TextStyle(color: Color(0xFF334477))),

              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                height: 300,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  border: Border.all(color: Colors.orange.shade200, width: 3),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, offset: Offset(4, 4), blurRadius: 4)
                  ],
                ),
                child: const Center(
                  child: Text("Photo", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF334477))),
                ),
              ),

              const SizedBox(height: 10),

              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("Nombres de points : X ", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334477))),
                  Icon(Icons.telegram, color: Colors.blue),
                ],
              ),

              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF5EEDC),
                  border: Border.all(color: Colors.orange.shade100),
                  boxShadow: const [BoxShadow(color: Colors.black12, offset: Offset(2, 2), blurRadius: 2)],
                ),
                child: const Text("Funfact :......", style: TextStyle(fontSize: 12)),
              ),

              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0088AA)),
                    child: const Text("Noter dans mon carnet", style: TextStyle(color: Colors.white)),
                  ),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[300]),
                    child: const Text("Relevé suivant", style: TextStyle(color: Colors.black)),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Autres espèces potentielles",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF334477)),
                    ),
                    const SizedBox(height: 15),
                    _buildSpeciesRow("Espèce n° 2"),
                    const SizedBox(height: 10),
                    _buildSpeciesRow("Espèce n° 3"),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpeciesRow(String name) {
    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFFE0F7F4),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.teal.shade100),
          ),
          child: const Icon(Icons.backup),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF334477))),
              const Text("Pourcentage %", style: TextStyle(fontSize: 12)),
            ],
          ),
        ),
        ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF3C66B),
            elevation: 3,
          ),
          child: const Text("Choisir", style: TextStyle(color: Colors.black)),
        ),
      ],
    );
  }
}