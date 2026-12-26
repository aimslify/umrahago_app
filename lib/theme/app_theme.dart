import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  // Primary & Secondary Emerald Greens
  static const Color primary = Color(0xFF064E3B);       // Deep Emerald (#064E3B)
  static const Color secondary = Color(0xFF047857);     // Islamic Green (#047857)
  static const Color emerald = Color(0xFF059669);       // Emerald (#059669)
  static const Color success = Color(0xFF10B981);       // Fresh Green (#10B981)

  // Golds
  static const Color accent = Color(0xFFC5A253);        // Champagne Gold (#C5A253)
  static const Color royalGold = Color(0xFFD4AF37);     // Royal Gold (#D4AF37)

  // Warm Creamy Ivory Background & Surfaces
  static const Color background = Color(0xFFFAF7F2);    // Warm Creamy Ivory (#FAF7F2)
  static const Color surface = Color(0xFFFFFFFF);       // White Surface (#FFFFFF)
  static const Color softGreen = Color(0xFFE5D5C5);     // Champagne Gold Accent (#E5D5C5)
  static const Color islamicMist = Color(0xFFF7F3EC);   // Soft Creamy Mist (#F7F3EC)
  static const Color mutedGreen = Color(0xFF6B8E72);    // Muted Green (#6B8E72)
  static const Color softOlive = Color(0xFFA7C4A0);     // Soft Olive (#A7C4A0)

  // Typography
  static const Color textPrimary = Color(0xFF173B2B);   // Primary Dark Emerald (#173B2B)
  static const Color textSecondary = Color(0xFF64756A); // Secondary Muted Slate (#64756A)
  static const Color borderLight = Color(0xFFE5E7EB);   // Border Light

  // Glossy Gradients
  static const LinearGradient glossyGold = LinearGradient(
    colors: [Color(0xFFFFF0A5), Color(0xFFD4AF37), Color(0xFFB89233)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glossyEmerald = LinearGradient(
    colors: [Color(0xFF0D7A5D), Color(0xFF064E3B), Color(0xFF032B20)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient glossyOverlay = LinearGradient(
    colors: [Colors.white38, Colors.transparent],
    begin: Alignment.topCenter,
    end: Alignment.center,
  );
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    fontFamily: 'Roboto',
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.royalGold,
      surface: AppColors.surface,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        side: const BorderSide(color: AppColors.primary),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.background,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.softGreen),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.softGreen),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.borderLight),
      ),
    ),
  );
}

/// Centers content with a max width on tablets/foldables while staying full-width on phones.
class ResponsiveBox extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveBox({
    super.key,
    required this.child,
    this.maxWidth = 720,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}