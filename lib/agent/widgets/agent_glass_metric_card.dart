import 'package:flutter/material.dart';
import '../../widgets/animated_touch_card.dart';

/// Glassmorphism Metric Card Widget for Agent Dashboard
class AgentGlassMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color titleColor;
  final List<Color> bgGradientColors;
  final Color borderColor;
  final VoidCallback onTap;

  const AgentGlassMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.titleColor,
    required this.bgGradientColors,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedTouchCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: titleColor.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Center-Right Semi-Transparent Watermark Icon
            Positioned(
              right: 2,
              top: 0,
              bottom: 0,
              child: Center(
                child: Opacity(
                  opacity: 0.16,
                  child: Icon(icon, size: 38, color: titleColor),
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Centered Full Word Title
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Large Metric Value
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF0F172A), // Dark High-Contrast Slate
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
