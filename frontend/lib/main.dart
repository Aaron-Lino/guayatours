import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';
import 'screens/main_screen.dart';
import 'constants/app_theme.dart';

void main() {
  runApp(const GuayaquilToursApp());
}

class GuayaquilToursApp extends StatelessWidget {
  const GuayaquilToursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Guayaquil Tours',
      theme: AppTheme.lightTheme,
      home: const WelcomeScreen(),
      routes: {
        '/home': (context) => const MainScreen(),
        '/welcome': (context) => const WelcomeScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
