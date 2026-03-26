# Hotel Reservation App - Complete Implementation Guide

## Project Overview

This is a production-ready Flutter hotel reservation application with:
- Firebase Authentication + Firestore backend
- Cloudinary image uploads
- PayMongo GCash payment integration
- Clean Architecture + BLoC state management
- Modern Material 3 UI design

## Architecture

### Clean Architecture Layers

1. **Presentation Layer** (`presentation/`)
   - BLoCs for state management
   - Screens and UI components
   - Reusable widgets

2. **Domain Layer** (`domain/`)
   - Entities (business objects)
   - Use cases (business logic)

3. **Data Layer** (`data/`)
   - Models (serialization)
   - Repositories (data access)
   - Services (external integrations)
   - Datasources (Firebase, APIs)

4. **Core Layer** (`core/`)
   - Constants (colors, strings, dimensions)
   - Utilities (validators, formatters, exceptions)

## Firebase Setup

### 1. Create Firebase Project
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Create project
firebase init
```

### 2. Configure firebase_options.dart
Update `lib/firebase_options.dart` with your Firebase credentials:
```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',
  appId: 'YOUR_ANDROID_APP_ID',
  projectId: 'YOUR_PROJECT_ID',
  storageBucket: 'YOUR_STORAGE_BUCKET',
);
```

### 3. Firestore Collections
Create these collections in Firestore:

**users/**
```
{
  id (doc): user_id
  email: string
  fullName: string
  phone: string
  profileImage: string (url)
  role: string ('user' | 'admin')
  isVerified: boolean
  createdAt: timestamp
  updatedAt: timestamp
}
```

**rooms/**
```
{
  id (doc): room_id
  name: string
  description: string
  pricePerNight: number
  capacity: number
  beds: number
  bathrooms: number
  type: string ('single', 'double', 'suite', etc.)
  amenities: array[string]
  imageUrls: array[string]
  rating: number
  reviewCount: number
  isAvailable: boolean
  houseRules: string
  createdAt: timestamp
  updatedAt: timestamp
}
```

**bookings/**
```
{
  id (doc): booking_id
  userId: string
  roomId: string
  checkInDate: timestamp
  checkOutDate: timestamp
  numberOfNights: number
  numberOfGuests: number
  totalPrice: number
  status: string ('pending', 'confirmed', 'completed', 'cancelled')
  specialRequests: string
  paymentId: string
  paymentStatus: string ('pending', 'completed', 'failed')
  paymentLink: string (url)
  createdAt: timestamp
  updatedAt: timestamp
}
```

## Cloudinary Setup

### 1. Create Account
Visit https://cloudinary.com and create an account

### 2. Get Credentials
- Cloud Name
- Upload Preset (create unsigned upload preset)

### 3. Update Configuration
Update `lib/core/constants/app_config.dart`:
```dart
static const String cloudinaryCloudName = 'your-cloud-name';
static const String cloudinaryUploadPreset = 'your-upload-preset';
```

## PayMongo Setup

### 1. Create Account
Visit https://paymongo.com and create merchant account

### 2. Get API Keys
- Public Key
- Secret Key

### 3. Update Configuration
Update `lib/core/constants/app_config.dart`:
```dart
static const String payMongoApiKey = 'pk_live_...';
static const String payMongoSecretKey = 'sk_live_...';
```

**IMPORTANT**: Never expose secret keys in frontend. For production, use:
- Backend endpoint that creates payment links securely
- Cloud Functions to handle sensitive operations

## Remaining Screens to Implement

### 1. Register Screen (`presentation/pages/auth/register_screen.dart`)
```dart
// Similar to LoginScreen but with:
// - Full name field
// - Password confirmation
// - Phone number field
// - Create new user via AuthRegisterEvent
```

### 2. Room Detail Screen (`presentation/pages/room/room_detail_screen.dart`)
```dart
// Shows:
// - Full room images carousel
// - Room amenities with icons
// - Description and house rules
// - Guest reviews/rating
// - Check-in/out date pickers
// - Reserve button (validates availability)
```

### 3. Booking Screen (`presentation/pages/booking/booking_screen.dart`)
```dart
// Shows:
// - Selected room and dates
// - Price breakdown
// - Guest details form
// - Special requests textarea
// - SelectPayment method (GCash button)
// - Confirm booking button
// - Integrates PaymentBloc for payment link generation
```

### 4. My Bookings Screen (`presentation/pages/booking/my_bookings_screen.dart`)
```dart
// Shows:
// - List of user's bookings
// - Status badges (pending, confirmed, etc.)
// - Cancel booking button with confirmation
// - Tap to view booking details
// - Filter by status
```

### 5. Payment Screen (`presentation/pages/booking/payment_screen.dart`)
```dart
// Shows:
// - Payment amount and breakdown
// - GCash payment button
// - Processing status
// - Success/failure handling
// - Redirect to payment URL
// - Handle deep link from PayMongo
```

### 6. Admin Dashboard (`presentation/pages/admin/admin_dashboard_screen.dart`)
```dart
// Shows:
// - Total bookings card
// - Total revenue card
// - Active guests card
// - Recent bookings list
// - Navigation to room/booking management
```

### 7. Room Management (`presentation/pages/admin/room_management_screen.dart`)
```dart
// Shows:
// - List of all rooms in table/grid
// - Add room button (opens modal)
// - Edit room button
// - Delete room button
// - Image upload via Cloudinary
// - Form validation
```

### 8. Booking Management (`presentation/pages/admin/booking_management_screen.dart`)
```dart
// Shows:
// - All bookings table
// - Status filter chips
// - Approve/Reject buttons for pending bookings
// - View booking details
// - Cancel booking option
```

## Reusable Widgets to Create

### 1. Custom Button (`presentation/widgets/custom_button.dart`)
```dart
class CustomButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isLoading;
  final ButtonVariant variant; // primary, secondary, outline

  @override
  Widget build(BuildContext context) { ... }
}
```

### 2. Room Card (`presentation/widgets/room_card.dart`)
```dart
class RoomCard extends StatelessWidget {
  final RoomEntity room;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) { ... }
}
```

### 3. Booking Card (`presentation/widgets/booking_card.dart`)
```dart
class BookingCard extends StatelessWidget {
  final BookingEntity booking;
  final RoomEntity room;

