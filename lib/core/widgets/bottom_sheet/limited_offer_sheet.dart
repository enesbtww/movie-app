import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../buttons/primary_button.dart';
import 'bonus_item.dart';
import 'package_card.dart';

class LimitedOfferSheet extends StatelessWidget {
  final bool isVisible;
  final VoidCallback onClose;

  const LimitedOfferSheet({
    super.key,
    required this.isVisible,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final sheetHeight = screenSize.height * 0.75;

    return AnimatedPositioned(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      bottom: isVisible ? 0 : -sheetHeight,
      left: 0,
      right: 0,
      child: Container(
        height: sheetHeight,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [const Color(0xFF480308), Colors.black.withOpacity(0.9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(width: 48),
                    Text('limited_offer'.tr(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                    CircleAvatar(
                      backgroundColor: Colors.black.withOpacity(0.3),
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: onClose,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "offer_sheet_subtitle".tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                ),
                child: Column(
                  children: [
                    Text('offer_sheet_bonus_title'.tr(), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        BonusItem(assetPath: 'assets/icons/limited_offer1.png', label: 'bonus_item_premium'.tr()),
                        BonusItem(assetPath: 'assets/icons/limited_offer2.png', label: 'bonus_item_matches'.tr()),
                        BonusItem(assetPath: 'assets/icons/limited_offer3.png', label: 'bonus_item_boost'.tr()),
                        BonusItem(assetPath: 'assets/icons/limited_offer4.png', label: 'bonus_item_likes'.tr()),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              Text('offer_sheet_select_package'.tr(), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),

              const SizedBox(
                height: 200,
                child: Row(
                  children: [
                    Expanded(
                      child: PackageCard(
                        discount: '+10%',
                        originalTokenCount: '200',
                        newTokenCount: '300',
                        price: '99,99',
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: PackageCard(
                        discount: '+70%',
                        originalTokenCount: '2.000',
                        newTokenCount: '3.375',
                        price: '799,99',
                        isPopular: true,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: PackageCard(
                        discount: '+35%',
                        originalTokenCount: '1.000',
                        newTokenCount: '1.350',
                        price: '399,99',
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  text: 'see_all_tokens_button'.tr(),
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 35),
            ],
          ),
        ),
      ),
    );
  }
}