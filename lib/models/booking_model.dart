import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String hotelId;
  final String hotelName;
  final String hotelImage;
  final double hotelPrice;
  final String hotelLocation;
  final String customerName;
  final String customerPhone;
  final DateTime checkInDate;
  final int duration; // ចំនួនយប់ ឬ ខែ
  final int guestsCount;
  final double totalPrice;
  final String note;
  final String status; // 'pending', 'confirmed', 'cancelled'
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.hotelId,
    required this.hotelName,
    required this.hotelImage,
    required this.hotelPrice,
    required this.hotelLocation,
    required this.customerName,
    required this.customerPhone,
    required this.checkInDate,
    required this.duration,
    required this.guestsCount,
    required this.totalPrice,
    required this.note,
    this.status = 'pending',
    required this.createdAt,
  });

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return BookingModel(
      id: doc.id,
      hotelId: data['hotelId'] ?? '',
      hotelName: data['hotelName'] ?? '',
      hotelImage: data['hotelImage'] ?? '',
      hotelPrice: (data['hotelPrice'] is num)
          ? (data['hotelPrice'] as num).toDouble()
          : 0.0,
      hotelLocation: data['hotelLocation'] ?? '',
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      checkInDate: (data['checkInDate'] is Timestamp)
          ? (data['checkInDate'] as Timestamp).toDate()
          : DateTime.now(),
      duration: data['duration'] ?? 1,
      guestsCount: data['guestsCount'] ?? 1,
      totalPrice: (data['totalPrice'] is num)
          ? (data['totalPrice'] as num).toDouble()
          : 0.0,
      note: data['note'] ?? '',
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] is Timestamp)
          ? (data['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'hotelId': hotelId,
      'hotelName': hotelName,
      'hotelImage': hotelImage,
      'hotelPrice': hotelPrice,
      'hotelLocation': hotelLocation,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'checkInDate': Timestamp.fromDate(checkInDate),
      'duration': duration,
      'guestsCount': guestsCount,
      'totalPrice': totalPrice,
      'note': note,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
