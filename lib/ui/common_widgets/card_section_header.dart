import 'package:flutter/material.dart';

class CardSectionHeader extends StatelessWidget {
  final IconData icon;
  final String label;

  const CardSectionHeader({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: Colors.blue.shade700,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Icon(icon, size: 16, color: Colors.blue.shade700),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade900),
        ),
      ],
    );
  }
}
