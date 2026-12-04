import 'package:flutter/material.dart';

const appTitle = 'Southsea Cinema';

const prefDarkMode = 'dark_mode';

const cinemaHeaderStyle = TextStyle(
  fontSize: 18,
  fontWeight: FontWeight.bold,
);

abstract final class AppColors {
  static const brand = Color(0xFF55BEDE);

  static const background = Color(0xFF1B1E28);
  static const surface = Color(0xFF242936);

  static const lightBackground = Color(0xFFF2F3F7);
  static const lightSurface = Color(0xFFFFFFFF);

  static const textPrimary = Color(0xFFFFFFFF);
  static const textDark = Color(0xFF1B1E28);
  static const textMuted = Color(0xFF8A90A0);
}
