import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';

/// Shows an animated, glassmorphism confirmation modal on screen with smooth entrance & exit animations.
Future<void> showAnimatedConfirmationModal(
  BuildContext context, {
  required String title,
  required String message,
  required IconData icon,
  required Color iconColor,
  required Color primaryColor,
  String buttonText = 'Got it',
  VoidCallback? onConfirm,
}) async {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'ConfirmationModal',
    barrierColor: Colors.black.withValues(alpha: 0.55),
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, animation, secondaryAnimation) {
      return const SizedBox.shrink();
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curve = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: 6.0 * animation.value,
          sigmaY: 6.0 * animation.value,
        ),
        child: ScaleTransition(
          scale: curve,
          child: FadeTransition(
            opacity: animation,
            child: _AnimatedConfirmationDialogContent(
              title: title,
              message: message,
              icon: icon,
              iconColor: iconColor,
              primaryColor: primaryColor,
              buttonText: buttonText,
              onConfirm: onConfirm,
            ),
          ),
        ),
      );
    },
  );
}

class _AnimatedConfirmationDialogContent extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final Color iconColor;
  final Color primaryColor;
  final String buttonText;
  final VoidCallback? onConfirm;

  const _AnimatedConfirmationDialogContent({
    required this.title,
    required this.message,
    required this.icon,
    required this.iconColor,
    required this.primaryColor,
    required this.buttonText,
    this.onConfirm,
  });

  @override
  State<_AnimatedConfirmationDialogContent> createState() =>
      __AnimatedConfirmationDialogContentState();
}

class __AnimatedConfirmationDialogContentState
    extends State<_AnimatedConfirmationDialogContent>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconPulseController;
  late Animation<double> _iconScaleAnimation;
  Timer? _autoDismissTimer;

  @override
  void initState() {
    super.initState();
    _iconPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _iconScaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(
        parent: _iconPulseController,
        curve: Curves.elasticOut,
      ),
    );

    _iconPulseController.forward();

    // Auto dismiss modal after 2.5 seconds
    _autoDismissTimer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted && Navigator.canPop(context)) {
        Navigator.pop(context);
        widget.onConfirm?.call();
      }
    });
  }

  @override
  void dispose() {
    _autoDismissTimer?.cancel();
    _iconPulseController.dispose();
    super.dispose();
  }

  void _dismiss() {
    _autoDismissTimer?.cancel();
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      widget.onConfirm?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: widget.primaryColor.withValues(alpha: 0.30),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.primaryColor.withValues(alpha: 0.20),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Glowing Icon Sphere
            ScaleTransition(
              scale: _iconScaleAnimation,
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      widget.primaryColor.withValues(alpha: 0.18),
                      widget.primaryColor.withValues(alpha: 0.06),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: widget.primaryColor.withValues(alpha: 0.40),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: widget.primaryColor.withValues(alpha: 0.25),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(
                    widget.icon,
                    color: widget.iconColor,
                    size: 38,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Title
            Text(
              widget.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.2,
              ),
            ),

            const SizedBox(height: 10),

            // Message
            Text(
              widget.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF475569),
                fontSize: 13.5,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 24),

            // Confirm / Close Action Button
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: _dismiss,
                style: ElevatedButton.styleFrom(
                  backgroundColor: widget.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  widget.buttonText,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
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
