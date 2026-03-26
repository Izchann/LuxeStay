# Hotel Reservation App - Quick Reference Guide

## Files Created & Their Purpose

### Core Layer (`lib/core/`)

| File | Purpose | Key Classes |
|------|---------|------------|
| `constants/app_colors.dart` | Color palette | `AppColors` - all colors, gradients |
| `constants/app_strings.dart` | Text strings | `AppStrings` - all app text |
| `constants/app_theme.dart` | Material 3 theme | `AppTheme.lightTheme` |
| `constants/app_dimensions.dart` | Spacing & sizes | `AppDimensions` - padding, radius, sizes |
| `constants/app_config.dart` | API configuration | `AppConfig` - Firebase, Cloudinary, PayMongo keys |
| `utils/exceptions.dart` | Custom exceptions | `AppException`, `FirebaseException`, etc. |
| `utils/validators.dart` | Input validation | `AppValidators` - validate email, password, etc. |
| `utils/formatters.dart` | Data formatting | `AppFormatters` - format currency, dates, etc. |

### Domain Layer (`lib/domain/`)

| File | Purpose | Key Classes |
|------|---------|------------|
| `entities/user_entity.dart` | User data model | `UserEntity` - immutable user object |
| `entities/room_entity.dart` | Room data model | `RoomEntity` - immutable room object |
| `entities/booking_entity.dart` | Booking data model | `BookingEntity` - immutable booking object |

### Data Layer (`lib/data/`)

#### Models (`data/models/`)
| File | Purpose | Key Classes |
|------|---------|------------|
| `user_model.dart` | User serialization | `UserModel` - JSON serializable |
| `room_model.dart` | Room serialization | `RoomModel` - JSON serializable |
| `booking_model.dart` | Booking serialization | `BookingModel` - JSON serializable |

#### Services (`data/datasources/services/`)
| File | Purpose | Key Methods |
|------|---------|-----------|
| `firebase_service.dart` | Firebase operations | `registerUser()`, `loginUser()`, `getRoomBookings()` |
| `cloudinary_service.dart` | Image uploads | `uploadImage()`, `optimizeImageUrl()` |
| `payment_service.dart` | PayMongo integration | `createPaymentLink()`, `getPaymentLink()` |

#### Repositories (`data/repositories/`)
| File | Purpose | Key Methods |
|------|---------|-----------|
| `auth_repository.dart` | Auth abstraction | `registerUser()`, `loginUser()`, `logoutUser()` |
| `room_repository.dart` | Room abstraction | `getAllRooms()`, `createRoom()`, `updateRoom()` |
| `booking_repository.dart` | Booking abstraction | `createBooking()`, `checkRoomAvailability()` |
| `image_repository.dart` | Image abstraction | `uploadImage()`, `getThumbnailUrl()` |
| `payment_repository.dart` | Payment abstraction | `createPaymentLink()` |

### Presentation Layer (`lib/presentation/`)

#### BLoCs (`bloc/`)
| File | Events | States | Purpose |
|------|--------|--------|---------|
| `auth_bloc.dart` | Register, Login, Logout | Success, Loading, Failure | User authentication |
| `room_bloc.dart` | FetchAll, Create, Update, Delete | Loaded, Loading, Failure | Room management |
| `booking_bloc.dart` | Create, Fetch, Update | Created, Loaded, Failure | Booking management |
| `image_bloc.dart` | Upload | Loaded, Loading, Failure | Image uploads |
| `payment_bloc.dart` | CreateLink | Generated, Loading, Failure | Payment processing |

#### Screens (`pages/`)
| File | Status | Purpose |
|------|--------|---------|
| `splash_screen.dart` | ✅ Complete | App startup & auth check |
| `home_screen.dart` | ✅ Complete | Room listing |
| `auth/login_screen.dart` | ✅ Complete | User login |
| `auth/register_screen.dart` | 📝 Template | User registration |
| `room/room_detail_screen.dart` | 📝 Template | Room details & booking |
| `booking/booking_screen.dart` | 📝 Template | Booking confirmation |
| `booking/my_bookings_screen.dart` | 📝 Template | User bookings list |
| `booking/payment_screen.dart` | 📝 Template | Payment gateway |
| `admin/admin_dashboard_screen.dart` | 📝 Template | Admin overview |
| `admin/room_management_screen.dart` | 📝 Template | Admin room CRUD |
| `admin/booking_management_screen.dart` | 📝 Template | Admin booking review |

