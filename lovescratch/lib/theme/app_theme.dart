import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Defines the named color themes (Romantic Pink, Midnight Black, etc.)
/// Selecting a theme just swaps which AppTheme is active app-wide.
class AppTheme {
  final String id;
  final String label;
  final Color primary;
  final Color secondary;
  final Color background;
  final Color cardSurface;
  final Color textPrimary;
  final Color textSecondary;
  final List<Color> gradient;

  const AppTheme({
    required this.id,
    required this.label,
    required this.primary,
    required this.secondary,
    required this.background,
    required this.cardSurface,
    required this.textPrimary,
    required this.textSecondary,
    required this.gradient,
  });

  static const romanticPink = AppTheme(
    id: 'romantic_pink',
    label: 'Romantic Pink',
    primary: Color(0xFFFF5C8A),
    secondary: Color(0xFFFFB8D1),
    background: Color(0xFFFFF5F8),
    cardSurface: Colors.white,
    textPrimary: Color(0xFF3A1F2B),
    textSecondary: Color(0xFF8A6B76),
    gradient: [Color(0xFFFF8FAE), Color(0xFFFF5C8A)],
  );

  static const midnightBlack = AppTheme(
    id: 'midnight_black',
    label: 'Midnight Black',
    primary: Color(0xFFE94560),
    secondary: Color(0xFF533483),
    background: Color(0xFF0F0E17),
    cardSurface: Color(0xFF1A1825),
    textPrimary: Color(0xFFF5F5F5),
    textSecondary: Color(0xFFA0A0B0),
    gradient: [Color(0xFF16213E), Color(0xFF0F0E17)],
  );

  static const lavender = AppTheme(
    id: 'lavender',
    label: 'Lavender',
    primary: Color(0xFF9B7EDE),
    secondary: Color(0xFFD8C8F5),
    background: Color(0xFFF6F2FC),
    cardSurface: Colors.white,
    textPrimary: Color(0xFF332B47),
    textSecondary: Color(0xFF8B7FA8),
    gradient: [Color(0xFFC8A8F0), Color(0xFF9B7EDE)],
  );

  static const oceanBlue = AppTheme(
    id: 'ocean_blue',
    label: 'Ocean Blue',
    primary: Color(0xFF2E9CCA),
    secondary: Color(0xFF8FDDE8),
    background: Color(0xFFF0FAFC),
    cardSurface: Colors.white,
    textPrimary: Color(0xFF1A3A45),
    textSecondary: Color(0xFF6B97A3),
    gradient: [Color(0xFF6FD0E8), Color(0xFF2E9CCA)],
  );

  static const valentinesEdition = AppTheme(
    id: 'valentines_edition',
    label: 'Valentine\'s Edition',
    primary: Color(0xFFE63950),
    secondary: Color(0xFFFFD3DE),
    background: Color(0xFFFFF0F3),
    cardSurface: Colors.white,
    textPrimary: Color(0xFF40121C),
    textSecondary: Color(0xFF9A5A68),
    gradient: [Color(0xFFFF6F91), Color(0xFFE63950)],
  );

  static const anniversaryGold = AppTheme(
    id: 'anniversary_gold',
    label: 'Anniversary Gold',
    primary: Color(0xFFC9A35C),
    secondary: Color(0xFFEAD9B4),
    background: Color(0xFFFFFBF2),
    cardSurface: Colors.white,
    textPrimary: Color(0xFF3D331A),
    textSecondary: Color(0xFF9C8A5E),
    gradient: [Color(0xFFE8C77E), Color(0xFFC9A35C)],
  );

  static const all = <AppTheme>[
    romanticPink,
    midnightBlack,
    lavender,
    oceanBlue,
    valentinesEdition,
    anniversaryGold,
  ];

  static AppTheme byId(String id) =>
      all.firstWhere((t) => t.id == id, orElse: () => romanticPink);

  ThemeData toThemeData() {
    final isDark = background.computeLuminance() < 0.4;
    return ThemeData(
      useMaterial3: true,
      brightness: isDark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme(
        brightness: isDark ? Brightness.dark : Brightness.light,
        primary: primary,
        onPrimary: Colors.white,
        secondary: secondary,
        onSecondary: textPrimary,
        surface: cardSurface,
        onSurface: textPrimary,
        error: const Color(0xFFD9534F),
        onError: Colors.white,
      ),
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: textPrimary,
        displayColor: textPrimary,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: textPrimary,
      ),
    );
  }
}
