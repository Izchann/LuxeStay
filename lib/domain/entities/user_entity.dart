import 'package:flutter/foundation.dart';

@immutable
class UserEntity {
  final String id;
  final String email;
  final String fullName;
  final String? phone;
  final String? profileImage;
  final String role; // 'user' or 'admin'
  final bool isVerified;
  final List<String> favoriteRoomIds; // List of room IDs that user has favorited
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserEntity({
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

  UserEntity copyWith({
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
    return UserEntity(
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

  bool get isAdmin => role == 'admin';
}
