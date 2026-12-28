import 'package:flutter/material.dart';

/// Cores do app: os verdes do corvo do símbolo, escurecidos onde há texto por
/// cima, para dar contraste.
abstract final class AppColors {
  static const Color ink = Color(0xFF1B1F17);
  static const Color inkSoft = Color(0xFF4A5244);
  static const Color darkGreen = Color(0xFF2F4A27);
  static const Color moss = Color(0xFF8AA868);
  static const Color paleGreen = Color(0xFFE6EDDA);
  static const Color line = Color(0xFFC3CCB8);
  static const Color red = Color(0xFF9C2B1F);
}

ThemeData buildTheme() {
  const text = TextStyle(color: AppColors.ink, height: 1.4, letterSpacing: 0);

  return ThemeData(
    fontFamily: 'Atkinson Hyperlegible',
    scaffoldBackgroundColor: Colors.white,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.darkGreen,
      primary: AppColors.darkGreen,
      surface: Colors.white,
      onSurface: AppColors.ink,
      error: AppColors.red,
    ),
    textTheme: TextTheme(
      headlineMedium: text.copyWith(
          fontSize: 26, height: 1.22, fontWeight: FontWeight.w700),
      titleLarge: text.copyWith(
          fontSize: 21, height: 1.25, fontWeight: FontWeight.w700),
      bodyLarge: text.copyWith(fontSize: 20),
      bodyMedium: text.copyWith(fontSize: 18),
      bodySmall: text.copyWith(fontSize: 16, color: AppColors.inkSoft),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkGreen,
      foregroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      toolbarHeight: 64,
      titleTextStyle: TextStyle(
        fontFamily: 'Atkinson Hyperlegible',
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      indicatorColor: AppColors.darkGreen,
      indicatorShape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      height: 76,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        return IconThemeData(
          size: 28,
          color: states.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.ink,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return TextStyle(
          fontFamily: 'Atkinson Hyperlegible',
          fontSize: 16,
          color: AppColors.ink,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w400,
        );
      }),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: Colors.white,
      unselectedLabelColor: Color(0xFFDDE7D0),
      indicatorColor: Colors.white,
      indicatorSize: TabBarIndicatorSize.tab,
      dividerColor: Colors.transparent,
      labelStyle: TextStyle(
        fontFamily: 'Atkinson Hyperlegible',
        fontSize: 19,
        fontWeight: FontWeight.w700,
      ),
      unselectedLabelStyle: TextStyle(
        fontFamily: 'Atkinson Hyperlegible',
        fontSize: 19,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.darkGreen,
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: const RoundedRectangleBorder(),
        textStyle: const TextStyle(
          fontFamily: 'Atkinson Hyperlegible',
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        textStyle: const TextStyle(
          fontFamily: 'Atkinson Hyperlegible',
          fontSize: 19,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.line,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.ink,
      actionTextColor: Color(0xFFCFE3B4),
      contentTextStyle: TextStyle(
        fontFamily: 'Atkinson Hyperlegible',
        fontSize: 18,
        color: Colors.white,
      ),
    ),
  );
}
