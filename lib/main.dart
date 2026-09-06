import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/main_menu_screen.dart';
import 'theme/crusade_theme.dart';

void main() {
  runApp(const ProviderScope(child: CrusadeCommandApp()));
}

class CrusadeCommandApp extends StatelessWidget {
  const CrusadeCommandApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Dark Angels: Crusade Command',
      theme: CrusadeTheme.data,
      home: const MainMenuScreen(),
    );
  }
}
