import 'package:flutter/material.dart';

import '../drawer/side_drawer.dart';

/// Profile tab (Screen 12). Reuses the side-menu panel so the profile page and
/// the drawer stay consistent.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: const SafeArea(child: AccountMenuPanel(fillHeight: true)),
    );
  }
}
