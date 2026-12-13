import 'package:flutter/material.dart';

/// Central design tokens for the entire app.
abstract final class AppTheme {
  // Backgrounds
  static const Color bg      = Color(0xFF09081E);
  static const Color surf    = Color(0xFF131130);
  static const Color surfHi  = Color(0xFF1E1B50);
  static const Color border  = Color(0xFF3A377E);

  // Semantic
  static const Color gold    = Color(0xFFFFD700);
  static const Color heart   = Color(0xFFFF4F7B);
  static const Color success = Color(0xFF34D399);

  // Text
  static const Color txtPrimary   = Color(0xFFFFFFFF);
  static const Color txtSecondary = Color(0xFFABA9D8);

  // Tile palette — cycle through for letter tiles
  static const List<Color> tiles = [
    Color(0xFFFF6B6B), Color(0xFF4ECDC4), Color(0xFFFFE66D),
    Color(0xFFA78BFA), Color(0xFF34D399), Color(0xFFFF9A5C),
    Color(0xFF60A5FA), Color(0xFFF472B6), Color(0xFF6EE7B7),
    Color(0xFFFBBF24),
  ];

  // Background gradient
  static const LinearGradient bgGradient = LinearGradient(
    begin: Alignment.topCenter,
    end:   Alignment.bottomCenter,
    colors: [Color(0xFF09081E), Color(0xFF120F40), Color(0xFF09081E)],
  );

  // Glass card decorator
  static BoxDecoration glass({Color? borderColor, double radius = 18}) =>
      BoxDecoration(
        color:        surf,
        borderRadius: BorderRadius.circular(radius),
        border:       Border.all(
          color: borderColor ?? border.withValues(alpha: 0.45),
        ),
        boxShadow: [
          BoxShadow(
            color:      Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset:     const Offset(0, 6),
          ),
        ],
      );

  static ThemeData materialTheme() => ThemeData(
        useMaterial3:            true,
        scaffoldBackgroundColor: bg,
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFA78BFA),
          surface: surf,
        ),
      );
}
