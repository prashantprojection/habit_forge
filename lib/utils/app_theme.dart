import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:habit_forge/utils/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.deepOrange,
      scaffoldBackgroundColor: AppColors.creamBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.deepOrange,
        brightness: Brightness.light,
        surface: AppColors.creamBackground,
        primary: AppColors.deepOrange,
        secondary: AppColors.softBlue,
        tertiary: AppColors.softSage,
      ),
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        displayLarge: GoogleFonts.outfit(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: AppColors.darkBrown,
        ),
        displayMedium: GoogleFonts.outfit(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: AppColors.darkBrown,
        ),
        displaySmall: GoogleFonts.outfit(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: AppColors.darkBrown,
        ),
        headlineMedium: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppColors.darkBrown,
        ),
        titleLarge: GoogleFonts.outfit(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.darkBrown,
        ),
        bodyLarge: GoogleFonts.outfit(fontSize: 16, color: AppColors.darkBrown),
        bodyMedium: GoogleFonts.outfit(
          fontSize: 14,
          color: AppColors.mediumBrown,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      iconTheme: const IconThemeData(color: AppColors.darkBrown),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.darkBrown),
        titleTextStyle: GoogleFonts.outfit(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: AppColors.darkBrown,
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    // For now, keep dark theme similar but with darker background
    // Ideally, this would be a separate palette, but we'll adapt the warm tones
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.deepOrange,
      scaffoldBackgroundColor: const Color(0xFF2D2420), // Dark brown background
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.deepOrange,
        brightness: Brightness.dark,
        surface: const Color(0xFF3E322C),
        primary: AppColors.deepOrange,
        secondary: AppColors.softBlue,
      ),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme)
          .copyWith(
            displayLarge: GoogleFonts.outfit(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.creamBackground,
            ),
            // ... add other text styles adjusted for dark mode
            bodyMedium: GoogleFonts.outfit(
              fontSize: 14,
              color: AppColors.pastelPeach,
            ),
          ),
      cardTheme: CardThemeData(
        color: const Color(0xFF3E322C),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
