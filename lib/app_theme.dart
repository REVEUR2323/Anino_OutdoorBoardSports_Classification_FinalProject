import 'package:flutter/material.dart';

/// Adventure-themed color palette for outdoor board sports app
class AppColors {
  // Primary gradient colors - Sunset over ocean
  static const Color primaryOrange = Color(0xFFFF6B35);
  static const Color primaryCoral = Color(0xFFFF8E72);
  static const Color accentTeal = Color(0xFF00D4AA);
  static const Color accentCyan = Color(0xFF00B4D8);
  
  // Dark theme colors
  static const Color darkNavy = Color(0xFF0D1B2A);
  static const Color darkSlate = Color(0xFF1B263B);
  
  // Light theme colors
  static const Color backgroundCream = Color(0xFFFFF8F0);
  static const Color backgroundSand = Color(0xFFFAF3E8);
  static const Color cardBackground = Color(0xFFFFFFFF);
  
  // Text colors
  static const Color textPrimary = Color(0xFF1B263B);
  static const Color textSecondary = Color(0xFF778DA9);
  static const Color textLight = Color(0xFFE0E1DD);

  // Gradient presets
  static const LinearGradient sunsetGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B35), Color(0xFFFF8E72), Color(0xFFFFAA85)],
  );

  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00B4D8), Color(0xFF00D4AA), Color(0xFF90E0EF)],
  );

  static const LinearGradient adventureGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF6B35), Color(0xFF00B4D8), Color(0xFF00D4AA)],
  );

  // Vibrant colors for each board sport type
  static const List<Color> classColors = [
    Color(0xFF06D6A0), // Bodyboard - Mint Green (ocean foam)
    Color(0xFFD4A373), // Longboard - Warm Wood
    Color(0xFF2D6A4F), // Mountainboard - Forest Green
    Color(0xFF48CAE4), // Paddleboard - Sky Blue
    Color(0xFFFFB703), // Sandboard - Golden Sand
    Color(0xFFE63946), // Skateboard - Bold Red
    Color(0xFF457B9D), // Skimboard - Ocean Blue
    Color(0xFF90E0EF), // Snowboard - Ice Blue
    Color(0xFF00B4D8), // Surfboard - Turquoise
    Color(0xFF7209B7), // Wakeboard - Electric Purple
  ];

  // Outdoor board sport types matching labels.txt
  static const List<String> classNames = [
    'Bodyboard',
    'Longboard',
    'Mountainboard',
    'Paddleboard',
    'Sandboard',
    'Skateboard',
    'Skimboard',
    'Snowboard',
    'Surfboard',
    'Wakeboard',
  ];

  // Image paths matching actual asset filenames
  static const List<String> classImages = [
    'assets/images/bodyboard.png',
    'assets/images/longboard.png',
    'assets/images/Mountainboard.png',
    'assets/images/PaddleBoard.png',
    'assets/images/sandboard.png',
    'assets/images/skateboard.png',
    'assets/images/skimboard.png',
    'assets/images/snowboard.png',
    'assets/images/surfboard.png',
    'assets/images/wakeboard.png',
  ];

  /// Get image path for a class index
  static String getImagePath(int index) {
    if (index >= 0 && index < classImages.length) {
      return classImages[index];
    }
    return classImages[0];
  }
}

/// Custom theme data for the app
class AppTheme {
  static ThemeData get lightTheme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primaryOrange,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppColors.backgroundCream,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      foregroundColor: AppColors.textPrimary,
      titleTextStyle: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      color: AppColors.cardBackground,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primaryOrange,
        side: const BorderSide(color: AppColors.primaryOrange, width: 2),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      elevation: 0,
      height: 70,
      indicatorColor: AppColors.primaryOrange.withOpacity(0.15),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryOrange,
          );
        }
        return const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(
            color: AppColors.primaryOrange,
            size: 26,
          );
        }
        return const IconThemeData(
          color: AppColors.textSecondary,
          size: 24,
        );
      }),
    ),
  );
}
