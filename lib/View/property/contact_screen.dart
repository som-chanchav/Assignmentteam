import 'package:flutter/material.dart';
import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';
import '../../models/hotel_model.dart';
import '../../widgets/brand_house_logo.dart';

class ContactScreen extends StatelessWidget {
  final HotelModel hotel;

  const ContactScreen({super.key, required this.hotel});

  @override
  Widget build(BuildContext context) {
    const primaryColor = AppColors.primary;
    final images = hotel.images.isNotEmpty ? hotel.images : [hotel.imageUrl];

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    backgroundColor: Colors.grey.shade100,
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        size: 16,
                        color: Colors.black87,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  const BrandHouseLogo(size: 36),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 10.0,
                ),
                child: Column(
                  children: [
                    // Top Hero Card with Arrows
                    Container(
                      height: 190,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (images.isNotEmpty &&
                              images.first.startsWith('http'))
                            Image.network(
                              images.first,
                              width: double.infinity,
                              height: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => _buildLogoCenter(),
                            )
                          else
                            _buildLogoCenter(),

                          // Left Arrow
                          Positioned(
                            left: 12,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: Colors.black.withOpacity(0.35),
                              child: const Icon(
                                Icons.arrow_back_ios_new,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          // Right Arrow
                          Positioned(
                            right: 12,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: Colors.black.withOpacity(0.35),
                              child: const Icon(
                                Icons.arrow_forward_ios,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Title: ទំនាក់ទំនង
                    const LocalizedText(
                      'ទំនាក់ទំនង',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Contact Card with Form Rows
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1.2,
                        ),
                      ),
                      child: Column(
                        children: [
                          // 1. Facebook
                          _buildContactRow(
                            iconWidget: const Icon(
                              Icons.facebook,
                              color: Color(0xFF1877F2),
                              size: 28,
                            ),
                            value: 'facebook.com/house.rental.kh',
                          ),
                          const SizedBox(height: 16),

                          // 2. Telegram
                          _buildContactRow(
                            iconWidget: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Color(0xFF2AABEE),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.send,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                            value: '@houserental_contact',
                          ),
                          const SizedBox(height: 16),

                          // 3. Phone
                          _buildContactRow(
                            iconWidget: const Icon(
                              Icons.phone,
                              color: primaryColor,
                              size: 24,
                            ),
                            value: hotel.phone.isNotEmpty
                                ? hotel.phone
                                : '012 345 678',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Profile Button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade200,
                    foregroundColor: primaryColor,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: primaryColor,
                    size: 24,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoCenter() {
    return Container(
      color: AppColors.primary,
      child: Center(
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10),
            ],
          ),
          child: const Icon(Icons.home, color: Colors.white, size: 48),
        ),
      ),
    );
  }

  Widget _buildContactRow({required Widget iconWidget, required String value}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE9ECEF).withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          iconWidget,
          const SizedBox(width: 14),
          Expanded(
            child: LocalizedText(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2B2D42),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
