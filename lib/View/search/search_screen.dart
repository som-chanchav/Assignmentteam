import 'package:flutter/material.dart';
import '../../l10n/app_language.dart';
import '../../Controller/favorites_store.dart';
import '../../theme/app_colors.dart';
import '../../Controller/hotel_controller.dart';
import '../../models/hotel_model.dart';
import '../../models/demo_properties.dart';
import '../../widgets/property_image.dart';
import '../property/property_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final FavoritesStore _favorites = FavoritesStore.current;
  final _catalog = HotelController().watchCatalog();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'ទាំងអស់';
  String _searchQuery = '';

  final List<String> _categories = [
    'ទាំងអស់',
    'ផ្ទះ',
    'ខុនដូ',
    'វីឡា',
    'សណ្ឋាគារ',
    'រីសត',
    'បឹងហ្គាឡូ',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = AppColors.primary;
    final width = MediaQuery.sizeOf(context).width;
    final columns = switch (width) {
      < 310 => 1,
      < 650 => 2,
      < 920 => 3,
      < 1150 => 4,
      < 1450 => 5,
      _ => 6,
    };

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      LocalizedText(
                        'ស្វែងរកផ្ទះ',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: primaryColor,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.tune, color: Colors.white, size: 15),
                        SizedBox(width: 4),
                        LocalizedText(
                          'តម្រង',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Search Input
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: context.translate('ស្វែងរកតាមឈ្មោះ ឬទីតាំង...'),
                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Category Chips
            SizedBox(
              height: 38,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: LocalizedText(
                      cat,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: primaryColor,
                    backgroundColor: Colors.white,
                    showCheckmark: false,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? primaryColor : Colors.grey.shade300,
                      ),
                    ),
                    onSelected: (_) => setState(() => _selectedCategory = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            // Results
            Expanded(
              child: StreamBuilder<List<HotelModel>>(
                stream: _catalog,
                initialData: demoProperties,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  var hotels = (snapshot.data ?? demoProperties)
                      .where(
                        (hotel) =>
                            matchesPropertyCategory(hotel, _selectedCategory),
                      )
                      .toList();
                  if (_searchQuery.isNotEmpty) {
                    final q = _searchQuery.toLowerCase();
                    hotels = hotels
                        .where(
                          (h) =>
                              h.name.toLowerCase().contains(q) ||
                              h.location.toLowerCase().contains(q),
                        )
                        .toList();
                  }

                  if (hotels.isEmpty) {
                    return const Center(
                      child: LocalizedText(
                        'រកមិនឃើញលទ្ធផលទេ',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    );
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: hotels.length,
                    itemBuilder: (context, index) {
                      final hotel = hotels[index];
                      return _buildSearchCard(hotel, primaryColor);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard(HotelModel hotel, Color primaryColor) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PropertyDetailScreen(hotel: hotel)),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image(
                    image: propertyImage(hotel.imageUrl),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade200,
                      child: const Center(child: Icon(Icons.home)),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: ListenableBuilder(
                      listenable: _favorites,
                      builder: (context, child) {
                        final selected = _favorites.contains(hotel.id);
                        return IconButton.filled(
                          tooltip: context.translate(
                            selected
                                ? 'ដកចេញពីបញ្ជីពេញចិត្ត'
                                : 'រក្សាទុកក្នុងបញ្ជីពេញចិត្ត',
                          ),
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: selected
                                ? Colors.redAccent
                                : AppColors.text,
                          ),
                          iconSize: 18,
                          icon: Icon(
                            selected ? Icons.favorite : Icons.favorite_border,
                          ),
                          onPressed: _favorites.isLoading
                              ? null
                              : () async {
                                  final saved = await _favorites.setFavorite(
                                    hotel,
                                    !selected,
                                  );
                                  if (saved == null && context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: LocalizedText(
                                          'មិនអាចរក្សាទុកចំណូលចិត្តបានទេ',
                                        ),
                                      ),
                                    );
                                  }
                                },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LocalizedText(
                    '\$${hotel.price.toStringAsFixed(0)}/ខែ',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  LocalizedText(
                    hotel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  LocalizedText(
                    hotel.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
