import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'kingdom_blue_colors.dart';

/// Centralized Kingdom Blue Material 3 theme configuration.
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildTheme(
        brightness: Brightness.light,
        palette: KingdomBlueColors.light,
      );

  static ThemeData get darkTheme => _buildTheme(
        brightness: Brightness.dark,
        palette: KingdomBlueColors.dark,
      );

  static ThemeData _buildTheme({
    required Brightness brightness,
    required KingdomBlueColors palette,
  }) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.primary,
      onPrimary: isDark ? const Color(0xFF0E1824) : Colors.white,
      primaryContainer: palette.selectedBackground,
      onPrimaryContainer: palette.mainText,
      secondary: palette.secondary,
      onSecondary: isDark ? const Color(0xFF0E1824) : Colors.white,
      secondaryContainer: palette.selectedBackground,
      onSecondaryContainer: palette.mainText,
      tertiary: palette.accentGold,
      onTertiary: isDark ? const Color(0xFF1A1407) : Colors.white,
      error: isDark ? const Color(0xFFE57373) : const Color(0xFFB3261E),
      onError: isDark ? const Color(0xFF1F0A0A) : Colors.white,
      surface: palette.surfaceCard,
      onSurface: palette.mainText,
      onSurfaceVariant: palette.secondaryText,
      outline: palette.dividerBorder,
      outlineVariant: palette.dividerBorder,
      surfaceContainerLowest: palette.background,
      surfaceContainerLow: palette.surfaceCard,
      surfaceContainer: palette.surfaceCard,
      surfaceContainerHigh: palette.selectedBackground,
      surfaceContainerHighest: palette.selectedBackground,
    );

    final loraFamily = GoogleFonts.lora().fontFamily;
    final tamilFamily = GoogleFonts.notoSansTamil().fontFamily;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      fontFamily: loraFamily,
      fontFamilyFallback: [?tamilFamily],
      scaffoldBackgroundColor: palette.background,
      extensions: [palette],
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.mainText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: palette.mainText,
          fontSize: 20,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.dividerBorder),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.dividerBorder,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceCard,
        hintStyle: TextStyle(color: palette.secondaryText),
        prefixIconColor: palette.secondaryText,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.dividerBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.dividerBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: palette.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.primary,
          foregroundColor: colorScheme.onPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.primary,
          side: BorderSide(color: palette.dividerBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return palette.selectedBackground;
            }
            return palette.surfaceCard;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return palette.primary;
            }
            return palette.secondaryText;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: palette.dividerBorder)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.surfaceCard,
        indicatorColor: palette.selectedBackground,
        elevation: 0,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: palette.primary);
          }
          return IconThemeData(color: palette.secondaryText);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return TextStyle(
              color: palette.primary,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            );
          }
          return TextStyle(
            color: palette.secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          );
        }),
      ),
    );
  }
}
