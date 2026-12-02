import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A premium 3D dual-color (light & dark shade) button widget with tactile press animation,
/// physical 3D base depth extrusion, and top light reflection bevels.
class ThreeDDualColorButton extends StatefulWidget {
  final VoidCallback? onPressed;
  final bool isLoading;
  final String text;
  final IconData? icon;
  final double height;
  final double borderRadius;
  final Color lightColor;
  final Color darkColor;
  final Color darkBaseColor;
  final Color iconColor;
  final Color textColor;

  const ThreeDDualColorButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    required this.text,
    this.icon,
    this.height = 52.0,
    this.borderRadius = 28.0,
    this.lightColor = const Color(0xFF10B981), // Light Emerald
    this.darkColor = const Color(0xFF064E3B),  // Deep Emerald
    this.darkBaseColor = const Color(0xFF022B1E), // 3D Base Dark Extrusion
    this.iconColor = const Color(0xFFFFF0A5), // Champagne Gold
    this.textColor = Colors.white,
  });

  @override
  State<ThreeDDualColorButton> createState() => _ThreeDDualColorButtonState();
}

class _ThreeDDualColorButtonState extends State<ThreeDDualColorButton> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() => _isPressed = true);
    HapticFeedback.lightImpact();
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onPressed == null || widget.isLoading) return;
    setState(() => _isPressed = false);
    widget.onPressed!();
  }

  void _handleTapCancel() {
    if (_isPressed) {
      setState(() => _isPressed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const double depth = 6.0;
    const double pressedOffset = 4.0;
    final bool isDisabled = widget.onPressed == null;

    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOutCubic,
        height: widget.height + depth,
        width: double.infinity,
        child: Stack(
          children: [
            // 1. Bottom Dark Base Layer (3D Extrusion Shadow Block)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              top: depth,
              child: Container(
                decoration: BoxDecoration(
                  color: isDisabled
                      ? Colors.grey.shade700
                      : widget.darkBaseColor,
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.40),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),

            // 2. Front Dual-Color Top Face Container (Depresses on press)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 80),
              curve: Curves.easeOutCubic,
              left: 0,
              right: 0,
              top: _isPressed ? pressedOffset : 0,
              bottom: _isPressed ? (depth - pressedOffset) : depth,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  gradient: isDisabled
                      ? LinearGradient(
                          colors: [
                            Colors.grey.shade400,
                            Colors.grey.shade600,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        )
                      : LinearGradient(
                          colors: [
                            widget.lightColor,
                            widget.darkColor,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                  boxShadow: _isPressed
                      ? []
                      : [
                          BoxShadow(
                            color: widget.lightColor.withValues(alpha: 0.30),
                            blurRadius: 8,
                            offset: const Offset(0, -2),
                          ),
                        ],
                ),
                child: Center(
                  child: widget.isLoading
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: widget.iconColor,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (widget.icon != null) ...[
                              Icon(
                                widget.icon,
                                color: widget.iconColor,
                                size: 22,
                              ),
                              const SizedBox(width: 10),
                            ],
                            Text(
                              widget.text,
                              style: TextStyle(
                                color: widget.textColor,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                                shadows: [
                                  Shadow(
                                    color: Colors.black.withValues(alpha: 0.35),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
