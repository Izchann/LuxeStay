import 'package:flutter/foundation.dart';

@immutable
class RoomEntity {
  final String id;
  final String name;
  final String description;
  final double pricePerNight;
  final int capacity;
  final int beds;
  final int bathrooms;
  final String type; // 'single', 'double', 'suite', etc.
  final List<String> amenities;
  final List<String> imageUrls;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final String? houseRules;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const RoomEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.pricePerNight,
    required this.capacity,
    required this.beds,
    required this.bathrooms,
    required this.type,
    required this.amenities,
    required this.imageUrls,
    required this.rating,
    required this.reviewCount,
    required this.isAvailable,
    this.houseRules,
    this.createdAt,
    this.updatedAt,
  });

  RoomEntity copyWith({
    String? id,
    String? name,
    String? description,
    double? pricePerNight,
    int? capacity,
    int? beds,
    int? bathrooms,
    String? type,
    List<String>? amenities,
    List<String>? imageUrls,
    double? rating,
    int? reviewCount,
    bool? isAvailable,
    String? houseRules,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return RoomEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      pricePerNight: pricePerNight ?? this.pricePerNight,
      capacity: capacity ?? this.capacity,
      beds: beds ?? this.beds,
      bathrooms: bathrooms ?? this.bathrooms,
      type: type ?? this.type,
      amenities: amenities ?? this.amenities,
      imageUrls: imageUrls ?? this.imageUrls,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      isAvailable: isAvailable ?? this.isAvailable,
      houseRules: houseRules ?? this.houseRules,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  String get thumbnailImage => imageUrls.isNotEmpty ? imageUrls.first : '';
}
