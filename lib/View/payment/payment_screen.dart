import 'package:flutter/material.dart';
import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';
import '../../models/hotel_model.dart';
import '../../models/booking_model.dart';
import '../../Controller/booking_controller.dart';
import 'demo_payment_screens.dart';

class PaymentScreen extends StatefulWidget {
  final HotelModel hotel;
  final BookingModel booking;

  const PaymentScreen({super.key, required this.hotel, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _bookingType = 'pay_online'; // 'pay_online' or 'pay_at_hotel'
  String _selectedMethod = 'aba'; // 'aba', 'acleda', 'card'
  bool _isProcessing = false;
  final BookingController _bookingController = BookingController();

  void _showSuccessModal(BuildContext context, {required bool isPayAtHotel}) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
          decoration: const BoxDecoration(
            color: Color(0xFFFDF6F4),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 1. Success Check Circle
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: Color(0xFF10B981),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 44),
              ),
              const SizedBox(height: 20),

              // 2. Heading
              LocalizedText(
                isPayAtHotel ? 'ការកក់ផ្ទាល់បានជោគជ័យ!' : 'Payment Successful',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 6),

              // 3. Subheading
              LocalizedText(
                isPayAtHotel
                    ? 'សូមអរគុណ! អ្នកអាចទូទាត់ប្រាក់ផ្ទាល់នៅពេលចូលស្នាក់នៅ (Pay at Hotel)'
                    : 'Thank you!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 28),

              // 4. Continue Booking Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    elevation: 0,
                  ),
                  child: const LocalizedText(
                    'Continue Booking',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Home indicator line
              Container(
                width: 60,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handlePayment() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final isPayAtHotel = _bookingType == 'pay_at_hotel';
    final method = _selectedMethod;
    final showDemoQr = !isPayAtHotel && (method == 'aba' || method == 'acleda');
    final updatedBooking = BookingModel(
      id: widget.booking.id,
      hotelId: widget.booking.hotelId,
      hotelName: widget.booking.hotelName,
      hotelImage: widget.booking.hotelImage,
      hotelPrice: widget.booking.hotelPrice,
      hotelLocation: widget.booking.hotelLocation,
      customerName: widget.booking.customerName,
      customerPhone: widget.booking.customerPhone,
      checkInDate: widget.booking.checkInDate,
      duration: widget.booking.duration,
      guestsCount: widget.booking.guestsCount,
      totalPrice: widget.booking.totalPrice,
      note: widget.booking.note,
      status: isPayAtHotel || showDemoQr ? 'pending' : 'confirmed',
      paymentType: _bookingType,
      paymentMethod: isPayAtHotel ? 'cash_at_hotel' : method,
      createdAt: widget.booking.createdAt,
    );

    try {
      if (showDemoQr) {
        final completed = await Navigator.of(context).push<bool>(
          MaterialPageRoute(builder: (_) => DemoQrScreen(method: method)),
        );
        if (!mounted) return;
        if (completed != true) {
          setState(() => _isProcessing = false);
          return;
        }
      }
      final bookingId = await _bookingController.createBooking(updatedBooking);

      if (!mounted) return;
      setState(() => _isProcessing = false);

      if (showDemoQr) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => DemoPaymentSuccessScreen(bookingId: bookingId),
          ),
        );
      } else {
        _showSuccessModal(context, isPayAtHotel: isPayAtHotel);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: LocalizedText('❌ មានបញ្ហាក្នុងការទូទាត់: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = AppColors.primary;
    final isPayAtHotel = _bookingType == 'pay_at_hotel';
    final rentPrice = widget.booking.totalPrice > 0
        ? widget.booking.totalPrice
        : widget.hotel.price;
    const depositPrice = 500.0;
    const serviceFee = 0.0;
    final grandTotal = rentPrice + depositPrice + serviceFee;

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
          'ការទូទាត់ប្រាក់',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Booking Type Selector: កក់តាម Payment (Pay Online) vs កក់ផ្ទាល់ (Pay at Hotel)
                const LocalizedText(
                  'ជ្រើសរើសប្រភេទការកក់',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildBookingTypeCard(
                        type: 'pay_online',
                        title: 'កក់តាម Payment',
                        subtitle: 'Pay Online',
                        icon: Icons.qr_code_2_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildBookingTypeCard(
                        type: 'pay_at_hotel',
                        title: 'កក់ផ្ទាល់',
                        subtitle: 'Pay at Hotel',
                        icon: Icons.storefront_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // 2. Payment Methods (Only when Pay Online is selected) OR Pay at Hotel Info
                if (!isPayAtHotel) ...[
                  const LocalizedText(
                    'ជ្រើសរើសវិធីសាស្ត្រទូទាត់',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Option 1: ABA KHQR
                  _buildPaymentMethodTile(
                    id: 'aba',
                    title: 'ABA KHQR',
                    subtitle: 'ស្កេន QR ដើម្បីទូទាត់',
                    iconWidget: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF004F71),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const LocalizedText(
                        'ABA',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Option 2: ACLEDA
                  _buildPaymentMethodTile(
                    id: 'acleda',
                    title: 'ACLEDA ទាន់ចិត្ត',
                    subtitle: 'ធនាគារ អេស៊ីលីដា ភីអិលស៊ី',
                    iconWidget: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D2554),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.shield,
                        color: Color(0xFFE5A823),
                        size: 20,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Option 3: Credit/Debit Card
                  _buildPaymentMethodTile(
                    id: 'card',
                    title: 'កាតធនាគារ / ឥណទាន',
                    subtitle: 'Visa / Mastercard / JCB / UPI',
                    iconWidget: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.credit_card,
                        color: AppColors.text,
                        size: 22,
                      ),
                    ),
                  ),
                ] else ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0F7F5),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: primaryColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.payments_outlined,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LocalizedText(
                                'កក់ផ្ទាល់ (Pay at Hotel)',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(height: 4),
                              LocalizedText(
                                'មិនចាំបាច់បង់ប្រាក់ជាមុនទេ។ អ្នកអាចទូទាត់ប្រាក់ផ្ទាល់នៅទីតាំងស្នាក់នៅក្នុងថ្ងៃចូលស្នាក់នៅ។',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF3A4A46),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 26),

                // 3. Title: សេចក្ដីលម្អិតនៃការទូទាត់
                const LocalizedText(
                  'សេចក្ដីលម្អិតនៃការទូទាត់',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 14),

                // Invoice Summary Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBFBFB),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LocalizedText(
                            'ថ្លៃឈ្នួលផ្ទះ (${widget.booking.duration} ខែ)',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          LocalizedText(
                            '\$${rentPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LocalizedText(
                                'ប្រាក់កក់សុវត្ថិភាព (១ ខែ)',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                              const LocalizedText(
                                'អាចដកវិញបានក្រោយពេលផុតកិច្ចសន្យា',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.redAccent,
                                ),
                              ),
                            ],
                          ),
                          LocalizedText(
                            '\$${depositPrice.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LocalizedText(
                            'ថ្លៃសេវាកម្ម',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          LocalizedText(
                            '\$${serviceFee.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          LocalizedText(
                            isPayAtHotel
                                ? 'ត្រូវបង់នៅថ្ងៃចូលស្នាក់នៅ'
                                : 'តម្លៃសរុប',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.text,
                            ),
                          ),
                          LocalizedText(
                            '\$${grandTotal.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isProcessing ? null : _handlePayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: _isProcessing
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : LocalizedText(
                            isPayAtHotel
                                ? 'បញ្ជាក់ការកក់ផ្ទាល់'
                                : 'បន្តការទូទាត់',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingTypeCard({
    required String type,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final isSelected = _bookingType == type;
    const primaryColor = AppColors.primary;

    return InkWell(
      onTap: () => setState(() => _bookingType = type),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.06)
              : AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade200,
            width: isSelected ? 1.8 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected ? primaryColor : Colors.grey.shade600,
              size: 26,
            ),
            const SizedBox(height: 6),
            LocalizedText(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? primaryColor : AppColors.text,
              ),
            ),
            LocalizedText(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodTile({
    required String id,
    required String title,
    required String subtitle,
    required Widget iconWidget,
  }) {
    final isSelected = _selectedMethod == id;

    return InkWell(
      onTap: () => setState(() => _selectedMethod = id),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.primary : Colors.grey.shade200,
            width: isSelected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            iconWidget,
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LocalizedText(
                    title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  LocalizedText(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: id,
              groupValue: _selectedMethod,
              activeColor: AppColors.primary,
              onChanged: (val) {
                if (val != null) setState(() => _selectedMethod = val);
              },
            ),
          ],
        ),
      ),
    );
  }
}
