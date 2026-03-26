# Advanced Customization Guide

## Custom Transition Builders

### Create a Rotation Transition

```dart
// In page_transitions.dart

/// Rotate transition (custom example)
static PageRoute<T> rotationTransition<T>(
  Widget page, {
  Duration duration = const Duration(milliseconds: 400),
}) {
  return _RotationPageRoute<T>(
    page: page,
    duration: duration,
  );
}

class _RotationPageRoute<T> extends PageRoute<T> {
  _RotationPageRoute({
    required this.page,
    required this.duration,
  });

  final Widget page;
  final Duration duration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return page;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return RotationTransition(
      turns: Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      ),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  @override
  Duration get transitionDuration => duration;

  @override
  bool get maintainState => true;

  @override
  bool get opaque => false;
}
```

### Create a Shutter Transition

```dart
/// Shutter transition (vertical blind effect)
static PageRoute<T> shutterTransition<T>(
  Widget page, {
  Duration duration = const Duration(milliseconds: 400),
}) {
  return _ShutterPageRoute<T>(
    page: page,
    duration: duration,
  );
}

class _ShutterPageRoute<T> extends PageRoute<T> {
  _ShutterPageRoute({
    required this.page,
    required this.duration,
  });

  final Widget page;
  final Duration duration;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return page;
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
    );

    return ClipPath(
      clipper: _ShutterClipper(curvedAnimation.value),
      child: FadeTransition(
        opacity: animation,
        child: child,
      ),
    );
  }

  @override
  Duration get transitionDuration => duration;

  @override
  bool get maintainState => true;

  @override
  bool get opaque => false;
}

class _ShutterClipper extends CustomClipper<Path> {
  final double progress;

  _ShutterClipper(this.progress);

  @override
  Path getClip(Size size) {
    final path = Path();
    final shutterWidth = size.width / 4;
    final offset = shutterWidth * progress;

    for (int i = 0; i < 4; i++) {
      final x = i * shutterWidth + offset;
      path.addRect(Rect.fromLTWH(x, 0, shutterWidth / 2, size.height));
    }

    return path;
  }

  @override
  bool shouldReclip(covariant _ShutterClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}
```

## Sidebar Customization

### Change Sidebar Colors

```dart
// In admin_sidebar.dart _buildNavItem()

Widget _buildNavItem(
  AdminNavItem item,
  bool isActive,
  bool isCollapsed,
) {
  return Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      color: isActive 
          ? Color(0xFFFFD700).withOpacity(0.1)  // Gold instead of blue
          : Colors.transparent,
    ),
    // ... rest of implementation
  );
}
```

### Customize Sidebar Width

```dart
// In admin_sidebar.dart _buildDesktopSidebar()

AnimatedContainer(
  duration: const Duration(milliseconds: 300),
  curve: Curves.easeInOut,
  width: isCollapsed ? 70 : 280,  // Adjust from 80/260
  // ... rest of implementation
)
```

### Add Sidebar Sections

```dart
// Custom sidebar structure with sections
class AdminSidebarWithSections extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text('Admin'),
        ),
        Divider(),
        
        // Main Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('MAIN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ),
        // Main items...

        Divider(),

        // Users Section
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('USERS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
          ),
        ),
        // User items...

        Spacer(),
        Divider(),

        // Logout
      ],
    );
  }
}
```

## Admin Page Customization

### Add a Custom Admin Page with Animations

```dart
import 'package:flutter/material.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/utils/responsive_layout.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ScaleTransition(
        scale: _scaleAnimation,
        child: SingleChildScrollView(
          padding: EdgeInsets.all(
            ResponsiveBreakpoints.getHorizontalPadding(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Your content
            ],
          ),
        ),
      ),
    );
  }
}
```

### Add Badges to Navigation Items

```dart
// In admin_shell.dart _navItems

AdminNavItem(
  label: 'Bookings',
  icon: Icons.calendar_today,
  route: '/admin/bookings',
  badge: '5',  // Shows red badge with count
),
```

## Advanced Responsive Design

### Create Device-Specific Layouts

```dart
class DeviceSpecificLayout extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    if (screenWidth >= 1600) {
      return _buildLargeDesktopLayout(context);
    } else if (screenWidth >= 1024) {
      return _buildDesktopLayout(context);
    } else if (screenWidth >= 600) {
      return _buildTabletLayout(context);
    } else {
      return _buildMobileLayout(context);
    }
  }

  Widget _buildLargeDesktopLayout(BuildContext context) {
    // 4-column layout for large screens
    return GridView.count(
      crossAxisCount: 4,
      children: [...],
    );
  }

  Widget _buildDesktopLayout(BuildContext context) {
    // 3-column layout
    return GridView.count(
      crossAxisCount: 3,
      children: [...],
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    // 2-column layout
    return GridView.count(
      crossAxisCount: 2,
      children: [...],
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    // 1-column layout
    return ListView(
      children: [...],
    );
  }
}
```

### Responsive Font Sizes

