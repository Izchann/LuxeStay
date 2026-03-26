# 🎨 Professional Design System - Implementation Guide

This guide shows how to use the new professional design system throughout your hotel app while maintaining all existing functionality.

## 📋 Table of Contents
1. [Quick Start](#quick-start)
2. [Color Usage Examples](#color-usage-examples)
3. [Typography Examples](#typography-examples)
4. [Component Examples](#component-examples)
5. [Layout Patterns](#layout-patterns)
6. [Migration Checklist](#migration-checklist)

---

## 🚀 Quick Start

### 1. Import the Design System
```dart
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_theme.dart';
import 'package:hotel_reservation_app/core/widgets/professional_widgets.dart';
```

### 2. Use in Your Widgets
```dart
class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('My Hotel App', style: Theme.of(context).textTheme.headlineSmall),
        elevation: 2,
      ),
      body: ListView(
        children: [
          // Your content using the design system
        ],
      ),
    );
  }
}
```

---

## 🎨 Color Usage Examples

### Primary Actions (Trust & Authority)
```dart
// Primary Button
ElevatedButton(
  onPressed: () {},
  // Uses AppColors.primary automatically via theme
  child: Text('Book Now'),
)

// Primary Container
Container(
  color: AppColors.primary,
  child: Text('Premium Feature', style: TextStyle(color: Colors.white)),
)

// Primary with Transparency
Container(
  color: AppColors.primary.withValues(alpha: 0.1),
  child: Text('Subtle Background'),
)
```

### Secondary Accents (Luxury & Hospitality)
```dart
// Gold Accent for Premium Features
Container(
  decoration: BoxDecoration(
    border: Border(
      left: BorderSide(color: AppColors.secondary, width: 4),
    ),
  ),
  child: Text('Premium Booking'),
)

// Gold Badge
Container(
  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
  decoration: BoxDecoration(
    color: AppColors.secondary,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Text('VIP', style: TextStyle(color: Colors.white)),
)
```

### Tertiary Colors (Wellness)
```dart
// Success Checkmark with Sage Green
Container(
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: AppColors.tertiary,
  ),
  child: Icon(Icons.check, color: Colors.white),
)

// Green Background for Positive Confirmation
Container(
  color: AppColors.tertiary.withValues(alpha: 0.1),
  child: Text('✓ Booking Confirmed'),
  padding: EdgeInsets.all(16),
)
```

### Semantic Colors
```dart
// Success Message
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Booking successful!'),
    backgroundColor: AppColors.success,
  ),
)

// Error Message
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: Text('Error: Please try again'),
    backgroundColor: AppColors.error,
  ),
)

// Warning State
Container(
  color: AppColors.warning.withValues(alpha: 0.1),
  border: Border.all(color: AppColors.warning),
  child: Text('This booking is almost full'),
)
```

---

## 🔤 Typography Examples

### Headlines & Titles
```dart
// Page Title
Text(
  'Luxury Hotels',
  style: Theme.of(context).textTheme.displayMedium,
)

// Section Header
Text(
  'Featured Bookings',
  style: Theme.of(context).textTheme.headlineSmall,
)

// Subsection
Text(
  'Available Rooms',
  style: Theme.of(context).textTheme.headlineMedium,
)
```

### Body Text
```dart
// Description
Text(
  'Browse our collection of premium hotels and luxury accommodations.',
  style: Theme.of(context).textTheme.bodyLarge,
)

// Meta Information
Text(
  'Updated 2 hours ago',
  style: Theme.of(context).textTheme.bodySmall,
)
```

### Labels & Actions
```dart
// Button Text
TextButton(
  onPressed: () {},
  child: Text(
    'Learn More',
    style: Theme.of(context).textTheme.labelLarge,
  ),
)

// Card Label
Text(
  'PREMIUM FEATURE',
  style: Theme.of(context).textTheme.titleSmall,
)
```

---

## 🎯 Component Examples

### 1. Professional Card with Content
```dart
ProfessionalCard(
  onTap: () => Navigator.push(context, ...),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        child: Image.network(
          'hotel_image_url',
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
        ),
      ),
      SizedBox(height: AppTheme.spacing16),
      Text(
        'Grand Luxury Hotel',
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      SizedBox(height: AppTheme.spacing8),
      Row(
        children: [
          Icon(Icons.star, color: AppColors.secondary, size: 18),
          SizedBox(width: AppTheme.spacing4),
          Text(
            '4.8 (512 reviews)',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ],
  ),
)
```

### 2. Premium Booking Button
```dart
PremiumButton(
  label: 'Book Now',
  onPressed: () => Navigator.push(context, ...),
  isPrimary: true,
  isFullWidth: true,
  icon: Icons.check_circle,
)
```

### 3. Professional Text Input
```dart
ProfessionalTextField(
  label: 'Email Address',
  hint: 'Enter your email',
  prefixIcon: Icons.email,
  keyboardType: TextInputType.emailAddress,
  validator: (value) {
    if (value?.isEmpty ?? true) return 'Email is required';
    if (!value!.contains('@')) return 'Invalid email';
    return null;
  },
)
```

### 4. Luxury Section Header
```dart
LuxurySectionHeader(
  title: 'Your Bookings',
  subtitle: '3 active bookings',
  showViewAll: true,
  onViewAll: () => Navigator.push(context, ...),
)
```

### 5. Empty State
```dart
EmptyStateWidget(
  icon: Icons.hotel,
  title: 'No Bookings Yet',
  subtitle: 'Start exploring luxury hotels and make your first booking today',
  actionButtonLabel: 'Explore Hotels',
  actionButtonOnPressed: () => Navigator.push(context, ...),
)
```

---

## 📐 Layout Patterns

### Premium Card Grid
```dart
GridView.builder(
  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 2,
    childAspectRatio: 0.9,
    mainAxisSpacing: AppTheme.spacing16,
    crossAxisSpacing: AppTheme.spacing16,
  ),
  itemBuilder: (context, index) {
    return ProfessionalCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card content
        ],
      ),
    );
  },
)
```

### Professional List Item
```dart
ListTile(
  contentPadding: EdgeInsets.symmetric(
    horizontal: AppTheme.spacing16,
    vertical: AppTheme.spacing12,
  ),
  leading: CircleAvatar(
    backgroundColor: AppColors.secondary,
    child: Icon(Icons.hotel, color: Colors.white),
  ),
  title: Text(
    'Hotel Name',
    style: Theme.of(context).textTheme.titleMedium,
  ),
  subtitle: Text(
    'City - \$99/night',
    style: Theme.of(context).textTheme.bodySmall,
  ),
  trailing: Icon(Icons.arrow_forward, color: AppColors.primary),
  onTap: () {},
)
```

### Feature Highlight Section
```dart
Container(
  padding: EdgeInsets.all(AppTheme.spacing24),
  decoration: BoxDecoration(
    gradient: AppColors.luxuryGradient,
    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
    boxShadow: AppTheme.shadowLarge,
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Limited Time Offer',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: Colors.white,
        ),
      ),
      SizedBox(height: AppTheme.spacing8),
      Text(
        'Get 30% off your next booking',
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
          color: Colors.white.withValues(alpha: 0.9),
        ),
      ),
      SizedBox(height: AppTheme.spacing16),
      PremiumButton(
        label: 'Claim Offer',
        onPressed: () {},
        isPrimary: false,
      ),
    ],
  ),
)
```

---

## ✅ Migration Checklist

When updating existing screens, follow this checklist:

### Step 1: Import Design System
- [ ] Import `AppColors` and `AppTheme`
- [ ] Import `ProfessionalCard` and other professional widgets

### Step 2: Update Colors
- [ ] Replace hardcoded colors with `AppColors.*`
- [ ] Update primary color to `AppColors.primary`
- [ ] Update secondary colors to `AppColors.secondary`
- [ ] Update backgrounds to `AppColors.background`
- [ ] Update text colors to `AppColors.text*`

### Step 3: Update Typography
- [ ] Replace text styles with theme text styles
- [ ] Use `Theme.of(context).textTheme.*`
- [ ] Ensure proper font weights and sizes

### Step 4: Add Spacing
- [ ] Replace magic numbers with `AppTheme.spacing*`
- [ ] Use consistent 8px multiples
- [ ] Update padding and margins

### Step 5: Add Elevation & Shadows
- [ ] Add subtle shadows to cards using `AppTheme.shadowMedium`
- [ ] Update card elevation to 2-4 based on usage

### Step 6: Test & Validate
- [ ] [ ] Verify all text is readable (4.5:1 contrast minimum)
- [ ] [ ] Test on multiple screen sizes (375px, 768px, 1024px)
- [ ] [ ] Verify touch targets are at least 48x48dp
- [ ] [ ] Test all interactive elements work correctly
- [ ] [ ] Check animations are smooth (no jank)

### Step 7: Functionality Check
- [ ] [ ] All bookings still work
- [ ] [ ] All navigation still works
- [ ] [ ] All API calls still work
- [ ] [ ] All notifications still display
- [ ] [ ] Admin dashboard still functions

---

## 🎬 Animation Examples

### Smooth Page Transition
```dart
Navigator.of(context).push(
  PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) {
      return YourScreen();
    },
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.3),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: child,
        ),
      );
    },
    transitionDuration: AppTheme.durationNormal,
  ),
)
```

### Animated Container Scale
```dart
AnimatedContainer(
  duration: AppTheme.durationNormal,
  curve: AppTheme.curveSmooth,
  transform: Matrix4.identity()..scale(_isHovered ? 1.05 : 1.0),
  child: YourChild(),
)
```

---

## 🚀 Performance Tips

1. **Use const constructors** for theme constants
2. **Memoize styles** to avoid rebuilds
3. **Use SingleChildScrollView** with proper constraints
4. **Lazy load images** in large lists
5. **Avoid shadow on every frame** - use static shadows
6. **Profile with DevTools** for bottlenecks

---

## 🔗 Next Steps

1. **Start with one screen** - Apply design system to home screen
2. **Update core widgets** - Cards, buttons, inputs
3. **Migrate screens gradually** - One at a time
4. **Test thoroughly** - Ensure all functionality works
5. **Gather feedback** - Validate with team

---

**Status**: ✅ Design System is production-ready
**Last Updated**: 2026
**Questions?** Refer to `DESIGN_SYSTEM.md` for detailed specifications
