import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/room_entity.dart';

part 'room_model.g.dart';

@JsonSerializable()
class RoomModel {
  final String id;
  final String name;
  final String description;
  final double pricePerNight;
  final int capacity;
  final int beds;
  final int bathrooms;
  final String type;
  final List<String> amenities;
  final List<String> imageUrls;
  final double rating;
  final int reviewCount;
  final bool isAvailable;
  final String? houseRules;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? createdAt;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? updatedAt;

  RoomModel({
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

  factory RoomModel.fromJson(Map<String, dynamic> json) =>
      _$RoomModelFromJson(json);

  Map<String, dynamic> toJson() => _$RoomModelToJson(this);

  RoomEntity toEntity() => RoomEntity(
        id: id,
        name: name,
        description: description,
        pricePerNight: pricePerNight,
        capacity: capacity,
        beds: beds,
        bathrooms: bathrooms,
        type: type,
        amenities: amenities,
        imageUrls: imageUrls,
        rating: rating,
        reviewCount: reviewCount,
        isAvailable: isAvailable,
        houseRules: houseRules,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory RoomModel.fromEntity(RoomEntity entity) => RoomModel(
        id: entity.id,
        name: entity.name,
        description: entity.description,
        pricePerNight: entity.pricePerNight,
        capacity: entity.capacity,
        beds: entity.beds,
        bathrooms: entity.bathrooms,
        type: entity.type,
        amenities: entity.amenities,
        imageUrls: entity.imageUrls,
        rating: entity.rating,
        reviewCount: entity.reviewCount,
        isAvailable: entity.isAvailable,
        houseRules: entity.houseRules,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  RoomModel copyWith({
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
    return RoomModel(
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
}

DateTime? _dateTimeFromJsonNullable(dynamic data) {
  if (data == null) return null;
  if (data is int) {
    return DateTime.fromMillisecondsSinceEpoch(data);
  } else if (data is String) {
    return DateTime.tryParse(data);
  } else if (data is DateTime) {
    return data;
  }
  return null;
}

dynamic _dateTimeToJsonNullable(DateTime? date) {
  return date?.millisecondsSinceEpoch;
}
