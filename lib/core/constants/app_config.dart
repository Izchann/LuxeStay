class AppConfig {
  // Firebase
  static const String firebaseProjectId = 'your-firebase-project-id';
  static const String firebaseApiKey = 'your-firebase-api-key';
  static const String firebaseAppId = 'your-firebase-app-id';
  static const String firebaseMessagingSenderId = 'your-firebase-messaging-id';

  // Cloudinary
  static const String cloudinaryCloudName = 'dkupdul2j';
  static const String cloudinaryUploadPreset = 'hotel_reservation_app';
  static const String cloudinaryApiUrl =
      'https://api.cloudinary.com/v1_1/\$cloudinaryCloudName/image/upload';

  // PayMongo
  static const String payMongoApiKey = 'pk_test_2HnA8FeQ25ceEHapPnTjx3fu';
  static const String payMongoSecretKey = 'sk_test_VNuRs4B3VCqReWEcDx2ZEroQ';
  static const String payMongoApiUrl = 'https://api.paymongo.com/v1';
  static const String payMongoLinksEndpoint = 'https://api.paymongo.com/v1/links';
  
  // Add missing constants for payment service
  static const int minPaymentAmount = 10000; // ₱100 in centavos
  static const int maxPaymentAmount = 999999900; // ₱9,999,999 in centavos

  // App
  static const String appName = 'LuxeStay';
  static const String appVersion = '1.0.0';
  static const int appBuildNumber = 1;

  // API
  static const int connectTimeout = 30000; // 30 seconds
  static const int readTimeout = 30000; // 30 seconds
  static const int writeTimeout = 30000; // 30 seconds

  // Image Upload
  static const int maxImageSize = 5 * 1024 * 1024; // 5 MB
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png', 'webp'];

  // Booking
  static const int minNights = 1;
  static const int maxNights = 365;
}
