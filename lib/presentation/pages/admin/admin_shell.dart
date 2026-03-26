import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_icons.dart';
import 'package:hotel_reservation_app/presentation/bloc/auth_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/booking_bloc.dart';
import 'package:hotel_reservation_app/presentation/widgets/admin_sidebar.dart';
import 'package:hotel_reservation_app/presentation/widgets/admin_top_bar.dart';
import 'package:hotel_reservation_app/presentation/widgets/admin_dashboard_widgets.dart';
import 'package:hotel_reservation_app/presentation/pages/admin/room_management_screen.dart';
import 'package:hotel_reservation_app/presentation/pages/admin/booking_management_screen.dart';
import 'package:hotel_reservation_app/presentation/pages/admin/user_management_screen.dart';
import 'package:hotel_reservation_app/presentation/pages/admin/revenue_reports_screen.dart';

/// Admin Shell - Main container for admin dashboard with sidebar and navigation
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _isSidebarCollapsed = false;
  String _currentRoute = '/admin';
  String _userName = 'Admin User';
  String _userEmail = 'admin@hotelapp.com';

  late final List<AdminNavItem> _navItems = [
    AdminNavItem(
      label: 'Dashboard',
      icon: AppIcons.dashboard,
      route: '/admin',
    ),
    AdminNavItem(
      label: 'Room Management',
      icon: AppIcons.hotel,
      route: '/admin/rooms',
    ),
    AdminNavItem(
      label: 'Bookings',
      icon: AppIcons.calendar,
      route: '/admin/bookings',
    ),
    AdminNavItem(
      label: 'Users',
      icon: AppIcons.user,
      route: '/admin/users',
    ),
    AdminNavItem(
      label: 'Revenue Reports',
      icon: AppIcons.report,
      route: '/admin/reports',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserInfo();
  }

  void _fetchUserInfo() {
    // Get user info from auth bloc
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) {
      setState(() {
        _userName = authState.user.fullName;
        _userEmail = authState.user.email;
      });
    }
  }

  void _handleNavigation(String route) {
    if (_currentRoute == route) return;

    // Keep admin booking data fresh when switching admin routes.
    if (route == '/admin' || route == '/admin/bookings') {
      context.read<BookingBloc>().add(const BookingFetchAllEvent());
    }

    setState(() => _currentRoute = route);
  }

  void _handleLogout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to logout?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            onPressed: () {
              Navigator.of(context).pop();
              context.read<AuthBloc>().add(const AuthLogoutEvent());
            },
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  Widget _getPageForRoute(String route) {
    switch (route) {
      case '/admin':
        return AdminDashboardOverview(onNavigate: _handleNavigation);
      case '/admin/rooms':
        return const RoomManagementScreen();
      case '/admin/bookings':
        return const BookingManagementScreen();
      case '/admin/users':
        return const UserManagementScreen();
      case '/admin/reports':
        return const RevenueReportsScreen();
      default:
        return AdminDashboardOverview(onNavigate: _handleNavigation);
    }
  }

  String _getTitleForRoute(String route) {
    switch (route) {
      case '/admin':
        return 'Admin Dashboard';
      case '/admin/rooms':
        return 'Room Management';
      case '/admin/bookings':
        return 'Booking Management';
      case '/admin/users':
        return 'User Management';
      case '/admin/reports':
        return 'Revenue Reports';
      default:
        return 'Admin Dashboard';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthLoggedOut) {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      },
      child: PopScope(
        canPop: false,
        child: Scaffold(
          appBar: AdminTopBar(
            title: _getTitleForRoute(_currentRoute),
            userName: _userName,
            onLogout: _handleLogout,
            showMenuButton: MediaQuery.of(context).size.width < 600,
            onMenuToggle: () {
              if (MediaQuery.of(context).size.width < 600) {
                Scaffold.of(context).openDrawer();
              }
            },
          ),
          drawer: MediaQuery.of(context).size.width < 600
              ? Drawer(
                  child: AdminSidebar(
                    items: _navItems,
                    currentRoute: _currentRoute,
                    onItemTap: _handleNavigation,
                    isCollapsed: false,
                    onCollapseToggle: () {},
                    userName: _userName,
                    userEmail: _userEmail,
                    onLogout: _handleLogout,
                  ),
                )
              : null,
          body: Row(
            children: [
              // Desktop Sidebar
              if (MediaQuery.of(context).size.width >= 600)
                AdminSidebar(
                  items: _navItems,
                  currentRoute: _currentRoute,
                  onItemTap: _handleNavigation,
                  isCollapsed: _isSidebarCollapsed,
                  onCollapseToggle: () {
                    setState(() => _isSidebarCollapsed = !_isSidebarCollapsed);
                  },
                  userName: _userName,
                  userEmail: _userEmail,
                  onLogout: _handleLogout,
                ),
              // Main Content Area
              Expanded(
                child: Container(
                  color: AppColors.background,
                  child: _buildContentArea(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentArea() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: _getPageForRoute(_currentRoute),
    );
  }
}
