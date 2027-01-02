import 'package:flutter/material.dart' as flutter;
import 'package:google_fonts/google_fonts.dart';

import 'app_tokens.dart';

class AppColors {
  static const flutter.Color primary = AppTokens.primary;
  static const flutter.Color text = flutter.Color(0xFF0F172A);
  static const flutter.Color textSecondary = flutter.Color(0xFF475569);
  static const flutter.Color surface = flutter.Color(0xFFFFFFFF);
  static const flutter.Color bg = AppTokens.background;
  static const flutter.Color border = flutter.Color(0xFFE2E8F0);
  static const flutter.Color error = flutter.Color(0xFFDC2626);
  static const flutter.Color errorFill = flutter.Color(0xFFFEE2E2);
  static const flutter.Color warning = flutter.Color(0xFF92400E);
  static const flutter.Color warningFill = flutter.Color(0xFFFEF3C7);
}

class AppTheme {
  static flutter.ThemeData get lightTheme {
    final flutter.TextTheme textTheme = flutter.TextTheme(
      headlineSmall: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: flutter.FontWeight.w700,
        color: AppColors.text,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: flutter.FontWeight.w600,
        color: AppColors.text,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: flutter.FontWeight.w400,
        color: AppColors.text,
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: flutter.FontWeight.w600,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: flutter.FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    );

    return flutter.ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: const flutter.ColorScheme.light(
        primary: AppColors.primary,
        surface: AppColors.surface,
        error: AppColors.error,
        onPrimary: flutter.Colors.white,
        onSurface: AppColors.text,
      ),
      textTheme: textTheme,
      cardTheme: flutter.CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        shape: flutter.RoundedRectangleBorder(
          borderRadius: flutter.BorderRadius.circular(12),
          side: const flutter.BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: flutter.InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const flutter.EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: flutter.OutlineInputBorder(
          borderRadius: flutter.BorderRadius.circular(12),
          borderSide: const flutter.BorderSide(color: AppColors.border),
        ),
        enabledBorder: flutter.OutlineInputBorder(
          borderRadius: flutter.BorderRadius.circular(12),
          borderSide: const flutter.BorderSide(color: AppColors.border),
        ),
        focusedBorder: flutter.OutlineInputBorder(
          borderRadius: flutter.BorderRadius.circular(12),
          borderSide: const flutter.BorderSide(
            color: AppColors.primary,
            width: 1.5,
          ),
        ),
        errorBorder: flutter.OutlineInputBorder(
          borderRadius: flutter.BorderRadius.circular(12),
          borderSide: const flutter.BorderSide(color: AppColors.error),
        ),
      ),
      elevatedButtonTheme: flutter.ElevatedButtonThemeData(
        style: flutter.ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: flutter.Colors.white,
          minimumSize: const flutter.Size(double.infinity, 48),
          shape: flutter.RoundedRectangleBorder(
            borderRadius: flutter.BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: flutter.FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: flutter.NavigationBarThemeData(
        backgroundColor: AppTokens.surface,
        surfaceTintColor: flutter.Colors.transparent,
        elevation: 0,
        height: 64,
        indicatorColor: flutter.Colors.transparent,
        iconTheme: flutter.WidgetStateProperty.resolveWith(
          (states) => flutter.IconThemeData(
            size: 24,
            color: states.contains(flutter.WidgetState.selected)
                ? AppTokens.primary
                : AppTokens.onSurfaceVariant,
          ),
        ),
        labelTextStyle: flutter.WidgetStateProperty.resolveWith(
          (states) => flutter.TextStyle(
            fontSize: 12,
            fontWeight: states.contains(flutter.WidgetState.selected)
                ? flutter.FontWeight.w700
                : flutter.FontWeight.w500,
            color: states.contains(flutter.WidgetState.selected)
                ? AppTokens.primary
                : AppTokens.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
