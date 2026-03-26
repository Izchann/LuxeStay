class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalException;

  AppException({
    required this.message,
    this.code,
    this.originalException,
  });

  @override
  String toString() => message;
}

class NetworkException extends AppException {
  NetworkException({String message = 'Network error occurred'})
      : super(message: message, code: 'NETWORK_ERROR');
}

class AuthenticationException extends AppException {
  AuthenticationException({String message = 'Authentication failed'})
      : super(message: message, code: 'AUTH_ERROR');
}

class AuthorizationException extends AppException {
  AuthorizationException({String message = 'You are not authorized'})
      : super(message: message, code: 'AUTHORIZATION_ERROR');
}

class ValidationException extends AppException {
  ValidationException({String message = 'Validation failed'})
      : super(message: message, code: 'VALIDATION_ERROR');
}

class ServerException extends AppException {
  ServerException({String message = 'Server error occurred'})
      : super(message: message, code: 'SERVER_ERROR');
}

class CacheException extends AppException {
  CacheException({String message = 'Cache error occurred'})
      : super(message: message, code: 'CACHE_ERROR');
}

class FirebaseServiceException extends AppException {
  FirebaseServiceException({required String message, String? code})
      : super(message: message, code: code ?? 'FIREBASE_SERVICE_ERROR');
}

class CloudinaryException extends AppException {
  CloudinaryException({required String message})
      : super(message: message, code: 'CLOUDINARY_ERROR');
}

class PaymentException extends AppException {
  PaymentException({required String message})
      : super(message: message, code: 'PAYMENT_ERROR');
}

class NotFoundException extends AppException {
  NotFoundException({String message = 'Not found'})
      : super(message: message, code: 'NOT_FOUND');
}

class TimeoutException extends AppException {
  TimeoutException({String message = 'Request timeout'})
      : super(message: message, code: 'TIMEOUT');
}
