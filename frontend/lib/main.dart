import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stadora_frontend/app_router.dart';
import 'package:stadora_frontend/core/theme/app_theme.dart';

void main() {
  runApp(
    const ProviderScope(
      child: StadoraApp(),
    ),
  );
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
      home: const AppRouter(),
    );
  }
}
