import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/user_role.dart';
import '../../screens/faq_screen.dart';
import '../../screens/privacy_terms_screen.dart';
import '../../screens/main_navigation_screen.dart';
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
  final ValueChanged<Map<String, dynamic>?>? onAuthChanged;

  const ProfileScreen({
    super.key,
    this.onViewAllBookingsTap,
    this.currentRole = UserRole.pilgrimUser,
    this.onSwitchRole,
    this.userData,
    this.onAuthChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _localAccountOverride;
  bool _loggedOutLocally = false;

  String _userName = 'Pilgrim';
  String _userMobile = '';
  String _userEmail = '';
  String _userCity = '';
  String _userState = '';
  String? _profilePicRelPath; // NULL -> renders Smart Initials Badge!
  File? _profileImageFile;
  bool _isSavingProfile = false;

  @override
  void initState() {
    super.initState();
    _syncFromPropsOrBackend();
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userData != oldWidget.userData) {
      _loggedOutLocally = false;
      _localAccountOverride = null;
      _syncFromPropsOrBackend();
    }
  }

  bool get _isGuest {
    if (_loggedOutLocally) return true;
    final activeMap = _localAccountOverride ?? widget.userData;
    return activeMap == null || activeMap['is_guest'] == true;
  }

  Future<void> _syncFromPropsOrBackend() async {
    final source = _localAccountOverride ?? widget.userData;
    if (source != null && source['is_guest'] != true) {
      _applyUserMap(source);
    } else if (await ApiService.isLoggedIn(role: 'pilgrim')) {
      final remote = await ApiService.fetchUserProfile();
      if (remote != null && mounted) {
        setState(() {
          _loggedOutLocally = false;
          _localAccountOverride = {...remote, 'is_guest': false};
        });
        _applyUserMap(remote);
      }
    }
  }

  void _applyUserMap(Map<String, dynamic> map) {
    final firstName = (map['first_name'] ?? '').toString();
    final lastName = (map['last_name'] ?? '').toString();
    final combined = '$firstName $lastName'.trim();
    final fullName = (map['full_name'] ?? '').toString().trim();

    final rawPic = (map['profile_pic_url'] ?? '').toString().trim();

    setState(() {
      _userName = fullName.isNotEmpty
          ? fullName
          : (combined.isNotEmpty ? combined : 'Pilgrim');
      _userMobile =
          (map['mobile'] ?? map['mobile_or_email'] ?? '').toString().trim();
      _userEmail = (map['email'] ?? '').toString().trim();
      _userCity =
          (map['city'] ?? map['departure_city'] ?? '').toString().trim();
      _userState = (map['state'] ?? '').toString().trim();
      _profilePicRelPath = rawPic.isNotEmpty ? rawPic : null;
    });
  }

  String get _formattedLocation {
    if (_userCity.isNotEmpty && _userState.isNotEmpty) {
      return '$_userCity, $_userState';
    }
    if (_userCity.isNotEmpty) return _userCity;
    if (_userState.isNotEmpty) return _userState;
    return 'India';
  }

  Future<void> _launchExternalUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('Opening $url...'),
          ),
        );
      }
    }
  }

  Future<void> _handleGuestSignIn(BuildContext context) async {
    final userObj = await MainNavigationScreen.showQuickOtpDialog(
      context,
      isAgentLogin: false,
    );
    if (!mounted) return;
    if (userObj != null) {
      setState(() {
        _loggedOutLocally = false;
        _localAccountOverride = {...userObj, 'is_guest': false};
      });
      _applyUserMap(userObj);
      widget.onAuthChanged?.call(userObj);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          content: Text(
            'Welcome, ${userObj['full_name'] ?? 'Pilgrim'}! Profile & wishlist synced.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = _isGuest;

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          UmrahAppBar(
            currentLocation: _userCity.isNotEmpty
                ? '$_userCity, India'
                : 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: isGuest ? 0 : 2,
          ),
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
                      _buildUserProfileCard(context),
                      const SizedBox(height: 16),
                    ],

                    _buildHelpSupportCard(context),
                    const SizedBox(height: 16),

                    _buildSocialMediaCard(context),
                    const SizedBox(height: 16),

                    // Travel Agent Partner Portal Section (Directly above Logout)
                    _buildAgentPortalCard(context),
                    const SizedBox(height: 16),

                    if (!isGuest) ...[
                      _buildLogoutButton(context),
                      const SizedBox(height: 16),
                    ],

                    _buildAppVersionFooter(context),
                    const SizedBox(height: 80),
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
            'Sign in with your mobile number (zero passwords!) to track your enquiries & bookings and sync your saved wishlist across devices.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ThreeDDualColorButton(
            onPressed: () => _handleGuestSignIn(context),
            text: 'Quick Sign In via OTP',
            icon: Icons.login_rounded,
          ),
        ],
      ),
    );
  }

  /// Renders Custom Photo OR Emerald-and-Gold Smart Initials Badge (`IS`) when `profile_pic_url == null`
  Widget _buildAvatarContent() {
    if (_profileImageFile != null) {
      return Image.file(
        _profileImageFile!,
        fit: BoxFit.cover,
        width: 76,
        height: 76,
      );
    }

    if (_profilePicRelPath != null && _profilePicRelPath!.isNotEmpty) {
      final fullUrl = ApiService.getImageUrl(_profilePicRelPath);
      return CachedNetworkImage(
        imageUrl: fullUrl,
        fit: BoxFit.cover,
        width: 76,
        height: 76,
        placeholder: (context, url) => _buildSmartInitialsCircle(),
        errorWidget: (context, url, error) => _buildSmartInitialsCircle(),
      );
    }

    return _buildSmartInitialsCircle();
  }

  Widget _buildSmartInitialsCircle() {
    final initials = ApiService.computeSmartInitials(_userName);
    return Container(
      width: 76,
      height: 76,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D7A5D), Color(0xFF064E3B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: Color(0xFFFDE68A),
          fontSize: 26,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildUserProfileCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F5EC),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // 1. Centered Avatar / Smart Initials Badge
          InkWell(
            onTap: () => _showProfilePhotoOptions(context),
            borderRadius: BorderRadius.circular(42),
            child: Stack(
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.royalGold,
                      width: 2.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.royalGold.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(38),
                    child: _buildAvatarContent(),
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
                      size: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // 2. Centered Name
          Text(
            _userName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: 6),

          // 3. Centered Verified Mobile & Location
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [
              const Icon(
                Icons.phone_android_rounded,
                color: Color(0xFF064E3B),
                size: 14,
              ),
              Text(
                _userMobile.startsWith('+91')
                    ? _userMobile
                    : '+91 $_userMobile',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  '•',
                  style: TextStyle(
                    color: Color(0xFF064E3B),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
              const Icon(
                Icons.location_on_rounded,
                color: Color(0xFF064E3B),
                size: 14,
              ),
              Text(
                _formattedLocation,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          if (_userEmail.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              _userEmail,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
              ),
            ),
          ],

          const SizedBox(height: 14),

          // 4. Quick Action Pills: Edit Profile + My Journeys
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              InkWell(
                onTap: () => _showEditPersonalDataModal(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF064E3B).withValues(alpha: 0.25),
                    ),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: Color(0xFF064E3B),
                      ),
                      SizedBox(width: 5),
                      Text(
                        'Edit Profile',
                        style: TextStyle(
                          color: Color(0xFF064E3B),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (widget.onViewAllBookingsTap != null) ...[
                const SizedBox(width: 10),
                InkWell(
                  onTap: widget.onViewAllBookingsTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF064E3B),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.confirmation_number_outlined,
                          size: 14,
                          color: Color(0xFFD4AF37),
                        ),
                        SizedBox(width: 5),
                        Text(
                          'My Bookings',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showEditPersonalDataModal(BuildContext context) {
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _userEmail);
    final cityController = TextEditingController(text: _userCity);
    final stateController = TextEditingController(text: _userState);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(modalContext).viewInsets.bottom,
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
                        const Row(
                          children: [
                            Icon(
                              Icons.edit_note_rounded,
                              color: Color(0xFF064E3B),
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Edit Pilgrim Profile',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF064E3B),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            color: Color(0xFF6B7280),
                            size: 20,
                          ),
                          onPressed: () => Navigator.pop(modalContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    const Text(
                      'Full Name *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: nameController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF173B2B),
                      ),
                      decoration: _buildModalInputDecoration(
                        hint: 'Enter your full name',
                        icon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Verified WhatsApp Mobile (Locked)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      initialValue: '+91 $_userMobile',
                      enabled: false,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _buildModalInputDecoration(
                        hint: 'Mobile Number',
                        icon: Icons.verified_user_outlined,
                      ),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Email Address (Optional)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF173B2B),
                      ),
                      decoration: _buildModalInputDecoration(
                        hint: 'Optional — leave blank if not needed',
                        icon: Icons.mail_outline_rounded,
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'City',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B2B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: cityController,
                                textCapitalization: TextCapitalization.words,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF173B2B),
                                ),
                                decoration: _buildModalInputDecoration(
                                  hint: 'e.g. Bengaluru',
                                  icon: Icons.location_city_rounded,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'State',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B2B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: stateController,
                                textCapitalization: TextCapitalization.words,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF173B2B),
                                ),
                                decoration: _buildModalInputDecoration(
                                  hint: 'e.g. Karnataka',
                                  icon: Icons.map_outlined,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: _isSavingProfile
                            ? null
                            : () async {
                          final newName = nameController.text.trim();
                          if (newName.isEmpty) return;

                          setModalState(() => _isSavingProfile = true);
                          final ok = await ApiService.updateUserProfile({
                            'full_name': newName,
                            'email': emailController.text.trim(),
                            'city': cityController.text.trim(),
                            'state': stateController.text.trim(),
                          });
                          setModalState(() => _isSavingProfile = false);

                          if (!mounted) return;
                          if (ok) {
                            if (!mounted) return;
                            setState(() {
                              _userName = newName;
                              _userEmail = emailController.text.trim();
                              _userCity = cityController.text.trim();
                              _userState = stateController.text.trim();
                            });
                            Navigator.pop(modalContext);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                backgroundColor: Color(0xFF064E3B),
                                content: Text(
                                  'Pilgrim profile saved to server!',
                                ),
                              ),
                            );
                          } else {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: const Color(0xFFDC2626),
                                content: Text(
                                  ApiService.lastError.isNotEmpty
                                      ? ApiService.lastError
                                      : 'Could not save profile changes.',
                                ),
                              ),
                            );
                          }
                        },
                        icon: _isSavingProfile
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(
                          Icons.check_circle_rounded,
                          color: Color(0xFFD4AF37),
                          size: 20,
                        ),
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



  Widget _buildAgentPortalCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0D7A5D), Color(0xFF064E3B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFD4AF37),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.30),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: () {
            if (widget.onSwitchRole != null) {
              widget.onSwitchRole!(UserRole.travelAgent);
            }
          },
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFF0A5), Color(0xFFEAA72A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB45309).withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Color(0xFF064E3B),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Travel Agent Portal',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Partner With Us — Login via OTP to manage packages & CRM leads.',
                        style: TextStyle(
                          color: Color(0xFFFDE68A),
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: Color(0xFFD4AF37),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelpSupportCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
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
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const PrivacyTermsScreen(isAgentMode: false),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSocialMediaCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.share_rounded, color: Color(0xFF064E3B), size: 18),
              SizedBox(width: 8),
              Text(
                'Connect with us on social media',
                style: TextStyle(
                  color: Color(0xFF064E3B),
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () =>
                      _launchExternalUrl('https://www.youtube.com/@umrahago'),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_circle_fill_rounded,
                          color: Color(0xFFFF0000),
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'YouTube',
                              style: TextStyle(
                                color: Color(0xFF991B1B),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: () =>
                      _launchExternalUrl('https://www.facebook.com/umrahago'),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFBFDBFE)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.facebook_rounded,
                          color: Color(0xFF1877F2),
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Facebook',
                              style: TextStyle(
                                color: Color(0xFF1E40AF),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: InkWell(
                  onTap: () =>
                      _launchExternalUrl('https://www.instagram.com/umrahago'),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFDF2F8),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFFBCFE8)),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.camera_alt_rounded,
                          color: Color(0xFFE4405F),
                          size: 18,
                        ),
                        SizedBox(width: 4),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Instagram',
                              style: TextStyle(
                                color: Color(0xFF9D174D),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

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

  Widget _buildLogoutButton(BuildContext context) {
    return Center(
      child: AnimatedTouchCard(
        onTap: () async {
          await ApiService.clearToken(role: 'pilgrim');
          globalProfileImageNotifier.value = null;
          if (!mounted) return;
          if (!mounted) return;
          setState(() {
            _loggedOutLocally = true;
            _localAccountOverride = null;
            _profileImageFile = null;
            _profilePicRelPath = null;
          });
          widget.onAuthChanged?.call(<String, dynamic>{'is_guest': true});
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: AppColors.primary,
              duration: Duration(seconds: 2),
              content: Text('Logged out cleanly. Continuing as Guest Pilgrim.'),
            ),
          );
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const MainNavigationScreen(
                initialRole: UserRole.pilgrimUser,
                userData: {'is_guest': true},
              ),
            ),
                (route) => false,
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
          decoration: BoxDecoration(
            color: const Color(0xFFFEF2F2),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFFCA5A5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFDC2626).withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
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

  Widget _buildAppVersionFooter(BuildContext context) {
    return Column(
      children: [
        const Text(
          'UmrahaGo v2.0.0',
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
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            const Icon(
              Icons.favorite_rounded,
              color: Color(0xFFE53935),
              size: 13,
            ),
            const Text(
              ' by ',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 11),
            ),
            InkWell(
              onTap: () => _launchExternalUrl('https://www.aimslify.com'),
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
                    decorationColor: AppColors.primary.withValues(alpha: 0.6),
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
        setState(() => _profileImageFile = imageFile);
        globalProfileImageNotifier.value = imageFile;

        final uploadedUrl = await ApiService.uploadProfileAvatar(imageFile);

        if (mounted) {
          if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
            setState(() {
              _profilePicRelPath = uploadedUrl;
              _profileImageFile = null; // Let CachedNetworkImage render server asset
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                backgroundColor: Color(0xFF064E3B),
                duration: Duration(seconds: 3),
                content: Text('Profile photo uploaded & saved to server!'),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFFB45309),
                content: Text(
                  ApiService.lastError.isNotEmpty
                      ? ApiService.lastError
                      : 'Photo preview updated locally.',
                ),
              ),
            );
          }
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

  Future<void> _removeCustomPhoto() async {
    final removed = await ApiService.removeProfileAvatar();
    if (!mounted) return;
    if (removed) {
      globalProfileImageNotifier.value = null;
      setState(() {
        _profileImageFile = null;
        _profilePicRelPath = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF064E3B),
          content: Text('Reverted to Smart Initials badge!'),
        ),
      );
    }
  }

  void _showProfilePhotoOptions(BuildContext context) {
    final hasCustomPhoto = _profileImageFile != null ||
        (_profilePicRelPath != null && _profilePicRelPath!.isNotEmpty);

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
                    const Row(
                      children: [
                        Icon(
                          Icons.camera_enhance_rounded,
                          color: Color(0xFF064E3B),
                          size: 22,
                        ),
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
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Color(0xFF6B7280),
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(modalContext),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_rounded,
                    color: Color(0xFF064E3B),
                  ),
                  title: const Text(
                    'Capture via Camera',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: const Text(
                    'Take a photo using device camera',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _pickProfileImage(ImageSource.camera);
                  },
                ),
                const Divider(height: 1, color: Color(0xFFF3F4F6)),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library_rounded,
                    color: Color(0xFF064E3B),
                  ),
                  title: const Text(
                    'Upload from Gallery',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                    ),
                  ),
                  subtitle: const Text(
                    'Choose a photo from device storage',
                    style: TextStyle(fontSize: 11.5),
                  ),
                  onTap: () {
                    Navigator.pop(modalContext);
                    _pickProfileImage(ImageSource.gallery);
                  },
                ),
                if (hasCustomPhoto) ...[
                  const Divider(height: 1, color: Color(0xFFF3F4F6)),
                  ListTile(
                    leading: const Icon(
                      Icons.delete_outline_rounded,
                      color: Color(0xFFDC2626),
                    ),
                    title: const Text(
                      'Remove Photo (Use Initials Badge)',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: Color(0xFFDC2626),
                      ),
                    ),
                    subtitle: const Text(
                      'Deletes custom photo & restores Smart Initials',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    onTap: () {
                      Navigator.pop(modalContext);
                      _removeCustomPhoto();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}