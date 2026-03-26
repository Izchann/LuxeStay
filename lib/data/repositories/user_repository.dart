import '../../domain/entities/user_entity.dart';
import '../datasources/services/firebase_service.dart';

abstract class UserRepository {
  Future<UserEntity> getUserById(String userId);
  Future<void> updateUser(String userId, UserEntity user);
}

class UserRepositoryImpl implements UserRepository {
  final FirebaseService _firebaseService;

  UserRepositoryImpl(this._firebaseService);

  @override
  Future<UserEntity> getUserById(String userId) async {
    final userModel = await _firebaseService.getUserById(userId);
    if (userModel == null) {
      throw Exception('User not found');
    }
    return userModel.toEntity();
  }

  @override
  Future<void> updateUser(String userId, UserEntity user) async {
    // Convert UserEntity to Map for FirebaseService
    final userData = {
      'id': user.id,
      'email': user.email,
      'fullName': user.fullName,
      'phone': user.phone,
      'profileImage': user.profileImage,
      'role': user.role,
      'isVerified': user.isVerified,
      'favoriteRoomIds': user.favoriteRoomIds,
      'createdAt': user.createdAt?.toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
    };
    await _firebaseService.updateUser(userId, userData);
  }
}