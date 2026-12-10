import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/hotel_model.dart';
import '../models/demo_properties.dart';

class HotelController {
  CollectionReference get _hotelsCollection =>
      FirebaseFirestore.instance.collection('hotels');

  Stream<List<HotelModel>> watchCatalog() async* {
    try {
      await for (final hotels in getAllHotelsStream()) {
        final liveIds = hotels.map((hotel) => hotel.id).toSet();
        yield [
          ...hotels,
          ...demoProperties.where((hotel) => !liveIds.contains(hotel.id)),
        ];
      }
    } on FirebaseException {
      yield demoProperties;
    }
  }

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
          return snapshot.docs
              .map((doc) => HotelModel.fromFirestore(doc))
              .toList();
        });
  }

  // ស្វែងរកតាមឈ្មោះ ឬទីតាំង
  Future<List<HotelModel>> searchHotels(String query) async {
    final snapshot = await _hotelsCollection.get();
    final allHotels = snapshot.docs
        .map((doc) => HotelModel.fromFirestore(doc))
        .toList();

    if (query.trim().isEmpty) return allHotels;

    final lower = query.toLowerCase();
    return allHotels.where((hotel) {
      return hotel.name.toLowerCase().contains(lower) ||
          hotel.location.toLowerCase().contains(lower) ||
          hotel.type.toLowerCase().contains(lower);
    }).toList();
  }
}
