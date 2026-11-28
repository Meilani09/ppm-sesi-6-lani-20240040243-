import 'package:flutter/material.dart';

/// Palet "Aurora Hijau": emerald, sky blue, dan amber di atas putih mint
/// (mode terang) atau hijau hutan malam (mode gelap).
class AppColors {
  AppColors._();

  // Light
  static const Color mintWhite = Color(0xFFF0FDF9);
  static const Color emerald = Color(0xFF059669);
  static const Color sky = Color(0xFF0284C7);
  static const Color amber = Color(0xFFD97706);
  static const Color forestInk = Color(0xFF0B2A20);
  static const Color mintLine = Color(0xFFCDEEE2);

  // Dark
  static const Color forestNight = Color(0xFF07130F);
  static const Color forestSurface = Color(0xFF0F2219);
  static const Color mint = Color(0xFF34D399);
  static const Color skyLight = Color(0xFF38BDF8);
  static const Color gold = Color(0xFFFBBF24);
  static const Color fog = Color(0xFFE6FBF3);
  static const Color forestLine = Color(0xFF1F4034);
}

/// Warna avatar berbeda untuk setiap userId, supaya daftar terlihat hidup.
const List<Color> _userPalette = [
  Color(0xFF059669),
  Color(0xFF0284C7),
  Color(0xFFD97706),
  Color(0xFFE11D48),
  Color(0xFF7C3AED),
  Color(0xFF0D9488),
  Color(0xFFDB2777),
  Color(0xFF4F46E5),
  Color(0xFF65A30D),
  Color(0xFFEA580C),
];

Color userColor(int userId) {
  final index = (userId <= 0 ? 0 : userId - 1) % _userPalette.length;
  return _userPalette[index];
}

class AppTheme {
  AppTheme._();

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: AppColors.emerald,
    onPrimary: Colors.white,
    secondary: AppColors.sky,
    onSecondary: Colors.white,
    tertiary: AppColors.amber,
    onTertiary: Colors.white,
    error: Color(0xFFD92D20),
    onError: Colors.white,
    surface: Colors.white,
    onSurface: AppColors.forestInk,
    outline: AppColors.mintLine,
  );

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.mint,
    onPrimary: AppColors.forestNight,
    secondary: AppColors.skyLight,
    onSecondary: AppColors.forestNight,
    tertiary: AppColors.gold,
    onTertiary: AppColors.forestNight,
    error: Color(0xFFFF7A70),
    onError: AppColors.forestNight,
    surface: AppColors.forestSurface,
    onSurface: AppColors.fog,
    outline: AppColors.forestLine,
  );

  static ThemeData get light => _build(_lightScheme, AppColors.mintWhite);
  static ThemeData get dark => _build(_darkScheme, AppColors.forestNight);

  static LinearGradient headerGradient(Brightness brightness) {
    return brightness == Brightness.dark
        ? const LinearGradient(
            colors: [Color(0xFF064E3B), Color(0xFF0C4A6E)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          )
        : const LinearGradient(
            colors: [AppColors.emerald, AppColors.sky],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          );
  }

  static ThemeData _build(ColorScheme scheme, Color scaffold) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: scheme.outline),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 1.5,
        shadowColor: scheme.primary.withAlpha(60),
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: scheme.outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surface,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.tertiary,
        foregroundColor: scheme.onTertiary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.primary,
        contentTextStyle: TextStyle(
          color: scheme.onPrimary,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline),
    );
  }
}
