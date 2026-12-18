import 'dart:io';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'crescent_mosque_logo.dart';

// Global ValueNotifier to dynamically update top-right profile avatar across the app
final ValueNotifier<File?> globalProfileImageNotifier = ValueNotifier<File?>(null);

class UmrahAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String currentLocation;
  final VoidCallback onLocationTap;
  final VoidCallback onNotificationTap;
  final VoidCallback? onAgentPortalTap;
  final int notificationCount;
  final bool isAgentMode;
  final File? profileImageFile;
  final String? profileImageUrl;

  const UmrahAppBar({
    super.key,
    required this.currentLocation,
    required this.onLocationTap,
    required this.onNotificationTap,
    this.onAgentPortalTap,
    this.notificationCount = 3,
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
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left: Hamburger Menu Icon ≡ in Soft Gold Circle
          InkWell(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: AppColors.primary,
                  content: Text('Menu Opened'),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE8DCCB)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.menu_rounded,
                color: Color(0xFF064E3B),
                size: 20,
              ),
            ),
          ),

          // Center: Logo & Dual-Tone Brand Name
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CrescentMosqueLogo(size: 34),
              const SizedBox(width: 6),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: isAgentMode ? 'UmrahaGO ' : 'Umraha',
                      style: const TextStyle(
                        color: Color(0xFF064E3B), // Deep Royal Emerald
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                    TextSpan(
                      text: isAgentMode ? 'Agent' : 'GO',
                      style: const TextStyle(
                        color: Color(0xFFB45309), // Warm Metallic Gold
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Right: Agent Portal Button + Bell Notification Icon
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (onAgentPortalTap != null) ...[
                InkWell(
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
                const SizedBox(width: 8),
              ],
              InkWell(
                onTap: onNotificationTap,
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE8DCCB)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.notifications_none_rounded,
                        color: Color(0xFF064E3B),
                        size: 20,
                      ),
                    ),
                    if (notificationCount > 0)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Container(
                          padding: const EdgeInsets.all(3.5),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDC2626),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.5),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 15,
                            minHeight: 15,
                          ),
                          child: Text(
                            '$notificationCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
