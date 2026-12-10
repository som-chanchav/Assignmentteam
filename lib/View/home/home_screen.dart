import 'dart:async';

import 'package:flutter/material.dart';
import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';

import '../../Controller/hotel_controller.dart';
import '../../Controller/favorites_store.dart';
import '../../models/hotel_model.dart';
import '../../models/demo_properties.dart';
import '../../widgets/property_image.dart';
import '../drawer/side_drawer.dart';
import '../property/property_detail_screen.dart';

const Color _primary = AppColors.primary;
const Color _ink = AppColors.text;
const Color _muted = AppColors.muted;
const Color _gold = AppColors.accent;

/// Home screen (Screen 06 in the spec) with the banner, search entry point,
/// category filters and the popular properties carousel.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onSearchTap,
    required this.onFavoritesTap,
    required this.onBookingsTap,
  });

  final VoidCallback onSearchTap;
  final VoidCallback onFavoritesTap;
  final VoidCallback onBookingsTap;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _bannerImages = [
    'assets/images/onboarding1.jpg',
    'assets/images/onboarding2.jpg',
    'assets/images/onboarding3.jpg',
  ];

  int _bannerPage = 0;
  final _bannerController = PageController();
  late final Timer _bannerTimer;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  static const List<String> _categories = ['ទាំងអស់', 'ផ្ទះ', 'ខុនដូ', 'វីឡា'];

  late final Stream<List<HotelModel>> _hotelsStream;
  late final FavoritesStore _favorites;

  String _selectedCategory = 'ទាំងអស់';

  @override
  void initState() {
    super.initState();
    _favorites = FavoritesStore.current..addListener(_refreshFavorites);
    _hotelsStream = HotelController().watchCatalog();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_bannerController.hasClients ||
          _bannerController.position.isScrollingNotifier.value) {
        return;
      }
      _bannerController.animateToPage(
        (_bannerPage + 1) % _bannerImages.length,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _favorites.removeListener(_refreshFavorites);
    _bannerTimer.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  void _refreshFavorites() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      drawer: AppSideDrawer(
        onFavoritesTap: widget.onFavoritesTap,
        onBookingsTap: widget.onBookingsTap,
      ),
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
                _languageOption('ខ្មែរ', 'km', !context.isEnglish),
                _languageOption('EN', 'en', context.isEnglish),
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

  Widget _languageOption(String label, String code, bool selected) {
    return GestureDetector(
      onTap: () => AppLanguage.select(code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? _primary : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: LocalizedText(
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
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SizedBox(
              height: MediaQuery.sizeOf(context).width >= 760 ? 224 : 180,
              child: PageView.builder(
                controller: _bannerController,
                itemCount: _bannerImages.length,
                onPageChanged: (page) => setState(() => _bannerPage = page),
                itemBuilder: (_, index) =>
                    _buildBannerSlide(_bannerImages[index]),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var index = 0; index < _bannerImages.length; index++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: index == _bannerPage ? 16 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: index == _bannerPage
                        ? _primary
                        : _primary.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBannerSlide(String image) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          image,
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
                _primary.withValues(alpha: 0.60),
                _primary.withValues(alpha: 0.30),
                _primary.withValues(alpha: 0.02),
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
                child: const LocalizedText(
                  'ប្រូម៉ូសិនពិសេស',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Spacer(),
              const LocalizedText(
                'បញ្ចុះតម្លៃ 20%\nសម្រាប់ការកក់ដំបូង',
                style: TextStyle(
                  fontSize: 17,
                  height: 1.35,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 4),
              const LocalizedText(
                'ជួលផ្ទះល្អៗ ក្នុងតម្លៃសមរម្យ',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      color: Color(0xB3000000),
                      offset: Offset(0, 1),
                      blurRadius: 4,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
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
          onTap: widget.onSearchTap,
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
                  child: LocalizedText(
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
              child: LocalizedText(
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
          const Expanded(
            child: Wrap(
              spacing: 5,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                LocalizedText(
                  'ទីតាំងពេញនិយម',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _ink,
                  ),
                ),
                LocalizedText(
                  '(ផ្ទះ វីឡា)',
                  style: TextStyle(fontSize: 11, color: _muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => setState(() => _selectedCategory = 'ទាំងអស់'),
            child: const LocalizedText(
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
      initialData: demoProperties,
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
            : demoProperties;
        final hotels = _selectedCategory == 'ទាំងអស់'
            ? source
            : source
                  .where(
                    (hotel) =>
                        matchesPropertyCategory(hotel, _selectedCategory),
                  )
                  .toList();

        final popular = [...source]
          ..sort((a, b) {
            if (a.isPopular != b.isPopular) return a.isPopular ? -1 : 1;
            return b.rating.compareTo(a.rating);
          });
        return Column(
          children: [
            _buildPropertyCarousel(hotels),
            _buildPopularNearYou(popular.take(4).toList()),
          ],
        );
      },
    );
  }

  Widget _buildPropertyCarousel(List<HotelModel> hotels) {
    if (hotels.isEmpty) {
      return Container(
        height: 160,
        margin: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const LocalizedText(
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
  }

  Widget _buildPopularNearYou(List<HotelModel> hotels) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: LocalizedText(
                  'ពេញនិយមនៅជិតអ្នក',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _ink,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.onSearchTap,
                child: const LocalizedText('មើលទាំងអស់'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 720 ? 2 : 1;
              const gap = 12.0;
              final cardWidth =
                  (constraints.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final (index, hotel) in hotels.indexed)
                    SizedBox(
                      width: cardWidth,
                      child: _buildNearbyCard(hotel, index),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNearbyCard(HotelModel hotel, int index) {
    final selected = _favorites.contains(hotel.id);
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Color(0xFFE6E8EC)),
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openProperty(hotel),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: SizedBox(
                  width: 80,
                  height: 84,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildPropertyImage(hotel, index),
                      Positioned(
                        left: 5,
                        bottom: 5,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F6F0),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 2,
                            ),
                            child: LocalizedText(
                              'ជួល',
                              style: TextStyle(
                                color: Color(0xFF196D60),
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: LocalizedText(
                            '\$${_formatPrice(hotel.price)}/ខែ',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _primary,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (hotel.rating > 0) ...[
                          const Icon(
                            Icons.star_rounded,
                            color: _primary,
                            size: 15,
                          ),
                          Text(
                            hotel.rating.toStringAsFixed(1),
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          tooltip: context.translate(
                            selected
                                ? 'ដកចេញពីបញ្ជីពេញចិត្ត'
                                : 'រក្សាទុកក្នុងបញ្ជីពេញចិត្ត',
                          ),
                          onPressed: _favorites.isLoading
                              ? null
                              : () => _toggleFavorite(hotel),
                          iconSize: 18,
                          icon: Icon(
                            selected ? Icons.favorite : Icons.favorite_border,
                            color: selected ? Colors.redAccent : _muted,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      hotel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _ink,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: _muted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            hotel.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 12,
                      children: [
                        _buildNearbyFeature(
                          Icons.king_bed_outlined,
                          '${hotel.bedrooms} បន្ទប់គេង',
                        ),
                        _buildNearbyFeature(
                          Icons.bathtub_outlined,
                          '${hotel.bathrooms} បន្ទប់ទឹក',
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

  Widget _buildNearbyFeature(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: _muted),
        const SizedBox(width: 4),
        LocalizedText(
          label,
          style: const TextStyle(color: _muted, fontSize: 11),
        ),
      ],
    );
  }

  void _openProperty(HotelModel hotel) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PropertyDetailScreen(hotel: hotel)),
    );
  }

  Future<void> _toggleFavorite(HotelModel hotel) async {
    if (_favorites.isLoading) return;
    final saved = await _favorites.setFavorite(
      hotel,
      !_favorites.contains(hotel.id),
    );
    if (saved == null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: LocalizedText('មិនអាចរក្សាទុកចំណូលចិត្តបានទេ')),
      );
    }
  }

  Widget _buildPropertyCard(HotelModel hotel, int index) {
    final isFavorite = _favorites.contains(hotel.id);

    return SizedBox(
      width: 208,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openProperty(hotel),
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
                        child: const LocalizedText(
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
                        onTap: () => _toggleFavorite(hotel),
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
                        LocalizedText(
                          '\$${_formatPrice(hotel.price)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _primary,
                          ),
                        ),
                        const SizedBox(width: 3),
                        const LocalizedText(
                          '/ខែ',
                          style: TextStyle(fontSize: 10, color: _muted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    LocalizedText(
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
                          child: LocalizedText(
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
                        LocalizedText(
                          hotel.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: _ink,
                          ),
                        ),
                        const SizedBox(width: 3),
                        LocalizedText(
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
                        LocalizedText(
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

    return Image(
      image: propertyImage(hotel.imageUrl),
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
        content: LocalizedText('$title: $message'),
      ),
    );
  }
}
