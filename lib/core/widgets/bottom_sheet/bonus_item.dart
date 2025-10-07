import 'package:flutter/material.dart';

class BonusItem extends StatelessWidget {
  final String assetPath;
  final String label;

  const BonusItem({
    super.key,
    required this.assetPath,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.white.withOpacity(0.5),
                blurRadius: 4,
                spreadRadius: 3,
              ),
            ],
          ),
          child: CircleAvatar(
            radius: 30,
            backgroundColor: const Color(0xFF480308).withOpacity(1),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset(assetPath),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ],
    );
  }
}