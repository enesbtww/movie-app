import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class OfferButton extends StatelessWidget {
  final VoidCallback onPressed;

  const OfferButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.diamond_outlined, color: Colors.white, size: 20),
     label: Text(
        'limited_offer'.tr(),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFE50914),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    );
  }
}