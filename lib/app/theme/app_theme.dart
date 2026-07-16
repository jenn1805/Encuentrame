import 'package:flutter/material.dart';

ThemeData buildOrigenTheme() {
  const ink = Color(0xFF152238);
  const lumen = Color(0xFF41D6C3);
  const ember = Color(0xFFFFB84D);

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: lumen,
      brightness: Brightness.dark,
      primary: lumen,
      secondary: ember,
      surface: ink,
    ),
    useMaterial3: true,
    scaffoldBackgroundColor: const Color(0xFF0D1424),
    textTheme: Typography.whiteMountainView.apply(
      bodyColor: const Color(0xFFE8F2F3),
      displayColor: const Color(0xFFE8F2F3),
    ),
  );
}
