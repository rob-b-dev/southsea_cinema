import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/main.dart';

// The theme mode the running MaterialApp is currently using.
ThemeMode? currentThemeMode(WidgetTester tester) =>
    tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode;

void main() {
  setUp(rootBundle.clear);

  test('Android, iOS and macOS are supported', () {
    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    ]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(isSupportedPlatform(), isTrue);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  test('Windows and Linux are not supported', () {
    for (final platform in [TargetPlatform.windows, TargetPlatform.linux]) {
      debugDefaultTargetPlatformOverride = platform;
      expect(isSupportedPlatform(), isFalse);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('the unsupported platform screen explains what to do', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const UnsupportedPlatformApp());
    expect(find.textContaining('Android emulator'), findsOneWidget);
  });

  testWidgets('app starts in dark mode when nothing is saved', (
    WidgetTester tester,
  ) async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();

    expect(currentThemeMode(tester), ThemeMode.dark);
  });

  testWidgets('saved light mode loads, and the switch changes and saves it', (
    WidgetTester tester,
  ) async {
    // Pretend the user chose light mode last time.
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({prefDarkMode: false});
    await tester.pumpWidget(const SouthseaCinemaApp());
    await tester.pumpAndSettle();
    expect(currentThemeMode(tester), ThemeMode.light);

    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/settings');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('darkModeSwitch')));
    await tester.pumpAndSettle();

    expect(currentThemeMode(tester), ThemeMode.dark);
    expect(await SharedPreferencesAsync().getBool(prefDarkMode), isTrue);
  });
}
