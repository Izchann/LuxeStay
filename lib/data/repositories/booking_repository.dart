import '../../domain/entities/booking_entity.dart';
import '../datasources/services/firebase_service.dart';
import '../models/booking_model.dart';

abstract class BookingRepository {
  Future<BookingEntity> createBooking(BookingEntity booking);
  Future<BookingEntity?> getBookingById(String id);
  Future<List<BookingEntity>> getUserBookings(String userId);
  Future<List<BookingEntity>> getRoomBookings(String roomId);
  Future<void> updateBooking(String id, BookingEntity booking);
  Future<void> updateBookingStatus(String id, String status, {Map<String, dynamic>? extraFields});
  Future<List<BookingEntity>> getAllBookings(); // Admin only
  Future<bool> checkRoomAvailability(
    String roomId,
    DateTime checkIn,
    DateTime checkOut,
  );
}

class BookingRepositoryImpl implements BookingRepository {
  final FirebaseService _firebaseService;

  BookingRepositoryImpl(this._firebaseService);

  @override
  Future<BookingEntity> createBooking(BookingEntity booking) async {
    // Check availability before creating
    final isAvailable = await checkRoomAvailability(
      booking.roomId,
      booking.checkInDate,
      booking.checkOutDate,
    );

    if (!isAvailable) {
      throw Exception('Room is not available for selected dates');
    }

    final bookingModel = BookingModel.fromEntity(booking);
    final created = await _firebaseService.createBooking(bookingModel);
    return created.toEntity();
  }

  @override
  Future<BookingEntity?> getBookingById(String id) async {
    final model = await _firebaseService.getBookingById(id);
    return model?.toEntity();
  }

  @override
  Future<List<BookingEntity>> getUserBookings(String userId) async {
    final models = await _firebaseService.getUserBookings(userId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<List<BookingEntity>> getRoomBookings(String roomId) async {
    final models = await _firebaseService.getRoomBookings(roomId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<void> updateBooking(String id, BookingEntity booking) async {
    final bookingModel = BookingModel.fromEntity(booking);
    final data = bookingModel.toJson();
    data.remove('id');
    await _firebaseService.updateBooking(id, data);
  }

  @override
  Future<void> updateBookingStatus(String id, String status, {Map<String, dynamic>? extraFields}) async {
    final data = <String, dynamic>{
      'status': status,
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
      'notificationRead': false, // New status means user should see a notification
      'notificationSentAt': DateTime.now().millisecondsSinceEpoch,
    };

    if (extraFields != null) {
      data.addAll(extraFields);
    }

    await _firebaseService.updateBooking(id, data);

    final activityMessage = 'Booking #${id.substring(0, 8).toUpperCase()} status updated to ${status.toUpperCase()}';

    await _firebaseService.createActivity({
      'type': 'booking_status',
      'bookingId': id,
      'status': status,
      'message': activityMessage,
      'metadata': {
        'extraFields': extraFields ?? {}
      },
    });
  }

  @override
  Future<List<BookingEntity>> getAllBookings() async {
    final models = await _firebaseService.getAllBookings();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<bool> checkRoomAvailability(
    String roomId,
    DateTime checkIn,
    DateTime checkOut,
  ) async {
    final bookings = await _firebaseService.getRoomBookings(roomId);

    for (final booking in bookings) {
      // Only check overlap against confirmed or completed bookings
      // Skip pending (not paid yet) and cancelled bookings
      if (booking.status != 'confirmed' && booking.status != 'completed') {
        continue;
      }

      // Check if date ranges overlap
      final bookingCheckIn = booking.checkInDate;
      final bookingCheckOut = booking.checkOutDate;

      final hasOverlap = checkIn.isBefore(bookingCheckOut) &&
          checkOut.isAfter(bookingCheckIn);

      if (hasOverlap) {
        return false; // Room is not available
      }
    }

    return true; // Room is available
  }
}
