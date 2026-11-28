import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/hotel_model.dart';

class HotelController {
  final CollectionReference _hotelsCollection =
      FirebaseFirestore.instance.collection('hotels');

  // Stream បញ្ជី Hotel ទាំងអស់ (Real-time)
  Stream<List<HotelModel>> getAllHotelsStream() {
    return _hotelsCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => HotelModel.fromFirestore(doc)).toList();
    });
  }

  // Stream Hotel ដែលពេញនិយម (isPopular == true)
  Stream<List<HotelModel>> getPopularHotelsStream() {
    return _hotelsCollection
        .where('isPopular', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) => HotelModel.fromFirestore(doc)).toList();
    });
  }

  // ស្វែងរកតាមឈ្មោះ ឬទីតាំង
  Future<List<HotelModel>> searchHotels(String query) async {
    final snapshot = await _hotelsCollection.get();
    final allHotels =
        snapshot.docs.map((doc) => HotelModel.fromFirestore(doc)).toList();

    if (query.trim().isEmpty) return allHotels;

    final lower = query.toLowerCase();
    return allHotels.where((hotel) {
      return hotel.name.toLowerCase().contains(lower) ||
          hotel.location.toLowerCase().contains(lower) ||
          hotel.type.toLowerCase().contains(lower);
    }).toList();
  }
}
