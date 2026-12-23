import 'package:flutter/material.dart';

const blue = Color(0xFF205FEB);
const mint = Color(0xFF22E28E);
const ink = Color(0xFF11181C);

final sprintTheme = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: blue,
  ).copyWith(primary: blue, secondary: mint),
  scaffoldBackgroundColor: Colors.white,
  fontFamily: 'Manrope',
  textTheme: const TextTheme(
    bodyMedium: TextStyle(fontVariations: [FontVariation('wght', 500)]),
    labelLarge: TextStyle(fontVariations: [FontVariation('wght', 600)]),
    headlineSmall: TextStyle(
      color: ink,
      fontSize: 23,
      height: 1.25,
      fontWeight: FontWeight.w500,
      fontVariations: [FontVariation("wght", 500)],
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(48),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      textStyle: const TextStyle(
        fontFamily: 'Manrope',
        fontWeight: FontWeight.w600,
        fontVariations: [FontVariation("wght", 600)],
        fontSize: 16,
      ),
    ),
  ),
);
