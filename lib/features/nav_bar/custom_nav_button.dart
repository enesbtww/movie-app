import 'package:flutter/material.dart';

class CustomNavButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const CustomNavButton({
    super.key,
    required this.text,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const activeGradient = RadialGradient(
      center: Alignment.center,
      radius: 0.8,
      colors: [Color(0xFFE50914), Color(0xFFB00710)],
    );

    final inactiveForegroundColor = Colors.white;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          gradient: isActive ? activeGradient : null,
          color: isActive ? null : Colors.black.withOpacity(0.8),
          border: isActive
              ? null
              : Border.all(
            color: Colors.white.withOpacity(0.2),
            width: 1.0,
          ),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : inactiveForegroundColor,
            ),
            const SizedBox(width: 8),
            Text(
              text,
              style: TextStyle(
                color: isActive ? Colors.white : inactiveForegroundColor,
                fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}