#### Widgets (`widgets/`)
| File | Status | Purpose |
|------|--------|---------|
| `custom_button.dart` | ✅ Complete | Reusable button component |
| `room_card.dart` | ✅ Complete | Room display card |
| `booking_card.dart` | ✅ Complete | Booking display card |

### Root Files

| File | Purpose |
|------|---------|
| `main.dart` | App entry point, Firebase init, BLoC setup |
| `firebase_options.dart` | Firebase configuration (UPDATE WITH YOUR CREDENTIALS) |

## Common Code Patterns

### Using BLoC in a Screen

```dart
class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocListener<MyBloc, MyState>(
      listener: (context, state) {
        if (state is MySuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Success!')),
          );
        }
      },
      child: BlocBuilder<MyBloc, MyState>(
        builder: (context, state) {
          if (state is MyLoading) {
            return const CircularProgressIndicator();
          } else if (state is MyLoaded) {
            return ListView(children: state.items);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
```

### Triggering BLoC Events

```dart
// From a button
ElevatedButton(
  onPressed: () {
    context.read<AuthBloc>().add(
      AuthLoginEvent(
        email: emailController.text,
        password: passwordController.text,
      ),
    );
  },
  child: const Text('Login'),
)

// In initState
@override
void initState() {
  super.initState();
  context.read<RoomBloc>().add(const RoomFetchAllEvent());
}
```

### Form Validation

```dart
final _formKey = GlobalKey<FormState>();

TextFormField(
  controller: _emailController,
  validator: AppValidators.validateEmail,
  decoration: InputDecoration(
    labelText: 'Email',
    errorStyle: TextStyle(color: AppColors.error),
  ),
)

// Submit form
if (_formKey.currentState!.validate()) {
  // Form is valid, proceed
}
```

### Formatting Data

```dart
// Format currency
String price = AppFormatters.formatCurrency(999.99);  // ₱999.99

// Format date
String date = AppFormatters.formatDate(DateTime.now());  // Mar 23, 2024

// Calculate nights
int nights = AppFormatters.calculateNights(checkIn, checkOut);

// Format phone
String phone = AppFormatters.formatPhoneNumber('09123456789');  // 0912 345 6789
```

### Handling Exceptions

```dart
try {
  final result = await _repository.doSomething();
} on FirebaseException catch (e) {
  print('Firebase error: ${e.message}');
  emit(MyFailure(e.message));
} on CloudinaryException catch (e) {
  print('Cloudinary error: ${e.message}');
  emit(MyFailure(e.message));
} on AppException catch (e) {
  print('App error: ${e.message}');
  emit(MyFailure(e.message));
} catch (e) {
  print('Unknown error: $e');
  emit(MyFailure('Unknown error'));
}
```

## Configuration Files Edit Checklist

### 1. `lib/firebase_options.dart` ⚠️ IMPORTANT
```dart
// Replace placeholders with your Firebase project values
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',  // Get from Firebase Console
  appId: 'YOUR_ANDROID_APP_ID',    // Get from Firebase Console
  projectId: 'YOUR_PROJECT_ID',    // Get from Firebase Console
  storageBucket: 'YOUR_STORAGE_BUCKET',  // Get from Firebase Console
);
// Do same for iOS, web, macos, windows, linux
```

### 2. `lib/core/constants/app_config.dart` ⚠️ IMPORTANT
```dart
class AppConfig {
  // Cloudinary (from https://cloudinary.com/console)
  static const String cloudinaryCloudName = 'your-cloud-name';
  static const String cloudinaryUploadPreset = 'your-upload-preset';

  // PayMongo (from https://dashboard.paymongo.com)
  static const String payMongoApiKey = 'pk_live_YOUR_KEY';
  static const String payMongoSecretKey = 'sk_live_YOUR_KEY';  // Keep private!
}
```

## Building Generated Files

