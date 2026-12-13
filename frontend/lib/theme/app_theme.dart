import 'package:flutter/material.dart';

const kBlue = Color(0xFF0D47A1);
const kLight = Color(0xFF42A5F5);

ThemeData buildTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final bg = dark ? const Color(0xFF0B1B3A) : Colors.white;
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(color: dark ? Colors.white24 : const Color(0xFFD7DDE8)),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
        seedColor: kBlue, brightness: b, primary: dark ? kLight : kBlue, secondary: kLight),
    scaffoldBackgroundColor: bg,
    appBarTheme: AppBarTheme(
      backgroundColor: bg,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
          fontSize: 20, fontWeight: FontWeight.bold, color: dark ? Colors.white : Colors.black87),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF13284F) : const Color(0xFFF5F7FB),
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(borderSide: BorderSide(color: dark ? kLight : kBlue, width: 1.5)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? const Color(0xFF0B1B3A) : Colors.white,
      indicatorColor: (dark ? kLight : kBlue).withValues(alpha: 0.15),
    ),
  );
}
