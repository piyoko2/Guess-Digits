import 'package:flutter/material.dart';

class AppTheme {
  // Colors — format is 0xAARRGGBB (AA = opacity, FF = fully opaque)
  static const Color background = Color(0xFF1E1E2E);
  static const Color tileTrue = Color(0xFF4CAF50);
  static const Color tileFalse = Color(0xFFFF5252);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B0B0);
  static const Color accent = Color(0xFF6200EE);

  // Text sizes
  static const double titleSize = 28;
  static const double bodySize = 18;
  static const double smallSize = 14;

  // Text styles (combine color + size)
  static const TextStyle title = TextStyle(fontSize: titleSize, color: textPrimary);
  static const TextStyle body = TextStyle(fontSize: bodySize, color: textPrimary);
  static const TextStyle small = TextStyle(fontSize: smallSize, color: textSecondary);
}   
