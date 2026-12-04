import 'package:flutter/material.dart';
import 'package:southsea_cinema/constants.dart';

class CinemaAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CinemaAppBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(appTitle),
    );
  }
}
