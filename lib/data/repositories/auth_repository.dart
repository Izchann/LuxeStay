import '../../domain/entities/user_entity.dart';
import '../datasources/services/firebase_service.dart';

abstract class AuthRepository {
  Future<UserEntity> registerUser({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  });

  Future<UserEntity> loginUser({
    required String email,
    required String password,
  });

  Future<void> logoutUser();
  Future<UserEntity?> getCurrentUser();
  Future<void> updateUser(UserEntity user);
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });
}

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseService _firebaseService;

  AuthRepositoryImpl(this._firebaseService);

  @override
  Future<UserEntity> registerUser({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    final userModel = await _firebaseService.registerUser(
      email: email,
      password: password,
      fullName: fullName,
      phone: phone,
    );
    return userModel.toEntity();
  }

  @override
  Future<UserEntity> loginUser({
    required String email,
    required String password,
  }) async {
    final userModel = await _firebaseService.loginUser(
      email: email,
      password: password,
    );
    return userModel.toEntity();
  }

  @override
  Future<void> logoutUser() async {
    await _firebaseService.logoutUser();
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _firebaseService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
    );
  }

  @override
  Future<UserEntity?> getCurrentUser() async {
    final user = _firebaseService.currentUser;
    if (user == null) return null;
    final userModel = await _firebaseService.getUserById(user.uid);
    return userModel?.toEntity();
  }

  @override
  Future<void> updateUser(UserEntity user) async {
    final userData = {
      'fullName': user.fullName,
      'phone': user.phone,
      'profileImage': user.profileImage,
    };
    await _firebaseService.updateUser(user.id, userData);
  }
}
