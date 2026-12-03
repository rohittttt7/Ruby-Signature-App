import 'package:material_ui/material_ui.dart';

const _green = Color(0xFF24483D);
const _cream = Color(0xFFF9F4ED);
const _paper = Color(0xFFFFFCF7);
const _line = Color(0xFFE0D8CA);

final signatureTheme = ThemeData(
  useMaterial3: true,
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    backgroundColor: _cream,
    surfaceTintColor: Colors.transparent,
  ),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: _paper,
    indicatorColor: Color(0xFFDCE8DE),
  ),
  cardTheme: CardThemeData(
    elevation: 0,
    color: _paper,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: _line),
    ),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    filled: true,
    fillColor: _paper,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
    ),
  ),
  colorScheme: ColorScheme.fromSeed(
    seedColor: _green,
    primary: _green,
    surface: _cream,
  ),
);
