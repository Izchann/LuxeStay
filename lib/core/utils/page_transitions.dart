import 'package:flutter/material.dart';

/// Custom page transition animations
class PageTransitions {
  /// Fade-in transition
  static PageRoute<T> fadeTransition<T>(
    Widget page, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return _FadePageRoute<T>(
      page: page,
      duration: duration,
    );
  }

  /// Slide-up transition (from bottom)
  static PageRoute<T> slideUpTransition<T>(
    Widget page, {
    Duration duration = const Duration(milliseconds: 350),
  }) {
    return _SlideUpPageRoute<T>(
      page: page,
      duration: duration,
    );
  }

  /// Slide-right transition (from left)
  static PageRoute<T> slideRightTransition<T>(
    Widget page, {
    Duration duration = const Duration(milliseconds: 350),
  }) {
    return _SlideRightPageRoute<T>(
      page: page,
      duration: duration,
    );
  }

  /// Fade + Scale transition (zoom in)
  static PageRoute<T> fadeScaleTransition<T>(
    Widget page, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return _FadeScalePageRoute<T>(
      page: page,
      duration: duration,
    );
  }

  /// Slide-left with fade (for horizontal navigation)
  static PageRoute<T> slideLeftFadeTransition<T>(
    Widget page, {
    Duration duration = const Duration(milliseconds: 350),
  }) {
    return _SlideLeftFadePageRoute<T>(
      page: page,
      duration: duration,
    );
  }
}

/// Fade-in page route
class _FadePageRoute<T> extends PageRoute<T> {
  _FadePageRoute({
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
    return FadeTransition(
      opacity: animation,
      child: child,
    );
  }

  @override
  Duration get transitionDuration => duration;

  @override
  bool get maintainState => true;

  @override
  bool get opaque => false;
}

/// Slide-up from bottom page route
class _SlideUpPageRoute<T> extends PageRoute<T> {
  _SlideUpPageRoute({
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
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 1),
        end: Offset.zero,
      ).animate(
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

/// Slide-right from left page route
class _SlideRightPageRoute<T> extends PageRoute<T> {
  _SlideRightPageRoute({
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
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(-1, 0),
        end: Offset.zero,
      ).animate(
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

/// Fade + Scale (zoom-in) page route
class _FadeScalePageRoute<T> extends PageRoute<T> {
  _FadeScalePageRoute({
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
    return ScaleTransition(
      scale: Tween<double>(begin: 0.85, end: 1).animate(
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

/// Slide-left with fade page route (for sequential navigation)
class _SlideLeftFadePageRoute<T> extends PageRoute<T> {
  _SlideLeftFadePageRoute({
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
    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0.3, 0),
        end: Offset.zero,
      ).animate(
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

/// Helper class for Material-style page transitions
class AdaptivePageTransitionsBuilder extends PageTransitionsBuilder {
  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.3, 0),
          end: Offset.zero,
        ).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    );
  }
}
