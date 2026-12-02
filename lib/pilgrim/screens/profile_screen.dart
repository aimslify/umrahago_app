import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user_role.dart';
import '../../screens/faq_screen.dart';
import '../../screens/login_screen.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/three_d_dual_color_button.dart';
import '../../widgets/umrah_app_bar.dart';

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onViewAllBookingsTap;
  final UserRole currentRole;
  final ValueChanged<UserRole>? onSwitchRole;
  final Map<String, dynamic>? userData;

  const ProfileScreen({
    super.key,
    this.onViewAllBookingsTap,
    this.currentRole = UserRole.pilgrimUser,
    this.onSwitchRole,
    this.userData,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _userName = 'Mohammed Farooq';
  String _userMobile = '+91 98765 43210';
  String _userEmail = 'farooq@gmail.com';
  String _userCity = 'Mumbai, Maharashtra';
  String _profileImageUrl =
      'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=400';
  File? _profileImageFile;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userData != oldWidget.userData) {
      _loadProfileData();
    }
  }

  void _loadProfileData() {
    if (widget.userData != null) {
      setState(() {
        final firstName = (widget.userData?['first_name'] ?? '').toString();
        final lastName = (widget.userData?['last_name'] ?? '').toString();
        final combinedName = '$firstName $lastName'.trim();

        if (combinedName.isNotEmpty) {
          _userName = combinedName;
        } else if (widget.userData?['full_name'] != null &&
            widget.userData!['full_name'].toString().isNotEmpty) {
          _userName = widget.userData!['full_name'].toString();
        }

        final mobileVal = (widget.userData?['mobile'] ??
                widget.userData?['mobile_or_email'] ??
                '')
            .toString();
        if (mobileVal.isNotEmpty) {
          _userMobile = mobileVal;
        }

        final emailVal = (widget.userData?['email'] ?? '').toString();
        if (emailVal.isNotEmpty) {
          _userEmail = emailVal;
        }

        final cityVal = (widget.userData?['city'] ??
                widget.userData?['departure_city'] ??
                '')
            .toString();
        final stateVal = (widget.userData?['state'] ?? '').toString();

        if (cityVal.isNotEmpty && stateVal.isNotEmpty) {
          _userCity = '$cityVal, $stateVal';
        } else if (cityVal.isNotEmpty) {
          _userCity = cityVal;
        } else if (stateVal.isNotEmpty) {
          _userCity = stateVal;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest =
        widget.userData?['is_guest'] == true || widget.userData == null;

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
                    if (isGuest) ...[
                      _buildGuestProfileView(context),
                      const SizedBox(height: 16),
                    ] else ...[
                      // User Profile Card (Acoustic Light Green Elegant)
                      _buildUserProfileCard(context),
                      const SizedBox(height: 16),

                      // Account Settings List Card
                      _buildAccountSettingsCard(context),
                      const SizedBox(height: 16),
                    ],

                    // Help & Support List Card
                    _buildHelpSupportCard(context),

                    const SizedBox(height: 16),

                    // 24/7 Support Button
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: AppColors.primary,
                              content: Text(
                                  'Connecting to UmrahaGo 24/7 Support...'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.headset_mic_rounded,
                            color: Colors.white, size: 18),
                        label: const Text('24/7 Support'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                          textStyle: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),

                    if (!isGuest) ...[
                      const SizedBox(height: 16),

                      // Modern Minimalist Short & Sweet Log Out Button
                      _buildLogoutButton(context),
                    ],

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

  Widget _buildGuestProfileView(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.royalGold.withValues(alpha: 0.40),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.islamicMist,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Welcome, Guest Pilgrim!',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Log in or register your account to view your bookings, download Umrah visas, manage payment receipts, and save favorite packages.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ThreeDDualColorButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
            text: 'Log In / Register Account',
            icon: Icons.login_rounded,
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
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar Circle
              InkWell(
                onTap: () => _showProfilePhotoOptions(context),
                borderRadius: BorderRadius.circular(38),
                child: Stack(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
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
                        borderRadius: BorderRadius.circular(34),
                        child: _profileImageFile != null
                            ? Image.file(
                                _profileImageFile!,
                                fit: BoxFit.cover,
                                width: 68,
                                height: 68,
                              )
                            : Image.network(
                                _profileImageUrl,
                                fit: BoxFit.cover,
                                width: 68,
                                height: 68,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  color: const Color(0xFF1E293B),
                                  child: const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                    size: 34,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(4),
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

              // Dynamic Name, Mobile, Email & City
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _userName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.phone_android_rounded,
                          color: Color(0xFF064E3B),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            _userMobile,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.mail_outline_rounded,
                          color: Color(0xFF064E3B),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            _userEmail,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_rounded,
                          color: Color(0xFF064E3B),
                          size: 13,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            _userCity,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFF86EFAC)),
          const SizedBox(height: 10),

          // Pilgrim Stats Summary Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPilgrimStatPill('2 Booked Trips', 'Past Journeys'),
              Container(height: 20, width: 1, color: const Color(0xFF86EFAC)),
              _buildPilgrimStatPill('4 Wishlist Packages', 'Saved Packages'),
              Container(height: 20, width: 1, color: const Color(0xFF86EFAC)),
              _buildPilgrimStatPill('Verified Pilgrim ✓', 'KSA Ready'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPilgrimStatPill(String title, String subtitle) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF064E3B),
            fontSize: 11.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFFB45309),
            fontSize: 9.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Personal Information Edit Modal
  void _showEditPersonalDataModal(BuildContext context) {
    final nameController = TextEditingController(text: _userName);
    final mobileController = TextEditingController(text: _userMobile);
    final emailController = TextEditingController(text: _userEmail);
    final cityController = TextEditingController(text: _userCity);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.edit_note_rounded,
                            color: Color(0xFF064E3B), size: 24),
                        SizedBox(width: 8),
                        Text(
                          'Edit Pilgrim Information',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: Color(0xFF6B7280), size: 20),
                      onPressed: () => Navigator.pop(modalContext),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Name
                const Text('Full Name',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B))),
                const SizedBox(height: 6),
                TextFormField(
                  controller: nameController,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                  decoration: _buildModalInputDecoration(
                      hint: 'Full Name', icon: Icons.person_outline_rounded),
                ),
                const SizedBox(height: 12),

                // Mobile Number
                const Text('Mobile Number',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B))),
                const SizedBox(height: 6),
                TextFormField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                  decoration: _buildModalInputDecoration(
                      hint: 'Mobile Number',
                      icon: Icons.phone_android_rounded),
                ),
                const SizedBox(height: 12),

                // Email Address
                const Text('Email Address',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B))),
                const SizedBox(height: 6),
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                  decoration: _buildModalInputDecoration(
                      hint: 'Email Address', icon: Icons.mail_outline_rounded),
                ),
                const SizedBox(height: 12),

                // Departure City
                const Text('Home / Departure City',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B))),
                const SizedBox(height: 6),
                TextFormField(
                  controller: cityController,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                  decoration: _buildModalInputDecoration(
                      hint: 'Departure City',
                      icon: Icons.location_city_rounded),
                ),
                const SizedBox(height: 20),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _userName = nameController.text.trim();
                        _userMobile = mobileController.text.trim();
                        _userEmail = emailController.text.trim();
                        _userCity = cityController.text.trim();
                      });
                      Navigator.pop(modalContext);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: Color(0xFF064E3B),
                          content: Text(
                              '🎉 Pilgrim Profile Updated Successfully!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.check_circle_rounded,
                        color: Color(0xFFD4AF37), size: 20),
                    label: const Text(
                      'Save Profile Changes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  InputDecoration _buildModalInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 18),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF064E3B)),
      ),
    );
  }

  void _showEnvironmentSwitcherModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Material(
              color: Colors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: Container(
                padding: const EdgeInsets.all(22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.dns_rounded,
                                color: Color(0xFF064E3B), size: 22),
                            SizedBox(width: 8),
                            Text(
                              'Select Backend API Target',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF064E3B),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Color(0xFF6B7280), size: 20),
                          onPressed: () => Navigator.pop(modalContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ListTile(
                      leading: Icon(
                        Icons.developer_board_rounded,
                        color: ApiService.currentEnvironment ==
                                AppEnvironment.localXampp
                            ? const Color(0xFF064E3B)
                            : const Color(0xFF6B7280),
                      ),
                      title: const Text('Local XAMPP Development Server',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13.5)),
                      subtitle: Text(
                          'http://localhost:8080/umrahago_api • Local PHP/MySQL',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: ApiService.currentEnvironment ==
                                      AppEnvironment.localXampp
                                  ? const Color(0xFF064E3B)
                                  : const Color(0xFF6B7280))),
                      trailing: ApiService.currentEnvironment ==
                              AppEnvironment.localXampp
                          ? const Icon(Icons.check_circle_rounded,
                              color: Color(0xFF064E3B), size: 20)
                          : null,
                      onTap: () async {
                        await ApiService.switchEnvironment(
                            AppEnvironment.localXampp);
                        setState(() {});
                        Navigator.pop(modalContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Color(0xFF064E3B),
                            content: Text(
                                '🟢 Switched to Local XAMPP PHP API (Port 8080)'),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF3F4F6)),
                    ListTile(
                      leading: Icon(
                        Icons.computer_rounded,
                        color: ApiService.currentEnvironment ==
                                AppEnvironment.localFlask
                            ? const Color(0xFF064E3B)
                            : const Color(0xFF6B7280),
                      ),
                      title: const Text('Local Flask Development Server',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13.5)),
                      subtitle: Text(
                          '${ApiService.localFlaskUrl} • Local Python/Flask',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: ApiService.currentEnvironment ==
                                      AppEnvironment.localFlask
                                  ? const Color(0xFF064E3B)
                                  : const Color(0xFF6B7280))),
                      trailing: ApiService.currentEnvironment ==
                              AppEnvironment.localFlask
                          ? const Icon(Icons.check_circle_rounded,
                              color: Color(0xFF064E3B), size: 20)
                          : null,
                      onTap: () async {
                        await ApiService.switchEnvironment(
                            AppEnvironment.localFlask);
                        setState(() {});
                        Navigator.pop(modalContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Color(0xFF064E3B),
                            content: Text(
                                '🔵 Switched to Local Flask API (Port 5000)'),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFF3F4F6)),
                    ListTile(
                      leading: Icon(
                        Icons.cloud_done_rounded,
                        color: ApiService.currentEnvironment ==
                                AppEnvironment.production
                            ? const Color(0xFFB45309)
                            : const Color(0xFF6B7280),
                      ),
                      title: const Text('Production VPS Server',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 13.5)),
                      subtitle: Text(
                          'https://api.umrahago.com • Live Production',
                          style: TextStyle(
                              fontSize: 11.5,
                              color: ApiService.currentEnvironment ==
                                      AppEnvironment.production
                                  ? const Color(0xFFB45309)
                                  : const Color(0xFF6B7280))),
                      trailing: ApiService.currentEnvironment ==
                              AppEnvironment.production
                          ? const Icon(Icons.check_circle_rounded,
                              color: Color(0xFFB45309), size: 20)
                          : null,
                      onTap: () async {
                        await ApiService.switchEnvironment(
                            AppEnvironment.production);
                        setState(() {});
                        Navigator.pop(modalContext);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Color(0xFFB45309),
                            content: Text(
                                '🟡 Switched to Production VPS (api.umrahago.com)'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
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
              icon: Icons.dns_outlined,
              title: 'API Target Environment',
              subtitle:
                  'Target: ${ApiService.currentEnvironment.name.toUpperCase()} (${ApiService.activeBaseUrl})',
              onTap: () => _showEnvironmentSwitcherModal(context),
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

  Future<void> _pickProfileImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );

      if (pickedFile != null && mounted) {
        final imageFile = File(pickedFile.path);
        setState(() {
          _profileImageFile = imageFile;
        });
        globalProfileImageNotifier.value = imageFile;

        // Upload photo to backend server /assets/profiles/
        final uploadedUrl = await ApiService.uploadProfileAvatar(imageFile);

        if (mounted) {
          final msg = (uploadedUrl != null && uploadedUrl.isNotEmpty)
              ? '🎉 Profile photo uploaded & saved to server!'
              : '🎉 Profile photo updated locally!';

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF064E3B),
              duration: const Duration(seconds: 3),
              content: Text(msg),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text('Failed to pick photo: $e'),
          ),
        );
      }
    }
  }

  void _showProfilePhotoOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return Material(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: const [
                        Icon(Icons.camera_enhance_rounded,
                            color: Color(0xFF064E3B), size: 22),
                        SizedBox(width: 8),
                        Text(
                          'Update Profile Photo',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded,
                          color: Color(0xFF6B7280), size: 20),
                      onPressed: () => Navigator.pop(modalContext),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const Icon(Icons.camera_alt_rounded,
                      color: Color(0xFF064E3B)),
                  title: const Text('Capture via Camera',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13.5)),
                  subtitle: const Text('Take a photo using device camera',
                      style: TextStyle(fontSize: 11.5)),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _pickProfileImage(ImageSource.camera);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF3F4F6)),
                ListTile(
                  leading: const Icon(Icons.photo_library_rounded,
                      color: Color(0xFF064E3B)),
                  title: const Text('Upload from Gallery',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13.5)),
                  subtitle: const Text('Choose a photo from device storage',
                      style: TextStyle(fontSize: 11.5)),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _pickProfileImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
