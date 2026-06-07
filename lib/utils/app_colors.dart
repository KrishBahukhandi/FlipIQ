import 'package:flutter/material.dart';

/// Central color definitions for the FlipIQ design system.
class AppColors {
  AppColors._();

  // Primary palette
  static const Color primary = Color(0xFF6C5CE7); // Deep purple
  static const Color accent = Color(0xFFFF6B6B); // Coral red (CTAs)
  static const Color success = Color(0xFF00B894); // Green (correct)
  static const Color error = Color(0xFFD63031); // Red (wrong)

  // Light mode
  static const Color bgLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF2D3436);
  static const Color textSecondary = Color(0xFF636E72);

  // Dark mode
  static const Color bgDark = Color(0xFF1A1A2E);
  static const Color surfaceDark = Color(0xFF242444);
  static const Color textPrimaryDark = Color(0xFFEEEEEE);
  static const Color textSecondaryDark = Color(0xFFA0A0BD); // derived muted

  /// Deck color tags (6 presets) — indexed by [DeckModel.colorIndex].
  static const List<Color> deckColors = [
    Color(0xFF6C5CE7), // Purple
    Color(0xFF00B894), // Teal
    Color(0xFFFF6B6B), // Coral
    Color(0xFF0984E3), // Blue
    Color(0xFFFDAC5D), // Orange
    Color(0xFFE17055), // Salmon
  ];

  /// Theme color presets shown in Settings (3 swatches).
  static const List<Color> themeColors = [
    Color(0xFF6C5CE7), // Purple
    Color(0xFF0984E3), // Blue
    Color(0xFF00B894), // Green
  ];

  static const List<String> themeColorNames = ['Purple', 'Blue', 'Green'];

  /// Safely resolve a deck color from an index.
  static Color deckColor(int index) =>
      deckColors[index % deckColors.length];

  /// Safely resolve a theme/primary color from an index.
  static Color themeColor(int index) =>
      themeColors[index % themeColors.length];
}
