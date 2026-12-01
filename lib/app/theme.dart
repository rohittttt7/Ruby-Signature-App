import 'package:material_ui/material_ui.dart';

final signatureTheme = ThemeData(
  useMaterial3: true,
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(),
  ),
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF782D43),
    surface: const Color(0xFFF9F4ED),
  ),
);
