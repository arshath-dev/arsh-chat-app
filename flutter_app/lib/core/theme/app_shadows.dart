import 'package:flutter/material.dart';

class AppShadows {
  static const List<BoxShadow> light = [
    BoxShadow(
      color: Color(0x1A000000), // 10% black
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];

  static const List<BoxShadow> medium = [
    BoxShadow(
      color: Color(0x26000000), // 15% black
      blurRadius: 16,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> dark = [
    BoxShadow(
      color: Color(0x80000000), // 50% black
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}
