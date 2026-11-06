import 'package:flutter/material.dart';

class FoodXShadows {
  static const List<BoxShadow> soft = [
    BoxShadow(
      color: Color(0x0A000000), // Reduced opacity for lighter, high-end feel
      blurRadius: 16,
      offset: Offset(0, 6),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> elite = [
    BoxShadow(
      color: Color(
        0x66000000,
      ), // Stronger opacity but very tight for dark theme
      blurRadius: 20,
      offset: Offset(0, 8),
      spreadRadius: -4,
    ),
  ];

  static const List<BoxShadow> medium = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 24,
      offset: Offset(0, 8),
      spreadRadius: 2,
    ),
  ];

  static const List<BoxShadow> floating = [
    BoxShadow(
      color: Color(0x29000000),
      blurRadius: 32,
      offset: Offset(0, 16),
      spreadRadius: 4,
    ),
  ];

  static const List<BoxShadow> none = [];
}
