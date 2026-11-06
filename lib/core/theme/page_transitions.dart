import 'package:flutter/material.dart';

import 'motion.dart';

class FoodXPageTransitions {
  static const PageTransitionsTheme theme = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: _FoodXPageTransitionBuilder(),
      TargetPlatform.iOS: _FoodXPageTransitionBuilder(),
    },
  );
}

class _FoodXPageTransitionBuilder extends PageTransitionsBuilder {
  const _FoodXPageTransitionBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    // If it's the root route or we prefer no animation, just return child.
    // For standard transitions, use a fade and upward slide.

    return FadeTransition(
      opacity: animation.drive(
        Tween<double>(
          begin: 0.0,
          end: 1.0,
        ).chain(CurveTween(curve: FoodXMotion.easeOut)),
      ),
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(
            begin: const Offset(0.0, 0.05), // Starts slightly lower
            end: Offset.zero,
          ).chain(CurveTween(curve: FoodXMotion.easeOut)),
        ),
        child: child,
      ),
    );
  }
}

class FoodXPageRoute<T> extends PageRouteBuilder<T> {
  final Widget page;

  FoodXPageRoute({required this.page})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: FoodXMotion.standard,
        reverseTransitionDuration: FoodXMotion.standard,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation.drive(
              Tween<double>(
                begin: 0.0,
                end: 1.0,
              ).chain(CurveTween(curve: FoodXMotion.easeOut)),
            ),
            child: SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(0.0, 0.05), // Starts slightly lower
                  end: Offset.zero,
                ).chain(CurveTween(curve: FoodXMotion.easeOut)),
              ),
              child: child,
            ),
          );
        },
      );
}
