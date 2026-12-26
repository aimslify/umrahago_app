import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/umrah_app_bar.dart';
import '../../models/user_role.dart';
import '../../screens/main_navigation_screen.dart';
import '../../screens/privacy_terms_screen.dart';
import '../widgets/agent_subscription_banner.dart';

typedef JsonMap = Map<String, dynamic>;
typedef DocItem = Map<String, String>;

class AgentProfileScreen extends StatefulWidget {
  final JsonMap? userData;
  final VoidCallback? onSwitchToPilgrimMode;
  final VoidCallback? onLogoutAgent;

  const AgentProfileScreen({
    super.key,
    this.userData,
    this.onSwitchToPilgrimMode,
    this.onLogoutAgent,
  });

  @override
  State<AgentProfileScreen> createState() => _AgentProfileScreenState();
}

class _AgentProfileScreenState extends State<AgentProfileScreen> {
  static const String _biometricPrefKey = 'agent_biometric_lock_enabled';

  static const List<DocItem> _partnerFaqs = [
    {
      'q': 'How long does Agency KYC & Office Video verification take?',
      'a':
      'Once all 5 mandatory KYC items (Owner Photo, Agency Logo/Signboard, GST Certificate, Trade License/Legal Doc, and your 120-second Office Walkthrough Video) are uploaded, our verification team typically reviews and approves genuine agencies within 24 business hours.',
    },
    {
      'q': 'Is my Office Walkthrough Video shown publicly to pilgrims?',
      'a':
      'No. Your walkthrough video is strictly used internally by UmrahaGo Super Admin to verify your physical office. Pilgrims only see your Verified Partner badge, agency name, logo, and city.',
    },
    {
      'q': 'How do Enquiries, Leads, and Bookings work in the CRM?',
      'a':
      '1. Enquiries: New pilgrim inquiries land in your active queue where you can call, WhatsApp, or schedule a Call-Back.\n2. Leads: When a pilgrim is ready to proceed, move the Enquiry to Leads to track Document & Payment status.\n3. Bookings: Confirming a Lead automatically reserves seats on your package.',
    },
    {
      'q': 'How do nearby pilgrims discover my Umrah packages?',
      'a':
      'UmrahaGo uses proximity discovery based on your pinned office city, state, and departure hub so local pilgrims see trusted nearby agencies first.',
    },
    {
      'q': 'What happens when my Partner Trial or Monthly Subscription expires?',
      'a':
      'If your plan expires, creating new packages or editing published packages is temporarily paused until renewal, while your existing bookings and CRM history stay safe. Early renewals stack +1 calendar month onto your remaining validity.',
    },
    {
      'q': 'How do I update my office address or KYC documents after approval?',
      'a':
      'Tap your Agency Card at the top of this screen and select "Request Profile / Document Update" so Super Admin can unlock your profile for revision.',
    },
  ];

  final LocalAuthentication _localAuth = LocalAuthentication();

  JsonMap? _agencyData;
  bool _isLoading = true;
  bool _deviceSupportsBiometrics = false;
  bool _isBiometricEnabled = false;

  @override
  void initState() {
    super.initState();
    _agencyData = widget.userData;
    _loadProfileAndSecurityState();
  }

