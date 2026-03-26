import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_reservation_app/core/utils/exceptions.dart';
import 'package:hotel_reservation_app/data/models/user_model.dart';
import 'package:hotel_reservation_app/data/models/room_model.dart';
import 'package:hotel_reservation_app/data/models/booking_model.dart';

class FirebaseService {
  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  FirebaseService({
    firebase_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  })  : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  /// Get current user
  firebase_auth.User? get currentUser => _firebaseAuth.currentUser;

  /// Register new user
  Future<UserModel> registerUser({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    try {
      final userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user;
      if (user == null) {
        throw FirebaseServiceException(message: 'Failed to create user');
      }

      // Create user document in Firestore
      final userModel = UserModel(
        id: user.uid,
        email: email,
        fullName: fullName,
        phone: phone,
        role: 'customer',
        isVerified: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _firestore.collection('users').doc(user.uid).set(userModel.toJson());

      return userModel;
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw FirebaseServiceException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
      );
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Registration failed: ${e.toString()}',
      );
    }
  }

  /// Login user
  Future<UserModel> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = currentUser;
      if (user == null) {
        throw FirebaseServiceException(message: 'Failed to login');
      }

      final userDoc =
          await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        throw FirebaseServiceException(message: 'User data not found');
      }

      return UserModel.fromJson(userDoc.data()!);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw FirebaseServiceException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
      );
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Login failed: ${e.toString()}',
      );
    }
  }

  /// Logout user
  Future<void> logoutUser() async {
    try {
      await _firebaseAuth.signOut();
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Logout failed: ${e.toString()}',
      );
    }
  }

  /// Change password for currently signed-in user
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      throw FirebaseServiceException(message: 'No authenticated user');
    }

    final email = user.email;
    if (email == null) {
      throw FirebaseServiceException(message: 'No email found for user');
    }

    try {
      final credential = firebase_auth.EmailAuthProvider.credential(
        email: email,
        password: currentPassword,
      );
      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } on firebase_auth.FirebaseAuthException catch (e) {
      throw FirebaseServiceException(
        message: _getAuthErrorMessage(e.code),
        code: e.code,
      );
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Password change failed: ${e.toString()}',
      );
    }
  }

  /// Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return doc.exists ? UserModel.fromJson(doc.data()!) : null;
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch user: ${e.toString()}',
      );
    }
  }

  /// Update user
  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = DateTime.now().toIso8601String();
      await _firestore.collection('users').doc(userId).update(data);
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to update user: ${e.toString()}',
      );
    }
  }

  // ===== ROOMS =====

  /// Get all rooms
  Future<List<RoomModel>> getAllRooms() async {
    try {
      final snapshot = await _firestore.collection('rooms').get();
      return snapshot.docs
          .map((doc) => RoomModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch rooms: ${e.toString()}',
      );
    }
  }

  /// Get room by ID
  Future<RoomModel?> getRoomById(String roomId) async {
    try {
      final doc = await _firestore.collection('rooms').doc(roomId).get();
      return doc.exists ? RoomModel.fromJson(doc.data()!) : null;
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch room: ${e.toString()}',
      );
    }
  }

  /// Create room (Admin only)
  Future<RoomModel> createRoom(RoomModel room) async {
    try {
      final docRef = _firestore.collection('rooms').doc();
      final roomWithId = room.copyWith(id: docRef.id);
      await docRef.set(roomWithId.toJson());
      return roomWithId;
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to create room: ${e.toString()}',
      );
    }
  }

  /// Update room (Admin only)
  Future<void> updateRoom(String roomId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = Timestamp.now();
      await _firestore.collection('rooms').doc(roomId).update(data);
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to update room: ${e.toString()}',
      );
    }
  }

  /// Delete room (Admin only)
  Future<void> deleteRoom(String roomId) async {
    try {
      await _firestore.collection('rooms').doc(roomId).delete();
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to delete room: ${e.toString()}',
      );
    }
  }

  // ===== BOOKINGS =====

  /// Create booking
  Future<BookingModel> createBooking(BookingModel booking) async {
    try {
      final docRef = _firestore.collection('bookings').doc();
      final bookingWithId = booking.copyWith(id: docRef.id);
      await docRef.set(bookingWithId.toJson());
      return bookingWithId;
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to create booking: ${e.toString()}',
      );
    }
  }

  /// Get booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final doc = await _firestore.collection('bookings').doc(bookingId).get();
      return doc.exists ? BookingModel.fromJson(doc.data()!) : null;
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch booking: ${e.toString()}',
      );
    }
  }

  /// Get user bookings
  Future<List<BookingModel>> getUserBookings(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .get();
      
      // Sort in code to avoid composite index requirement
      final bookings = snapshot.docs
          .map((doc) => BookingModel.fromJson(doc.data()))
          .toList();
      
      bookings.sort((a, b) => 
          (b.createdAt?.millisecondsSinceEpoch ?? 0)
          .compareTo(a.createdAt?.millisecondsSinceEpoch ?? 0));
      
      return bookings;
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch bookings: ${e.toString()}',
      );
    }
  }

  /// Get bookings for specific room (for checking overlaps)
  Future<List<BookingModel>> getRoomBookings(
    String roomId, {
    String? excludeStatus,
  }) async {
    try {
      final query = _firestore
          .collection('bookings')
          .where('roomId', isEqualTo: roomId)
          .orderBy('checkInDate');

      final snapshot = await query.get();
      var bookings = snapshot.docs
          .map((doc) => BookingModel.fromJson(doc.data()))
          .toList();

      // Filter by status in code to avoid Firestore composite index requirement
      if (excludeStatus != null) {
        bookings = bookings.where((b) => b.status != excludeStatus).toList();
      }

      return bookings;
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch room bookings: ${e.toString()}',
      );
    }
  }

  /// Update booking
  Future<void> updateBooking(String bookingId, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = Timestamp.now();
      // Use set with merge to avoid "No document to update" error
      // This will update existing doc or create if it doesn't exist
      await _firestore.collection('bookings').doc(bookingId).set(data, SetOptions(merge: true));
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to update booking: ${e.toString()}',
      );
    }
  }

  /// Get all bookings (Admin only)
  Future<List<BookingModel>> getAllBookings() async {
    try {
      final snapshot = await _firestore
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => BookingModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch bookings: ${e.toString()}',
      );
    }
  }

  /// Create an activity log record (Admin notifications)
  Future<void> createActivity(Map<String, dynamic> activity) async {
    try {
      final record = Map<String, dynamic>.from(activity);
      record['createdAt'] = DateTime.now().millisecondsSinceEpoch;

      await _firestore.collection('activity').add(record);
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to create activity log: ${e.toString()}',
      );
    }
  }

  /// Get recent admin activity logs
  Future<List<Map<String, dynamic>>> getRecentActivities({int limit = 20}) async {
    try {
      final snapshot = await _firestore
          .collection('activity')
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) {
            final data = Map<String, dynamic>.from(doc.data());
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch activity logs: ${e.toString()}',
      );
    }
  }

  /// Get all users (Admin only)
  Future<List<UserModel>> getAllUsers() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs
          .map((doc) => UserModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch users: ${e.toString()}',
      );
    }
  }

  /// Set user role (Admin only)
  Future<void> setUserRole(String userId, String role) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'role': role,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to update user role: ${e.toString()}',
      );
    }
  }

  /// Delete user (Admin only)
  Future<void> deleteUserAdmin(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).delete();
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to delete user: ${e.toString()}',
      );
    }
  }

  /// Get revenue stats (Admin only)
  Future<Map<String, dynamic>> getRevenueStats() async {
    try {
      final bookings = await getAllBookings();
      double totalRevenue = 0;
      int totalBookings = bookings.length;
      
      for (var booking in bookings) {
        totalRevenue += booking.totalPrice;
      }
      
      return {
        'totalRevenue': totalRevenue,
        'totalBookings': totalBookings,
        'averageBookingValue': totalBookings > 0 ? totalRevenue / totalBookings : 0,
      };
    } catch (e) {
      throw FirebaseServiceException(
        message: 'Failed to fetch revenue stats: ${e.toString()}',
      );
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'User not found';
      case 'wrong-password':
        return 'Wrong password';
      case 'email-already-in-use':
        return 'Email already in use';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      default:
        return 'Authentication error: $code';
    }
  }
}
