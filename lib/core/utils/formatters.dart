import 'package:intl/intl.dart';

class AppFormatters {
  static String formatDate(DateTime date) {
    try {
      return DateFormat('MMM dd, yyyy').format(date);
    } catch (e) {
      return date.toString();
    }
  }

  static String formatDateTime(DateTime dateTime) {
    try {
      return DateFormat('MMM dd, yyyy - hh:mm a').format(dateTime);
    } catch (e) {
      return dateTime.toString();
    }
  }

  static String formatTime(DateTime dateTime) {
    try {
      return DateFormat('hh:mm a').format(dateTime);
    } catch (e) {
      return dateTime.toString();
    }
  }

  static String formatCurrency(double amount, {String currency = '₱'}) {
    try {
      final formatter = NumberFormat('#,##0.00', 'en_PH');
      return '$currency${formatter.format(amount)}';
    } catch (e) {
      return '$currency${amount.toStringAsFixed(2)}';
    }
  }

  static String formatShortCurrency(double amount, {String currency = '₱'}) {
    try {
      if (amount >= 1000000) {
        return '${currency}${(amount / 1000000).toStringAsFixed(1)}M';
      } else if (amount >= 1000) {
        return '${currency}${(amount / 1000).toStringAsFixed(1)}K';
      }
      return '$currency${amount.toStringAsFixed(0)}';
    } catch (e) {
      return '$currency${amount.toStringAsFixed(0)}';
    }
  }

  static String formatPhoneNumber(String phone) {
    final cleaned = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.length >= 10) {
      return '${cleaned.substring(0, 4)} ${cleaned.substring(4, 7)} ${cleaned.substring(7)}';
    }
    return phone;
  }

  static String formatDateRange(DateTime startDate, DateTime endDate) {
    return '${formatDate(startDate)} - ${formatDate(endDate)}';
  }

  static int calculateNights(DateTime checkIn, DateTime checkOut) {
    return checkOut.difference(checkIn).inDays;
  }

  static String formatNights(int nights) {
    if (nights == 1) {
      return '1 night';
    }
    return '$nights nights';
  }

  static String truncateString(String text, int length) {
    if (text.length <= length) {
      return text;
    }
    return '${text.substring(0, length)}...';
  }

  static String capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }

  static String toTitleCase(String text) {
    return text
        .split(' ')
        .map((word) => word.isEmpty
            ? ''
            : word[0].toUpperCase() + word.substring(1).toLowerCase())
        .join(' ');
  }

  static double pricePerNight(double totalPrice, int nights) {
    return nights > 0 ? totalPrice / nights : totalPrice;
  }

  static double calculateTotalPrice(double pricePerNight, int nights) {
    return pricePerNight * nights;
  }

  static String formatRating(double rating) {
    return rating.toStringAsFixed(1);
  }
}