```bash
# Generate JSON serialization files (.g.dart files)
flutter pub run build_runner build --delete-conflicting-outputs

# Watch for changes and rebuild automatically
flutter pub run build_runner watch

# Clean generated files
flutter pub run build_runner clean
```

## Testing the App

### Test Login Flow
1. Run app with `flutter run`
2. Go to login screen
3. Enter test email: `test@example.com`
4. Enter password: `password123`
5. Should authenticate with Firebase

### Test Room Listing
1. After login, home screen shows rooms
2. Rooms are fetched from Firestore
3. Tap on room to navigate to detail

### Test Image Upload (Admin)
1. In admin room management
2. Click upload image
3. Select image via ImagePicker
4. Image uploads to Cloudinary
5. URL stored in Firestore

### Test Payment
1. In booking screen
2. Click GCash payment
3. PaymentBloc creates PayMongo link
4. Redirect to checkout page
5. Return and update booking status

## Troubleshooting Checklist

```
⬜ Is Flutter installed? → flutter --version
⬜ Is Firebase configured? → Check firebase_options.dart
⬜ Is Cloudinary set? → Check app_config.dart
⬜ Is PayMongo set? → Check app_config.dart
⬜ Did you run build_runner? → flutter pub run build_runner build
⬜ Are dependencies installed? → flutter pub get
⬜ Is device running? → flutter devices
⬜ Check console logs? → Look for error messages
⬜ Try flutter clean? → flutter clean && flutter pub get
```

## Performance Tips

1. **Use BlocBuilder to rebuild only affected widgets**
2. **Use CachedNetworkImage for images**
3. **Lazy load data instead of fetching all at once**
4. **Use const constructors where possible**
5. **Profile with Dart DevTools**

```bash
# Run with performance monitoring
flutter run --profile

# Profile memory
flutter run --profile --trace-memory
```

## Debugging Tips

```dart
// Enable BLoC observer to see all events/state changes
Bloc.observer = SimpleBlocObserver();

class SimpleBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    print('${bloc.runtimeType}: $change');
    super.onChange(bloc, change);
  }
}

// Check Firebase connection
FirebaseAuth.instance.authStateChanges().listen((user) {
  print('Auth state: ${user?.email ?? 'Not logged in'}');
});

// Monitor network requests
print('Making request to endpoint...');
```

## Directory Commands

```bash
# Navigate to project
cd d:\HOTEL_PROJECT\flutter_application_1

# Get dependencies
flutter pub get

# Generate code
flutter pub run build_runner build --delete-conflicting-outputs

# Run app
flutter run

# Run with verbose output
flutter run -v

# Run on specific device
flutter run -d device_id

# Build release APK
flutter build apk --release

# Build app bundle (Google Play)
flutter build appbundle --release
```

## Key Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| firebase_core | ^2.24.0 | Firebase initialization |
| firebase_auth | ^4.17.0 | Authentication |
| cloud_firestore | ^4.14.0 | Database |
| flutter_bloc | ^8.1.3 | State management |
| http | ^1.1.0 | HTTP requests |
| image_picker | ^1.0.4 | Image selection |
| cached_network_image | ^3.3.0 | Image caching |
| url_launcher | ^6.2.0 | Open URLs |
| intl | ^0.19.0 | Internationalization |

## Next Steps

1. ✅ Review this entire guide
2. ✅ Update firebase_options.dart with your credentials
3. ✅ Update app_config.dart with Cloudinary & PayMongo keys
4. ✅ Run `flutter pub get`
5. ✅ Run `flutter pub run build_runner build`
6. ✅ Run `flutter run` to test
7. 📝 Implement remaining screens from IMPLEMENTATION_GUIDE.md
8. 🧪 Test each feature thoroughly
9. 🚀 Deploy to Play Store/App Store

## Support Resources

- [Flutter Docs](https://flutter.dev)
- [Firebase Docs](https://firebase.google.com/docs)
- [BLoC Library](https://bloclibrary.dev)
- [Dart Language](https://dart.dev)

---

**Quick Links**:
- README.md - Overview
- SETUP_GUIDE.md - Detailed setup
- IMPLEMENTATION_GUIDE.md - Architecture & remaining screens
- This file - Quick reference
