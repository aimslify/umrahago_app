import 'dart:io';
import 'package:flutter/material.dart';
import 'crescent_mosque_logo.dart';

// Global ValueNotifier to dynamically update top-right profile avatar across the app
final ValueNotifier<File?> globalProfileImageNotifier = ValueNotifier<File?>(null);

class UmrahAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String currentLocation;
  final VoidCallback onLocationTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onAgentPortalTap;
  final int notificationCount;
  final bool isAgentMode;
  final File? profileImageFile;
  final String? profileImageUrl;

  const UmrahAppBar({
    super.key,
    required this.currentLocation,
    required this.onLocationTap,
    this.onNotificationTap,
    this.onAgentPortalTap,
    this.notificationCount = 0,
    this.isAgentMode = false,
    this.profileImageFile,
    this.profileImageUrl,
  });

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFAF7F2), // Warm Cream Ivory Background
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 4,
        bottom: 8,
        left: 12,
        right: 12,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Center: Logo1 Image + Title for Agent Mode or Crescent Mosque Logo + Title for Pilgrim Mode
          if (isAgentMode)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/logo1.png',
                  height: 36,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const CrescentMosqueLogo(size: 40),
                ),
                const SizedBox(width: 8),
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'UmrahaGO ',
                        style: TextStyle(
                          color: Color(0xFF064E3B), // Deep Royal Emerald
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                      TextSpan(
                        text: 'Agent',
                        style: TextStyle(
                          color: Color(0xFFB45309), // Warm Metallic Gold
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CrescentMosqueLogo(size: 44),
                const SizedBox(width: 8),
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Umraha',
                        style: TextStyle(
                          color: Color(0xFF064E3B), // Deep Royal Emerald
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                      TextSpan(
                        text: 'GO',
                        style: TextStyle(
                          color: Color(0xFFB45309), // Warm Metallic Gold
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

          // Right Side: Optional Agent Portal Switch Button
          if (onAgentPortalTap != null)
            Positioned(
              right: 0,
              child: InkWell(
                onTap: onAgentPortalTap,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF064E3B), Color(0xFF047857)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: const Color(0xFFD4AF37), width: 1.0),
                    boxShadow: [
                      BoxShadow(
                        color:
                            const Color(0xFF064E3B).withValues(alpha: 0.25),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.business_center_rounded,
                          color: Color(0xFFEAA72A), size: 14),
                      SizedBox(width: 5),
                      Text(
                        'Agent Portal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
