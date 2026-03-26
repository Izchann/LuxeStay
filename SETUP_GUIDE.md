# Hotel Reservation App - Setup & Run Guide

## Quick Start

### 1. Prerequisites
- Flutter 3.13+
- Dart 3.0+
- Firebase account
- Cloudinary account
- PayMongo account

### 2. Clone & Install

```bash
cd d:\HOTEL_PROJECT\flutter_application_1

# Install dependencies
flutter pub get

# Generate generated files (models, etc)
flutter pub run build_runner build --delete-conflicting-outputs

# Get Flutter packages
flutter clean
flutter pub get
```

### 3. Firebase Configuration

#### Option A: Using Firebase CLI (Recommended)
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Log in to Firebase
firebase login

# Configure Flutter project
flutterfire configure

# This automatically updates lib/firebase_options.dart
```

#### Option B: Manual Configuration
Edit `lib/firebase_options.dart` with your credentials from Firebase Console:

1. Go to Firebase Console > Project Settings
2. Copy API Key, App ID, Project ID, etc.
3. Update the corresponding values in `firebase_options.dart`

### 4. Cloudinary Configuration

Edit `lib/core/constants/app_config.dart`:
```dart
static const String cloudinaryCloudName = 'YOUR_CLOUD_NAME';
static const String cloudinaryUploadPreset = 'YOUR_UPLOAD_PRESET';
```

Steps:
1. Log in to Cloudinary Dashboard
2. Go to Settings > Upload
3. Create unsigned upload preset
4. Copy Cloud Name and Preset name

### 5. PayMongo Configuration

Edit `lib/core/constants/app_config.dart`:
```dart
static const String payMongoApiKey = 'pk_live_YOUR_KEY';
static const String payMongoSecretKey = 'sk_live_YOUR_KEY';
```

**Important**: 
- Store secret key securely (never in frontend for production)
- Use Cloud Functions for production payment operations
- Test with PayMongo test API keys first

### 6. Run the App

```bash
# Run on emulator/device
flutter run

# Run with specific device
flutter run -d emulator-5554

# Run in release mode
flutter run --release

# Run on web
flutter run -d chrome

# Run on iOS
flutter run -d iphone

# Run on Android
flutter run -d android
```

## Project Structure Explained

```
lib/
├── main.dart                          # App entry point with BLoC setup
├── firebase_options.dart              # Firebase configuration (fill your own)
│
├── core/
│   ├── constants/
│   │   ├── app_colors.dart            # Color palette
│   │   ├── app_strings.dart           # Text strings
│   │   ├── app_theme.dart             # Material 3 theme
│   │   ├── app_dimensions.dart        # Spacing & sizing
│   │   └── app_config.dart            # API keys & config
│   │
│   └── utils/
│       ├── exceptions.dart            # Custom exceptions
│       ├── validators.dart            # Input validation
│       └── formatters.dart            # Data formatting
│
├── domain/
│   └── entities/
│       ├── user_entity.dart
│       ├── room_entity.dart
│       └── booking_entity.dart
│
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   ├── room_model.dart
│   │   └── booking_model.dart
│   │
│   ├── datasources/
│   │   └── services/
│   │       ├── firebase_service.dart
│   │       ├── cloudinary_service.dart
│   │       └── payment_service.dart
│   │
│   └── repositories/
│       ├── auth_repository.dart
│       ├── room_repository.dart
│       ├── booking_repository.dart
│       ├── image_repository.dart
│       └── payment_repository.dart
│
├── presentation/
│   ├── bloc/
│   │   ├── auth_bloc.dart
│   │   ├── room_bloc.dart
│   │   ├── booking_bloc.dart
│   │   ├── image_bloc.dart
│   │   └── payment_bloc.dart
│   │
│   ├── pages/
│   │   ├── splash_screen.dart         # ✅ Implemented
│   │   ├── home_screen.dart           # ✅ Implemented
│   │   ├── auth/
│   │   │   └── login_screen.dart      # ✅ Implemented
│   │   │   └── register_screen.dart   # 📝 To implement
│   │   ├── room/
│   │   │   └── room_detail_screen.dart # 📝 To implement
│   │   ├── booking/
│   │   │   ├── booking_screen.dart    # 📝 To implement
│   │   │   ├── my_bookings_screen.dart # 📝 To implement
│   │   │   └── payment_screen.dart    # 📝 To implement
│   │   └── admin/
│   │       ├── admin_dashboard_screen.dart    # 📝 To implement
│   │       ├── room_management_screen.dart    # 📝 To implement
│   │       └── booking_management_screen.dart # 📝 To implement
│   │
│   └── widgets/
│       ├── custom_button.dart         # ✅ Implemented
│       ├── room_card.dart             # ✅ Implemented
│       └── booking_card.dart          # ✅ Implemented
```

## Key Features Status

✅ = Complete & Working
📝 = Template/Scaffold provided in IMPLEMENTATION_GUIDE.md

### Backend Services
- ✅ Firebase Authentication
- ✅ Firestore Database
- ✅ Cloudinary Image Upload
- ✅ PayMongo Payment Links

### Authentication
- ✅ Login BLoC
- ✅ Register BLoC (setup ready)
- ✅ Logout
- ✅ Current user check

### Room Management
- ✅ Fetch all rooms
- ✅ Fetch room by ID
- ✅ Admin: Create room
- ✅ Admin: Update room
- ✅ Admin: Delete room

### Bookings
- ✅ Create booking
- ✅ Check availability
- ✅ Fetch user bookings
- ✅ Update booking status
- ✅ Admin: Fetch all bookings

### Payments
- ✅ Generate PayMongo link
- ✅ Get payment status
- ✅ Payment link validation

### Images
- ✅ Upload to Cloudinary
- ✅ Image optimization
- ✅ Thumbnail generation

## Common Tasks

### Add a New Screen

1. Create file: `lib/presentation/pages/my_screen.dart`

2. Create BLoC event:
```dart
class MyEvent extends AuthEvent { ... }
```

3. Create BLoC state:
```dart
class MyState extends AuthState { ... }
```

4. Create screen:
```dart
class MyScreen extends StatefulWidget {
  @override
  Widget build(BuildContext context) {
    return BlocListener<MyBloc, MyState>(
      listener: (context, state) { ... },
      child: BlocBuilder<MyBloc, MyState>(
        builder: (context, state) { ... },
      ),
    );
  }
}
```

5. Add route in `main.dart`:
```dart
routes: {
  '/my-screen': (_) => const MyScreen(),
}
```

### Add a New Widget

1. Create file: `lib/presentation/widgets/my_widget.dart`

2. Implement widget:
```dart
class MyWidget extends StatelessWidget {
  @override
  Widget build(BuildContext context) { ... }
}
```

3. Import and use in screens

### Listen to BLoC State Changes

```dart
BlocListener<MyBloc, MyState>(
  listener: (context, state) {
    if (state is MySuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Success!')),
      );
    }
  },
  child: // ... your widget
);
```

### Trigger BLoC Events

```dart
context.read<MyBloc>().add(MyEvent(...));
```

## Testing

### Test Authentication
```dart
// In your test
testWidgets('Login test', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  
  // Enter credentials
  await tester.enterText(find.byType(TextField).first, 'test@example.com');
  await tester.enterText(find.byType(TextField).at(1), 'password123');
  
  // Tap login button
  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();
  
  // Verify navigation
  expect(find.text('Home'), findsWidgets);
});
```

## Debugging

### Enable Debug Logging
```dart
// In main.dart before runApp()
import 'package:flutter_bloc/flutter_bloc.dart';

