import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';
import 'package:southsea_cinema/widgets/app_bar.dart';
import 'package:southsea_cinema/widgets/nav_drawer.dart';

// Settings page; the app passes in the current choice and a callback.
class SettingsView extends StatefulWidget {
  final bool darkMode;
  final ValueChanged<bool> onDarkModeChanged; // Function taking a bool.

  const SettingsView({
    super.key,
    required this.darkMode,
    required this.onDarkModeChanged,
  });

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  // Local copy: an open page is not rebuilt with the app's new value,
  // so the switch keeps track of its own position.
  late bool _darkMode;

  @override
  void initState() {
    super.initState();
    _darkMode = widget.darkMode;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CinemaAppBar(),
      drawer: const NavDrawer(),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Settings', style: cinemaHeaderStyle),
          SwitchListTile(
            key: const Key('darkModeSwitch'),
            title: const Text('Dark mode'),
            subtitle: const Text('Turn off for a light theme'),
            value: _darkMode,
            onChanged: (value) {
              setState(() => _darkMode = value);
              widget.onDarkModeChanged(value); // App switches theme and saves.
            },
          ),
        ],
      ),
    );
  }
}