  @override
  Widget build(BuildContext context) { ... }
}
```

### 4. Date Range Picker (`presentation/widgets/date_range_picker.dart`)
```dart
class CustomDateRangePicker extends StatefulWidget {
  final Function(DateTimeRange) onDateSelected;

  @override
  Widget build(BuildContext context) { ... }
}
```

### 5. Amenity Grid (`presentation/widgets/amenity_grid.dart`)
```dart
class AmenityGrid extends StatelessWidget {
  final List<String> amenities;

  @override
  Widget build(BuildContext context) { ... }
}
```

## BLoC Events & States Summary

### AuthBloc
- `AuthRegisterEvent` → `AuthSuccess` / `AuthFailure`
- `AuthLoginEvent` → `AuthSuccess` / `AuthFailure`
- `AuthLogoutEvent` → `AuthLoggedOut`
- `AuthGetCurrentUserEvent` → `AuthSuccess` / `AuthLoggedOut`

### RoomBloc
- `RoomFetchAllEvent` → `RoomsLoaded` / `RoomFailure`
- `RoomFetchByIdEvent` → `RoomLoaded` / `RoomFailure`
- `RoomCreateEvent` → `RoomSuccess` / `RoomFailure`
- `RoomUpdateEvent` → `RoomSuccess` / `RoomFailure`
- `RoomDeleteEvent` → `RoomSuccess` / `RoomFailure`

### BookingBloc
- `BookingCreateEvent` → `BookingCreated` / `BookingFailure`
- `BookingFetchUserBookingsEvent` → `BookingsLoaded` / `BookingFailure`
- `BookingCheckAvailabilityEvent` → `BookingAvailabilityChecked`
- `BookingUpdateEvent` → `BookingSuccess` / `BookingFailure`
- `BookingFetchAllEvent` → `BookingsLoaded` / `BookingFailure` (Admin)

### ImageBloc
- `ImageUploadEvent` → `ImageLoaded` / `ImageFailure`

### PaymentBloc
- `PaymentCreateLinkEvent` → `PaymentLinkGenerated` / `PaymentFailure`

## Key Features Implementation

### 1. Booking Availability Check
```dart
// BookingRepository checks for overlapping bookings
Future<bool> checkRoomAvailability(
  String roomId,
  DateTime checkIn,
  DateTime checkOut,
) async {
  // Fetch all non-cancelled bookings for room
  // Check if date ranges overlap
  // Return true if available, false otherwise
}
```

### 2. Price Calculation
```dart
// AppFormatters utility
int nights = checkOut.difference(checkIn).inDays;
double totalPrice = pricePerNight * nights;
```

### 3. Payment Flow
```dart
// User initiates payment
// PaymentBloc creates PayMongo link
// Open checkout_url in browser/webview
// Listen for payment completion via webhook (backend)
// Update booking status to 'confirmed' after payment
```

### 4. Image Upload
```dart
// User picks image via ImagePicker
// ImageBloc uploads to Cloudinary
// Store returned secure_url in Firestore
// Display thumbnail with optimization
```

## Security Considerations

1. **Firebase Rules**
```firestore
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
    match /rooms/{roomId} {
      allow read: if true;
      allow write: if request.auth.token.admin == true;
    }
    match /bookings/{bookingId} {
      allow read, write: if request.auth != null;
      allow delete: if request.auth.token.admin == true;
    }
  }
}
```

2. **API Keys**
   - Cloudinary: unsigned upload is safe(public)
   - PayMongo: Secret key must stay on backend
   - Firebase: Use Firebase Security Rules

3. **Input Validation**
   - All user inputs validated before sending to backend
   - Date ranges validated
   - Price/amount validated against allowed ranges

## Testing

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## Deployment

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Environment Variables

Create `.env` file (not committed):
```
FIREBASE_PROJECT_ID=your_project_id
CLOUDINARY_CLOUD_NAME=your_cloud_name
CLOUDINARY_UPLOAD_PRESET=your_preset
PAYMONGO_API_KEY=your_api_key
```

Load via:
```dart
import 'package:dotenv/dotenv.dart';

void main() {
  load();
  // ...
}
```

## Troubleshooting

### Firebase Connection Issues
1. Check `firebase_options.dart` configuration
2. Ensure Firebase rules allow operations
3. Check network connectivity

### Cloudinary Upload Fails
1. Verify upload preset exists and is unsigned
2. Check file size (max 5MB)
3. Verify CORS settings

### PayMongo Payment Issues
1. Check API key configuration
2. Verify amount is in correct format (centavos)
3. Test with PayMongo test cards

## Production Checklist

- [ ] Firebase security rules configured
- [ ] Cloudinary upload preset verified
- [ ] PayMongo API keys set securely
- [ ] Error handling comprehensive
- [ ] Loading states implemented
- [ ] Offline support considered
- [ ] Performance optimized
- [ ] Tested on actual devices
- [ ] Analytics integrated
- [ ] Crashlytics configured

## References

- [Flutter BLoC](https://bloclibrary.dev)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Cloudinary API](https://cloudinary.com/documentation)
- [PayMongo API](https://developers.paymongo.com)
- [Clean Architecture](https://resocoder.com/clean-code-tdd)
