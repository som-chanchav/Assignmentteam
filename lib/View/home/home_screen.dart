import 'package:flutter/material.dart';

import '../../Controller/hotel_controller.dart';
import '../../models/hotel_model.dart';
import '../drawer/side_drawer.dart';
import '../property/property_detail_screen.dart';
import '../search/search_screen.dart';

const Color _primary = Color(0xFF163A35);
const Color _ink = Color(0xFF1C1C1E);
const Color _muted = Color(0xFF8A8A8E);
const Color _background = Color(0xFFF9F9F7);
const Color _gold = Color(0xFFD4A373);

/// Home screen (Screen 06 in the spec) with the banner, search entry point,
/// category filters and the popular properties carousel.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<String> _categories = ['ទាំងអស់', 'ផ្ទះ', 'ខុនដូ', 'វីឡា'];

  late final Stream<List<HotelModel>> _hotelsStream;
  final Set<String> _favoriteIds = {};

  String _selectedCategory = 'ទាំងអស់';
  bool _isKhmer = true;

  @override
  void initState() {
    super.initState();
    _hotelsStream = _createHotelsStream();
  }

  Stream<List<HotelModel>> _createHotelsStream() {
    try {
      return HotelController().getAllHotelsStream();
    } catch (_) {
      return Stream<List<HotelModel>>.value(_demoHotels);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _background,
      drawer: const AppSideDrawer(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 28),
          children: [
            _buildTopBar(),
            const SizedBox(height: 16),
            _buildBanner(),
            const SizedBox(height: 16),
            _buildSearchBar(),
            const SizedBox(height: 16),
            _buildCategories(),
            const SizedBox(height: 18),
            _buildSectionHeader(),
            const SizedBox(height: 12),
            _buildPopularProperties(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top bar
  // ---------------------------------------------------------------------------
  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          _circleButton(
            icon: Icons.menu_rounded,
            onTap: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                _languageOption('ខ្មែរ', _isKhmer),
                _languageOption('EN', !_isKhmer),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Stack(
            clipBehavior: Clip.none,
            children: [
              _circleButton(
                icon: Icons.notifications_none_rounded,
                onTap: () =>
                    _showMessage('ជូនដំណឹង', 'មិនទាន់មានជូនដំណឹងថ្មីទេ។'),
              ),
              Positioned(
                top: 8,
                right: 9,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE59500),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _languageOption(String label, bool selected) {
    return GestureDetector(
      onTap: () => setState(() => _isKhmer = label == 'ខ្មែរ'),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? _primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : _muted,
          ),
        ),
      ),
    );
  }

  Widget _circleButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Icon(icon, size: 21, color: _ink),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Promotional banner
  // ---------------------------------------------------------------------------
  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 152,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                'assets/images/onboarding1.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const ColoredBox(
                  color: _primary,
                  child: Icon(
                    Icons.home_work_outlined,
                    size: 64,
                    color: Colors.white24,
                  ),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      _primary.withValues(alpha: 0.96),
                      _primary.withValues(alpha: 0.72),
                      _primary.withValues(alpha: 0.18),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _gold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'ប្រូម៉ូសិនពិសេស',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      'បញ្ចុះតម្លៃ 20%\nសម្រាប់ការកក់ដំបូង',
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.35,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'ជួលផ្ទះល្អៗ ក្នុងតម្លៃសមរម្យ',
                      style: TextStyle(fontSize: 11, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Search entry point
  // ---------------------------------------------------------------------------
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          ),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFEFEFEA)),
            ),
            child: const Row(
              children: [
                Icon(Icons.search, size: 20, color: _muted),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ស្វែងរកផ្ទះ ខុនដូ វីឡា...',
                    style: TextStyle(fontSize: 13, color: _muted),
                  ),
                ),
                Icon(Icons.tune, size: 18, color: _primary),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Category chips
  // ---------------------------------------------------------------------------
  Widget _buildCategories() {
    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = category == _selectedCategory;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? _primary : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? _primary : const Color(0xFFEFEFEA),
                ),
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  color: selected ? Colors.white : _ink.withValues(alpha: 0.7),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Section header
  // ---------------------------------------------------------------------------
  Widget _buildSectionHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          const Text(
            'ទីតាំងពេញនិយម',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _ink,
            ),
          ),
          const SizedBox(width: 5),
          const Padding(
            padding: EdgeInsets.only(bottom: 2),
            child: Text(
              '(ផ្ទះ វីឡា)',
              style: TextStyle(fontSize: 11, color: _muted),
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => setState(() => _selectedCategory = 'ទាំងអស់'),
            child: const Text(
              'មើលទាំងអស់',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: _primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Property carousel (Firestore data with a demo fallback)
  // ---------------------------------------------------------------------------
  Widget _buildPopularProperties() {
    return StreamBuilder<List<HotelModel>>(
      stream: _hotelsStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasError) {
          return const SizedBox(
            height: 240,
            child: Center(
              child: CircularProgressIndicator(color: _primary, strokeWidth: 2),
            ),
          );
        }

        final source = (snapshot.hasData && snapshot.data!.isNotEmpty)
            ? snapshot.data!
            : _demoHotels;
        final hotels = _selectedCategory == 'ទាំងអស់'
            ? source
            : source.where((hotel) => hotel.type == _selectedCategory).toList();

        if (hotels.isEmpty) {
          return Container(
            height: 160,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Text(
              'មិនមានផ្ទះក្នុងប្រភេទនេះទេ',
              style: TextStyle(fontSize: 12.5, color: _muted),
            ),
          );
        }

        return SizedBox(
          height: 252,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: hotels.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) =>
                _buildPropertyCard(hotels[index], index),
          ),
        );
      },
    );
  }

  Widget _buildPropertyCard(HotelModel hotel, int index) {
    final isFavorite = _favoriteIds.contains(hotel.id);

    return SizedBox(
      width: 208,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => PropertyDetailScreen(hotel: hotel),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  SizedBox(
                    height: 122,
                    width: double.infinity,
                    child: _buildPropertyImage(hotel, index),
                  ),
                  if (hotel.isPopular)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: _gold,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'ពេញនិយម',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          setState(() {
                            if (isFavorite) {
                              _favoriteIds.remove(hotel.id);
                            } else {
                              _favoriteIds.add(hotel.id);
                            }
                          });
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 16,
                            color: isFavorite
                                ? const Color(0xFFE05454)
                                : _ink.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '\$${_formatPrice(hotel.price)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _primary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const Text(
                          '/ខែ',
                          style: TextStyle(fontSize: 10, color: _muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      hotel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 12,
                          color: _muted,
                        ),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            hotel.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: _muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, size: 14, color: _gold),
                        const SizedBox(width: 2),
                        Text(
                          hotel.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(width: 3),
                        Text(
                          '(${hotel.reviewsCount})',
                          style: const TextStyle(fontSize: 10, color: _muted),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.king_bed_outlined,
                          size: 12,
                          color: _muted,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${hotel.bedrooms}',
                          style: const TextStyle(fontSize: 10, color: _muted),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPropertyImage(HotelModel hotel, int index) {
    const fallbacks = [
      'assets/images/onboarding1.jpg',
      'assets/images/onboarding2.jpg',
      'assets/images/onboarding3.jpg',
    ];
    final fallback = fallbacks[index % fallbacks.length];

    return Image.network(
      hotel.imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Image.asset(
        fallback,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => const ColoredBox(
          color: Color(0xFFEDEDE8),
          child: Icon(Icons.home_work_outlined, color: Colors.white),
        ),
      ),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const ColoredBox(
          color: Color(0xFFEDEDE8),
          child: Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: _muted),
            ),
          ),
        );
      },
    );
  }

  String _formatPrice(double value) {
    final digits = value.toStringAsFixed(0);
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  void _showMessage(String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: _primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text('$title: $message'),
      ),
    );
  }

  // Demo content so the screen still looks complete before Firestore is seeded.
  static final List<HotelModel> _demoHotels = [
    HotelModel(
      id: 'demo_villa_1',
      name: 'វីឡាទំនើបប្រណិតជាមួយអាងហែលទឹក',
      type: 'វីឡា',
      price: 1200,
      rating: 4.9,
      reviewsCount: 128,
      location: 'ទួលគោក, ភ្នំពេញ',
      address: 'ផ្ទះលេខ 12 ផ្លូវ 315 សង្កាត់បឹងកក់ 1',
      imageUrl:
          'https://images.unsplash.com/photo-1580587771525-78b9dba3b914?auto=format&fit=crop&w=800&q=80',
      images: const [],
      bedrooms: 3,
      bathrooms: 2,
      maxGuests: 6,
      description: '',
      amenities: const [],
      isPopular: true,
      isFeatured: true,
      phone: '012345678',
    ),
    HotelModel(
      id: 'demo_condo_1',
      name: 'ខុនដូទំនើបកណ្តាលក្រុង',
      type: 'ខុនដូ',
      price: 750,
      rating: 4.8,
      reviewsCount: 96,
      location: 'បឹងកេងកង, ភ្នំពេញ',
      address: 'ផ្ទះលេខ 45 ផ្លូវ 278',
      imageUrl:
          'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?auto=format&fit=crop&w=800&q=80',
      images: const [],
      bedrooms: 2,
      bathrooms: 2,
      maxGuests: 4,
      description: '',
      amenities: const [],
      isPopular: true,
      isFeatured: false,
      phone: '012345678',
    ),
    HotelModel(
      id: 'demo_house_1',
      name: 'ផ្ទះល្វែងគ្រួសារស្ងប់ស្ងាត់',
      type: 'ផ្ទះ',
      price: 500,
      rating: 4.7,
      reviewsCount: 64,
      location: 'ច្បារអំពៅ, ភ្នំពេញ',
      address: 'ផ្ទះលេខ 88 ផ្លូវជាតិលេខ 1',
      imageUrl:
          'https://images.unsplash.com/photo-1600596542815-ffad4c1539a9?auto=format&fit=crop&w=800&q=80',
      images: const [],
      bedrooms: 3,
      bathrooms: 3,
      maxGuests: 5,
      description: '',
      amenities: const [],
      isPopular: true,
      isFeatured: false,
      phone: '012345678',
    ),
  ];
}
