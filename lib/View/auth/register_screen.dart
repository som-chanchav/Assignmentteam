import 'package:flutter/material.dart';
import '../../Controller/auth_controller.dart';
import '../../widgets/brand_house_logo.dart';
import '../property/property_detail_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Matches Login & Onboarding palette (change _primaryColor to 0xFF163A35 or 0xFF0A4DA2 if preferred)
  static const _primaryColor = Color(0xFF2D241E);
  static const _accentColor = Color(0xFFC08A5E);
  static const _textPrimary = Color(0xFF1C1C1E);
  static const _textSecondary = Color(0xFF8E8E93);

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _authController = AuthController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;
  String _selectedRole = 'renter';

  final List<({String id, String title, String subtitle, IconData icon})>
      _roleOptions = const [
    (
      id: 'renter',
      title: 'អ្នកជួលផ្ទះ',
      subtitle: '(Renter)',
      icon: Icons.person_search_rounded,
    ),
    (
      id: 'owner',
      title: 'ម្ចាស់ផ្ទះ',
      subtitle: '(Owner)',
      icon: Icons.home_work_rounded,
    ),
    (
      id: 'agent',
      title: 'ភ្នាក់ងារ',
      subtitle: '(Agent)',
      icon: Icons.badge_rounded,
    ),
    (
      id: 'admin',
      title: 'អ្នកគ្រប់គ្រង',
      subtitle: '(Admin)',
      icon: Icons.manage_accounts_rounded,
    ),
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await _authController.register(
        fullName: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        password: _passwordController.text,
        role: _selectedRole,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('បង្កើតគណនីបានជោគជ័យ!'),
          backgroundColor: _primaryColor,
        ),
      );

      // TODO: ប្ដូរទៅ MainNavigationScreen() ពេល Home Screen រួចរាល់
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PropertyDetailScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. Top Hero Property Photo + Curved White Sheet Transition
            SizedBox(
              height: 215,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/onboarding1.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Image.network(
                        'https://images.unsplash.com/photo-1613977257363-707ba9348227?w=900&q=80',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: const Color(0xFF163A35)),
                      ),
                    ),
                  ),

                  // Circular Back Button (Top-Left)
                  Positioned(
                    top: topPadding + 10,
                    left: 16,
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 38,
                        height: 38,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.arrow_back_ios_new,
                          size: 16,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                  ),

                  // Soft Tint Accent Curve Behind White Sheet
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 58,
                    child: ClipPath(
                      clipper: const _TopArchClipper(),
                      child: Container(
                        color: _accentColor.withValues(alpha: 0.28),
                      ),
                    ),
                  ),

                  // White Curved Sheet Edge
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: 46,
                    child: ClipPath(
                      clipper: const _TopArchClipper(),
                      child: Container(color: Colors.white),
                    ),
                  ),

                  // Centered Brand Logo Resting on the Arch
                  const Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: BrandHouseLogo(
                        size: 54,
                        primaryColor: _accentColor,
                        backgroundColor: Color(0xFFFAF6F2),
                        borderColor: Color(0xFFEBDCCB),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // 2. Form Content
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 28),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'ចុះឈ្មោះគណនីថ្មី',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'បំពេញព័ត៌មានខាងក្រោម ដើម្បីបង្កើតគណនីរបស់អ្នក',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12.5, color: _textSecondary),
                    ),
                    const SizedBox(height: 18),

                    // Field 1: Full Name
                    TextFormField(
                      controller: _nameController,
                      decoration: _compactDecoration(
                        hintText: 'ឈ្មោះពេញ',
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                      validator: (val) => (val == null || val.trim().isEmpty)
                          ? 'សូមបញ្ចូលឈ្មោះពេញ'
                          : null,
                    ),
                    const SizedBox(height: 10),

                    // Field 2: Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _compactDecoration(
                        hintText: 'អ៊ីមែល (Email)',
                        prefixIcon: Icons.mail_outline_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'សូមបញ្ចូលអ៊ីមែល';
                        }
                        if (!val.contains('@')) {
                          return 'ទម្រង់អ៊ីមែលមិនត្រឹមត្រូវ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    // Field 3: Phone
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _compactDecoration(
                        hintText: 'លេខទូរស័ព្ទ',
                        prefixIcon: Icons.phone_outlined,
                      ),
                      validator: (val) =>
                          (val == null || val.trim().length < 8)
                              ? 'សូមបញ្ចូលលេខទូរស័ព្ទឱ្យបានត្រឹមត្រូវ'
                              : null,
                    ),
                    const SizedBox(height: 10),

                    // Field 4: Password
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: _compactDecoration(
                        hintText: 'ពាក្យសម្ងាត់',
                        prefixIcon: Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: _textSecondary,
                            size: 20,
                          ),
                          onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'សូមបញ្ចូលពាក្យសម្ងាត់';
                        }
                        if (val.length < 6) {
                          return 'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    // Field 5: Confirm Password
                    TextFormField(
                      controller: _confirmPasswordController,
                      obscureText: _obscureConfirm,
                      decoration: _compactDecoration(
                        hintText: 'បញ្ជាក់ពាក្យសម្ងាត់',
                        prefixIcon: Icons.lock_outline_rounded,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            color: _textSecondary,
                            size: 20,
                          ),
                          onPressed: () =>
                              setState(() => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                      validator: (val) {
                        if (val != _passwordController.text) {
                          return 'ពាក្យសម្ងាត់ទាំងពីរមិនដូចគ្នាទេ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 18),

                    // Role Selector (2x2 Grid)
                    const Text(
                      'ជ្រើសរើសប្រភេទអ្នកប្រើ',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _roleOptions.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 2.9,
                      ),
                      itemBuilder: (context, index) {
                        final role = _roleOptions[index];
                        final isSelected = _selectedRole == role.id;

                        return InkWell(
                          onTap: () => setState(() => _selectedRole = role.id),
                          borderRadius: BorderRadius.circular(18),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _accentColor.withValues(alpha: 0.12)
                                  : const Color(0xFFF6F7F9),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isSelected
                                    ? _accentColor
                                    : const Color(0xFFE9ECEF),
                                width: isSelected ? 1.4 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  role.icon,
                                  size: 20,
                                  color: isSelected
                                      ? _accentColor
                                      : _primaryColor,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        role.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: _textPrimary,
                                        ),
                                      ),
                                      Text(
                                        role.subtitle,
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          color: _textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 18),

                    // Register Stadium Button with Circle Arrow
                    InkWell(
                      onTap: _isLoading ? null : _handleRegister,
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: _primaryColor,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: _isLoading
                            ? const Center(
                                child: SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.2,
                                  ),
                                ),
                              )
                            : Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Text(
                                    'ចុះឈ្មោះ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Positioned(
                                    right: 0,
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        color: Colors.white
                                            .withValues(alpha: 0.18),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // "ឬ" Divider
                    Row(
                      children: [
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'ឬ',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: _textSecondary,
                            ),
                          ),
                        ),
                        Expanded(child: Divider(color: Colors.grey.shade300)),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Continue with Google Button
                    SizedBox(
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('មុខងារ Google Sign-In កំពុងអភិវឌ្ឍ'),
                            ),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFFD6D8DE)),
                          shape: const StadiumBorder(),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'G',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF4285F4),
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'បន្តដោយ Google',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: _textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Bottom Link Back to Login
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'មានគណនីរួចហើយ? ',
                          style: TextStyle(fontSize: 13, color: _textSecondary),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: const Text(
                            'ចូលគណនី',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _accentColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _compactDecoration({
    required String hintText,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Color(0xFFB5B5BA), fontSize: 13),
      prefixIcon: Icon(prefixIcon, color: _textSecondary, size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE6E8EC)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE6E8EC)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: _accentColor, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }
}

/// Smooth upward arch matching the Register screen hero curve
class _TopArchClipper extends CustomClipper<Path> {
  const _TopArchClipper();

  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(0, size.height * 0.72);
    path.quadraticBezierTo(
      size.width * 0.5,
      -size.height * 0.55,
      size.width,
      size.height * 0.72,
    );
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}