import 'package:flutter/material.dart';
import '../../models/user_role.dart';
import '../../screens/faq_screen.dart';
import '../../screens/login_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/umrah_app_bar.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onViewAllBookingsTap;
  final UserRole currentRole;
  final ValueChanged<UserRole>? onSwitchRole;

  const ProfileScreen({
    super.key,
    this.onViewAllBookingsTap,
    this.currentRole = UserRole.pilgrimUser,
    this.onSwitchRole,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _profileImageUrl =
      'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=400';

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Same Standard Top App Bar as Home, Packages, Bookings & Wishlist
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
          ),

          // Rounded Container Body
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  children: [
                    // User Profile Card (Acoustic Light Green Elegant)
                    _buildUserProfileCard(context),

                    const SizedBox(height: 16),

                    // Account Settings List Card
                    _buildAccountSettingsCard(context),

                    const SizedBox(height: 16),

                    // Help & Support List Card
                    _buildHelpSupportCard(context),

                    const SizedBox(height: 22),

                    // Modern Minimalist Short & Sweet Log Out Button
                    _buildLogoutButton(context),

                    const SizedBox(height: 18),

                    // App Version & Embedded Aimslify Link Footer
                    _buildAppVersionFooter(),

                    const SizedBox(height: 80), // Space for floating nav bar
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // User Profile Summary Card (Acoustic Light Green Elegant)
  Widget _buildUserProfileCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F5EC), // Acoustic Light Green Soft Mint
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 3,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Clickable Circular Avatar with Camera Badge
          InkWell(
            onTap: () => _showProfilePhotoOptions(context),
            borderRadius: BorderRadius.circular(38),
            child: Stack(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.royalGold,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.royalGold.withOpacity(0.25),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(36),
                    child: _profileImageUrl.isNotEmpty
                        ? Image.network(
                            _profileImageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: const Color(0xFF1E293B),
                              child: const Icon(
                                Icons.person,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          )
                        : Container(
                            color: const Color(0xFF1E293B),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 36,
                            ),
                          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(5),
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          // Name, Phone, Email & Premium Badge
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Isaq Pasha',
                  style: TextStyle(
                    color: AppColors.textPrimary, // Dark Emerald (#173B2B)
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  '+91 98765 43210',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const Text(
                  'isaq.pasha@gmail.com',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 8),

                // Premium Member Pill
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFFDE68A),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD97706).withOpacity(0.12),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(
                        Icons.diamond_outlined,
                        color: AppColors.royalGold,
                        size: 13,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Premium Member',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 1. Account Settings List Card
  Widget _buildAccountSettingsCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            _buildSettingsTile(
              icon: Icons.person_outline,
              title: 'Personal Information',
              subtitle: 'Update name, phone & email',
              onTap: () {},
            ),
            const Divider(height: 1, indent: 50, color: AppColors.borderLight),
            _buildSettingsTile(
              icon: Icons.lock_outline,
              title: 'Security & Password',
              subtitle: 'Manage password & 2FA',
              onTap: () {},
            ),
            const Divider(height: 1, indent: 50, color: AppColors.borderLight),
            _buildSettingsTile(
              icon: Icons.notifications_none_outlined,
              title: 'Notification Preferences',
              subtitle: 'Manage alerts & push notifications',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  // 2. Help & Legal List Card
  Widget _buildHelpSupportCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            _buildSettingsTile(
              icon: Icons.headset_mic_outlined,
              title: 'Pilgrim 24/7 Support',
              subtitle: 'Chat with our travel experts',
              onTap: () {},
            ),
            const Divider(height: 1, indent: 50, color: AppColors.borderLight),
            _buildSettingsTile(
              icon: Icons.quiz_outlined,
              title: 'FAQs & Guidelines',
              subtitle: 'Umrah visa & travel FAQs',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FaqScreen(isAgentMode: false),
                  ),
                );
              },
            ),
            const Divider(height: 1, indent: 50, color: AppColors.borderLight),
            _buildSettingsTile(
              icon: Icons.policy_outlined,
              title: 'Privacy Policy & Terms',
              subtitle: 'Read terms & conditions',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  // Settings List Tile Helper
  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: AppColors.islamicMist,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 10.5,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  // Modern Minimalist Short & Sweet Log Out Button
  Widget _buildLogoutButton(BuildContext context) {
    return Center(
      child: AnimatedTouchCard(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: AppColors.primary,
              duration: Duration(seconds: 2),
              content: Text('Logged out successfully.'),
            ),
          );

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const LoginScreen(
                initialRole: UserRole.pilgrimUser,
              ),
            ),
            (route) => false,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2), // Soft Acoustic Crimson Tint
            borderRadius: BorderRadius.circular(24), // Elegant Pill Capsule Shape
            border: Border.all(
              color: const Color(0xFFFCA5A5), // Delicate Crimson Border
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDC2626).withOpacity(0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
                size: 16,
              ),
              SizedBox(width: 8),
              Text(
                'Log Out',
                style: TextStyle(
                  color: Color(0xFFDC2626),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // App Version & Embedded Aimslify Website Link Footer
  Widget _buildAppVersionFooter() {
    return Column(
      children: [
        const Text(
          'UmrahaGo v1.0.0',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Made with ',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            const Icon(
              Icons.favorite_rounded,
              color: Color(0xFFE53935),
              size: 13,
            ),
            const Text(
              ' by ',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
              ),
            ),
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppColors.primary,
                    content: Text('Opening www.aimslify.com...'),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                child: Text(
                  'Aimslify',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.primary.withOpacity(0.6),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showProfilePhotoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Profile Photo Options',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: AppColors.primary),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  setState(() {
                    _profileImageUrl =
                        'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=400';
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.primary,
                      content: Text('Profile photo updated'),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined,
                    color: AppColors.primary),
                title: const Text('Take a New Photo'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.primary,
                      content: Text('Opening camera...'),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
