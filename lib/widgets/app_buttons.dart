import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Official Modern App Buttons Component Library
/// Implements Primary, Secondary, Tertiary, Outline, Ghost, Toggle, and Icon Buttons
/// with strict typography rules (Bold 700 for Primary, SemiBold 600 for Secondary, Medium 500 for Tertiary/Outline).
class AppButtons {
  /// 1. Primary Button (Main action, e.g. Book Now ➔, Continue)
  static Widget primary({
    required VoidCallback? onPressed,
    required String text,
    IconData? icon,
    bool isLoading = false,
    double height = 48.0,
    double? width,
    double borderRadius = 28.0,
  }) {
    return SizedBox(
      height: height,
      width: width,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 3,
          shadowColor: AppColors.primary.withValues(alpha: 0.35),
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
              )
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700, // Bold (700)
                        color: Colors.white,
                        letterSpacing: 0.2,
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: 6),
                      Icon(icon, size: 18, color: Colors.white),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  /// 2. Secondary Button (Alternative action, e.g. Learn More ➔)
  static Widget secondary({
    required VoidCallback? onPressed,
    required String text,
    IconData? icon = Icons.arrow_forward_rounded,
    double height = 48.0,
    double? width,
    double borderRadius = 28.0,
  }) {
    return SizedBox(
      height: height,
      width: width,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600, // SemiBold (600)
                color: AppColors.primary,
                letterSpacing: 0.2,
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 8),
              Icon(icon, size: 18, color: AppColors.primary),
            ],
          ],
        ),
      ),
    );
  }

  /// 3. Tertiary (Text) Button (Subtle action, e.g. Skip for Now)
  static Widget tertiary({
    required VoidCallback? onPressed,
    required String text,
    bool isUnderlined = true,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w600, // Medium / SemiBold (500 - 600)
          color: AppColors.primary,
          decoration:
              isUnderlined ? TextDecoration.underline : TextDecoration.none,
          decorationColor: AppColors.primary,
        ),
      ),
    );
  }

  /// 4. Outline Button (Clean, minimal action, e.g. 📅 Select Date)
  static Widget outline({
    required VoidCallback? onPressed,
    required String text,
    IconData? icon,
    double height = 44.0,
    double borderRadius = 16.0,
  }) {
    return SizedBox(
      height: height,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon != null
            ? Icon(icon, size: 16, color: AppColors.textPrimary)
            : const SizedBox.shrink(),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500, // Medium (500)
            color: AppColors.textPrimary,
          ),
        ),
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.borderLight, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),
    );
  }

  /// 5. Ghost Button (Very light / transparent style, e.g. ▶ Watch Video)
  static Widget ghost({
    required VoidCallback? onPressed,
    required String text,
    IconData? icon,
    double height = 44.0,
    double borderRadius = 16.0,
  }) {
    return SizedBox(
      height: height,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: icon != null
            ? Icon(icon, size: 18, color: AppColors.primary)
            : const SizedBox.shrink(),
        label: Text(
          text,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600, // SemiBold (600)
            color: AppColors.primary,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.islamicMist,
          foregroundColor: AppColors.primary,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
      ),
    );
  }

  /// 6. Toggle Button Row (Switch between options, e.g. Economy / Standard / Premium)
  static Widget toggleRow({
    required List<String> options,
    required String selectedOption,
    required ValueChanged<String> onSelected,
  }) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.islamicMist,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: options.map((option) {
          final isSelected = option == selectedOption;
          return GestureDetector(
            onTap: () => onSelected(option),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : AppColors.textPrimary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
