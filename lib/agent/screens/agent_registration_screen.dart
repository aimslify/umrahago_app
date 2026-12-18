import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/crescent_mosque_logo.dart';

typedef JsonMap = Map<String, dynamic>;

// ============================================================================
// 1. FULL-SCREEN HOLDING GATE ("UNDER REVIEW" / "REVISION NEEDED")
// Blocks Agent Dashboard & Bottom Nav until Super Admin sets status = 'Approved'
// ============================================================================
class AgentKycReviewGateScreen extends StatefulWidget {
  final JsonMap agencyData;
  final VoidCallback onRefreshStatus;
  final VoidCallback onEditResubmitKyc;
  final VoidCallback onSwitchToPilgrim;
  final VoidCallback onLogoutAgent;
  final bool isRefreshing;

  const AgentKycReviewGateScreen({
    super.key,
    required this.agencyData,
    required this.onRefreshStatus,
    required this.onEditResubmitKyc,
    required this.onSwitchToPilgrim,
    required this.onLogoutAgent,
    this.isRefreshing = false,
  });

  @override
  State<AgentKycReviewGateScreen> createState() =>
      _AgentKycReviewGateScreenState();
}

class _AgentKycReviewGateScreenState extends State<AgentKycReviewGateScreen> {
  @override
  Widget build(BuildContext context) {
    final status =
    (widget.agencyData['verification_status'] ?? 'Pending_Review')
        .toString();
    final isRejected = status == 'Rejected';
    final agencyName =
    (widget.agencyData['agency_name'] ?? 'Your Travel Agency').toString();
    final agencyCode = (widget.agencyData['agency_code'] ??
        'UGA${1000 + (int.tryParse('${widget.agencyData['agent_id'] ?? 1}') ?? 1)}')
        .toString();
    final rejectionReason =
    (widget.agencyData['rejection_reason'] ?? '').toString().trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          tooltip: 'Back to Pilgrim Mode',
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF064E3B),
          ),
          onPressed: widget.onSwitchToPilgrim,
        ),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CrescentMosqueLogo(size: 26),
            SizedBox(width: 8),
            Text(
              'Partner Verification',
              style: TextStyle(
                color: Color(0xFF064E3B),
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Log Out Agent',
            icon: const Icon(
              Icons.logout_rounded,
              color: Color(0xFFDC2626),
              size: 20,
            ),
            onPressed: widget.onLogoutAgent,
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(
                color: isRejected
                    ? const Color(0xFFFCA5A5)
                    : const Color(0xFFD4AF37).withValues(alpha: 0.55),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: isRejected
                        ? const Color(0xFFFEF2F2)
                        : const Color(0xFFE3F5EC),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isRejected
                          ? const Color(0xFFDC2626)
                          : const Color(0xFFD4AF37),
                      width: 1.8,
                    ),
                  ),
                  child: Icon(
                    isRejected
                        ? Icons.error_outline_rounded
                        : Icons.hourglass_top_rounded,
                    color: isRejected
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF064E3B),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8EB),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Text(
                    '$agencyName • ID: $agencyCode',
                    style: const TextStyle(
                      color: Color(0xFFB45309),
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isRejected
                      ? 'KYC Revision Needed'
                      : 'Registration Under Review',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isRejected
                        ? const Color(0xFF991B1B)
                        : const Color(0xFF064E3B),
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isRejected
                      ? (rejectionReason.isNotEmpty
                      ? 'Super Admin Feedback: "$rejectionReason"\n\nPlease update your documents or details and resubmit.'
                      : 'Our verification team requested an update to your submitted KYC details before unlocking your Partner Dashboard.')
                      : 'Alhamdulillah! Your agency registration & verification documents have been received.\n\nOur Super Admin team is currently reviewing your profile. Your Agent Dashboard will unlock automatically once approved.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Color(0xFF64756A),
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),

                // Verification Checklist Pills
                if (!isRejected) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        _buildStepRow(
                          Icons.check_circle_rounded,
                          const Color(0xFF16A34A),
                          '1. Agency & Mobile OTP Verified',
                        ),
                        const SizedBox(height: 8),
                        _buildStepRow(
                          Icons.check_circle_rounded,
                          const Color(0xFF16A34A),
                          '2. KYC Documents & Office Details Submitted',
                        ),
                        const SizedBox(height: 8),
                        _buildStepRow(
                          Icons.timelapse_rounded,
                          const Color(0xFFD97706),
                          '3. Super Admin Approval (Pending)',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ],

                // Primary Action Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: widget.isRefreshing
                        ? null
                        : (isRejected
                        ? widget.onEditResubmitKyc
                        : widget.onRefreshStatus),
                    icon: widget.isRefreshing
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                        : Icon(
                      isRejected
                          ? Icons.edit_document
                          : Icons.refresh_rounded,
                      color: const Color(0xFFD4AF37),
                    ),
                    label: Text(
                      isRejected
                          ? 'Update & Resubmit KYC'
                          : (widget.isRefreshing
                          ? 'Checking Approval Status...'
                          : 'Check Approval Status'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: widget.onSwitchToPilgrim,
                  icon: const Icon(
                    Icons.explore_outlined,
                    size: 17,
                    color: Color(0xFF064E3B),
                  ),
                  label: const Text(
                    'Browse Packages in Pilgrim Mode',
                    style: TextStyle(
                      color: Color(0xFF064E3B),
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStepRow(IconData icon, Color color, String label) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              color: Color(0xFF173B2B),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ============================================================================
// 2. 3-STEP TRAVEL AGENT KYC REGISTRATION WIZARD
// Automatically shown after OTP verification for brand-new or Draft agencies
// ============================================================================
class AgentRegistrationScreen extends StatefulWidget {
  final JsonMap? initialAgencyData;
  final ValueChanged<JsonMap>? onKycSubmitted;
  final VoidCallback? onSwitchToPilgrim;
  final VoidCallback? onLogoutAgent;

  const AgentRegistrationScreen({
    super.key,
    this.initialAgencyData,
    this.onKycSubmitted,
    this.onSwitchToPilgrim,
    this.onLogoutAgent,
  });

  @override
  State<AgentRegistrationScreen> createState() =>
      _AgentRegistrationScreenState();
}

class _AgentRegistrationScreenState extends State<AgentRegistrationScreen> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  int _currentStep = 1;
  bool _isSaving = false;

  // Step 1 Controllers
  final _agencyNameCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Step 2 Controllers
  final _addressCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _gstinCtrl = TextEditingController();
  double? _officeLat;
  double? _officeLng;
  bool _isFetchingGps = false;

  // Step 3 Media Files
  File? _ownerPhotoFile;
  File? _agencyLogoFile;
  File? _gstCertFile;
  File? _legalDocFile;
  File? _officeVideoFile;

  String? _existingLegalDocUrl;
  String? _existingOfficeVideoUrl;

  @override
  void initState() {
    super.initState();
    _prefillFromExistingData();
  }

  void _prefillFromExistingData() {
    final d = widget.initialAgencyData;
    if (d == null) return;

    _agencyNameCtrl.text = (d['agency_name'] ?? '').toString();
    _ownerNameCtrl.text = (d['owner_name'] ?? '').toString();
    _whatsappCtrl.text =
        (d['whatsapp_number'] ?? d['mobile'] ?? '').toString();
    _emailCtrl.text = (d['email'] ?? '').toString();

    _addressCtrl.text = (d['office_address'] ?? '').toString();
    _cityCtrl.text = (d['city'] ?? '').toString();
    _districtCtrl.text = (d['district'] ?? d['city'] ?? '').toString();
    _stateCtrl.text = (d['state'] ?? '').toString();
    _pincodeCtrl.text = (d['pincode'] ?? '').toString();
    _gstinCtrl.text = (d['gstin_number'] ?? '').toString();

    _officeLat = double.tryParse('${d['latitude'] ?? ''}');
    _officeLng = double.tryParse('${d['longitude'] ?? ''}');
    _existingLegalDocUrl = d['legal_doc_url']?.toString();
    _existingOfficeVideoUrl = d['office_video_url']?.toString();

    final savedStep = int.tryParse('${d['kyc_step'] ?? 1}') ?? 1;
    if (_agencyNameCtrl.text.isNotEmpty && savedStep >= 2) {
      _currentStep = savedStep.clamp(1, 3);
    }
  }

  @override
  void dispose() {
    _agencyNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    _addressCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _gstinCtrl.dispose();
    super.dispose();
  }

  Future<void> _captureOfficeGps() async {
    setState(() => _isFetchingGps = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFFB45309),
              content: Text('Please turn ON device Location/GPS first.'),
            ),
          );
        }
        setState(() => _isFetchingGps = false);
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse) {
        final pos = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 6),
          ),
        );
        if (mounted) {
          setState(() {
            _officeLat = pos.latitude;
            _officeLng = pos.longitude;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF064E3B),
              content: Text('Office GPS Coordinates pinned accurately!'),
            ),
          );
        }
      }
    } catch (_) {}
    if (mounted) setState(() => _isFetchingGps = false);
  }

  Future<void> _pickImageFor(String slot) async {
    final xfile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (xfile == null || !mounted) return;
    final file = File(xfile.path);
    setState(() {
      switch (slot) {
        case 'owner':
          _ownerPhotoFile = file;
          break;
        case 'logo':
          _agencyLogoFile = file;
          break;
        case 'gst':
          _gstCertFile = file;
          break;
        case 'legal':
          _legalDocFile = file;
          break;
      }
    });
  }

  Future<void> _pickOfficeVideo() async {
    final xfile = await _picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: const Duration(minutes: 3),
    );
    if (xfile == null || !mounted) return;
    final file = File(xfile.path);
    final sizeMb = (await file.length()) / (1024 * 1024);
    if (sizeMb > 100) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFDC2626),
          content: Text('Office video must be under 100 MB.'),
        ),
      );
      return;
    }
    setState(() => _officeVideoFile = file);
  }

  Future<void> _handleNextOrSubmit() async {
    if (_isSaving) return;

    if (_currentStep == 1) {
      if (!_step1FormKey.currentState!.validate()) return;
      setState(() => _isSaving = true);
      final ok = await ApiService.saveAgentKycStep1(
        agencyName: _agencyNameCtrl.text,
        ownerName: _ownerNameCtrl.text,
        whatsappNumber: _whatsappCtrl.text,
        email: _emailCtrl.text,
      );
      if (!mounted) return;
      setState(() => _isSaving = false);

      if (ok) {
        setState(() => _currentStep = 2);
      } else {
        _showError(ApiService.lastError);
      }
      return;
    }

    if (_currentStep == 2) {
      if (!_step2FormKey.currentState!.validate()) return;
      setState(() => _isSaving = true);
      final ok = await ApiService.saveAgentKycStep2(
        officeAddress: _addressCtrl.text,
        city: _cityCtrl.text,
        district: _districtCtrl.text.trim().isNotEmpty
            ? _districtCtrl.text
            : _cityCtrl.text,
        state: _stateCtrl.text,
        pincode: _pincodeCtrl.text,
        latitude: _officeLat,
        longitude: _officeLng,
        gstinNumber: _gstinCtrl.text,
      );
      if (!mounted) return;
      setState(() => _isSaving = false);

      if (ok) {
        setState(() => _currentStep = 3);
      } else {
        _showError(ApiService.lastError);
      }
      return;
    }

    // Step 3: Upload KYC Docs + Office Video & Transition status -> 'Pending_Review'
    final hasLegal = _legalDocFile != null ||
        _gstCertFile != null ||
        (_existingLegalDocUrl != null && _existingLegalDocUrl!.isNotEmpty);
    final hasVideo = _officeVideoFile != null ||
        (_existingOfficeVideoUrl != null &&
            _existingOfficeVideoUrl!.isNotEmpty);

    if (!hasLegal || !hasVideo) {
      _showError(
        'Please attach at least 1 Legal/Shop License photo and your Office Verification Video.',
      );
      return;
    }

    setState(() => _isSaving = true);
    final res = await ApiService.uploadAgentKycMedia(
      ownerPhoto: _ownerPhotoFile,
      agencyLogo: _agencyLogoFile,
      gstCert: _gstCertFile,
      legalDoc: _legalDocFile ?? _gstCertFile,
      officeVideo: _officeVideoFile,
      submitForReview: true,
    );

    if (!mounted) return;

    if (res != null && res['success'] == true) {
      final refreshed = await ApiService.fetchAgentProfile();
      if (!mounted) return;
      setState(() => _isSaving = false);

      final updatedAgency = <String, dynamic>{
        ...?widget.initialAgencyData,
        ...?refreshed,
        'agency_name': _agencyNameCtrl.text.trim(),
        'owner_name': _ownerNameCtrl.text.trim(),
        'verification_status':
        refreshed?['verification_status'] ?? 'Pending_Review',
        'kyc_step': 3,
      };

      if (widget.onKycSubmitted != null) {
        widget.onKycSubmitted!(updatedAgency);
      } else {
        Navigator.of(context).pop(updatedAgency);
      }
    } else {
      setState(() => _isSaving = false);
      _showError(
        ApiService.lastError.isNotEmpty
            ? ApiService.lastError
            : 'Could not submit KYC documents. Please try again.',
      );
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC2626),
        content: Text(msg.isNotEmpty ? msg : 'Something went wrong.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF064E3B),
          ),
          onPressed: () {
            if (_currentStep > 1) {
              setState(() => _currentStep--);
            } else if (widget.onSwitchToPilgrim != null) {
              widget.onSwitchToPilgrim!();
            } else if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CrescentMosqueLogo(size: 26),
            SizedBox(width: 8),
            Text(
              'Agency KYC Registration',
              style: TextStyle(
                color: Color(0xFF064E3B),
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          if (widget.onLogoutAgent != null)
            IconButton(
              tooltip: 'Log Out',
              icon: const Icon(
                Icons.logout_rounded,
                color: Color(0xFFDC2626),
                size: 20,
              ),
              onPressed: widget.onLogoutAgent,
            ),
        ],
      ),
      body: Column(
        children: [
          _buildStepHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: _currentStep == 1
                  ? _buildStep1Form()
                  : (_currentStep == 2 ? _buildStep2Form() : _buildStep3Media()),
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildStepHeader() {
    final labels = ['1. Agency Info', '2. Office & GPS', '3. KYC & Video'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE5D5C5))),
      ),
      child: Row(
        children: List.generate(3, (idx) {
          final stepNum = idx + 1;
          final isCurrent = _currentStep == stepNum;
          final isDone = _currentStep > stepNum;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? const Color(0xFF064E3B)
                      : (isDone
                      ? const Color(0xFFE3F5EC)
                      : const Color(0xFFF8FAFC)),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isCurrent
                        ? const Color(0xFFD4AF37)
                        : const Color(0xFFCBD5E1),
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  labels[idx],
                  style: TextStyle(
                    color: isCurrent
                        ? Colors.white
                        : const Color(0xFF064E3B),
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStep1Form() {
    return Form(
      key: _step1FormKey,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5D5C5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 1: Travel Agency & Owner Identity',
              style: TextStyle(
                color: Color(0xFF064E3B),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Complete your agency registration to submit for Super Admin approval.',
              style: TextStyle(color: Color(0xFF64756A), fontSize: 12),
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _agencyNameCtrl,
              label: 'Registered Travel Agency Name *',
              hint: 'e.g. Al-Noor Umrah Tours & Travels',
              icon: Icons.storefront_rounded,
              required: true,
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: _ownerNameCtrl,
              label: 'Owner / Proprietor Full Name *',
              hint: 'e.g. Mohammed Irfan',
              icon: Icons.person_outline_rounded,
              required: true,
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: _whatsappCtrl,
              label: 'Business WhatsApp Number *',
              hint: '10-digit WhatsApp number for pilgrim leads',
              icon: Icons.chat_outlined,
              keyboardType: TextInputType.phone,
              required: true,
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: _emailCtrl,
              label: 'Official Agency Email (Optional)',
              hint: 'contact@agency.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              required: false,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2Form() {
    return Form(
      key: _step2FormKey,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5D5C5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 2: Office Address & Local Discovery Pin',
              style: TextStyle(
                color: Color(0xFF064E3B),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pinning your office GPS helps nearby pilgrims within 5–20 km discover your packages first.',
              style: TextStyle(color: Color(0xFF64756A), fontSize: 12),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _isFetchingGps ? null : _captureOfficeGps,
                icon: Icon(
                  _officeLat != null
                      ? Icons.check_circle_rounded
                      : Icons.my_location_rounded,
                  color: const Color(0xFF064E3B),
                  size: 18,
                ),
                label: Text(
                  _officeLat != null
                      ? 'GPS Pinned (${_officeLat!.toStringAsFixed(4)}, ${_officeLng!.toStringAsFixed(4)})'
                      : (_isFetchingGps
                      ? 'Detecting GPS...'
                      : 'Pin Current Office GPS Location'),
                  style: const TextStyle(
                    color: Color(0xFF064E3B),
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFE3F5EC),
                  side: const BorderSide(color: Color(0xFF064E3B)),
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _buildTextField(
              controller: _addressCtrl,
              label: 'Full Office / Shop Street Address *',
              hint: 'Building, Floor, Landmark, Road',
              icon: Icons.location_on_outlined,
              required: true,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _cityCtrl,
                    label: 'City *',
                    hint: 'e.g. Bengaluru',
                    icon: Icons.location_city_rounded,
                    required: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    controller: _stateCtrl,
                    label: 'State *',
                    hint: 'e.g. Karnataka',
                    icon: Icons.map_outlined,
                    required: true,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _pincodeCtrl,
                    label: 'Pincode *',
                    hint: '560001',
                    icon: Icons.pin_drop_outlined,
                    keyboardType: TextInputType.number,
                    required: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildTextField(
                    controller: _gstinCtrl,
                    label: 'GSTIN (Optional)',
                    hint: 'Optional 15-char GST',
                    icon: Icons.receipt_long_outlined,
                    required: false,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3Media() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5D5C5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Step 3: Verification Documents & Office Video',
            style: TextStyle(
              color: Color(0xFF064E3B),
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Upload clear photos of your trade/shop license and a quick walkthrough video showing your office signboard & interior (up to 100 MB).',
            style: TextStyle(color: Color(0xFF64756A), fontSize: 12),
          ),
          const SizedBox(height: 16),
          _buildUploadTile(
            title: 'Shop / Trade License or Legal Proof *',
            subtitle: _legalDocFile != null
                ? 'Selected: ${_legalDocFile!.path.split(Platform.pathSeparator).last}'
                : ((_existingLegalDocUrl ?? '').isNotEmpty
                ? 'Previously uploaded on server ✓'
                : 'Required — Udhyam / Shop Act / IATA / Passport'),
            icon: Icons.verified_user_outlined,
            isSelected: _legalDocFile != null ||
                (_existingLegalDocUrl ?? '').isNotEmpty,
            onTap: () => _pickImageFor('legal'),
          ),
          const SizedBox(height: 10),
          _buildUploadTile(
            title: 'Office Walkthrough Video (Max 100 MB) *',
            subtitle: _officeVideoFile != null
                ? 'Video Ready: ${_officeVideoFile!.path.split(Platform.pathSeparator).last}'
                : ((_existingOfficeVideoUrl ?? '').isNotEmpty
                ? 'Previously uploaded on server ✓'
                : 'Required — 15–60 sec video of office & signboard'),
            icon: Icons.videocam_outlined,
            isSelected: _officeVideoFile != null ||
                (_existingOfficeVideoUrl ?? '').isNotEmpty,
            onTap: _pickOfficeVideo,
          ),
          const SizedBox(height: 10),
          _buildUploadTile(
            title: 'Owner Photo (Optional)',
            subtitle: _ownerPhotoFile != null
                ? 'Selected: ${_ownerPhotoFile!.path.split(Platform.pathSeparator).last}'
                : 'Passport-style owner photo',
            icon: Icons.account_box_outlined,
            isSelected: _ownerPhotoFile != null,
            onTap: () => _pickImageFor('owner'),
          ),
          const SizedBox(height: 10),
          _buildUploadTile(
            title: 'Agency Brand Logo (Optional)',
            subtitle: _agencyLogoFile != null
                ? 'Selected: ${_agencyLogoFile!.path.split(Platform.pathSeparator).last}'
                : 'Displayed on your published Umrah package cards',
            icon: Icons.branding_watermark_outlined,
            isSelected: _agencyLogoFile != null,
            onTap: () => _pickImageFor('logo'),
          ),
          const SizedBox(height: 10),
          _buildUploadTile(
            title: 'GST Certificate Photo (Optional)',
            subtitle: _gstCertFile != null
                ? 'Selected: ${_gstCertFile!.path.split(Platform.pathSeparator).last}'
                : 'Attach if GST registered',
            icon: Icons.description_outlined,
            isSelected: _gstCertFile != null,
            onTap: () => _pickImageFor('gst'),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFE3F5EC)
              : const Color(0xFFFAF7F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF16A34A)
                : const Color(0xFFE5D5C5),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                isSelected ? Icons.check_circle_rounded : icon,
                color: isSelected
                    ? const Color(0xFF16A34A)
                    : const Color(0xFF064E3B),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF173B2B),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF64756A),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.upload_file_rounded,
              color: Color(0xFF064E3B),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool required = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF173B2B),
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
          validator: required
              ? (val) => (val == null || val.trim().isEmpty)
              ? 'This field is required'
              : null
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
            prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 18),
            filled: true,
            fillColor: const Color(0xFFFAF7F2),
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5D5C5)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE5D5C5)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5D5C5))),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentStep > 1) ...[
              OutlinedButton(
                onPressed:
                _isSaving ? null : () => setState(() => _currentStep--),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF064E3B),
                  side: const BorderSide(color: Color(0xFF064E3B)),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: SizedBox(
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _isSaving ? null : _handleNextOrSubmit,
                  icon: _isSaving
                      ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Icon(
                    _currentStep == 3
                        ? Icons.send_rounded
                        : Icons.arrow_forward_rounded,
                    color: const Color(0xFFD4AF37),
                    size: 19,
                  ),
                  label: Text(
                    _isSaving
                        ? (_currentStep == 3
                        ? 'Uploading & Submitting...'
                        : 'Saving...')
                        : (_currentStep == 3
                        ? 'Submit Registration for Review'
                        : 'Save & Continue'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF064E3B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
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