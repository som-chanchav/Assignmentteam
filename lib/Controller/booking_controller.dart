import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingController {
  final CollectionReference _bookingsCollection =
      FirebaseFirestore.instance.collection('bookings');

  // បង្កើតការកក់ថ្មី (Save Booking into Firestore)
  Future<String> createBooking(BookingModel booking) async {
    final docRef = await _bookingsCollection.add(booking.toMap());
    return docRef.id;
  }

  // ទាញយកប្រវត្តិការកក់ (Stream)
  Stream<List<BookingModel>> getAllBookingsStream() {
    return _bookingsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BookingModel.fromFirestore(doc))
          .toList();
    });
  }

  // លុប ឬ បោះបង់ការកក់
  Future<void> cancelBooking(String bookingId) async {
    await _bookingsCollection.doc(bookingId).update({'status': 'cancelled'});
  }
}
