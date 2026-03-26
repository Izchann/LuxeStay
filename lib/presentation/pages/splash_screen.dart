import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/auth_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/room_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _navigationHandled = false;

  @override
  void initState() {
    super.initState();
    _navigateAfterDelay();
  }

  void _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 2));
    
    if (!mounted || _navigationHandled) return;

    // Check if user is authenticated
    context.read<AuthBloc>().add(const AuthGetCurrentUserEvent());
    
    // Pre-load rooms
    context.read<RoomBloc>().add(const RoomFetchAllEvent());
    
    // Add a safety timeout to prevent infinite loading
    Future.delayed(const Duration(seconds: 8), () {
      if (mounted && !_navigationHandled) {
        // If we haven't navigated after 10 seconds total, force to login
        _navigationHandled = true;
        Navigator.of(context).pushReplacementNamed('/login');
      }
    });
  }

  void _handleNavigation(AuthState state) {
    if (_navigationHandled) return;
    
    if (state is AuthSuccess) {
      _navigationHandled = true;
      // Route based on user role
      if (state.user.role == 'admin') {
        Navigator.of(context).pushReplacementNamed('/admin');
      } else {
        Navigator.of(context).pushReplacementNamed('/home');
      }
    } else if (state is AuthLoggedOut || state is AuthFailure) {
      _navigationHandled = true;
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) {
          // Only listen if we haven't handled navigation yet
          return !_navigationHandled;
        },
        listener: (context, state) {
          _handleNavigation(state);
        },
        child: PopScope(
          canPop: false,
          onPopInvoked: (didPop) {
            // Prevent back navigation from splash screen
            return;
          },
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.blue[700],
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Text(
                      'HM',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Hotel Management',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 8),
                const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
