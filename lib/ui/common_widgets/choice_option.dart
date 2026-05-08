import 'package:flutter/material.dart';

class ChoiceOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const ChoiceOption({super.key, required this.label, required this.icon, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFF4A89BF) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: isSelected ? null : [const BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: Icon(icon, color: isSelected ? Colors.white : const Color(0xFF4A89BF)),
          ),
          const SizedBox(height: 5),
          Text(label, style: TextStyle(fontSize: 12, color: isSelected ? const Color(0xFF4A89BF) : Colors.grey[600], fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}