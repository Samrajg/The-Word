import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'features/home/presentation/starter_screen.dart';

void main() {
  runApp(const TheWordApp());
}

/// Root widget for The Word bilingual Bible application.
class TheWordApp extends StatelessWidget {
  const TheWordApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'The Word',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const StarterScreen(),
    );
  }
}
