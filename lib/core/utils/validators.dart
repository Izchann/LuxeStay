class AppValidators {
  static String? validateEmail(String? email) {
    if (email == null || email.isEmpty) {
      return 'Email is required';
    }
    final emailRegex =
        RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  static String? validatePassword(String? password) {
    if (password == null || password.isEmpty) {
      return 'Password is required';
    }
    if (password.length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }

  static String? validateConfirmPassword(
      String? password, String? confirmPassword) {
    final passwordError = validatePassword(password);
    if (passwordError != null) return passwordError;

    if (confirmPassword == null || confirmPassword.isEmpty) {
      return 'Please confirm your password';
    }

    if (password != confirmPassword) {
      return 'Passwords do not match';
    }
    return null;
  }

  static String? validateFullName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Full name is required';
    }
    if (name.length < 3) {
      return 'Name must be at least 3 characters';
    }
    if (!RegExp(r'^[a-zA-Z\s]+$').hasMatch(name)) {
      return 'Name can only contain letters and spaces';
    }
    return null;
  }

  static String? validatePhone(String? phone) {
    if (phone == null || phone.isEmpty) {
      return 'Phone number is required';
    }
    final phoneRegex = RegExp(r'^(\+?63|0)[0-9]{9,10}$');
    if (!phoneRegex.hasMatch(phone.replaceAll(' ', '').replaceAll('-', ''))) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  static String? validateRoomName(String? name) {
    if (name == null || name.isEmpty) {
      return 'Room name is required';
    }
    if (name.length < 3) {
      return 'Room name must be at least 3 characters';
    }
    return null;
  }

  static String? validateRoomPrice(String? price) {
    if (price == null || price.isEmpty) {
      return 'Price is required';
    }
    final priceNum = double.tryParse(price);
    if (priceNum == null || priceNum <= 0) {
      return 'Please enter a valid price';
    }
    return null;
  }

  static String? validateRoomCapacity(String? capacity) {
    if (capacity == null || capacity.isEmpty) {
      return 'Capacity is required';
    }
    final capacityNum = int.tryParse(capacity);
    if (capacityNum == null || capacityNum <= 0) {
      return 'Please enter a valid capacity';
    }
    return null;
  }

  static String? validateCheckInDate(DateTime? date) {
    if (date == null) {
      return 'Check-in date is required';
    }
    return null;
  }

  static String? validateCheckOutDate(DateTime? checkOut, DateTime? checkIn) {
    if (checkOut == null) {
      return 'Check-out date is required';
    }
    if (checkIn != null && checkOut.isBefore(checkIn)) {
      return 'Check-out date must be after check-in';
    }
    return null;
  }

  static String? validateNotEmpty(String? value, String fieldName) {
    if (value == null || value.isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }
}
