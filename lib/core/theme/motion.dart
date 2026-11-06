import 'package:flutter/material.dart';

class FoodXMotion {
  // Durations (Phase 12 specifications)
  /// 120–180ms - For button press, icon changes, heart toggle, quantity changes
  static const Duration micro = Duration(milliseconds: 150);

  /// 180–280ms - For cards, sheets, navigation, expanding content
  static const Duration standard = Duration(milliseconds: 250);

  /// 280–450ms - For major transitions, checkout success, onboarding
  static const Duration expressive = Duration(milliseconds: 350);

  /// 450–800ms - For cinematic transitions
  static const Duration cinematic = Duration(milliseconds: 600);

  // Fallback for older references
  static const Duration fast = micro;
  static const Duration normal = standard;
  static const Duration medium = standard;
  static const Duration emphasis = expressive;
  static const Duration slow = cinematic;
  static const Duration long = cinematic;

  // Easings
  /// Preferred for entering (brings elements onto the screen quickly, then slows down)
  static const Curve easeOut = Curves.easeOutCubic;

  /// Preferred for exiting (starts slowly, accelerates off screen)
  static const Curve easeIn = Curves.easeInCubic;

  /// Preferred for transformations
  static const Curve easeInOut = Curves.easeInOutCubic;

  /// Physical spring (responsive, not overly bouncy)
  static const Curve spring = SpringCurve();
  static const Curve springSubtle = SpringCurveSubtle();

  /// Check if animations should be disabled based on system settings
  static bool shouldReduceMotion(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }
}

/// A custom curve that simulates a responsive, non-bouncy physical spring.
class SpringCurve extends Curve {
  const SpringCurve();

  @override
  double transformInternal(double t) {
    // using a fast out, slow in approach that feels physical
    return Curves.fastOutSlowIn.transform(t);
  }
}

class SpringCurveSubtle extends Curve {
  const SpringCurveSubtle();

  @override
  double transformInternal(double t) {
    return Curves.easeOutCubic.transform(t); // Very subtle, physical feeling
  }
}
