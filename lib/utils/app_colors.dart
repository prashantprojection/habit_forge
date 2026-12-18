import 'package:material_ui/material_ui.dart';
import 'package:habit_forge/providers/theme_provider.dart';

class AppColors {
  // Warm Pastel Palette
  static const Color creamBackground = Color(0xFFFFF8E7); // Warm cream
  static const Color softYellow = Color(0xFFFFE082); // Sunny yellow
  static const Color warmOrange = Color(0xFFFFB74D); // Soft orange
  static const Color deepOrange = Color(
    0xFFFF9800,
  ); // Deeper orange for accents
  static const Color pastelPeach = Color(0xFFFFCCBC); // Peach
  static const Color softSage = Color(
    0xFFA5D6A7,
  ); // Soft green for health stats
  static const Color softBlue = Color(0xFF90CAF9); // Soft blue for water/stats

  // Text Colors
  static const Color darkBrown = Color(0xFF4E342E); // Primary text
  static const Color mediumBrown = Color(0xFF795548); // Secondary text
  static const Color lightBrown = Color(0xFFA1887F); // Tertiary text

  // Card Colors
  static const Color cardSurface = Color(
    0xFFFFF3E0,
  ); // Slightly darker cream for cards
  static const Color cardWhite = Color(0xFFFFFFFF); // White cards

  // Legacy/Compatibility Colors (mapped to new palette where possible)
  static const Color lightPrimary = deepOrange;
  static const Color lightPrimaryLight = warmOrange;
  static const Color lightPrimaryDark = darkBrown;
  static const Color lightAccent = softYellow;

  static const Color darkPrimary =
      deepOrange; // Keep warm even in dark mode for now
  static const Color darkPrimaryLight = warmOrange;
  static const Color darkPrimaryDark = darkBrown;
  static const Color darkAccent = softYellow;

  static const Color lightSecondary = softBlue;
  static const Color darkSecondary = softBlue;

  static const Color lightSuccess = softSage;
  static const Color darkSuccess = softSage;

  static const Color lightWarning = deepOrange;
  static const Color darkWarning = deepOrange;

  static const Color lightError = Color(0xFFEF5350);
  static const Color darkError = Color(0xFFEF5350);

  static const Color lightProgress = softBlue;
  static const Color darkProgress = softBlue;

  // Helper methods
  static Color getPrimaryColor(BuildContext context) {
    return deepOrange;
  }

  static Color getPrimaryLightColor(BuildContext context) {
    return warmOrange;
  }

  static Color getPrimaryDarkColor(BuildContext context) {
    return darkBrown;
  }

  static Color getAccentColor(BuildContext context) {
    return softYellow;
  }

  static Color getSecondaryColor(BuildContext context) {
    return softBlue;
  }

  static Color getSuccessColor(BuildContext context) {
    return softSage;
  }

  static Color getWarningColor(BuildContext context) {
    return deepOrange;
  }

  static Color getErrorColor(BuildContext context) {
    return lightError;
  }

  static Color getProgressColor(BuildContext context) {
    return softBlue;
  }

  // Gradient colors for backgrounds
  static List<Color> getBackgroundGradient(BuildContext context) {
    return [
      softYellow.withValues(alpha: 0.6),
      warmOrange.withValues(alpha: 0.4),
      creamBackground,
    ];
  }

  // Card gradient colors
  static List<Color> getCardGradient(BuildContext context) {
    return [cardWhite.withValues(alpha: 0.9), cardWhite.withValues(alpha: 0.8)];
  }

  // Completed habit colors
  static List<Color> getCompletedHabitGradient(BuildContext context) {
    return [softSage.withValues(alpha: 0.4), softSage.withValues(alpha: 0.2)];
  }

  // Aurora Theme Colors
  static const Color auroraPurple = Color(0xFF9C27B0);
  static const Color auroraPink = Color(0xFFE91E63);
  static const Color auroraTeal = Color(0xFF00BCD4);
  static const Color auroraLavender = Color(0xFFE1BEE7);
  static const Color auroraMint = Color(0xFFB2DFDB);
  static const Color auroraPeach = Color(0xFFFFCCBC);

  // Minimal Theme Colors
  static const Color minimalBlack = Color(0xFF212121);
  static const Color minimalGray = Color(0xFF757575);
  static const Color minimalLightGray = Color(0xFFBDBDBD);
  static const Color minimalWhite = Color(0xFFFAFAFA);
  static const Color minimalAccent = Color(0xFF2196F3);

  // Theme-aware color getters
  static Color getThemeBackground(BuildContext context, ThemeVariant variant) {
    switch (variant) {
      case ThemeVariant.aurora:
        return auroraLavender;
      case ThemeVariant.minimal:
        return minimalWhite;
      case ThemeVariant.classic:
        return creamBackground;
    }
  }

  static Color getThemePrimary(BuildContext context, ThemeVariant variant) {
    switch (variant) {
      case ThemeVariant.aurora:
        return auroraPurple;
      case ThemeVariant.minimal:
        return minimalBlack;
      case ThemeVariant.classic:
        return darkBrown;
    }
  }

  static Color getThemeAccent(BuildContext context, ThemeVariant variant) {
    switch (variant) {
      case ThemeVariant.aurora:
        return auroraPink;
      case ThemeVariant.minimal:
        return minimalAccent;
      case ThemeVariant.classic:
        return warmOrange;
    }
  }

  static List<Color> getThemeBackgroundGradient(
    BuildContext context,
    ThemeVariant variant,
  ) {
    switch (variant) {
      case ThemeVariant.aurora:
        return [
          auroraPurple.withValues(alpha: 0.3),
          auroraPink.withValues(alpha: 0.2),
          auroraLavender,
        ];
      case ThemeVariant.minimal:
        return [minimalWhite, minimalWhite];
      case ThemeVariant.classic:
        return [
          softYellow.withValues(alpha: 0.6),
          warmOrange.withValues(alpha: 0.4),
          creamBackground,
        ];
    }
  }
}
