import 'package:flutter/material.dart';

import 'screens/home_screen.dart';

void main() {
  runApp(const DragonBallCharacterExplorerApp());
}

class DragonBallCharacterExplorerApp extends StatelessWidget {
  const DragonBallCharacterExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const colorScheme = ColorScheme.dark(
      primary: _AppColors.dbOrange,
      secondary: _AppColors.dbGold,
      surface: _AppColors.dbSurface,
      onSurface: _AppColors.dbText,
      onPrimary: Colors.black,
      onSecondary: Colors.black,
      error: _AppColors.dbRed,
      onError: Colors.black,
    );

    return MaterialApp(
      title: _AppText.appTitle,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: _AppColors.dbBackground,
        appBarTheme: const AppBarTheme(
          backgroundColor: _AppColors.dbBackground,
          foregroundColor: _AppColors.dbText,
          centerTitle: false,
        ),
        cardTheme: const CardThemeData(
          color: _AppColors.dbSurface,
          margin: EdgeInsets.zero,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style:
              ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                backgroundColor: colorScheme.primary,
                foregroundColor: colorScheme.onPrimary,
                elevation: 0,
              ).copyWith(
                overlayColor: WidgetStateProperty.resolveWith<Color?>((states) {
                  if (states.contains(WidgetState.pressed)) {
                    return Colors.black.withValues(alpha: 0.14);
                  }
                  return null;
                }),
              ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class _AppColors {
  const _AppColors();

  static const Color dbOrange = Color(0xFFF57C00);
  static const Color dbGold = Color(0xFFFFD54F);
  static const Color dbBackground = Color(0xFF0D0D10);
  static const Color dbSurface = Color(0xFF17171D);
  static const Color dbText = Color(0xFFF2F2F2);
  static const Color dbRed = Color(0xFFEF5350);
}

class _AppText {
  const _AppText();

  static const String appTitle = 'Dragon Ball Character Explorer';
}
