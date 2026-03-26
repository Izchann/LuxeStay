# 🎨 Quick Design System Reference Card

**Keep this handy while developing!**

---

## 🎯 One-Liner Imports

```dart
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_theme.dart';
import 'package:hotel_reservation_app/core/widgets/professional_widgets.dart';
```

---

## 🌈 Color Cheat Sheet

| Color | Hex Code | Usage |
|-------|----------|-------|
| **Primary** | `#1A3A52` | Main actions, headers, UI focus |
| **Secondary** | `#D4A574` | Luxury accents, highlights |
| **Tertiary** | `#6B9E7F` | Success states, wellness |
| **Error** | `#E53935` | Errors, destructive actions |
| **Success** | `#4CAF50` | Confirmations, positive feedback |
| **Warning** | `#F57C00` | Warnings, alerts |
| **Info** | `#2196F3` | Informational messages |
| **Background** | `#FAF8F3` | Page backgrounds |
| **Surface** | `#FFFFFF` | Cards, surfaces |
| **Text Primary** | `#1F1F1F` | Body text |
| **Text Secondary** | `#6F6F6F` | Secondary text |
| **Divider** | `#E0E0E0` | Lines, borders |

---

## 📏 Spacing Tokens

```dart
AppTheme.spacing8   // Micro spacing
AppTheme.spacing16  // Standard padding (default)
AppTheme.spacing24  // Section spacing
AppTheme.spacing32  // Large spacing
AppTheme.spacing48  // Extra large spacing
```

---

## 🔲 Border Radius

```dart
AppTheme.radiusMedium   // 12px (buttons, cards)
AppTheme.radiusLarge    // 16px (large cards)
```

---

## 📝 Typography Quick Use

```dart
// Headlines
Theme.of(context).textTheme.displayMedium    // 45px bold - Page titles
Theme.of(context).textTheme.headlineSmall    // 24px bold - Section titles
Theme.of(context).textTheme.headlineMedium   // 28px bold - Subsections

// Body
Theme.of(context).textTheme.bodyLarge        // 16px - Main text
Theme.of(context).textTheme.bodyMedium       // 14px - Description
Theme.of(context).textTheme.bodySmall        // 12px - Helper text

// Labels
Theme.of(context).textTheme.labelLarge       // 14px bold - Buttons
```

---

## 🎨 Component Usage

### Professional Card (Clickable)
```dart
ProfessionalCard(
  onTap: () {},
  child: YourContent(),
)
```

### Premium Button
```dart
PremiumButton(
  label: 'Book Now',
  onPressed: () {},
  isPrimary: true,
  isFullWidth: true,
)
```

### Professional Input
```dart
ProfessionalTextField(
  label: 'Email',
  prefixIcon: Icons.email,
  keyboardType: TextInputType.emailAddress,
)
```

### Luxury Section Header
```dart
LuxurySectionHeader(
  title: 'Featured Hotels',
  showViewAll: true,
  onViewAll: () {},
)
```

---

## 🎬 Animation Durations

```dart
Duration.milliseconds(150)  // Quick interactions
Duration.milliseconds(300)  // Standard transitions
Duration.milliseconds(500)  // Slow animations
```

---

## ✨ Shadow Presets

```dart
boxShadow: AppTheme.shadowSmall    // Subtle elevation
boxShadow: AppTheme.shadowMedium   // Standard cards
boxShadow: AppTheme.shadowLarge    // Floating buttons
```

---

## 🎯 Accessibility Checklist

- ✅ Use `AppColors.*` instead of hardcoded colors
- ✅ Use theme text styles instead of custom TextStyle
- ✅ Use `AppTheme.spacing*` for all padding/margins
- ✅ Ensure text contrast ≥ 4.5:1
- ✅ Minimum touch target 48x48dp
- ✅ Use semantic widgets (Button, TextField, etc.)
- ✅ Test with screen readers
- ✅ Verify keyboard navigation

---

## 🚀 Common Patterns

### Card with Hover Effect
```dart
ProfessionalCard(
  onTap: () => Navigator.push(context, ...),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Image.network(url),
      SizedBox(height: AppTheme.spacing16),
      Text('Title', style: Theme.of(context).textTheme.headlineSmall),
    ],
  ),
)
```

### Form Input
```dart
ProfessionalTextField(
  label: 'Full Name',
  prefixIcon: Icons.person,
  validator: (value) => value?.isEmpty ?? true ? 'Required' : null,
)
```

### Empty State
```dart
EmptyStateWidget(
  icon: Icons.inbox,
  title: 'No Bookings',
  subtitle: 'Start exploring hotels',
  actionButtonLabel: 'Explore',
  actionButtonOnPressed: () {},
)
```

### Feature Highlight
```dart
Container(
  padding: EdgeInsets.all(AppTheme.spacing24),
  decoration: BoxDecoration(
    gradient: AppColors.luxuryGradient,
    borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
  ),
  child: Column(
    children: [
      Text('Special Offer', style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white)),
      PremiumButton(label: 'Claim', onPressed: () {}),
    ],
  ),
)
```

---

## 🔗 Documentation

| Document | Purpose |
|----------|---------|
| `DESIGN_SYSTEM.md` | Complete specifications and guidelines |
| `IMPLEMENTATION_GUIDE_DESIGN.md` | Code examples and patterns |
| `VERIFICATION_REPORT.md` | Validation results and testing |

---

## ⚠️ Don't Do This

❌ `Color(0xFF2196F3)` → Use `AppColors.info`  
❌ `FontSize: 20` → Use theme text styles  
❌ `padding: EdgeInsets.all(20)` → Use `AppTheme.spacing20`  
❌ `BorderRadius.circular(15)` → Use `AppTheme.radiusMedium`  
❌ `elevation: 8` → Use `AppTheme.shadowLarge`  

---

## ✅ The Right Way

✅ `AppColors.primary`  
✅ `Theme.of(context).textTheme.bodyLarge`  
✅ `EdgeInsets.all(AppTheme.spacing16)`  
✅ `BorderRadius.circular(AppTheme.radiusLarge)`  
✅ `boxShadow: AppTheme.shadowMedium`  

---

## 🎓 Pro Tips

1. **Hover Effects**: Use scale animation (0.95) for interactive elements
2. **Accessibility**: Always provide focus states for keyboard users
3. **Performance**: Use const constructors throughout
4. **Consistency**: Never hardcode values - always use tokens
5. **Testing**: Test on actual devices, not just emulators
6. **Responsiveness**: Check 375px, 768px, 1024px breakpoints

---

## 🚨 If Something Breaks

1. Check imports are correct
2. Verify you're using theme text styles, not custom TextStyle
3. Ensure colors use AppColors constants
4. Check spacing uses AppTheme constants
5. Make sure border radius uses AppTheme values
6. Run `flutter analyze` for errors

---

**Version**: 1.0.0  
**Last Updated**: 2026  
**Questions?** Refer to full documentation files
