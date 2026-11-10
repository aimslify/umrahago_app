import 'package:flutter/material.dart';

class AppColors {
  // Primary & Secondary Emerald Greens
  static const Color primary = Color(0xFF064E3B);       // Deep Emerald (#064E3B)
  static const Color secondary = Color(0xFF047857);     // Islamic Green (#047857)
  static const Color emerald = Color(0xFF059669);       // Emerald (#059669)
  static const Color success = Color(0xFF10B981);       // Fresh Green (#10B981)

  // Golds
  static const Color accent = Color(0xFFC5A253);        // Champagne Gold (#C5A253)
  static const Color royalGold = Color(0xFFD4AF37);     // Royal Gold (#D4AF37)

  // Clean White Background & Surfaces (Replaced Cream with White)
  static const Color background = Color(0xFFFAFAFA);    // Clean White Background (#FAFAFA)
  static const Color surface = Color(0xFFFFFFFF);       // White Surface (#FFFFFF)
  static const Color softGreen = Color(0xFFD1E7D5);     // Mint Soft Green (#D1E7D5)
  static const Color islamicMist = Color(0xFFF4F9F6);   // Soft Light Green Mist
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
