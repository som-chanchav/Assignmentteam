import 'package:flutter/material.dart';
import '../../widgets/property_image.dart';
import '../../l10n/app_language.dart';
import '../../l10n/english_strings.dart';
import '../../Controller/favorites_store.dart';
import '../../theme/app_colors.dart';
import '../../models/hotel_model.dart';
import '../../widgets/brand_house_logo.dart';
import 'contact_screen.dart';
import 'rental_booking_screen.dart';

class PropertyDetailScreen extends StatefulWidget {
  final HotelModel? hotel;

  const PropertyDetailScreen({super.key, this.hotel});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  final PageController _pageController = PageController();
  int _currentImageIndex = 0;
  late final FavoritesStore _favorites;
  bool get _isFavorite => _favorites.contains(_displayHotel.id);

  late final HotelModel _displayHotel;

  @override
  void initState() {
    super.initState();
    _favorites = FavoritesStore.current..addListener(_refreshFavorites);
    _displayHotel =
        widget.hotel ??
        HotelModel(
          id: 'sample_villa_1',
          name: 'វីឡាទំនើបប្រណិតជាមួយអាងហែលទឹក',
          type: 'វីឡា',
          price: 1200.0,
          rating: 4.9,
          reviewsCount: 128,
          location: 'ទួលគោក, រាជធានីភ្នំពេញ',
          address: 'ផ្ទះលេខ 12 ផ្លូវ 315 សង្កាត់បឹងកក់ 1 ខណ្ឌទួលគោក',
          imageUrl:
              'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?auto=format&fit=crop&w=1000&q=80',
          images: [
            'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?auto=format&fit=crop&w=1000&q=80',
            'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=1000&q=80',
            'https://images.unsplash.com/photo-1613977257363-707ba9348227?auto=format&fit=crop&w=1000&q=80',
          ],
          bedrooms: 3,
          bathrooms: 2,
          maxGuests: 6,
          description:
              'វីឡាទំនើបឌីហ្សាញបែបស្ថាបត្យកម្មថ្មី មានអាងហែលទឹក ទេសភាពស្រស់ត្រកាល មានបន្ទប់គេង ៣ បន្ទប់ទឹក ២ ផ្ទះបាយបំពាក់ដោយគ្រឿងបរិក្ខារពេញលេញ សុវត្ថិភាពខ្ពស់ និងបរិយាកាសស្ងប់ស្ងាត់ល្អបំផុត។',
          amenities: [
            'អាងហែលទឹក',
            'បន្ទប់គេង',
            'បន្ទប់ទឹក',
            'ចំណតរថយន្ត',
            'សុវត្ថិភាព',
            'WiFi',
          ],
          isPopular: true,
          isFeatured: true,
          phone: '012 345 678',
        );
  }

  @override
  void dispose() {
    _favorites.removeListener(_refreshFavorites);
    _pageController.dispose();
    super.dispose();
  }

  void _refreshFavorites() => setState(() {});

