import 'package:flutter/material.dart';
import 'package:stadora_frontend/core/theme/app_theme.dart';
import 'package:stadora_frontend/features/splash/splash_screen.dart';

void main() {
  runApp(const StadoraApp());
}

class StadoraApp extends StatelessWidget {
  const StadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STADORA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}
