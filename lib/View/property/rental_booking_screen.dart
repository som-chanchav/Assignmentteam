import 'package:flutter/material.dart';
import '../../widgets/property_image.dart';
import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';
import '../../models/hotel_model.dart';
import '../../models/booking_model.dart';
import '../../Controller/auth_controller.dart';
import '../payment/payment_screen.dart';

class RentalBookingScreen extends StatefulWidget {
  final HotelModel hotel;

  const RentalBookingScreen({super.key, required this.hotel});

  @override
  State<RentalBookingScreen> createState() => _RentalBookingScreenState();
}

class _RentalBookingScreenState extends State<RentalBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _nameEdited = false;
  bool _phoneEdited = false;

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  int _selectedMonths = 1; // 1 ខែ, 2 ខែ, 3 ខែ, 6 ខែ, 12 ខែ
  int _selectedBeds = 1;
  bool _isLoading = false;

  final List<int> _monthOptions = [1, 2, 3, 6, 12];
  static const _bedOptions = [1, 2, 3, 4, 5];

  @override
  void initState() {
    super.initState();
    _prefillContact();
  }

  Future<void> _prefillContact() async {
    try {
      final auth = AuthController();
      final user = auth.currentUser;
      if (user == null) return;

      _nameController.text = user.displayName?.trim() ?? '';
      _phoneController.text = user.phoneNumber?.trim() ?? '';

      final profile = await auth.getCurrentUserProfile();
      if (!mounted || profile == null || auth.currentUser?.uid != user.uid) {
        return;
      }
      if (!_nameEdited && profile.fullName.trim().isNotEmpty) {
        _nameController.text = profile.fullName.trim();
      }
      if (!_phoneEdited && profile.phone.trim().isNotEmpty) {
        _phoneController.text = profile.phone.trim();
      }
    } catch (error) {
      debugPrint('Could not load the booking contact profile: $error');
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: AppColors.text,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _submitBooking() {
    if (!_formKey.currentState!.validate()) return;

    final totalPrice = widget.hotel.price * _selectedMonths;

    final booking = BookingModel(
      id: '',
      hotelId: widget.hotel.id,
      hotelName: widget.hotel.name,
      hotelImage: widget.hotel.imageUrl,
      hotelPrice: widget.hotel.price,
      hotelLocation: widget.hotel.location,
      customerName: _nameController.text.trim(),
      customerPhone: _phoneController.text.trim(),
      checkInDate: _selectedDate,
      duration: _selectedMonths,
      guestsCount: 2,
      totalPrice: totalPrice,
      note: 'ស្នាក់នៅ $_selectedMonths ខែ, ចំនួនគ្រែ $_selectedBeds',
      status: 'pending',
      createdAt: DateTime.now(),
    );

    // បន្តទៅកាន់ផ្ទាំង Payment (08 - 1 payment)
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            PaymentScreen(hotel: widget.hotel, booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = AppColors.primary;
    final hotel = widget.hotel;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 16,
            color: Colors.black87,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const LocalizedText(
          'ស្នើសុំជួលផ្ទះ',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Property Summary Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 75,
                            height: 75,
                            color: Colors.grey.shade200,
                            child: hotel.imageUrl.isNotEmpty
                                ? Image(
                                    image: propertyImage(hotel.imageUrl),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.home,
                                      color: Colors.grey,
                                    ),
                                  )
                                : const Icon(Icons.home, color: Colors.grey),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LocalizedText(
                                '\$${hotel.price.toStringAsFixed(0)}/ខែ',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.accent,
                                ),
                              ),
                              const SizedBox(height: 4),
                              LocalizedText(
                                hotel.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    size: 13,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 2),
                                  Expanded(
                                    child: LocalizedText(
                                      hotel.location,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 2. Personal Information Section
                  const LocalizedText(
                    'ព័ត៌មានបុគ្គល',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  const LocalizedText(
                    'ឈ្មោះពេញរបស់អ្នក',
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _nameController,
                    onChanged: (_) => _nameEdited = true,
                    decoration: InputDecoration(
                      hintText: context.translate('បញ្ចូលឈ្មោះពេញរបស់អ្នក'),
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(Icons.person_outline, size: 20),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? context.translate('សូមបញ្ចូលឈ្មោះ')
                        : null,
                  ),
                  const SizedBox(height: 14),

                  const LocalizedText(
                    'លេខទូរស័ព្ទដែលប្រើប្រាស់',
                    style: TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _phoneController,
                    onChanged: (_) => _phoneEdited = true,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: '012 345 678',
                      hintStyle: TextStyle(
                        color: Colors.grey.shade400,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(Icons.phone_outlined, size: 20),
                      filled: true,
                      fillColor: AppColors.background,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                    ),
                    validator: (val) => val == null || val.trim().isEmpty
                        ? context.translate('សូមបញ្ចូលលេខទូរស័ព្ទ')
                        : null,
                  ),
                  const SizedBox(height: 22),

                  // 3. Select Beds
                  const LocalizedText(
                    'ជ្រើសរើសចំនួនគ្រែ',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _bedOptions.map((beds) {
                      final isSelected = _selectedBeds == beds;
                      return InkWell(
                        onTap: () => setState(() => _selectedBeds = beds),
                        child: Container(
                          width: 58,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : Colors.grey.shade200,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: LocalizedText(
                            '$beds គ្រែ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 22),

                  // 4. Select Stay Duration in Months
                  const LocalizedText(
                    'ជ្រើសរើសចំនួនខែស្នាក់នៅ',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _monthOptions.map((months) {
                      final isSelected = _selectedMonths == months;
                      return InkWell(
                        onTap: () => setState(() => _selectedMonths = months),
                        child: Container(
                          width: 58,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? primaryColor
                                : AppColors.background,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? primaryColor
                                  : Colors.grey.shade200,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: LocalizedText(
                            '$months ខែ',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),

                  // Pick Date Input Box
                  InkWell(
                    onTap: () => _pickDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 18,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 10),
                          LocalizedText(
                            '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          const Icon(Icons.arrow_drop_down, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // 5. Terms / Information
                  const LocalizedText(
                    'ការទូទាត់និងលក្ខខណ្ឌផ្សេងៗ',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _submitBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.check, size: 18),
                                SizedBox(width: 8),
                                LocalizedText(
                                  'បញ្ជាក់ការស្នើសុំ (១ ខែ)',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