```dart
class ResponsiveFonts {
  static double getHeadlineSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) return 32;
    if (width >= 600) return 28;
    return 24;
  }

  static double getBodySize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) return 16;
    if (width >= 600) return 15;
    return 14;
  }

  static double getIconSize(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1024) return 32;
    if (width >= 600) return 28;
    return 24;
  }
}

// Usage
Text(
  'Dashboard',
  style: TextStyle(
    fontSize: ResponsiveFonts.getHeadlineSize(context),
  ),
)
```

## Advanced State Management

### Add Global Admin State

```dart
import 'package:flutter/material.dart';

class AdminState with ChangeNotifier {
  bool _isSidebarCollapsed = false;
  String _currentRoute = '/admin';

  bool get isSidebarCollapsed => _isSidebarCollapsed;
  String get currentRoute => _currentRoute;

  void toggleSidebar() {
    _isSidebarCollapsed = !_isSidebarCollapsed;
    notifyListeners();
  }

  void setRoute(String route) {
    _currentRoute = route;
    notifyListeners();
  }
}

// In main.dart or app setup
ChangeNotifierProvider(
  create: (_) => AdminState(),
  child: MaterialApp(...),
)

// In admin_shell.dart
class _AdminShellState extends State<AdminShell> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AdminState>(
      builder: (context, adminState, _) {
        return Scaffold(
          // Use adminState properties
        );
      },
    );
  }
}
```

## Performance Optimization

### Lazy Load Navigation Items

```dart
class LazyAdminNavigation extends StatefulWidget {
  @override
  State<LazyAdminNavigation> createState() => _LazyAdminNavigationState();
}

class _LazyAdminNavigationState extends State<LazyAdminNavigation> {
  final Map<String, Widget?> _pageCache = {};

  Widget _getPage(String route) {
    if (_pageCache[route] != null) {
      return _pageCache[route]!;
    }

    switch (route) {
      case '/admin/rooms':
        _pageCache[route] = const RoomManagementScreen();
        break;
      // ... other routes
    }

    return _pageCache[route]!;
  }

  @override
  Widget build(BuildContext context) {
    // Use _getPage() for lazy loading
    return Container();
  }
}
```

### Optimize Animation Performance

```dart
// Use `shouldRasterize` for complex animations
RotationTransition(
  turns: animation,
  child: Transform(
    alignment: Alignment.center,
    transform: Matrix4.identity()..setEntry(3, 2, 0.001),
    child: Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: _renderComplexWidget(),
    ),
  ),
)
```

## Theme Customization

### Create Dark Theme for Admin

```dart
class AdminThemes {
  static ThemeData lightTheme() {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: Color(0xFF2E7DFF),
      // Customize light theme
    );
  }

  static ThemeData darkTheme() {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: Color(0xFF5BA3FF),
      scaffoldBackgroundColor: Color(0xFF1a1a1a),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: Color(0xFF252525),
      ),
      // Customize dark theme
    );
  }
}

// Use in main.dart
MaterialApp(
  theme: AdminThemes.lightTheme(),
  darkTheme: AdminThemes.darkTheme(),
  themeMode: ThemeMode.system,
)
```

## Advanced Navigation

### Add Navigation History

```dart
class NavigationHistory {
  final List<String> _history = ['/admin'];
  int _currentIndex = 0;

  void push(String route) {
    // Remove forward history when new route is pushed
    _history.removeRange(_currentIndex + 1, _history.length);
    _history.add(route);
    _currentIndex = _history.length - 1;
  }

  String? canGoBack() {
    if (_currentIndex > 0) {
      _currentIndex--;
      return _history[_currentIndex];
    }
    return null;
  }

  String? canGoForward() {
    if (_currentIndex < _history.length - 1) {
      _currentIndex++;
      return _history[_currentIndex];
    }
    return null;
  }

  String get current => _history[_currentIndex];
}
```

## Testing Advanced Features

### Test Custom Transitions

```dart
testWidgets('Rotation transition rotates page', (WidgetTester tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ElevatedButton(
          onPressed: () {
            Navigator.push(
              tester.element(find.byType(Scaffold)).context,
              PageTransitions.rotationTransition(const TestPage()),
            );
          },
          child: const Text('Open'),
        ),
      ),
    ),
  );

  await tester.tap(find.byType(ElevatedButton));
  await tester.pumpAndSettle();

  expect(find.byType(TestPage), findsOneWidget);
});
```

## Adding Analytics

### Track Admin Navigation

```dart
class AdminAnalytics {
  static void trackPageView(String routeName) {
    // Log to analytics service
    print('Viewed: $routeName');
    // analytics.logEvent(name: 'admin_page_view', parameters: {'page': routeName});
  }

  static void trackActionEvent(String actionName) {
    // Log action
    print('Action: $actionName');
    // analytics.logEvent(name: 'admin_action', parameters: {'action': actionName});
  }
}

// In admin_shell.dart
void _handleNavigation(String route) {
  AdminAnalytics.trackPageView(route);
  // ... rest of navigation
}
```

## Conclusion

These customization examples show how to extend and enhance the admin dashboard system while maintaining the clean architecture and performance optimizations. Feel free to adapt these patterns to your specific needs.
