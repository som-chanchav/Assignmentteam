import 'package:flutter/material.dart';
import '../../widgets/property_image.dart';
import '../../l10n/app_language.dart';
import '../../theme/app_colors.dart';
import '../../Controller/booking_controller.dart';
import '../../models/booking_model.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final BookingController _bookingController = BookingController();
  String _selectedFilter = 'all'; // 'all', 'pending', 'confirmed', 'cancelled'

  final List<Map<String, String>> _filters = [
    {'key': 'all', 'label': 'ទាំងអស់'},
    {'key': 'pending', 'label': 'កំពុងរង់ចាំ'},
    {'key': 'confirmed', 'label': 'បានបញ្ជាក់'},
    {'key': 'cancelled', 'label': 'បានបោះបង់'},
  ];

  @override
  Widget build(BuildContext context) {
    const primaryColor = AppColors.primary;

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
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LocalizedText(
                          'ការកក់ផ្ទះរបស់អ្នក',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.text,
                          ),
                        ),
                        LocalizedText(
                          'តាមដានស្ថានភាពការស្នើសុំជួលរបស់អ្នក',
                          style: TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Filter Chips
            SizedBox(
              height: 40,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final f = _filters[index];
                  final isSelected = _selectedFilter == f['key'];
                  return ChoiceChip(
                    label: LocalizedText(
                      f['label']!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : Colors.black87,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: primaryColor,
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? primaryColor : Colors.grey.shade300,
                      ),
                    ),
                    showCheckmark: false,
                    onSelected: (_) {
                      setState(() => _selectedFilter = f['key']!);
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 14),

            // Bookings List from Firestore
            Expanded(
              child: StreamBuilder<List<BookingModel>>(
                stream: _bookingController.getAllBookingsStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: LocalizedText('Error: ${snapshot.error}'),
                    );
                  }

                  final allBookings = snapshot.data ?? [];
                  final filtered = _selectedFilter == 'all'
                      ? allBookings
                      : allBookings
                            .where((b) => b.status == _selectedFilter)
                            .toList();

                  if (filtered.isEmpty) {
                    return const Center(
                      child: LocalizedText(
                        'មិនទាន់មានការកក់នៅឡើយទេ',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    );
                  }

                  final isWide = MediaQuery.sizeOf(context).width >= 760;
                  if (isWide) {
                    return GridView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 14,
                            mainAxisSpacing: 14,
                            mainAxisExtent: 174,
                          ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final booking = filtered[index];
                        return _buildBookingCard(booking, primaryColor);
                      },
                    );
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final booking = filtered[index];
                      return _buildBookingCard(booking, primaryColor);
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

  Widget _buildBookingCard(BookingModel booking, Color primaryColor) {
    Color statusBg;
    Color statusText;
    String statusLabel;

    switch (booking.status) {
      case 'confirmed':
        statusBg = const Color(0xFFE6F4EA);
        statusText = const Color(0xFF137333);
        statusLabel = 'បានបញ្ជាក់';
        break;
      case 'cancelled':
        statusBg = const Color(0xFFFCE8E6);
        statusText = const Color(0xFFC5221F);
        statusLabel = 'បានបោះបង់';
        break;
      default:
        statusBg = const Color(0xFFFEF7E0);
        statusText = const Color(0xFFB06000);
        statusLabel = 'កំពុងរង់ចាំ';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image(
                  image: propertyImage(booking.hotelImage),
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 72,
                    height: 72,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.home, color: Colors.grey),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        LocalizedText(
                          '\$${booking.totalPrice.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: LocalizedText(
                            statusLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: statusText,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    LocalizedText(
                      booking.hotelName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    LocalizedText(
                      '${booking.customerName} • ${booking.duration} ខែ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.phone, size: 16),
                  label: const LocalizedText(
                    'ទំនាក់ទំនង',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryColor,
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              if (booking.status == 'pending') ...[
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () => _bookingController.cancelBooking(booking.id),
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                  tooltip: context.translate('បោះបង់ការកក់'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
