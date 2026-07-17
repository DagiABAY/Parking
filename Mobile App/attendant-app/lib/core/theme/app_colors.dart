import 'package:flutter/material.dart';

/// Centralized color palette for the app.
///
/// Kept as static constants (rather than theme extensions) so every
/// existing call site (`AppColors.primary`, `AppColors.surface`, ...)
/// keeps compiling untouched. Values below were upgraded to a deeper,
/// more premium "fintech/mobility" palette (think Stripe/Uber) while
/// preserving every existing field name used across the app.
class AppColors {
  AppColors._();

  // --- Brand -----------------------------------------------------------
  /// Deep indigo-blue — feels more premium than a flat SaaS blue and still
  /// reads clearly as "trustworthy / official" for a parking authority app.
  static const Color primary = Color(0xFF3454D1);
  static const Color primaryDark = Color(0xFF1E3A8A);
  static const Color primaryLight = Color(0xFFE7ECFC);
  static const Color secondary = Color(0xFF7C3AED);

  // --- Surfaces ----------------------------------------------------------
  static const Color background = Color(0xFFF4F6FB);
  static const Color surface = Colors.white;
  static const Color surfaceAlt = Color(0xFFF8F9FD);
  static const Color border = Color(0xFFE7E9F2);

  // --- Text ----------------------------------------------------------
  static const Color textPrimary = Color(0xFF10131F);
  static const Color textSecondary = Color(0xFF6B7086);

  // --- Semantic --------------------------------------------------------
  static const Color error = Color(0xFFDC2626);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF0EA5E9);

  // --- Dark theme surfaces (used by AppTheme.darkTheme) -----------------
  static const Color backgroundDark = Color(0xFF0B0D14);
  static const Color surfaceDark = Color(0xFF151823);
  static const Color cardDark = Color(0xFF1A1E2B);
  static const Color borderDark = Color(0xFF2A2F40);
  static const Color textPrimaryDark = Color(0xFFF3F4F8);
  static const Color textSecondaryDark = Color(0xFF9CA1B5);

  // --- Gradients ---------------------------------------------------------
  static const List<Color> brandGradient = [primary, Color(0xFF1D2E9C)];
  static const List<Color> successGradient = [Color(0xFF22C55E), Color(0xFF0F7A38)];
  static const List<Color> warningGradient = [Color(0xFFF59E0B), Color(0xFFB45309)];
  static const List<Color> errorGradient = [Color(0xFFEF4444), Color(0xFF991B1B)];
  static const List<Color> violetGradient = [Color(0xFF8B5CF6), Color(0xFF5B21B6)];
  static const List<Color> skyGradient = [Color(0xFF0EA5E9), Color(0xFF0369A1)];

  /// Status → color mapping used across badges, chips and hero cards.
  static Color statusColor(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return primary;
      case 'COMPLETED':
        return success;
      case 'REJECTED':
        return error;
      case 'PENDING':
      default:
        return warning;
    }
  }

  static List<Color> statusGradient(String status) {
    switch (status.toUpperCase()) {
      case 'ACTIVE':
        return brandGradient;
      case 'COMPLETED':
        return successGradient;
      case 'REJECTED':
        return errorGradient;
      case 'PENDING':
      default:
        return warningGradient;
    }
  }
}
