import 'package:flutter/material.dart';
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
  bool _isFavorite = false;

  late final HotelModel _displayHotel;

  @override
  void initState() {
    super.initState();
    _displayHotel = widget.hotel ??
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
            'WiFi'
          ],
          isPopular: true,
          isFeatured: true,
          phone: '012 345 678',
        );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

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
    const primaryColor = Color(0xFF163A35);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top App Bar (ដូចក្នុង Figma 07 - House Detail)
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Back Button
                  CircleAvatar(
                    backgroundColor: Colors.grey.shade100,
                    radius: 20,
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new,
                          size: 16, color: Colors.black87),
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
                          _isFavorite ? Icons.favorite : Icons.favorite_border,
                          color: _isFavorite ? Colors.red : Colors.black87,
                          size: 26,
                        ),
                        onPressed: () {
                          setState(() {
                            _isFavorite = !_isFavorite;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                _isFavorite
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
                    horizontal: 20.0, vertical: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Top Hero Image Card with Left & Right Arrows
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B2E3D),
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
                              if (img.startsWith('http')) {
                                return Image.network(
                                  img,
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
                                backgroundColor: Colors.black.withOpacity(0.35),
                                child: const Icon(Icons.arrow_back_ios_new,
                                    size: 12, color: Colors.white),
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
                                backgroundColor: Colors.black.withOpacity(0.35),
                                child: const Icon(Icons.arrow_forward_ios,
                                    size: 12, color: Colors.white),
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
                            Text(
                              '\$${hotel.price.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1C1C1E),
                              ),
                            ),
                            const Text(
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
                              horizontal: 16, vertical: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.grey.shade300, width: 1.2),
                          ),
                          child: Text(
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
                    Text(
                      hotel.name.isNotEmpty
                          ? hotel.name
                          : 'វីឡាទំនើបប្រណិតជាមួយអាងហែលទឹក',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1C1C1E),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // D. Section: សេចក្តីពណ៌នា (Description)
                    const Text(
                      'សេចក្តីពណ៌នា',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1C1C1E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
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
                    const Text(
                      'គ្រឿងសង្ហារឹម និងសេវាកម្ម',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1C1C1E),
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
                        _buildAmenityItem(
                          icon: Icons.wifi,
                          label: 'WiFi',
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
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
                      icon: const Icon(Icons.person,
                          color: primaryColor, size: 26),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ContactScreen(hotel: hotel),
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
                        child: const Text(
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
    );
  }

  Widget _buildFallbackBanner() {
    return Container(
      color: const Color(0xFF1B2E3D),
      child: Center(
        child: Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: const Color(0xFFC49A45),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
              ),
            ],
          ),
          child: const Icon(Icons.home, color: Colors.white, size: 48),
        ),
      ),
    );
  }

  Widget _buildAmenityItem({
    required IconData icon,
    required String label,
  }) {
    return SizedBox(
      width: 100,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF163A35)),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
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
