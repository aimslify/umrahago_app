import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../models/user_role.dart';
import '../../screens/faq_screen.dart';
import '../../screens/login_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/umrah_app_bar.dart';

class AgentProfileScreen extends StatefulWidget {
  const AgentProfileScreen({super.key});

  @override
  State<AgentProfileScreen> createState() => _AgentProfileScreenState();
}

class _AgentProfileScreenState extends State<AgentProfileScreen> {
  bool _whatsappAlertsEnabled = true;
  bool _biometricLoginEnabled = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Agent Mode Top App Bar
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
            isAgentMode: true,
          ),

          // Main Profile Scrollable Body
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Agency Hero Profile Card
                    _buildAgencyHeroCard(context),

                    const SizedBox(height: 18),

                    // Section Title: Agency Business & Operations
                    const Text(
                      'Agency Operations & Management',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Agency Operations Options Box
                    _buildOperationsBox(context),

                    const SizedBox(height: 18),

                    // Section Title: Preferences & Security
                    const Text(
                      'Preferences & Security',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Preferences Options Box
                    _buildPreferencesBox(context),

                    const SizedBox(height: 18),

                    // Section Title: Support & Helpdesk
                    const Text(
                      'Agent Support & Guidance',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Support Box
                    _buildSupportBox(context),

                    const SizedBox(height: 24),

                    // Sign Out Button
                    _buildSignOutButton(context),

                    const SizedBox(height: 20),

                    // App Version Footer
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

  // Agency Hero Summary Card
  Widget _buildAgencyHeroCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFFBEB),
            Color(0xFFFEF3C7),
            Color(0xFFFDE68A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withOpacity(0.20),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Agency Avatar Circle
              Container(
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF064E3B), Color(0xFF047857)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  border:
                      Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF064E3B).withOpacity(0.30),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Center(
                  child: HugeIcon(
                    icon: HugeIcons.strokeRoundedBriefcase01,
                    color: Color(0xFFD4AF37),
                    size: 28.0,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Flexible(
                          child: Text(
                            'Al-Hidayah Travels',
                            style: TextStyle(
                              color: Color(0xFF173B2B),
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.verified_rounded,
                            color: Color(0xFF16A34A), size: 18),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'IATA & Ministry Lic: UM-884920',
                      style: TextStyle(
                        color: Color(0xFFB45309),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Head Office: Abids, Hyderabad, TS',
                      style: TextStyle(
                        color: Color(0xFF64756A),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF59E0B)),
          const SizedBox(height: 12),

          // Statistics Pills Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatPill('4.9 ★ Rating', '320+ Pilgrims'),
              Container(
                  height: 24, width: 1, color: const Color(0xFFF59E0B)),
              _buildStatPill('28 Groups', 'Active Season'),
              Container(
                  height: 24, width: 1, color: const Color(0xFFF59E0B)),
              _buildStatPill('Verified Partner', 'Ministry Approved'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatPill(String title, String subtitle) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF064E3B),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          subtitle,
          style: const TextStyle(
            color: Color(0xFFB45309),
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Agency Operations Box
  Widget _buildOperationsBox(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            _buildSettingsTile(
              icon: HugeIcons.strokeRoundedBuilding01,
              title: 'Agency Business Profile',
              subtitle: 'Company details, GSTIN, bank accounts & office address',
              onTap: () => _showMsg(context, 'Opening Agency Business Profile'),
            ),
            const Divider(height: 1, indent: 52),
            _buildSettingsTile(
              icon: HugeIcons.strokeRoundedLicense,
              title: 'Ministry Licenses & Certificates',
              subtitle: 'IATA certificate & Saudi Hajj Ministry approvals',
              onTap: () => _showMsg(context, 'Opening Ministry Licenses'),
            ),
            const Divider(height: 1, indent: 52),
            _buildSettingsTile(
              icon: HugeIcons.strokeRoundedUserGroup,
              title: 'Team & Staff Management',
              subtitle: 'Sub-agents, tour leaders & bus captains',
              onTap: () => _showMsg(context, 'Opening Team Management'),
            ),
          ],
        ),
      ),
    );
  }

  // Preferences & Security Box
  Widget _buildPreferencesBox(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            // WhatsApp Lead Alerts Switch
            SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F2EC),
                  shape: BoxShape.circle,
                ),
                child: const HugeIcon(
                  icon: HugeIcons.strokeRoundedNotification01,
                  color: Color(0xFF064E3B),
                  size: 18.0,
                ),
              ),
              title: const Text(
                'Instant WhatsApp Lead Alerts',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B2B),
                ),
              ),
              subtitle: const Text(
                'Get instant WhatsApp alerts when pilgrims enquire',
                style: TextStyle(fontSize: 11, color: Color(0xFF64756A)),
              ),
              value: _whatsappAlertsEnabled,
              activeColor: const Color(0xFF064E3B),
              onChanged: (val) {
                setState(() {
                  _whatsappAlertsEnabled = val;
                });
              },
            ),
            const Divider(height: 1, indent: 52),

            // Biometric Login Switch
            SwitchListTile(
              secondary: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F2EC),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.fingerprint_rounded,
                  color: Color(0xFF064E3B),
                  size: 20.0,
                ),
              ),
              title: const Text(
                'Biometric / Fingerprint Login',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B2B),
                ),
              ),
              subtitle: const Text(
                'Secure quick portal access via fingerprint',
                style: TextStyle(fontSize: 11, color: Color(0xFF64756A)),
              ),
              value: _biometricLoginEnabled,
              activeColor: const Color(0xFF064E3B),
              onChanged: (val) {
                setState(() {
                  _biometricLoginEnabled = val;
                });
              },
            ),
            const Divider(height: 1, indent: 52),

            _buildSettingsTile(
              icon: HugeIcons.strokeRoundedLock,
              title: 'Change Account Password',
              subtitle: 'Update portal password & security credentials',
              onTap: () => _showMsg(context, 'Opening Change Password'),
            ),
          ],
        ),
      ),
    );
  }

  // Agent Support Box
  Widget _buildSupportBox(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            _buildSettingsTile(
              icon: HugeIcons.strokeRoundedCustomerSupport,
              title: '24/7 Agent Account Manager',
              subtitle: 'Direct WhatsApp chat with dedicated UmrahaGo desk',
              onTap: () => _showMsg(context, 'Connecting with Account Manager...'),
            ),
            const Divider(height: 1, indent: 52),
            _buildSettingsTile(
              icon: HugeIcons.strokeRoundedHelpCircle,
              title: 'Partner FAQs & Guidelines',
              subtitle: 'Package creation, passport scan & booking FAQs',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FaqScreen(isAgentMode: true),
                  ),
                );
              },
            ),
            const Divider(height: 1, indent: 52),
            _buildSettingsTile(
              icon: HugeIcons.strokeRoundedCall02,
              title: 'Saudi Ground Support Helpline',
              subtitle: 'Emergency assistance in Makkah & Madinah',
              onTap: () => _showMsg(context, 'Calling Saudi Ground Desk...'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required List<List<dynamic>> icon, // HugeIcon pattern or IconData
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFE8F2EC),
                shape: BoxShape.circle,
              ),
              child: HugeIcon(
                icon: icon,
                color: const Color(0xFF064E3B),
                size: 18.0,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B2B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64756A),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                color: Color(0xFF9CA3AF), size: 14),
          ],
        ),
      ),
    );
  }

  // Sign Out Button
  Widget _buildSignOutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton.icon(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF064E3B),
              duration: Duration(seconds: 2),
              content: Text('Signed out of Agent Portal.'),
            ),
          );

          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const LoginScreen(
                initialRole: UserRole.travelAgent,
              ),
            ),
            (route) => false,
          );
        },
        icon: const Icon(Icons.logout_rounded, color: Color(0xFFDC2626), size: 18),
        label: const Text(
          'Sign Out of Agent Portal',
          style: TextStyle(
            color: Color(0xFFDC2626),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          backgroundColor: const Color(0xFFFEF2F2),
        ),
      ),
    );
  }

  // App Version Footer
  Widget _buildAppVersionFooter() {
    return Column(
      children: const [
        Text(
          'UmrahaGo Agent Portal • v1.0.4',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 2),
        Text(
          'Powered by Aimslify Enterprise Systems',
          style: TextStyle(
            color: Color(0xFF9CA3AF),
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  void _showMsg(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF064E3B),
        duration: const Duration(seconds: 2),
        content: Text(msg),
      ),
    );
  }
}
