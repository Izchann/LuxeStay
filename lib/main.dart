import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hotel_reservation_app/firebase_options.dart';
import 'package:hotel_reservation_app/core/constants/app_theme.dart';
import 'package:hotel_reservation_app/core/constants/app_strings.dart';
import 'package:hotel_reservation_app/core/utils/page_transitions.dart';
import 'package:hotel_reservation_app/data/datasources/services/firebase_service.dart';
import 'package:hotel_reservation_app/data/datasources/services/cloudinary_service.dart';
import 'package:hotel_reservation_app/data/datasources/services/payment_service.dart';
import 'package:hotel_reservation_app/data/repositories/auth_repository.dart';
import 'package:hotel_reservation_app/data/repositories/room_repository.dart';
import 'package:hotel_reservation_app/data/repositories/booking_repository.dart';
import 'package:hotel_reservation_app/data/repositories/image_repository.dart';
import 'package:hotel_reservation_app/data/repositories/payment_repository.dart';
import 'package:hotel_reservation_app/data/repositories/user_repository.dart';
import 'package:hotel_reservation_app/presentation/bloc/auth_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/room_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/booking_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/image_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/payment_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/favorites_bloc.dart';
import 'package:hotel_reservation_app/presentation/pages/splash_screen.dart';
import 'package:hotel_reservation_app/presentation/pages/auth/login_screen.dart';
import 'package:hotel_reservation_app/presentation/pages/auth/register_screen.dart';
import 'package:hotel_reservation_app/presentation/pages/home_screen.dart';
import 'package:hotel_reservation_app/presentation/pages/admin/admin_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize services
    final firebaseService = FirebaseService();
    final cloudinaryService = CloudinaryService();
    final paymentService = PayMongoService();

    // Initialize repositories
    final authRepository = AuthRepositoryImpl(firebaseService);
    final roomRepository = RoomRepositoryImpl(firebaseService);
    final bookingRepository = BookingRepositoryImpl(firebaseService);
    final imageRepository = ImageRepositoryImpl(cloudinaryService);
    final paymentRepository = PaymentRepositoryImpl(paymentService);
    final userRepository = UserRepositoryImpl(firebaseService);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => authRepository),
        RepositoryProvider<RoomRepository>(create: (_) => roomRepository),
        RepositoryProvider<BookingRepository>(create: (_) => bookingRepository),
        RepositoryProvider<ImageRepository>(create: (_) => imageRepository),
        RepositoryProvider<PaymentRepository>(create: (_) => paymentRepository),
        RepositoryProvider<UserRepository>(create: (_) => userRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => AuthBloc(authRepository),
          ),
          BlocProvider(
            create: (context) => RoomBloc(roomRepository),
          ),
          BlocProvider(
            create: (context) => BookingBloc(bookingRepository),
          ),
          BlocProvider(
            create: (context) => ImageBloc(imageRepository),
          ),
          BlocProvider(
            create: (context) => PaymentBloc(paymentRepository),
          ),
          BlocProvider(
            create: (context) => FavoritesBloc(userRepository: userRepository),
          ),
        ],
        child: MaterialApp(
          title: AppStrings.appName,
          theme: AppTheme.lightTheme,
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
          onGenerateRoute: (settings) {
            switch (settings.name) {
              case '/login':
                return PageTransitions.fadeTransition(const LoginScreen());
              case '/register':
                return PageTransitions.slideUpTransition(const RegisterScreen());
              case '/home':
                return PageTransitions.slideRightTransition(const HomeScreen());
              case '/admin':
              case '/admin/rooms':
              case '/admin/bookings':
              case '/admin/users':
              case '/admin/reports':
                return PageTransitions.fadeTransition(const AdminShell());
              default:
                return null;
            }
          },
          routes: {
            '/login': (_) => const LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/home': (_) => const HomeScreen(),
            '/admin': (_) => const AdminShell(),
          },
        ),
      ),
    );
  }
}
