import 'package:hotel_reservation_app/core/utils/exceptions.dart';

class DateValidator {
  /// Validate check-in and check-out dates
  /// Returns true if valid, throws exception if invalid
  static bool validateBookingDates({
    required DateTime checkInDate,
    required DateTime checkOutDate,
  }) {
    // Check-out must be after check-in
    if (checkOutDate.isBefore(checkInDate) ||
        checkOutDate.isAtSameMomentAs(checkInDate)) {
      throw AppException(
        message: 'Check-out date must be after check-in date',
      );
    }

    // Check-in must not be in the past (same day is allowed)
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(checkInDate.year, checkInDate.month, checkInDate.day);
    
    if (selectedDate.isBefore(today)) {
      throw AppException(
        message: 'Check-in date cannot be in the past',
      );
    }

    // Maximum 365-day advance booking
    if (checkInDate.difference(DateTime.now()).inDays > 365) {
      throw AppException(
        message: 'Booking can be made up to 365 days in advance',
      );
    }

    return true;
  }

  /// Calculate number of nights between check-in and check-out
  static int calculateNights(DateTime checkIn, DateTime checkOut) {
    return checkOut.difference(checkIn).inDays;
  }

  /// Check if a date is today
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Check if a date is in the past
  static bool isPast(DateTime date) {
    return date.isBefore(DateTime.now());
  }

  /// Format date as readable string
  static String formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  /// Format date as short format (YYYY-MM-DD)
  static String formatDateShort(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
