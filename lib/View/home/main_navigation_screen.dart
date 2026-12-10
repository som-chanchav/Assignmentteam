import 'package:flutter/material.dart';
import '../../l10n/app_language.dart';

import '../../theme/app_colors.dart';
import '../../widgets/responsive_layout.dart';
import '../bookings/my_bookings_screen.dart';
import '../favorites/favorites_screen.dart';
import '../profile/profile_screen.dart';
import '../search/search_screen.dart';
import 'home_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  static const Color _unselectedColor = Color(0xFF758493);
  static const int _searchIndex = 3;
  static const int _favoritesIndex = 2;
  static const int _bookingsIndex = 1;
  static const _destinations = [
    (Icons.home_outlined, Icons.home, 'ទំព័រដើម'),
    (Icons.calendar_today_outlined, Icons.calendar_today, 'ការកក់'),
    (Icons.favorite_border, Icons.favorite, 'ចំណូលចិត្ត'),
    (Icons.search, Icons.search, 'ស្វែងរក'),
    (Icons.person_outline, Icons.person, 'គណនី'),
  ];

  late int _currentIndex;

  late final List<Widget> _pages = [
    HomeScreen(
      onSearchTap: () => _selectTab(_searchIndex),
      onFavoritesTap: _showFavorites,
      onBookingsTap: _showBookings,
    ),
    const MyBookingsScreen(),
    const FavoritesScreen(),
    const SearchScreen(),
    ProfileScreen(onFavoritesTap: _showFavorites, onBookingsTap: _showBookings),
  ];

  /// Tabs are mounted on first visit so hidden tabs don't open Firestore
  /// listeners (or fail) before the user opens them.
  final Set<int> _visitedTabs = {0};

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex.clamp(0, _pages.length - 1);
    _visitedTabs.add(_currentIndex);
  }

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _currentIndex = index;
      _visitedTabs.add(index);
    });
  }

  void _showFavorites() => _selectTab(_favoritesIndex);

  void _showBookings() => _selectTab(_bookingsIndex);

  @override
  Widget build(BuildContext context) {
    final desktop = MediaQuery.sizeOf(context).width >= desktopLayoutBreakpoint;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          desktop ? _buildSidebar() : const SizedBox.shrink(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final media = MediaQuery.of(context);
                return MediaQuery(
                  data: media.copyWith(
                    size: Size(constraints.maxWidth, media.size.height),
                  ),
                  child: IndexedStack(
                    index: _currentIndex,
                    children: [
                      for (var i = 0; i < _pages.length; i++)
                        _visitedTabs.contains(i)
                            ? _pages[i]
                            : const SizedBox.shrink(),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: desktop ? null : _buildBottomNavigation(),
    );
  }

  Widget _buildSidebar() {
    return SizedBox(
      width: 216,
      child: Material(
        color: Colors.white,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
            children: [
              const ListTile(
                leading: Icon(
                  Icons.home_work_outlined,
                  color: AppColors.primary,
                ),
                title: Text(
                  'House Rental',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 22),
              for (final (index, (icon, activeIcon, label))
                  in _destinations.indexed)
                ListTile(
                  leading: Icon(index == _currentIndex ? activeIcon : icon),
                  title: LocalizedText(label),
                  selected: index == _currentIndex,
                  selectedColor: AppColors.text,
                  selectedTileColor: AppColors.primary.withValues(alpha: 0.18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onTap: () => _selectTab(index),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: Align(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Material(
            color: const Color(0xFFFCFCFC),
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            elevation: 4,
            shadowColor: const Color(0x2279674D),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  for (final (index, (icon, activeIcon, label))
                      in _destinations.indexed)
                    _buildNavItem(
                      index: index,
                      icon: icon,
                      activeIcon: activeIcon,
                      label: label,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;
    final color = isSelected ? AppColors.primary : _unselectedColor;
    return Expanded(
      child: InkWell(
        onTap: () => _selectTab(index),
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(isSelected ? activeIcon : icon, color: color, size: 21),
              const SizedBox(height: 4),
              LocalizedText(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
