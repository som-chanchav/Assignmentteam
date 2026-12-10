import 'package:flutter/material.dart';
import '../../widgets/responsive_layout.dart';
import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';
import '../../Controller/auth_controller.dart';
import '../../widgets/brand_house_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  static const _primaryColor = AppColors.primary;
  static const _accentColor = AppColors.accent;
  static const _textPrimary = AppColors.text;
  static const _textSecondary = AppColors.muted;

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

    final email = _emailController.text.trim();
    final password = _passwordController.text;
    setState(() => _isLoading = true);
    try {
      await _authController.register(
        fullName: _nameController.text,
        email: email,
        phone: _phoneController.text,
        password: password,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: LocalizedText('បង្កើតគណនីបានជោគជ័យ!'),
          backgroundColor: _primaryColor,
        ),
      );

      Navigator.of(context).pop((email: email, password: password));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocalizedText(e.toString()),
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
    final desktop = MediaQuery.sizeOf(context).width >= desktopLayoutBreakpoint;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ResponsiveSplitLayout(
        image: 'assets/images/onboarding2.jpg',
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                color: Colors.white,
                child: Column(
                  children: [
                    // 1. Top Hero Property Photo + Curved White Sheet Transition
                    if (!desktop)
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
                                      Container(color: AppColors.primary),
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

                    if (desktop)
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          topPadding + 12,
                          16,
                          0,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: BackButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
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
                            const LocalizedText(
                              'ចុះឈ្មោះគណនីថ្មី',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: _textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const LocalizedText(
                              'បំពេញព័ត៌មានខាងក្រោម ដើម្បីបង្កើតគណនីរបស់អ្នក',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12.5,
                                color: _textSecondary,
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Field 1: Full Name
                            TextFormField(
                              controller: _nameController,
                              decoration: _compactDecoration(
                                hintText: 'ឈ្មោះពេញ',
                                prefixIcon: Icons.person_outline_rounded,
                              ),
                              validator: (val) =>
                                  (val == null || val.trim().isEmpty)
                                  ? context.translate('សូមបញ្ចូលឈ្មោះពេញ')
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
                                  return context.translate('សូមបញ្ចូលអ៊ីមែល');
                                }
                                if (!val.contains('@')) {
                                  return context.translate(
                                    'ទម្រង់អ៊ីមែលមិនត្រឹមត្រូវ',
                                  );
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
                                  ? context.translate(
                                      'សូមបញ្ចូលលេខទូរស័ព្ទឱ្យបានត្រឹមត្រូវ',
                                    )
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
                                    () => _obscurePassword = !_obscurePassword,
                                  ),
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.isEmpty) {
                                  return context.translate(
                                    'សូមបញ្ចូលពាក្យសម្ងាត់',
                                  );
                                }
                                if (val.length < 6) {
                                  return context.translate(
                                    'ពាក្យសម្ងាត់ត្រូវមានយ៉ាងតិច ៦ តួអក្សរ',
                                  );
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
                                  onPressed: () => setState(
                                    () => _obscureConfirm = !_obscureConfirm,
                                  ),
                                ),
                              ),
                              validator: (val) {
                                if (val != _passwordController.text) {
                                  return context.translate(
                                    'ពាក្យសម្ងាត់ទាំងពីរមិនដូចគ្នាទេ',
                                  );
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 18),

                            // Role Selector (2x2 Grid)

                            // Register Stadium Button with Circle Arrow
                            InkWell(
                              onTap: _isLoading ? null : _handleRegister,
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                height: 52,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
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
                                          const LocalizedText(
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
                                                color: Colors.white.withValues(
                                                  alpha: 0.18,
                                                ),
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
                                Expanded(
                                  child: Divider(color: Colors.grey.shade300),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: LocalizedText(
                                    'ឬ',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      color: _textSecondary,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: Colors.grey.shade300),
                                ),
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
                                      content: LocalizedText(
                                        'មុខងារ Google Sign-In កំពុងអភិវឌ្ឍ',
                                      ),
                                    ),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  side: const BorderSide(
                                    color: Color(0xFFD6D8DE),
                                  ),
                                  shape: const StadiumBorder(),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    LocalizedText(
                                      'G',
                                      style: TextStyle(
                                        fontSize: 19,
                                        fontWeight: FontWeight.w800,
                                        color: Color(0xFF4285F4),
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    LocalizedText(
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
                                const LocalizedText(
                                  'មានគណនីរួចហើយ? ',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: _textSecondary,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => Navigator.pop(context),
                                  child: const LocalizedText(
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
            ),
          ),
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
      hintText: context.translate(hintText),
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
