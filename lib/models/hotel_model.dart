import 'package:cloud_firestore/cloud_firestore.dart';

class HotelModel {
  final String id;
  final String name;
  final String type;
  final double price;
  final double rating;
  final int reviewsCount;
  final String location;
  final String address;
  final String imageUrl;
  final List<String> images;
  final int bedrooms;
  final int bathrooms;
  final int maxGuests;
  final String description;
  final List<String> amenities;
  final bool isPopular;
  final bool isFeatured;
  final String phone;

  HotelModel({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
    required this.rating,
    required this.reviewsCount,
    required this.location,
    required this.address,
    required this.imageUrl,
    required this.images,
    required this.bedrooms,
    required this.bathrooms,
    required this.maxGuests,
    required this.description,
    required this.amenities,
    required this.isPopular,
    required this.isFeatured,
    required this.phone,
  });

  factory HotelModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return HotelModel.fromMap(doc.id, data);
  }

  factory HotelModel.fromMap(String id, Map<String, dynamic> data) {
    return HotelModel(
      id: id,
      name: data['name'] ?? data['title'] ?? '',
      type: data['type'] ?? 'Hotel',
      price: (data['price'] is num) ? (data['price'] as num).toDouble() : 0.0,
      rating: (data['rating'] is num)
          ? (data['rating'] as num).toDouble()
          : 0.0,
      reviewsCount: data['reviewsCount'] ?? 0,
      location: data['location'] ?? '',
      address: data['address'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      images: List<String>.from(data['images'] ?? []),
      bedrooms: data['bedrooms'] ?? 1,
      bathrooms: data['bathrooms'] ?? 1,
      maxGuests: data['maxGuests'] ?? 2,
      description: data['description'] ?? '',
      amenities: List<String>.from(data['amenities'] ?? []),
      isPopular: data['isPopular'] ?? false,
      isFeatured: data['isFeatured'] ?? false,
      phone: data['phone'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'title': name,
      'type': type,
      'price': price,
      'rating': rating,
      'reviewsCount': reviewsCount,
      'location': location,
      'address': address,
      'imageUrl': imageUrl,
      'images': images,
      'bedrooms': bedrooms,
      'bathrooms': bathrooms,
      'maxGuests': maxGuests,
      'description': description,
      'amenities': amenities,
      'isPopular': isPopular,
      'isFeatured': isFeatured,
      'phone': phone,
    };
  }
}
