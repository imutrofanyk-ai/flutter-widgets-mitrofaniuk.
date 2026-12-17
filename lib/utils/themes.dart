import 'package:flutter/material.dart';

/// Єдина дизайн-система: кольори й форма беруться з однієї seed-кольорової схеми.
class AppThemes {
  static const Color seed = Color(0xFF3F51B5);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: brightness),
    );
  }
}
