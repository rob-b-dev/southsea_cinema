import 'package:flutter/material.dart'; // Required Flutter standard library.

const appTitle = 'Southsea Cinema';

// shared_preferences key for the saved light/dark choice.
const prefDarkMode = 'dark_mode';

// No colour, so it inherits the light or dark theme's text colour.
const cinemaHeaderStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
);

// abstract class: cannot be instantiated; final: cannot be extended.
abstract final class AppColors {
  // Brand
  static const brand = Color(0xFF55BEDE); // Primary brand colour.

  // Dark mode surfaces
  static const background = Color(0xFF1B1E28); // Screen background.
  static const surface = Color(0xFF242936); // Cards and panels.

  // Light mode surfaces
  static const lightBackground = Color(0xFFF2F3F7);
  static const lightSurface = Color(0xFFFFFFFF);

  // Text
  static const textPrimary = Color(0xFFFFFFFF); // Main text in dark mode.
  static const textDark = Color(0xFF1B1E28); // Main text in light mode.
  static const textMuted = Color(0xFF8A90A0); // Secondary text.
}
