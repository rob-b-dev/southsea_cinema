import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/views/home_view.dart';
import 'package:southsea_cinema/views/basket_view.dart';
import 'package:southsea_cinema/views/settings_view.dart';

// sqflite (bookings) works on Android, iOS and macOS, but not in a browser.
bool isSupportedPlatform() {
  if (kIsWeb) return false;
  return [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  ].contains(defaultTargetPlatform);
}

// Entry point; shows a fallback screen where the database would fail.
void main() {
  runApp(
    isSupportedPlatform()
        ? const SouthseaCinemaApp()
        : const UnsupportedPlatformApp(),
  );
}

class UnsupportedPlatformApp extends StatelessWidget {
  const UnsupportedPlatformApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'This app saves bookings with SQLite and runs on Android, iOS '
              'or macOS only. Stop the app and run it on an Android emulator, '
              'iOS simulator or macOS instead.',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}

// One function builds both themes, so light and dark only differ in colours.
ThemeData buildTheme(
  ThemeData base, {
  required Color background,
  required Color surface,
  required Color text,
}) {
  return base.copyWith(
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: text,
      surface: surface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      iconTheme: const IconThemeData(color: AppColors.brand),
      titleTextStyle: cinemaHeaderStyle.copyWith(color: text),
      elevation: 0,
    ),
    cardTheme: CardThemeData(color: surface),
    drawerTheme: DrawerThemeData(backgroundColor: background),
  );
}

// Root widget; stateful because the light/dark choice can change while running.
class SouthseaCinemaApp extends StatefulWidget {
  const SouthseaCinemaApp({super.key});

  @override
  State<SouthseaCinemaApp> createState() => _SouthseaCinemaAppState();
}

class _SouthseaCinemaAppState extends State<SouthseaCinemaApp> {
  bool _darkMode = true; // Dark is the default look.

  @override
  void initState() {
    super.initState();
    _loadDarkMode();
  }

  // Reads the saved choice; null (never saved) keeps dark mode.
  Future<void> _loadDarkMode() async {
    final saved = await SharedPreferencesAsync().getBool(prefDarkMode);
    if (!mounted) return;
    setState(() => _darkMode = saved ?? true);
  }

  // Called by the settings switch: update the app now and save for next time.
  Future<void> _setDarkMode(bool value) async {
    setState(() => _darkMode = value);
    await SharedPreferencesAsync().setBool(prefDarkMode, value);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '$appTitle & Arts Centre',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(
        ThemeData.light(),
        background: AppColors.lightBackground,
        surface: AppColors.lightSurface,
        text: AppColors.textDark,
      ),
      darkTheme: buildTheme(
        ThemeData.dark(),
        background: AppColors.background,
        surface: AppColors.surface,
        text: AppColors.textPrimary,
      ),
      // Picks which of the two themes above is used.
      themeMode: _darkMode ? ThemeMode.dark : ThemeMode.light,
      routes: {
        '/': (context) => const HomeView(),
        '/basket': (context) => const BasketView(),
        '/settings': (context) => SettingsView(
              darkMode: _darkMode,
              onDarkModeChanged: _setDarkMode,
            ),
      },
    );
  }
}
