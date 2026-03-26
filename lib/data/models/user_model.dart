import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? profileImage;
  final String role;
  final bool isVerified;
  final List<String> favoriteRoomIds;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? createdAt;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? updatedAt;

  UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    this.phone,
    this.profileImage,
    required this.role,
    required this.isVerified,
    this.favoriteRoomIds = const [],
    this.createdAt,
    this.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  UserEntity toEntity() => UserEntity(
        id: id,
        email: email,
        fullName: fullName,
        phone: phone,
        profileImage: profileImage,
        role: role,
        isVerified: isVerified,
        favoriteRoomIds: favoriteRoomIds,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory UserModel.fromEntity(UserEntity entity) => UserModel(
        id: entity.id,
        email: entity.email,
        fullName: entity.fullName,
        phone: entity.phone,
        profileImage: entity.profileImage,
        role: entity.role,
        isVerified: entity.isVerified,
        favoriteRoomIds: entity.favoriteRoomIds,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phone,
    String? profileImage,
    String? role,
    bool? isVerified,
    List<String>? favoriteRoomIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      role: role ?? this.role,
      isVerified: isVerified ?? this.isVerified,
      favoriteRoomIds: favoriteRoomIds ?? this.favoriteRoomIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

DateTime? _dateTimeFromJsonNullable(dynamic data) {
  if (data == null) return null;
  if (data is Timestamp) {
    return data.toDate();
  } else if (data is int) {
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
