import 'package:flutter/material.dart';

import '../drawer/side_drawer.dart';

/// Profile tab (Screen 12). Reuses the side-menu panel so the profile page and
/// the drawer stay consistent.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.onFavoritesTap,
    required this.onBookingsTap,
  });

  final VoidCallback onFavoritesTap;
  final VoidCallback onBookingsTap;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: AccountMenuPanel(
              fillHeight: true,
              onFavoritesTap: onFavoritesTap,
              onBookingsTap: onBookingsTap,
            ),
          ),
        ),
      ),
    );
  }
}