  @override
  void didUpdateWidget(covariant AgentProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userData != oldWidget.userData && widget.userData != null) {
      _agencyData = {...?_agencyData, ...widget.userData!};
    }
  }

  Future<void> _loadProfileAndSecurityState() async {
    setState(() => _isLoading = true);

    bool hardwareSupported = false;
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      final enrolled = await _localAuth.getAvailableBiometrics();
      hardwareSupported = (canCheck || isSupported) && enrolled.isNotEmpty;
    } catch (_) {
      hardwareSupported = false;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedBioPref = prefs.getBool(_biometricPrefKey) ?? true;

    final freshProfile = await ApiService.fetchAgentProfile();

    if (!mounted) return;
    setState(() {
      if (freshProfile != null) {
        _agencyData = {...?widget.userData, ...freshProfile};
      } else {
        _agencyData = widget.userData;
      }
      _deviceSupportsBiometrics = hardwareSupported;
      _isBiometricEnabled = hardwareSupported && savedBioPref;
      _isLoading = false;
    });
  }

  Future<void> _toggleBiometricLock(bool nextValue) async {
    if (!_deviceSupportsBiometrics) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB45309),
          content: Text(
            'No Fingerprint or FaceID is enrolled on this device. Enable it in phone Settings first.',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
      return;
    }

    if (nextValue) {
      try {
        final authenticated = await _localAuth.authenticate(
          localizedReason: 'Confirm Fingerprint / FaceID for Partner Portal',
        );
        if (!authenticated) return;
      } catch (_) {
        return;
      }
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricPrefKey, nextValue);
    if (!mounted) return;
    setState(() => _isBiometricEnabled = nextValue);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF064E3B),
        content: Text(
          nextValue
              ? 'Biometric Unlock Enabled for Partner Portal.'
              : 'Biometric Unlock Disabled.',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ),
    );
  }

  String _cleanField(List<String> keys) {
    for (final k in keys) {
      final raw = (_agencyData?[k] ?? '').toString().trim();
      if (raw.isNotEmpty && raw.toLowerCase() != 'null') {
        return raw;
      }
    }
    return '';
  }

  String _computeInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'AG';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _buildPlanStatusText(AgentPlanState plan) {
    if (plan.expiryDate == null) {
      return 'Launch Partner Access';
    }
    final label = plan.isExpired
        ? (plan.isTrial ? 'Trial Ended' : 'Plan Expired')
        : (plan.isTrial ? 'Free Trial' : 'Active Plan');
    final rateSuffix = _agencyData?['custom_monthly_price_inr'] != null
        ? ' (${plan.formattedPrice}/mo)'
        : '';
    return '$label • Valid till ${plan.formattedExpiryDate}$rateSuffix';
  }

  List<DocItem> _extractUploadedDocuments() {
    final List<DocItem> docs = <DocItem>[];

    void addIfUploaded(
        String label,
        String subtitle,
        List<String> fieldKeys, {
          bool isVideo = false,
        }) {
      final path = _cleanField(fieldKeys);
      if (path.isNotEmpty) {
        final isPurgedVerified =
            isVideo && path.startsWith('VERIFIED_PURGED');
        docs.add({
          'label': label,
          'subtitle': isPurgedVerified
              ? 'Office Walkthrough Video Uploaded & Verified ✓'
              : subtitle,
          'url': isPurgedVerified ? '' : ApiService.getImageUrl(path),
          'raw': path,
          'type': isVideo ? 'video' : 'doc',
          'purged_verified': isPurgedVerified ? '1' : '0',
        });
      }
    }

    addIfUploaded(
      'GST Certificate',
      'Uploaded GST Registration Proof (Read-Only)',
      ['gst_cert_url', 'gst_doc_url'],
    );
    addIfUploaded(
      'Business / Legal Registration Proof',
      'Uploaded Legal Registration Document (Read-Only)',
      [
        'legal_doc_url',
        'business_doc_url',
        'registration_doc_url',
        'trade_license_url',
        'kyc_doc_url',
      ],
    );
    addIfUploaded(
      'Owner Photo / Identity Proof',
      'Uploaded Authorized Signatory Photo / ID (Read-Only)',
      [
        'owner_photo_url',
        'pan_doc_url',
        'owner_id_doc_url',
        'id_proof_url',
      ],
    );
    addIfUploaded(
      'Agency Logo / Signboard Photo',
      'Uploaded Branding / Office Photo (Read-Only)',
      [
        'agency_logo_url',
        'logo_url',
        'office_photo_url',
      ],
    );
    addIfUploaded(
      'Office Verification Video',
      'Uploaded KYC Walkthrough Video (Read-Only)',
      [
        'office_video_url',
        'verification_video_url',
        'kyc_video_url',
      ],
      isVideo: true,
    );

    return docs;
  }

  Future<void> _previewUploadedFile(
      String fullUrl,
      String title, {
        bool isVideo = false,
      }) async {
    if (fullUrl.isEmpty) return;

    final lower = fullUrl.toLowerCase();
    final isImage = lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp');

    if (isImage && !isVideo) {
      showDialog(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 420),
                    child: InteractiveViewer(
                      child: Image.network(
                        fullUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Padding(
                          padding: EdgeInsets.all(24),
                          child: Text('Unable to preview document image.'),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return;
    }

    final uri = Uri.tryParse(fullUrl);
    if (uri != null) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _openReadOnlyBusinessProfileSheet() {
    final agencyName = _cleanField(['agency_name']);
    final ownerName = _cleanField(['owner_name']);
    final agencyCode = _cleanField(['agency_code']);
    final mobile = _cleanField(['mobile']);
    final whatsapp = _cleanField(['whatsapp_number']);
    final email = _cleanField(['email']);
    final gstNumber = _cleanField(['gstin_number', 'gst_number', 'gstin']);
    final panNumber = _cleanField(['pan_number']);
    final address = _cleanField(['office_address', 'address']);
    final city = _cleanField(['city']);
    final state = _cleanField(['state']);
    final pincode = _cleanField(['pincode', 'postal_code']);
    final status = _cleanField(['verification_status']);
    final plan = AgentPlanState.fromAgencyJson(_agencyData);
    final uploadedDocs = _extractUploadedDocuments();

    final locationCombined = [
      if (address.isNotEmpty) address,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
      if (pincode.isNotEmpty) pincode,
    ].join(', ');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.78,
          minChildSize: 0.55,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollCtrl) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F2EC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.verified_user_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Agency Business Profile',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                'Verified KYC details & uploaded documents (Read-Only)',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(sheetCtx),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(20),
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(
                                    Icons.lock_outline_rounded,
                                    size: 15,
                                    color: AppColors.textSecondary,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'APPROVED BUSINESS DETAILS',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.6,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (agencyCode.isNotEmpty)
                                _buildReadOnlyFieldRow(
                                  'Partner ID',
                                  agencyCode,
                                ),
                              if (status == 'Approved')
                                _buildReadOnlyFieldRow(
                                  'Partner Plan',
                                  _buildPlanStatusText(plan),
                                ),
                              if (agencyName.isNotEmpty)
                                _buildReadOnlyFieldRow(
                                  'Agency Name',
                                  agencyName,
                                ),
                              if (ownerName.isNotEmpty)
                                _buildReadOnlyFieldRow('Owner Name', ownerName),
                              if (mobile.isNotEmpty)
                                _buildReadOnlyFieldRow(
                                  'Registered Mobile',
                                  '+91 $mobile',
                                ),
                              if (whatsapp.isNotEmpty && whatsapp != mobile)
                                _buildReadOnlyFieldRow(
                                  'WhatsApp Number',
                                  '+91 $whatsapp',
                                ),
                              if (email.isNotEmpty)
                                _buildReadOnlyFieldRow('Official Email', email),
                              if (gstNumber.isNotEmpty)
                                _buildReadOnlyFieldRow('GST Number', gstNumber),
                              if (panNumber.isNotEmpty)
                                _buildReadOnlyFieldRow('PAN Number', panNumber),
                              if (locationCombined.isNotEmpty)
                                _buildReadOnlyFieldRow(
                                  'Office Location',
                                  locationCombined,
                                  isLast: true,
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        const Text(
                          'Uploaded KYC Documents (Read-Only)',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (uploadedDocs.isEmpty)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.folder_copy_outlined,
                                  color: AppColors.textSecondary,
                                  size: 20,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    'Your KYC documents are verified and archived securely with UmrahaGo Compliance.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...uploadedDocs.map((doc) {
                            final isPurgedVerified =
                                doc['purged_verified'] == '1';
                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isPurgedVerified
                                    ? const Color(0xFFF0FDF4)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: isPurgedVerified
                                      ? const Color(0xFF86EFAC)
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(9),
                                    decoration: BoxDecoration(
                                      color: isPurgedVerified
                                          ? const Color(0xFFDCFCE7)
                                          : const Color(0xFFE8F2EC),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      isPurgedVerified
                                          ? Icons.verified_rounded
                                          : (doc['type'] == 'video'
                                          ? Icons.videocam_outlined
                                          : Icons.description_outlined),
                                      color: isPurgedVerified
                                          ? const Color(0xFF15803D)
                                          : AppColors.primary,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          doc['label'] ?? 'KYC Document',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          doc['subtitle'] ?? 'Read-Only',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: isPurgedVerified
                                                ? FontWeight.w700
                                                : FontWeight.normal,
                                            color: isPurgedVerified
                                                ? const Color(0xFF166534)
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (isPurgedVerified)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCFCE7),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Text(
                                        'Verified ✓',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF15803D),
                                        ),
                                      ),
                                    )
                                  else
                                    TextButton.icon(
                                      onPressed: () => _previewUploadedFile(
                                        doc['url'] ?? '',
                                        doc['label'] ?? 'Uploaded Document',
                                        isVideo: doc['type'] == 'video',
                                      ),
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        size: 16,
                                      ),
                                      label: const Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      style: TextButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),
                        const SizedBox(height: 18),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.pop(sheetCtx);
                              _openRequestProfileUpdateDialog();
                            },
                            icon: const Icon(
                              Icons.edit_note_rounded,
                              size: 20,
                            ),
                            label: const Text(
                              'Request Profile / Document Update',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(
                                color: AppColors.primary,
                                width: 1.4,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _submitProfileUpdateRequestToBackend(String noteText) async {
    String message = noteText.isNotEmpty
        ? 'Update request sent to Super Admin. Our team will unlock KYC edit shortly.'
        : 'Profile update request submitted to Super Admin.';

    try {
      final token = await ApiService.getToken(forRole: 'agent');
      if (token != null && token.isNotEmpty) {
        final uri = Uri.parse(
          '${ApiService.baseUrl}/api/agent/request-profile-update',
        );
        final res = await http
            .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer $token',
          },
          body: jsonEncode({
            'note': noteText.isNotEmpty
                ? noteText
                : 'Agency requested KYC / business profile update.',
          }),
        )
            .timeout(const Duration(seconds: 10));

        if (res.statusCode >= 200 && res.statusCode < 300) {
          final body = jsonDecode(res.body);
          if (body is Map && body['message'] != null) {
            message = body['message'].toString();
          }
        }
      }
    } catch (_) {
      // Graceful fallback toast if offline or local timeout
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  void _openRequestProfileUpdateDialog() {
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Request KYC / Profile Update',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Because approved agency documents are locked for pilgrim trust, tell Super Admin what you need to update (e.g. new GST certificate, office address, or logo):',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                hintText:
                'Describe the fields or documents you want to update...',
                hintStyle: const TextStyle(fontSize: 12),
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              final text = noteCtrl.text.trim();
              Navigator.pop(dialogCtx);
              _submitProfileUpdateRequestToBackend(text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Submit Request',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }

  void _openPartnerFaqSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.84,
          minChildSize: 0.55,
          maxChildSize: 0.94,
          expand: false,
          builder: (_, scrollCtrl) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8F2EC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.quiz_rounded,
                            color: AppColors.primary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Partner Agency FAQ',
                                style: TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                              ),
                              Text(
                                'Offline answers for verified travel partners',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(ctx),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollCtrl,
                      padding: const EdgeInsets.all(16),
                      itemCount: _partnerFaqs.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (_, idx) {
                        final item = _partnerFaqs[idx];
                        return Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              dividerColor: Colors.transparent,
                            ),
                            child: ExpansionTile(
                              initiallyExpanded: idx == 0,
                              tilePadding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 2,
                              ),
                              childrenPadding: const EdgeInsets.fromLTRB(
                                14,
                                0,
                                14,
                                14,
                              ),
                              iconColor: AppColors.primary,
                              collapsedIconColor: AppColors.textSecondary,
                              title: Text(
                                item['q'] ?? '',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              children: [
                                Text(
                                  item['a'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: AppColors.textSecondary,
                                    height: 1.48,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _openPrivacyPolicySheet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PrivacyTermsScreen(isAgentMode: true),
      ),
    );
  }

  Future<void> _handleSwitchToPilgrimTap() async {
    if (widget.onSwitchToPilgrimMode != null) {
      widget.onSwitchToPilgrimMode!();
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('last_active_role', 'pilgrim');
    ApiService.activeRole = 'pilgrim';

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const MainNavigationScreen(
          initialRole: UserRole.pilgrimUser,
        ),
      ),
          (route) => false,
    );
  }

  Future<void> _confirmAndLogoutAgent() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Log Out of Partner Portal?',
          style: TextStyle(
            fontSize: 16.5,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        content: const Text(
          'This clears your Partner session on this device and switches to Pilgrim Home. You will verify a 6-digit SMS OTP next time you open the Partner Portal.',
          style: TextStyle(
            fontSize: 12.5,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              'Log Out',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (widget.onLogoutAgent != null) {
        widget.onLogoutAgent!();
      } else {
        await ApiService.clearToken(role: 'agent');
      }
    }
  }

  Widget _buildReadOnlyFieldRow(
      String label,
      String value, {
        bool isLast = false,
      }) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildElegantUploadedAgentCard() {
    final agencyName = _cleanField(['agency_name']);
    final ownerName = _cleanField(['owner_name']);
    final agencyCode = _cleanField(['agency_code']);
    final mobile = _cleanField(['mobile']);
    final email = _cleanField(['email']);
    final gstNumber = _cleanField(['gstin_number', 'gst_number', 'gstin']);
    final city = _cleanField(['city']);
    final state = _cleanField(['state']);
    final status = _cleanField(['verification_status']);
    final logoPath = _cleanField(['agency_logo_url', 'logo_url']);
    final logoUrl = logoPath.isNotEmpty ? ApiService.getImageUrl(logoPath) : '';
    final plan = AgentPlanState.fromAgencyJson(_agencyData);

    final displayTitle = agencyName.isNotEmpty
        ? agencyName
        : (ownerName.isNotEmpty ? ownerName : 'Partner Agency');

    final cityState = [
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
    ].join(', ');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _openReadOnlyBusinessProfileSheet,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppColors.royalGold.withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.07),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.royalGold.withValues(alpha: 0.7),
                        width: 1.4,
                      ),
                    ),
                    child: logoUrl.isNotEmpty
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: ValueListenableBuilder<int>(
                        valueListenable: ApiService.agencyLogoVersion,
                        builder: (_, version, __) {
                          final bustedUrl = logoUrl.contains('?')
                              ? '$logoUrl&v=$version'
                              : '$logoUrl?v=$version';
                          return Image.network(
                            bustedUrl,
                            key: ValueKey('profile_logo_$bustedUrl'),
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Center(
                              child: Text(
                                _computeInitials(displayTitle),
                                style: const TextStyle(
                                  color: AppColors.royalGold,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                        : Center(
                      child: Text(
                        _computeInitials(displayTitle),
                        style: const TextStyle(
                          color: AppColors.royalGold,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                displayTitle,
                                style: const TextStyle(
                                  fontSize: 16.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (status == 'Approved')
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      color: Color(0xFF15803D),
                                      size: 12,
                                    ),
                                    SizedBox(width: 3),
                                    Text(
                                      'Verified',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF15803D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        if (ownerName.isNotEmpty &&
                            ownerName != displayTitle) ...[
                          const SizedBox(height: 2),
                          Text(
                            ownerName,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (agencyCode.isNotEmpty)
                              Text(
                                'ID: $agencyCode',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            if (status == 'Approved' && plan.expiryDate != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: plan.isExpired
                                      ? const Color(0xFFFEE2E2)
                                      : (plan.isInSevenDayReminderWindow
                                      ? const Color(0xFFFEF3C7)
                                      : const Color(0xFFECFDF5)),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${plan.isTrial ? "Trial" : "Active"} • Till ${plan.formattedExpiryDate}',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: plan.isExpired
                                        ? const Color(0xFFB91C1C)
                                        : (plan.isInSevenDayReminderWindow
                                        ? const Color(0xFFB45309)
                                        : const Color(0xFF047857)),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1, color: Color(0xFFE2E8F0)),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 8,
                      children: [
                        if (mobile.isNotEmpty)
                          _buildCompactDetailChip(
                            Icons.call_outlined,
                            '+91 $mobile',
                          ),
                        if (cityState.isNotEmpty)
                          _buildCompactDetailChip(
                            Icons.location_on_outlined,
                            cityState,
                          ),
                        if (email.isNotEmpty)
                          _buildCompactDetailChip(
                            Icons.mail_outline_rounded,
                            email,
                          ),
                        if (gstNumber.isNotEmpty)
                          _buildCompactDetailChip(
                            Icons.receipt_long_outlined,
                            'GST: $gstNumber',
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F2EC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'KYC & Plan',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompactDetailChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.primary),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final city = _cleanField(['city']);
    final state = _cleanField(['state']);
    final topLocation = city.isNotEmpty
        ? '$city${state.isNotEmpty ? ", $state" : ""}'
        : 'Partner Portal';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          UmrahAppBar(
            currentLocation: topLocation,
            onLocationTap: () {},
            onNotificationTap: _loadProfileAndSecurityState,
            notificationCount: 0,
            isAgentMode: true,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadProfileAndSecurityState,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildElegantUploadedAgentCard(),
                    const SizedBox(height: 22),
                    _buildSectionTitle('FAQ & LEGAL POLICIES'),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        child: Column(
                          children: [
                            ListTile(
                              onTap: _openPartnerFaqSheet,
                              leading: Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F2EC),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.quiz_outlined,
                                  color: AppColors.primary,
                                  size: 20,
                                ),
                              ),
                              title: const Text(
                                'Partner FAQ',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: const Text(
                                'KYC verification, package visibility, CRM & plan answers',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const Divider(height: 1, indent: 60),
                            ListTile(
                              onTap: _openPrivacyPolicySheet,
                              leading: Container(
                                padding: const EdgeInsets.all(9),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.privacy_tip_outlined,
                                  color: Color(0xFFB45309),
                                  size: 20,
                                ),
                              ),
                              title: const Text(
                                'Privacy & Policy',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              subtitle: const Text(
                                'KYC document safety, video archival & pilgrim data rules',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    _buildSectionTitle('SECURITY'),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(9),
                            decoration: BoxDecoration(
                              color: _isBiometricEnabled
                                  ? const Color(0xFFDCFCE7)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.fingerprint_rounded,
                              color: _isBiometricEnabled
                                  ? const Color(0xFF15803D)
                                  : AppColors.textSecondary,
                              size: 22,
                            ),
                          ),
                          title: Row(
                            children: [
                              const Flexible(
                                child: Text(
                                  'Fingerprint / Biometric Lock',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 2.5,
                                ),
                                decoration: BoxDecoration(
                                  color: _isBiometricEnabled
                                      ? const Color(0xFFDCFCE7)
                                      : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  _isBiometricEnabled
                                      ? 'Enabled'
                                      : (_deviceSupportsBiometrics
                                      ? 'Off'
                                      : 'Not Enrolled'),
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: _isBiometricEnabled
                                        ? const Color(0xFF15803D)
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          subtitle: Text(
                            _isBiometricEnabled
                                ? 'Active — Instant unlock when switching back from Pilgrim Mode'
                                : (_deviceSupportsBiometrics
                                ? 'Turn on to protect Partner Portal with Fingerprint / FaceID'
                                : 'Set up Fingerprint or FaceID in phone Settings to enable'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: Switch.adaptive(
                            value: _isBiometricEnabled,
                            activeTrackColor: AppColors.primary,
                            onChanged: _isLoading ? null : _toggleBiometricLock,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 26),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: _handleSwitchToPilgrimTap,
                        icon: const Icon(
                          Icons.swap_horiz_rounded,
                          color: AppColors.royalGold,
                          size: 21,
                        ),
                        label: const Text(
                          'Switch to Pilgrim Mode',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _confirmAndLogoutAgent,
                        icon: const Icon(
                          Icons.logout_rounded,
                          color: Color(0xFFDC2626),
                          size: 19,
                        ),
                        label: const Text(
                          'Log Out of Partner Portal',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(
                            color: Color(0xFFFCA5A5),
                            width: 1.3,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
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
    );
  }
}