  void _nextImage(int total) {
    if (_currentImageIndex < total - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _pageController.animateToPage(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prevImage(int total) {
    if (_currentImageIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      _pageController.animateToPage(
        total - 1,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hotel = _displayHotel;
    final images = hotel.images.isNotEmpty ? hotel.images : [hotel.imageUrl];
    const primaryColor = AppColors.primary;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              children: [
                // 1. Top App Bar (ដូចក្នុង Figma 07 - House Detail)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Back Button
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

                      // Actions on Right: Brand Logo + Heart Icon
                      Row(
                        children: [
                          const BrandHouseLogo(size: 34),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              _isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: _isFavorite ? Colors.red : Colors.black87,
                              size: 26,
                            ),
                            onPressed: _favorites.isLoading
                                ? null
                                : () async {
                                    final saved = await _favorites.setFavorite(
                                      _displayHotel,
                                      !_isFavorite,
                                    );
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: LocalizedText(
                                          saved == null
                                              ? 'មិនអាចរក្សាទុកចំណូលចិត្តបានទេ'
                                              : saved
                                              ? '❤️ បានរក្សាទុកក្នុងបញ្ជីពេញចិត្ត'
                                              : '💔 បានដកចេញពីបញ្ជីពេញចិត្ត',
                                        ),
                                        duration: const Duration(seconds: 1),
                                      ),
                                    );
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. Main Content (Scrollable)
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 8.0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // A. Top Hero Image Card with Left & Right Arrows
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              PageView.builder(
                                controller: _pageController,
                                itemCount: images.length,
                                onPageChanged: (idx) {
                                  setState(() => _currentImageIndex = idx);
                                },
                                itemBuilder: (context, index) {
                                  final img = images[index];
                                  if (img.isNotEmpty) {
                                    return Image(
                                      image: propertyImage(img),
                                      width: double.infinity,
                                      height: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          _buildFallbackBanner(),
                                    );
                                  }
                                  return _buildFallbackBanner();
                                },
                              ),

                              // Left Arrow
                              Positioned(
                                left: 12,
                                child: InkWell(
                                  onTap: () => _prevImage(images.length),
                                  child: CircleAvatar(
                                    radius: 15,
                                    backgroundColor: Colors.black.withOpacity(
                                      0.35,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_back_ios_new,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),

                              // Right Arrow
                              Positioned(
                                right: 12,
                                child: InkWell(
                                  onTap: () => _nextImage(images.length),
                                  child: CircleAvatar(
                                    radius: 15,
                                    backgroundColor: Colors.black.withOpacity(
                                      0.35,
                                    ),
                                    child: const Icon(
                                      Icons.arrow_forward_ios,
                                      size: 12,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),

                        // B. Price & Property Type
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                LocalizedText(
                                  '\$${hotel.price.toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.text,
                                  ),
                                ),
                                const LocalizedText(
                                  'រៀងរាល់ខែ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),

                            // Type Outline Badge (e.g. វីឡា)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.grey.shade300,
                                  width: 1.2,
                                ),
                              ),
                              child: LocalizedText(
                                hotel.type.isNotEmpty ? hotel.type : 'វីឡា',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2B2D42),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // C. Title
                        LocalizedText(
                          hotel.name.isNotEmpty
                              ? hotel.name
                              : 'វីឡាទំនើបប្រណិតជាមួយអាងហែលទឹក',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // D. Section: សេចក្តីពណ៌នា (Description)
                        const LocalizedText(
                          'សេចក្តីពណ៌នា',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        LocalizedText(
                          hotel.description.isNotEmpty
                              ? hotel.description
                              : 'វីឡាទំនើបឌីហ្សាញបែបស្ថាបត្យកម្មថ្មី មានអាងហែលទឹក ទេសភាពស្រស់ត្រកាល មានបន្ទប់គេងធំទូលាយ បន្ទប់ទឹកទំនើប ផ្ទះបាយបំពាក់ដោយគ្រឿងបរិក្ខារពេញលេញ សុវត្ថិភាពខ្ពស់ និងបរិយាកាសស្ងប់ស្ងាត់ល្អបំផុត។',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade700,
                            height: 1.6,
                          ),
                        ),
                        const SizedBox(height: 22),

                        // E. Section: គ្រឿងសង្ហារឹម និងសេវាកម្ម (Amenities)
                        const LocalizedText(
                          'គ្រឿងសង្ហារឹម និងសេវាកម្ម',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Amenities Grid matching Figma layout
                        Wrap(
                          spacing: 16,
                          runSpacing: 14,
                          children: [
                            _buildAmenityItem(
                              icon: Icons.pool,
                              label: 'អាងហែលទឹក',
                            ),
                            _buildAmenityItem(
                              icon: Icons.king_bed_outlined,
                              label: '${hotel.bedrooms} បន្ទប់គេង',
                            ),
                            _buildAmenityItem(
                              icon: Icons.bathtub_outlined,
                              label: '${hotel.bathrooms} បន្ទប់ទឹក',
                            ),
                            _buildAmenityItem(
                              icon: Icons.local_parking_outlined,
                              label: 'ចំណតរថយន្ត',
                            ),
                            _buildAmenityItem(
                              icon: Icons.security_outlined,
                              label: 'សុវត្ថិភាព',
                            ),
                            _buildAmenityItem(icon: Icons.wifi, label: 'WiFi'),
                          ],
                        ),
                        const SizedBox(height: 22),
                        _buildLocationPreview(hotel.location),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),

                // 3. Bottom Action Bar (Contact button on Left & Book button on Right)
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
                  child: Row(
                    children: [
                      // Left Button: Contact / Person Icon -> Navigates to 07 - 1 Contact
                      Container(
                        width: 58,
                        height: 50,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9ECEF),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.person,
                            color: primaryColor,
                            size: 26,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    ContactScreen(hotel: hotel),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Right Button: ស្នើសុំជួល -> Navigates to 08 - ស្នើសុំជួលផ្ទះ
                      Expanded(
                        child: SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      RentalBookingScreen(hotel: hotel),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: const LocalizedText(
                              'ស្នើសុំជួល',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackBanner() {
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

  Widget _buildLocationPreview(String location) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.location_on, color: AppColors.primary, size: 25),
            SizedBox(width: 8),
            LocalizedText(
              'ទីតាំង',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 108,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _LocationPreviewPainter(context.isEnglish),
                ),
                const Positioned(
                  top: 8,
                  left: 10,
                  child: LocalizedText(
                    'រាជធានីភ្នំពេញ',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ),
                const Center(
                  child: Icon(
                    Icons.location_on,
                    color: Color(0xFFCC3E39),
                    size: 34,
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 7,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: LocalizedText(
                        'ផែនទីគំរូ',
                        style: TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (location.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          LocalizedText(
            location,
            style: const TextStyle(fontSize: 12, color: AppColors.text),
          ),
        ],
      ],
    );
  }

  Widget _buildAmenityItem({required IconData icon, required String label}) {
    return SizedBox(
      width: 100,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 6),
          Expanded(
            child: LocalizedText(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF2B2D42),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationPreviewPainter extends CustomPainter {
  const _LocationPreviewPainter(this.isEnglish);

  final bool isEnglish;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 360, size.height / 108);
    final paint = Paint()..color = const Color(0xFFE5E7E6);
    canvas.drawRect(const Rect.fromLTWH(0, 0, 360, 108), paint);
    for (var row = 0; row < 7; row++) {
      for (var column = 0; column < 26; column++) {
        final variation = (row * 7 + column * 3) % 5;
        final left = column * 14.0 + row % 2 * 4;
        final top = row * 16.0 + variation;
        paint.color = variation.isEven
            ? const Color(0xFFD4D8D8)
            : const Color(0xFFEEF0EF);
        canvas.drawRect(
          Rect.fromLTWH(left, top, 6 + variation.toDouble(), 7),
          paint,
        );
      }
    }
    paint.color = const Color(0xFFD9E8D6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(265, 8, 81, 34),
        const Radius.circular(8),
      ),
      paint,
    );
    canvas.drawRect(const Rect.fromLTWH(14, 78, 63, 26), paint);
    paint.color = const Color(0xFFD4EBF1);
    canvas.drawPath(
      Path()
        ..moveTo(350, 0)
        ..quadraticBezierTo(331, 38, 356, 108)
        ..lineTo(360, 108)
        ..lineTo(360, 0)
        ..close(),
      paint,
    );

    paint
      ..color = const Color(0xFFF9F9F8)
      ..strokeWidth = 2;
    for (var x = 18.0; x < 350; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x + 12, 108), paint);
    }
    for (var y = 13.0; y < 108; y += 16) {
      canvas.drawLine(Offset(0, y), Offset(360, y + 6), paint);
    }

    final roads = Path()
      ..moveTo(0, 25)
      ..lineTo(94, 35)
      ..lineTo(185, 24)
      ..lineTo(360, 39)
      ..moveTo(0, 67)
      ..lineTo(103, 58)
      ..lineTo(245, 72)
      ..lineTo(360, 58)
      ..moveTo(0, 99)
      ..lineTo(132, 86)
      ..lineTo(245, 95)
      ..lineTo(360, 88)
      ..moveTo(34, 0)
      ..lineTo(48, 108)
      ..moveTo(82, 0)
      ..lineTo(104, 108)
      ..moveTo(136, 0)
      ..lineTo(146, 108)
      ..moveTo(188, 0)
      ..lineTo(178, 108)
      ..moveTo(232, 0)
      ..lineTo(245, 108)
      ..moveTo(285, 35)
      ..lineTo(301, 108)
      ..moveTo(330, 42)
      ..lineTo(342, 108);
    paint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = const Color(0xFFD4DAD8);
    canvas.drawPath(roads, paint);
    paint
      ..strokeWidth = 4
      ..color = Colors.white;
    canvas.drawPath(roads, paint);

    final mainRoad = Path()
      ..moveTo(-8, 77)
      ..cubicTo(60, 82, 115, 39, 175, 45)
      ..cubicTo(229, 51, 282, 81, 368, 69);
    paint
      ..strokeWidth = 9
      ..color = const Color(0xFFE6D6A5);
    canvas.drawPath(mainRoad, paint);
    paint
      ..strokeWidth = 6
      ..color = const Color(0xFFFFF4CC);
    canvas.drawPath(mainRoad, paint);
    _drawLabel(
      canvas,
      'ផ្សារធំថ្មី',
      const Offset(89, 13),
      const Color(0xFF8C5CA5),
    );
    _drawLabel(
      canvas,
      'វត្តភ្នំ',
      const Offset(250, 12),
      const Color(0xFF487D5A),
    );
    _drawLabel(
      canvas,
      'មហាវិថីព្រះមុនីវង្ស',
      const Offset(67, 78),
      const Color(0xFF626D73),
    );
    _drawLabel(
      canvas,
      'សួនសាធារណៈ',
      const Offset(270, 49),
      const Color(0xFF487D5A),
    );
    canvas.restore();
  }

  void _drawLabel(Canvas canvas, String text, Offset position, Color color) {
    canvas.drawCircle(
      position + const Offset(-4, 4),
      2,
      Paint()..color = color,
    );
    final painter = TextPainter(
      text: TextSpan(
        text: isEnglish ? englishStrings[text] ?? text : text,
        style: TextStyle(fontFamily: 'Battambang', fontSize: 7, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(_LocationPreviewPainter oldDelegate) =>
      oldDelegate.isEnglish != isEnglish;
}
