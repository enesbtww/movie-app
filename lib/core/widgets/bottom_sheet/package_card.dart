import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class PackageCard extends StatelessWidget {
  final String discount;
  final String originalTokenCount;
  final String newTokenCount;
  final String price;
  final bool isPopular;

  const PackageCard({
    super.key,
    required this.discount,
    required this.originalTokenCount,
    required this.newTokenCount,
    required this.price,
    this.isPopular = false,
  });

  @override
  Widget build(BuildContext context) {
    const popularColor = Color(0xFF5949E6);
    const popularHighlightColor = Color(0xFFE50914);
    const normalColor = Color(0xFF6F060B);
    const normalHighlightColor = Color(0xFFE50914);

    const popularGradient = RadialGradient(
      center: Alignment(0.47, -0.69),
      radius: 1.44,
      colors: [popularColor, popularHighlightColor],
    );
    const standardGradient = RadialGradient(
      center: Alignment(0.47, -0.69),
      radius: 1.44,
      colors: [normalColor, normalHighlightColor],
    );

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 15),
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
          decoration: BoxDecoration(
            gradient: isPopular ? popularGradient : standardGradient,
            borderRadius: BorderRadius.circular(20),
            border: isPopular ? Border.all(color: popularColor, width: 2) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      originalTokenCount,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Text(
                      newTokenCount,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 26,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'tokens_label'.tr(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  Text(
                    '₺$price',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'per_week_label'.tr(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
        ),

        Positioned(
          top: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isPopular ? popularColor : normalColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withOpacity(0.5)),
            ),
            child: Text(
              discount,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ),
      ],
    );
  }
}