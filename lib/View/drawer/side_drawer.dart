import 'package:flutter/material.dart';

import '../auth/login_screen.dart';
import '../bookings/my_bookings_screen.dart';
import '../favorites/favorites_screen.dart';

const Color _primary = Color(0xFF163A35);
const Color _ink = Color(0xFF1C1C1E);
const Color _muted = Color(0xFF8A8A8E);
const Color _cream = Color(0xFFF6EDE2);
const Color _line = Color(0xFFEFEFEA);

/// Side menu shown from the home screen (Screen 05 in the spec).
class AppSideDrawer extends StatelessWidget {
  const AppSideDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 330,
      elevation: 0,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: const SafeArea(child: AccountMenuPanel(isInDrawer: true)),
    );
  }
}

/// Contents of the account side menu. Reused by [AppSideDrawer] and the
/// profile tab so both stay in sync.
class AccountMenuPanel extends StatelessWidget {
  final bool isInDrawer;

  /// Pushes the logout button to the bottom on tall screens.
  final bool fillHeight;

  const AccountMenuPanel({
    super.key,
    this.isInDrawer = false,
    this.fillHeight = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(context),
        const SizedBox(height: 22),
        _sectionTitle('គណនី'),
        _menuItem(
          context,
          icon: Icons.person_outline,
          title: 'គណនី',
          selected: true,
          onTap: () {
            if (isInDrawer) Navigator.of(context).pop();
          },
        ),
        _menuItem(
          context,
          icon: Icons.calendar_today_outlined,
          title: 'ការកក់',
          onTap: () => _push(context, const MyBookingsScreen()),
        ),
        _menuItem(
          context,
          icon: Icons.favorite_border,
          title: 'ចំណូលចិត្ត',
          onTap: () => _push(context, const FavoritesScreen()),
        ),
        _menuItem(
          context,
          icon: Icons.settings_outlined,
          title: 'ការកំណត់',
          onTap: () => _showInfo(
            context,
            'ការកំណត់',
            'គ្រប់គ្រងការជូនដំណឹង គណនី និងភាពឯកជនរបស់អ្នកនៅទីនេះ។',
          ),
        ),
        _menuItem(
          context,
          icon: Icons.help_outline,
          title: 'ជំនួយ',
          onTap: () => _showInfo(
            context,
            'ជំនួយ',
            'ត្រូវការជំនួយ? សូមទាក់ទងមកយើងតាមរយៈ support@assignmentteam.app '
                'ឬខលមកលេខ 012 345 678។',
          ),
        ),
        const Divider(height: 30, color: _line),
        _sectionTitle('ព័ត៌មានបន្ថែម'),
        _menuItem(
          context,
          icon: Icons.info_outline,
          title: 'អំពីយើង',
          onTap: () => _showInfo(
            context,
            'អំពីយើង',
            'AssignmentTeam គឺជាវេទិកាជួលផ្ទះ ខុនដូ និងវីឡា '
                'ដែលជួយអ្នកស្វែងរកកន្លែងរស់នៅយ៉ាងងាយស្រួល។',
          ),
        ),
        _menuItem(
          context,
          icon: Icons.lock_outline,
          title: 'ភាពឯកជន',
          onTap: () => _showInfo(
            context,
            'ភាពឯកជន',
            'យើងគោរពការពារព័ត៌មានផ្ទាល់ខ្លួនរបស់អ្នក '
                'ហើយមិនចែករំលែកទៅភាគីទីបីដោយគ្មានការយល់ព្រមឡើយ។',
          ),
        ),
        _menuItem(
          context,
          icon: Icons.description_outlined,
          title: 'លក្ខខណ្ឌ',
          onTap: () => _showInfo(
            context,
            'លក្ខខណ្ឌ',
            'ការប្រើប្រាស់កម្មវិធីនេះ មានន័យថាអ្នកយល់ព្រមគោរពតាមលក្ខខណ្ឌ '
                'និងគោលការណ៍របស់យើង។',
          ),
        ),
        const Divider(height: 30, color: _line),
        _sectionTitle('ផ្សេងៗ'),
        _menuItem(
          context,
          icon: Icons.language,
          title: 'ភាសា',
          onTap: () => _showLanguage(context),
        ),
        _menuItem(
          context,
          icon: Icons.phone_iphone,
          title: 'អំពីកម្មវិធី',
          onTap: () => _showInfo(
            context,
            'អំពីកម្មវិធី',
            'AssignmentTeam v1.0.0\nកម្មវិធីស្វែងរក និងជួលផ្ទះ ខុនដូ និងវីឡា។',
          ),
        ),
        SizedBox(height: fillHeight ? 28 : 18),
        _buildLogout(context),
        const SizedBox(height: 16),
      ],
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: content,
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _cream,
            border: Border.all(color: Colors.white, width: 2),
            boxShadow: [
              BoxShadow(
                color: _primary.withValues(alpha: 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'C',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _primary,
              ),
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
                  const Flexible(
                    child: Text(
                      'Chang',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(Icons.verified, size: 16, color: _primary),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                'គណនីផ្ទាល់ខ្លួន',
                style: TextStyle(fontSize: 11.5, color: _muted),
              ),
            ],
          ),
        ),
        InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => _showInfo(
            context,
            'កែប្រែគណនី',
            'មុខងារកែប្រែរូបភាព និងព័ត៌មានផ្ទាល់ខ្លួននឹងមានក្នុងកំណែបន្ទាប់។',
          ),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _line),
            ),
            child: const Icon(Icons.edit_outlined, size: 16, color: _ink),
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 6, bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: _muted,
        ),
      ),
    );
  }

  Widget _menuItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Material(
        color: selected ? _cream : Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: selected ? _primary : _ink.withValues(alpha: 0.72),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                      color: selected ? _primary : _ink,
                    ),
                  ),
                ),
                if (selected)
                  Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: _primary.withValues(alpha: 0.6),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogout(BuildContext context) {
    return Material(
      color: const Color(0xFFFDECEC),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _confirmLogout(context),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.logout, size: 18, color: Color(0xFFD64545)),
              SizedBox(width: 8),
              Text(
                'ចាកចេញ',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFD64545),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _push(BuildContext context, Widget screen) {
    final navigator = Navigator.of(context);
    if (isInDrawer) navigator.pop();
    navigator.push(MaterialPageRoute(builder: (_) => screen));
  }

  void _showInfo(BuildContext context, String title, String message) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24,
            0,
            24,
            24 + MediaQuery.of(sheetContext).viewPadding.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: _muted,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _primary,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('យល់ព្រម'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showLanguage(BuildContext context) {
    var selected = 'ខ្មែរ';
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                20 + MediaQuery.of(context).viewPadding.bottom,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'ជ្រើសរើសភាសា',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _ink,
                      ),
                    ),
                  ),
                  for (final language in const ['ខ្មែរ', 'English'])
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: Text(
                        language,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: selected == language
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: selected == language ? _primary : _ink,
                        ),
                      ),
                      trailing: Icon(
                        selected == language
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        color: selected == language ? _primary : _muted,
                        size: 20,
                      ),
                      onTap: () {
                        setSheetState(() => selected = language);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _confirmLogout(BuildContext context) {
    final navigator = Navigator.of(context, rootNavigator: true);
    showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'ចាកចេញពីគណនី?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'តើអ្នកប្រាកដជាចង់ចាកចេញមែនទេ?',
            style: TextStyle(fontSize: 13, color: _muted),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('បោះបង់'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'ចាកចេញ',
                style: TextStyle(color: Color(0xFFD64545)),
              ),
            ),
          ],
        );
      },
    ).then((confirmed) {
      if (confirmed != true) return;
      if (isInDrawer) navigator.pop();
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    });
  }
}
