import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:southsea_cinema/views/settings_view.dart';

void main() {
  testWidgets('dark mode switch shows the current choice and reports changes',
      (WidgetTester tester) async {
    bool? reported; // Records what the switch sent to the callback.
    await tester.pumpWidget(
      MaterialApp(
        home: SettingsView(
          darkMode: true,
          onDarkModeChanged: (value) => reported = value,
        ),
      ),
    );

    final switchFinder = find.byKey(const Key('darkModeSwitch'));
    expect(tester.widget<SwitchListTile>(switchFinder).value, isTrue);

    await tester.tap(switchFinder);
    await tester.pump();

    expect(tester.widget<SwitchListTile>(switchFinder).value, isFalse);
    expect(reported, isFalse);
  });
}
