import 'package:material_ui/material_ui.dart';

/// Helper transisi halaman yang halus dan elegan (Fade + Slide ringan)
/// menggantikan perpindahan layar bawaan yang terasa kaku.
class AppRoutes {
  static Route<T> fadeSlide<T>(Widget page, {int durationMs = 320}) {
    return PageRouteBuilder<T>(
      transitionDuration: Duration(milliseconds: durationMs),
      reverseTransitionDuration: Duration(milliseconds: durationMs),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );

        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  /// Transisi fade murni untuk perpindahan tab Masuk <-> Daftar atau Splash.
  static Route<T> fade<T>(Widget page, {int durationMs = 350}) {
    return PageRouteBuilder<T>(
      transitionDuration: Duration(milliseconds: durationMs),
      reverseTransitionDuration: Duration(milliseconds: durationMs),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          ),
          child: child,
        );
      },
    );
  }
}
