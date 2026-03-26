// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'room_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RoomModel _$RoomModelFromJson(Map<String, dynamic> json) => RoomModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      pricePerNight: (json['pricePerNight'] as num).toDouble(),
      capacity: (json['capacity'] as num).toInt(),
      beds: (json['beds'] as num).toInt(),
      bathrooms: (json['bathrooms'] as num).toInt(),
      type: json['type'] as String,
      amenities:
          (json['amenities'] as List<dynamic>).map((e) => e as String).toList(),
      imageUrls:
          (json['imageUrls'] as List<dynamic>).map((e) => e as String).toList(),
      rating: (json['rating'] as num).toDouble(),
      reviewCount: (json['reviewCount'] as num).toInt(),
      isAvailable: json['isAvailable'] as bool,
      houseRules: json['houseRules'] as String?,
      createdAt: _dateTimeFromJsonNullable(json['createdAt']),
      updatedAt: _dateTimeFromJsonNullable(json['updatedAt']),
    );

Map<String, dynamic> _$RoomModelToJson(RoomModel instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'pricePerNight': instance.pricePerNight,
      'capacity': instance.capacity,
      'beds': instance.beds,
      'bathrooms': instance.bathrooms,
      'type': instance.type,
      'amenities': instance.amenities,
      'imageUrls': instance.imageUrls,
      'rating': instance.rating,
      'reviewCount': instance.reviewCount,
      'isAvailable': instance.isAvailable,
      'houseRules': instance.houseRules,
      'createdAt': _dateTimeToJsonNullable(instance.createdAt),
      'updatedAt': _dateTimeToJsonNullable(instance.updatedAt),
    };