Bloc.observer = SimpleBlocObserver();

class SimpleBlocObserver extends BlocObserver {
  @override
  void onChange(BlocBase bloc, Change change) {
    print('${bloc.runtimeType}: $change');
    super.onChange(bloc, change);
  }
}
```

### Check Firebase Connection
```dart
FirebaseAuth.instance.authStateChanges().listen((User? user) {
  if (user == null) {
    print('User is currently signed out!');
  } else {
    print('User is signed in: ${user.email}');
  }
});
```

### Monitor Network Requests
```dart
// Use Fiddler, Charles, or Android Studio Network Profiler
// or add logging to repositories
```

## Performance Optimization

1. **Image Caching**
   - CachedNetworkImage handles caching automatically
   - Configure cache duration if needed

2. **BLoC Efficiency**
   - Use BlocBuilder for selective rebuilds
   - Use BlocListener for one-time actions

3. **Lazy Loading**
   - Implement pagination for room lists
   - Fetch bookings on demand

4. **Code Splitting**
   - Consider feature-based modules for larger app

## Common Errors & Solutions

| Error | Cause | Solution |
|-------|-------|----------|
| `FirebaseException: User not found` | Firebase config missing | Run `flutterfire configure` |
| `Cloudinary upload fails` | Invalid upload preset | Verify preset is unsigned |
| `PayMongo payment error` | Invalid API key | Check API key in app_config.dart |
| `Image not loading` | Network/CORS issue | Check image URL and transformations |
| `BLoC not updating UI` | Missing BlocListener | Wrap widget with BlocListener |
| `Null safety error` | Type mismatch | Add null checks or use ?? operator |

## Environment Variables (Optional)

Create `.env` file in root:
```
FIREBASE_PROJECT_ID=your-project
CLOUDINARY_CLOUD_NAME=your-cloud
PAYMONGO_API_KEY=your-key
```

Load in `main.dart`:
```dart
import 'package:dotenv/dotenv.dart';

void main() async {
  load('.env');
  // ...
}

// Access:
String projectId = env['FIREBASE_PROJECT_ID'] ?? '';
```

## Next Steps

1. ✅ Follow steps 1-6 above to configure
2. ✅ Run `flutter run` to test basic app
3. 📝 Implement remaining screens from IMPLEMENTATION_GUIDE.md
4. 📝 Set up Firestore security rules
5. 📝 Add payment webhook handling
6. 📝 Implement push notifications (optional)
7. 📝 Add analytics (Firebase Analytics)
8. 📝 Test on real devices
9. 📝 Deploy to Play Store/App Store

## Support

For issues:
1. Check IMPLEMENTATION_GUIDE.md
2. Review error messages carefully
3. Check Firebase Console logs
4. Enable debug logging
5. Test API endpoints manually with Postman

## References

- [Flutter Documentation](https://flutter.dev)
- [BLoC Pattern](https://bloclibrary.dev)
- [Firebase Setup](https://firebase.google.com/docs/flutter/setup)
- [Cloudinary Flutter](https://cloudinary.com/documentation/flutter_integration)
- [PayMongo Docs](https://developers.paymongo.com/reference)
