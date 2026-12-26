import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../services/location_utils.dart';
import '../../theme/app_theme.dart';

typedef JsonMap = Map<String, dynamic>;

class AgentRegistrationScreen extends StatefulWidget {
  final JsonMap? initialAgencyData;
  final VoidCallback? onSwitchToPilgrim;
  final VoidCallback? onLogoutAgent;
  final ValueChanged<JsonMap>? onKycSubmitted;

  const AgentRegistrationScreen({
    super.key,
    this.initialAgencyData,
    this.onSwitchToPilgrim,
    this.onLogoutAgent,
    this.onKycSubmitted,
  });

  @override
  State<AgentRegistrationScreen> createState() =>
      _AgentRegistrationScreenState();
}

class _AgentRegistrationScreenState extends State<AgentRegistrationScreen> {
  // 120-second camera recording cap & 500 MB raw safety ceiling (covers any 120s 1080p/4K clip)
  static const Duration _maxWalkthroughDuration = Duration(seconds: 120);
  static const int _maxSafetyVideoBytes = 500 * 1024 * 1024;

  int _currentStep = 1; // 1: Basic Info, 2: Office Location, 3: Mandatory KYC
  bool _isSaving = false;
  bool _isDetectingGps = false;

  // Live Multipart Upload Progress (Step 3)
  int _uploadedBytes = 0;
  int _totalUploadBytes = 0;

  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();

  // Step 1 Controllers
  final _agencyNameCtrl = TextEditingController();
  final _ownerNameCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();

  // Step 2 Controllers (GSTIN removed; City placed below State & Pincode)
  final _officeAddressCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  double? _latitude;
  double? _longitude;

  // Step 3 Mandatory Files (All 5 required)
  File? _ownerPhotoFile;
  File? _agencyLogoFile;
  File? _gstCertFile;
  File? _legalDocFile;
  File? _officeVideoFile;
  double? _officeVideoSizeMb;

  // Existing server URLs (or 'VERIFIED_PURGED|YYYY-MM-DD' marker)
  String? _existingOwnerPhotoUrl;
  String? _existingAgencyLogoUrl;
  String? _existingGstCertUrl;
  String? _existingLegalDocUrl;
  String? _existingOfficeVideoUrl;

  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _hydrateFromExistingData(widget.initialAgencyData);
    _fetchFreshAgentDraft();
  }

  @override
  void dispose() {
    _agencyNameCtrl.dispose();
    _ownerNameCtrl.dispose();
    _whatsappCtrl.dispose();
    _emailCtrl.dispose();
    _officeAddressCtrl.dispose();
    _stateCtrl.dispose();
    _pincodeCtrl.dispose();
    _cityCtrl.dispose();
    super.dispose();
  }

  String _cleanUrl(dynamic val) {
    final s = (val ?? '').toString().trim();
    return (s.isEmpty || s.toLowerCase() == 'null') ? '' : s;
  }

  void _hydrateFromExistingData(JsonMap? data) {
    if (data == null) return;

    final agName = (data['agency_name'] ?? '').toString().trim();
    if (agName.isNotEmpty && agName != 'New Travel Partner') {
      _agencyNameCtrl.text = agName;
    }
    final owName = (data['owner_name'] ?? '').toString().trim();
    if (owName.isNotEmpty && owName != 'Agency Owner') {
      _ownerNameCtrl.text = owName;
    }
    final wa = (data['whatsapp_number'] ?? data['mobile'] ?? '')
        .toString()
        .replaceAll(RegExp(r'[^0-9]'), '');
    if (wa.length >= 10) {
      _whatsappCtrl.text = wa.substring(wa.length - 10);
    }
    final em = (data['email'] ?? '').toString().trim();
    if (em.isNotEmpty && em.toLowerCase() != 'null') {
      _emailCtrl.text = em;
    }

    final addr = (data['office_address'] ?? '').toString().trim();
    if (addr.isNotEmpty && addr.toLowerCase() != 'null') {
      _officeAddressCtrl.text = addr;
    }
    final st = (data['state'] ?? '').toString().trim();
    if (st.isNotEmpty && st.toLowerCase() != 'null') {
      _stateCtrl.text = st;
    }
    final pin = (data['pincode'] ?? '').toString().trim();
    if (pin.isNotEmpty && pin.toLowerCase() != 'null') {
      _pincodeCtrl.text = pin;
    }
    final ct = (data['city'] ?? '').toString().trim();
    if (ct.isNotEmpty && ct.toLowerCase() != 'null') {
      _cityCtrl.text = ct;
    }

    _latitude = double.tryParse('${data['latitude'] ?? ''}');
    _longitude = double.tryParse('${data['longitude'] ?? ''}');

    final p1 = _cleanUrl(
      data['owner_photo_url'] ??
          data['pan_doc_url'] ??
          data['owner_id_doc_url'],
    );
    final p2 = _cleanUrl(
      data['agency_logo_url'] ??
          data['logo_url'] ??
          data['office_photo_url'],
    );
    final p3 = _cleanUrl(
      data['gst_cert_url'] ??
          data['gst_doc_url'] ??
          data['business_doc_url'],
    );
    final p4 = _cleanUrl(
      data['legal_doc_url'] ??
          data['registration_doc_url'] ??
          data['kyc_doc_url'],
    );
    final p5 = _cleanUrl(
      data['office_video_url'] ??
          data['verification_video_url'] ??
          data['kyc_video_url'],
    );

    _existingOwnerPhotoUrl = p1.isNotEmpty ? p1 : _existingOwnerPhotoUrl;
    _existingAgencyLogoUrl = p2.isNotEmpty ? p2 : _existingAgencyLogoUrl;
    _existingGstCertUrl = p3.isNotEmpty ? p3 : _existingGstCertUrl;
    _existingLegalDocUrl = p4.isNotEmpty ? p4 : _existingLegalDocUrl;
    _existingOfficeVideoUrl = p5.isNotEmpty ? p5 : _existingOfficeVideoUrl;
  }

  Future<void> _fetchFreshAgentDraft() async {
    final remote = await ApiService.fetchAgentProfile();
    if (remote != null && mounted) {
      setState(() {
        _hydrateFromExistingData(remote);
      });
    }
  }

  Future<void> _detectOfficeGpsLocation() async {
    setState(() => _isDetectingGps = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) {
        _showToast(
          'Please enable Location / GPS on your phone.',
          isError: true,
        );
        return;
      }

      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        _showToast('Location permission denied.', isError: true);
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 6),
        ),
      );

      _latitude = pos.latitude;
      _longitude = pos.longitude;

      final uri = Uri.parse(
        'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=${pos.latitude}&longitude=${pos.longitude}&localityLanguage=en',
      );
      final res = await http.get(uri).timeout(const Duration(seconds: 4));
      if (res.statusCode == 200) {
        final geo = json.decode(res.body) as JsonMap;
        final rawCity =
        (geo['city'] ?? geo['locality'] ?? '').toString().trim();
        final rawState = (geo['principalSubdivision'] ?? '').toString().trim();
        final rawPost = (geo['postcode'] ?? '').toString().trim();

        if (mounted) {
          setState(() {
            if (rawState.isNotEmpty && _stateCtrl.text.trim().isEmpty) {
              _stateCtrl.text = rawState;
            }
            if (rawPost.isNotEmpty && _pincodeCtrl.text.trim().isEmpty) {
              _pincodeCtrl.text = rawPost;
            }
            if (rawCity.isNotEmpty && _cityCtrl.text.trim().isEmpty) {
              _cityCtrl.text = LocationUtils.normalizeCityName(rawCity);
            }
          });
        }
      }
      _showToast('Office GPS coordinates captured!');
    } catch (_) {
      _showToast(
        'Could not detect GPS automatically. Enter details manually.',
        isError: true,
      );
    } finally {
      if (mounted) setState(() => _isDetectingGps = false);
    }
  }

  void _showToast(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
        isError ? const Color(0xFFDC2626) : const Color(0xFF064E3B),
        content: Text(
          msg,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5),
        ),
      ),
    );
  }

  // ===========================================================================
  // STEP TRANSITIONS & MANDATORY VALIDATION
  // ===========================================================================
  Future<void> _saveStep1AndNext() async {
    if (!_step1FormKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final ok = await ApiService.saveAgentKycStep1(
      agencyName: _agencyNameCtrl.text.trim(),
      ownerName: _ownerNameCtrl.text.trim(),
      whatsappNumber: _whatsappCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      setState(() => _currentStep = 2);
    } else {
      _showToast(
        ApiService.lastError.isNotEmpty
            ? ApiService.lastError
            : 'Could not save Step 1 details.',
        isError: true,
      );
    }
  }

  Future<void> _saveStep2AndNext() async {
    if (!_step2FormKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    final ok = await ApiService.saveAgentKycStep2(
      officeAddress: _officeAddressCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      pincode: _pincodeCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      district: _cityCtrl.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);

    if (ok) {
      setState(() => _currentStep = 3);
    } else {
      _showToast(
        ApiService.lastError.isNotEmpty
            ? ApiService.lastError
            : 'Could not save Office Location details.',
        isError: true,
      );
    }
  }

  bool get _hasOwnerPhoto =>
      _ownerPhotoFile != null ||
          (_existingOwnerPhotoUrl != null && _existingOwnerPhotoUrl!.isNotEmpty);

  bool get _hasAgencyLogo =>
      _agencyLogoFile != null ||
          (_existingAgencyLogoUrl != null && _existingAgencyLogoUrl!.isNotEmpty);

  bool get _hasGstCert =>
      _gstCertFile != null ||
          (_existingGstCertUrl != null && _existingGstCertUrl!.isNotEmpty);

  bool get _hasLegalDoc =>
      _legalDocFile != null ||
          (_existingLegalDocUrl != null && _existingLegalDocUrl!.isNotEmpty);

  bool get _isVideoVerifiedAndArchived =>
      _officeVideoFile == null &&
          (_existingOfficeVideoUrl ?? '').startsWith('VERIFIED_PURGED');

  bool get _hasOfficeVideo =>
      _officeVideoFile != null ||
          (_existingOfficeVideoUrl != null && _existingOfficeVideoUrl!.isNotEmpty);

  List<String> _missingMandatoryUploads() {
    final List<String> missing = [];
    if (!_hasOwnerPhoto) missing.add('Owner Passport/Selfie Photo');
    if (!_hasAgencyLogo) missing.add('Agency Logo / Signboard');
    if (!_hasGstCert) missing.add('GST Certificate');
    if (!_hasLegalDoc) missing.add('Trade License / Legal Registration Doc');
    if (!_hasOfficeVideo) missing.add('Office Walkthrough Video (Max 120s)');
    return missing;
  }

  Future<void> _submitMandatoryStep3Kyc() async {
    final missing = _missingMandatoryUploads();
    if (missing.isNotEmpty) {
      _showToast(
        'All 5 KYC uploads are mandatory. Missing: ${missing.first}',
        isError: true,
      );
      return;
    }

    setState(() {
      _isSaving = true;
      _uploadedBytes = 0;
      _totalUploadBytes = 0;
    });

    final res = await ApiService.uploadAgentKycMedia(
      ownerPhoto: _ownerPhotoFile,
      agencyLogo: _agencyLogoFile,
      gstCert: _gstCertFile,
      legalDoc: _legalDocFile,
      officeVideo: _officeVideoFile,
      submitForReview: true,
      onUploadProgress: (sent, total) {
        if (!mounted) return;
        setState(() {
          _uploadedBytes = sent;
          _totalUploadBytes = total;
        });
      },
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (res != null && res['success'] == true) {
      _showToast('KYC & Office Video submitted for Super Admin review!');
      final JsonMap agencyPayload = res['agency'] is Map
          ? JsonMap.from(res['agency'] as Map)
          : {
        ...?widget.initialAgencyData,
        'verification_status': 'Pending_Review',
      };
      if (widget.onKycSubmitted != null) {
        widget.onKycSubmitted!(agencyPayload);
      } else if (Navigator.canPop(context)) {
        Navigator.pop(context, agencyPayload);
      }
    } else {
      _showToast(
        ApiService.lastError.isNotEmpty
            ? ApiService.lastError
            : 'Upload failed. Please check your internet connection & try again.',
        isError: true,
      );
    }
  }

  // ===========================================================================
  // MEDIA PICKERS (RAW 120-SEC VIDEO — ZERO COMPRESSION FREEZES)
  // ===========================================================================
  Future<void> _pickImageForSlot({
    required String slotKey,
    required ImageSource source,
  }) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      final file = File(picked.path);
      setState(() {
        if (slotKey == 'owner_photo') _ownerPhotoFile = file;
        if (slotKey == 'agency_logo') _agencyLogoFile = file;
      });
    } catch (e) {
      _showToast('Could not select image: $e', isError: true);
    }
  }

  Future<void> _pickDocumentOrImage({required String slotKey}) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: Color(0xFF064E3B),
                  ),
                  title: const Text(
                    'Upload PDF or Image File',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('Supports PDF, JPG, PNG, WEBP'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    try {
                      final pickedFile = await FilePicker.pickFile(
                        type: FileType.custom,
                        allowedExtensions: [
                          'pdf',
                          'jpg',
                          'jpeg',
                          'png',
                          'webp',
                        ],
                      );
                      if (pickedFile != null &&
                          pickedFile.path != null &&
                          mounted) {
                        final f = File(pickedFile.path!);
                        setState(() {
                          if (slotKey == 'gst_cert') _gstCertFile = f;
                          if (slotKey == 'legal_doc') _legalDocFile = f;
                        });
                      }
                    } catch (e) {
                      _showToast('Could not pick document: $e', isError: true);
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt_rounded,
                    color: Color(0xFF064E3B),
                  ),
                  title: const Text(
                    'Capture Photo via Camera',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final picked = await _imagePicker.pickImage(
                      source: ImageSource.camera,
                      maxWidth: 1800,
                      imageQuality: 85,
                    );
                    if (picked != null && mounted) {
                      final f = File(picked.path);
                      setState(() {
                        if (slotKey == 'gst_cert') _gstCertFile = f;
                        if (slotKey == 'legal_doc') _legalDocFile = f;
                      });
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Direct Raw 120-Second Video Picker (Any resolution/size up to 500 MB safety ceiling)
  Future<void> _pickOfficeWalkthroughVideo(ImageSource source) async {
    try {
      final XFile? pickedVideo = await _imagePicker.pickVideo(
        source: source,
        maxDuration: _maxWalkthroughDuration,
      );
      if (pickedVideo == null || !mounted) return;

      final rawFile = File(pickedVideo.path);
      final int rawBytes = await rawFile.length();
      final double rawMb = rawBytes / (1024 * 1024);

      if (rawBytes > _maxSafetyVideoBytes) {
        _showToast(
          'Selected video is ${rawMb.toStringAsFixed(0)} MB. Please keep your office walkthrough within 120 seconds.',
          isError: true,
        );
        return;
      }

      setState(() {
        _officeVideoFile = rawFile;
        _officeVideoSizeMb = rawMb;
      });
      _showToast(
        'Office walkthrough video attached (${rawMb.toStringAsFixed(1)} MB — ready to upload)!',
      );
    } catch (e) {
      _showToast('Could not attach video: $e', isError: true);
    }
  }

  void _showImageSourceSheet(String slotKey, String title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF064E3B),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: Color(0xFF064E3B),
                ),
                title: const Text(
                  'Capture with Camera',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImageForSlot(
                    slotKey: slotKey,
                    source: ImageSource.camera,
                  );
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: Color(0xFF064E3B),
                ),
                title: const Text(
                  'Choose from Gallery',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickImageForSlot(
                    slotKey: slotKey,
                    source: ImageSource.gallery,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showVideoSourceSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 4, 14, 4),
                child: Text(
                  'Office Walkthrough Video (Max 120 Seconds)',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF064E3B),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: Text(
                  'Tip: Start outside showing your agency signboard, walk inside, and pan across your reception & work desks in one continuous shot (up to 2 minutes).',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                    height: 1.35,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(
                  Icons.videocam_rounded,
                  color: Color(0xFF064E3B),
                ),
                title: const Text(
                  'Record Walkthrough via Camera',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text('Up to 120 seconds (2 minutes)'),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickOfficeWalkthroughVideo(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.video_library_rounded,
                  color: Color(0xFF064E3B),
                ),
                title: const Text(
                  'Select Video from Gallery',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: const Text(
                  'MP4 / MOV • Up to 120 seconds (any HD / 4K resolution)',
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  _pickOfficeWalkthroughVideo(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // UI BUILDERS
  // ===========================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Partner Agency Registration',
          style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (widget.onSwitchToPilgrim != null)
            TextButton.icon(
              onPressed: _isSaving ? null : widget.onSwitchToPilgrim,
              icon: const Icon(
                Icons.swap_horiz_rounded,
                color: Color(0xFFD4AF37),
                size: 18,
              ),
              label: const Text(
                'Pilgrim Mode',
                style: TextStyle(
                  color: Color(0xFFFDE68A),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          if (widget.onLogoutAgent != null)
            IconButton(
              tooltip: 'Logout Partner',
              onPressed: _isSaving ? null : widget.onLogoutAgent,
              icon: const Icon(
                Icons.logout_rounded,
                color: Colors.white70,
                size: 20,
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildStepProgressHeader(),
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: _currentStep == 1
                  ? _buildStep1BasicInfo()
                  : (_currentStep == 2
                  ? _buildStep2OfficeLocation()
                  : _buildStep3MandatoryKycUploads()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepProgressHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF064E3B),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
      ),
      child: Row(
        children: [
          _buildStepPill(1, 'Agency Info'),
          _buildStepConnector(_currentStep >= 2),
          _buildStepPill(2, 'Office Address'),
          _buildStepConnector(_currentStep >= 3),
          _buildStepPill(3, 'KYC & Video'),
        ],
      ),
    );
  }

  Widget _buildStepPill(int stepNum, String label) {
    final isActive = _currentStep == stepNum;
    final isDone = _currentStep > stepNum;

    return Expanded(
      child: InkWell(
        onTap: (stepNum < _currentStep && !_isSaving)
            ? () => setState(() => _currentStep = stepNum)
            : null,
        child: Column(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isDone
                    ? const Color(0xFF16A34A)
                    : (isActive
                    ? const Color(0xFFD4AF37)
                    : Colors.white.withValues(alpha: 0.16)),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: isDone
                  ? const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 17,
              )
                  : Text(
                '$stepNum',
                style: TextStyle(
                  color:
                  isActive ? const Color(0xFF064E3B) : Colors.white70,
                  fontWeight: FontWeight.w900,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: isActive || isDone
                    ? Colors.white
                    : Colors.white.withValues(alpha: 0.65),
                fontSize: 11,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepConnector(bool active) {
    return Container(
      width: 24,
      height: 2,
      margin: const EdgeInsets.only(bottom: 16),
      color: active
          ? const Color(0xFFD4AF37)
          : Colors.white.withValues(alpha: 0.22),
    );
  }

  Widget _buildStep1BasicInfo() {
    return Form(
      key: _step1FormKey,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Step 1: Agency & Owner Identity',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF064E3B),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'All fields marked with * are mandatory for verified partner onboarding.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            const SizedBox(height: 16),
            _buildFieldLabel('Travel Agency Name *'),
            TextFormField(
              controller: _agencyNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDeco(
                hint: 'e.g. Al-Haramain Tours & Travels',
                icon: Icons.storefront_rounded,
              ),
              validator: (v) => (v == null || v.trim().length < 3)
                  ? 'Enter your registered agency name'
                  : null,
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Owner / Authorized Director Full Name *'),
            TextFormField(
              controller: _ownerNameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDeco(
                hint: 'e.g. Mohammedayan Khan',
                icon: Icons.person_outline_rounded,
              ),
              validator: (v) => (v == null || v.trim().length < 2)
                  ? 'Enter owner full name'
                  : null,
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Agency WhatsApp Support Number *'),
            TextFormField(
              controller: _whatsappCtrl,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: _inputDeco(
                hint: '10-digit WhatsApp mobile number',
                icon: Icons.chat_outlined,
                prefixText: '+91 ',
              ),
              validator: (v) => (v == null || v.trim().length != 10)
                  ? 'Enter a valid 10-digit WhatsApp number'
                  : null,
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Official Email Address *'),
            TextFormField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: _inputDeco(
                hint: 'e.g. support@youragency.com',
                icon: Icons.mail_outline_rounded,
              ),
              validator: (v) {
                final val = (v ?? '').trim();
                if (val.isEmpty || !val.contains('@')) {
                  return 'Enter a valid official email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _saveStep1AndNext,
                icon: _isSaving
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.arrow_forward_rounded, size: 19),
                label: const Text(
                  'Save & Continue to Office Location',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF064E3B),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep2OfficeLocation() {
    return Form(
      key: _step2FormKey,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Text(
                    'Step 2: Office Location',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _isDetectingGps ? null : _detectOfficeGpsLocation,
                  icon: _isDetectingGps
                      ? const SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF064E3B),
                    ),
                  )
                      : const Icon(Icons.my_location_rounded, size: 15),
                  label: const Text(
                    'Auto-Detect GPS',
                    style:
                    TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF064E3B),
                    side: const BorderSide(color: Color(0xFF064E3B)),
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Provide your physical office address so nearby pilgrims discover your packages first.',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
            ),
            if (_latitude != null && _longitude != null) ...[
              const SizedBox(height: 10),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Color(0xFF15803D),
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'GPS Pinned (${_latitude!.toStringAsFixed(4)}, ${_longitude!.toStringAsFixed(4)})',
                      style: const TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            _buildFieldLabel('Full Office Address *'),
            TextFormField(
              controller: _officeAddressCtrl,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDeco(
                hint: 'Building, Floor, Street & Landmark',
                icon: Icons.business_rounded,
              ),
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Enter your complete physical office address'
                  : null,
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('State *'),
                      TextFormField(
                        controller: _stateCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: _inputDeco(
                          hint: 'e.g. Karnataka',
                          icon: Icons.map_outlined,
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter state'
                            : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Pincode *'),
                      TextFormField(
                        controller: _pincodeCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 6,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _inputDeco(
                          hint: '560001',
                          icon: Icons.pin_drop_outlined,
                        ),
                        validator: (v) => (v == null || v.trim().length != 6)
                            ? '6-digit PIN'
                            : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('City *'),
            TextFormField(
              controller: _cityCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: _inputDeco(
                hint: 'e.g. Bengaluru',
                icon: Icons.location_city_rounded,
              ),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Enter your office city'
                  : null,
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                OutlinedButton(
                  onPressed:
                  _isSaving ? null : () => setState(() => _currentStep = 1),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF064E3B),
                    minimumSize: const Size(88, 48),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Back',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: _isSaving ? null : _saveStep2AndNext,
                      icon: _isSaving
                          ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : const Icon(Icons.arrow_forward_rounded, size: 19),
                      label: const Text(
                        'Save & Upload KYC',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF064E3B),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep3MandatoryKycUploads() {
    final completedCount = [
      _hasOwnerPhoto,
      _hasAgencyLogo,
      _hasGstCert,
      _hasLegalDoc,
      _hasOfficeVideo,
    ].where((x) => x).length;

    String videoSubtitle;
    if (_officeVideoFile != null) {
      final mb = (_officeVideoSizeMb ?? 0).toStringAsFixed(1);
      videoSubtitle =
      'Ready: ${_fileName(_officeVideoFile!.path)} ($mb MB)';
    } else if (_isVideoVerifiedAndArchived) {
      videoSubtitle = 'Office Walkthrough Video Uploaded & Verified ✓';
    } else if (_hasOfficeVideo) {
      videoSubtitle =
      'Office Walkthrough Video Uploaded ✓ • Tap to replace (Max 120s)';
    } else {
      videoSubtitle =
      'Record up to 120 seconds showing agency signboard & office interior (Mandatory)';
    }

    final double uploadFraction = _totalUploadBytes > 0
        ? (_uploadedBytes / _totalUploadBytes).clamp(0.0, 1.0)
        : 0.0;
    final int uploadPct = (uploadFraction * 100).round();
    final String sentMb = (_uploadedBytes / (1024 * 1024)).toStringAsFixed(1);
    final String totalMb =
    (_totalUploadBytes / (1024 * 1024)).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Step 3: Mandatory KYC & Video',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF064E3B),
                  ),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: completedCount == 5
                      ? const Color(0xFFDCFCE7)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$completedCount / 5 Uploaded',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: completedCount == 5
                        ? const Color(0xFF15803D)
                        : const Color(0xFFB45309),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'All 5 verification items below are mandatory before submitting for Super Admin approval.',
            style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
          const SizedBox(height: 16),

          _buildMandatoryUploadTile(
            title: '1. Owner Photo *',
            subtitle: _ownerPhotoFile != null
                ? 'Selected: ${_fileName(_ownerPhotoFile!.path)}'
                : (_hasOwnerPhoto
                ? 'Uploaded on server • Tap to replace'
                : 'Clear passport photo or selfie of agency owner (Mandatory)'),
            icon: Icons.account_box_rounded,
            isUploaded: _hasOwnerPhoto,
            onTap: () =>
                _showImageSourceSheet('owner_photo', 'Upload Owner Photo *'),
          ),
          const SizedBox(height: 10),

          _buildMandatoryUploadTile(
            title: '2. Agency Logo / Signboard *',
            subtitle: _agencyLogoFile != null
                ? 'Selected: ${_fileName(_agencyLogoFile!.path)}'
                : (_hasAgencyLogo
                ? 'Uploaded on server • Tap to replace'
                : 'Official agency logo or office front signboard (Mandatory)'),
            icon: Icons.store_mall_directory_rounded,
            isUploaded: _hasAgencyLogo,
            onTap: () => _showImageSourceSheet(
              'agency_logo',
              'Upload Agency Logo / Signboard *',
            ),
          ),
          const SizedBox(height: 10),

          _buildMandatoryUploadTile(
            title: '3. GST Certificate *',
            subtitle: _gstCertFile != null
                ? 'Selected: ${_fileName(_gstCertFile!.path)}'
                : (_hasGstCert
                ? 'Uploaded on server • Tap to replace'
                : 'Upload GST certificate PDF or clear photo (Mandatory)'),
            icon: Icons.verified_outlined,
            isUploaded: _hasGstCert,
            onTap: () => _pickDocumentOrImage(slotKey: 'gst_cert'),
          ),
          const SizedBox(height: 10),

          _buildMandatoryUploadTile(
            title: '4. Trade License / Legal Registration Doc *',
            subtitle: _legalDocFile != null
                ? 'Selected: ${_fileName(_legalDocFile!.path)}'
                : (_hasLegalDoc
                ? 'Uploaded on server • Tap to replace'
                : 'Shop & Establishment, MSME/Udyam, IATA, or Incorporation doc (Mandatory)'),
            icon: Icons.description_outlined,
            isUploaded: _hasLegalDoc,
            onTap: () => _pickDocumentOrImage(slotKey: 'legal_doc'),
          ),
          const SizedBox(height: 10),

          _buildMandatoryUploadTile(
            title: '5. Office Walkthrough Video (Max 120 Sec) *',
            subtitle: videoSubtitle,
            icon: Icons.videocam_rounded,
            isUploaded: _hasOfficeVideo,
            isVideoHighlight: true,
            actionLabelOverride:
            _isVideoVerifiedAndArchived ? 'Verified' : null,
            onTap: _showVideoSourceSheet,
          ),

          // LIVE UPLOAD PROGRESS BAR WHEN SUBMITTING
          if (_isSaving) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF0FDF4),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF86EFAC)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _totalUploadBytes > 0
                              ? 'Uploading KYC & Video ($uploadPct%)...'
                              : 'Preparing upload...',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                      ),
                      if (_totalUploadBytes > 0) ...[
                        const SizedBox(width: 8),
                        Text(
                          '$sentMb / $totalMb MB',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF15803D),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: _totalUploadBytes > 0 ? uploadFraction : null,
                      minHeight: 7,
                      backgroundColor: const Color(0xFFDCFCE7),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF16A34A),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Please keep this screen open until upload reaches 100%.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF166534),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 22),
          Row(
            children: [
              OutlinedButton(
                onPressed:
                _isSaving ? null : () => setState(() => _currentStep = 2),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF064E3B),
                  minimumSize: const Size(88, 48),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Back',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _submitMandatoryStep3Kyc,
                    icon: _isSaving
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.2,
                      ),
                    )
                        : const Icon(
                      Icons.verified_user_rounded,
                      color: Color(0xFFD4AF37),
                      size: 20,
                    ),
                    label: Text(
                      _isSaving
                          ? (_totalUploadBytes > 0
                          ? 'Uploading ($uploadPct%)...'
                          : 'Uploading KYC...')
                          : 'Submit KYC for Review',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: completedCount == 5
                          ? const Color(0xFF064E3B)
                          : const Color(0xFF475569),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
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

  String _fileName(String path) {
    final parts = path.split(RegExp(r'[/\\]'));
    return parts.isNotEmpty ? parts.last : path;
  }

  Widget _buildMandatoryUploadTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isUploaded,
    required VoidCallback onTap,
    bool isVideoHighlight = false,
    String? actionLabelOverride,
  }) {
    final buttonText =
        actionLabelOverride ?? (isUploaded ? 'Change' : 'Upload');

    return InkWell(
      onTap: _isSaving ? null : onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: isUploaded
              ? const Color(0xFFF0FDF4)
              : (isVideoHighlight
              ? const Color(0xFFFFFBEB)
              : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isUploaded
                ? const Color(0xFF86EFAC)
                : (isVideoHighlight
                ? const Color(0xFFFCD34D)
                : const Color(0xFFCBD5E1)),
            width: 1.3,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isUploaded
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isUploaded ? Icons.check_circle_rounded : icon,
                color: isUploaded
                    ? const Color(0xFF15803D)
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
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: isUploaded
                          ? const Color(0xFF166534)
                          : const Color(0xFF64748B),
                      fontWeight:
                      isUploaded ? FontWeight.w600 : FontWeight.normal,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: isUploaded ? Colors.white : const Color(0xFF064E3B),
                borderRadius: BorderRadius.circular(10),
                border: isUploaded
                    ? Border.all(color: const Color(0xFF86EFAC))
                    : null,
              ),
              child: Text(
                buttonText,
                style: TextStyle(
                  color: isUploaded ? const Color(0xFF15803D) : Colors.white,
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFieldLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }

  InputDecoration _inputDeco({
    required String hint,
    required IconData icon,
    String? prefixText,
  }) {
    return InputDecoration(
      counterText: '',
      hintText: hint,
      prefixText: prefixText,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 19),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF064E3B), width: 1.6),
      ),
    );
  }
}

// =============================================================================
// KYC REVIEW GATE SCREEN
// =============================================================================
class AgentKycReviewGateScreen extends StatelessWidget {
  final JsonMap agencyData;
  final bool isRefreshing;
  final VoidCallback onRefreshStatus;
  final VoidCallback onEditResubmitKyc;
  final VoidCallback onSwitchToPilgrim;
  final VoidCallback onLogoutAgent;

  const AgentKycReviewGateScreen({
    super.key,
    required this.agencyData,
    required this.isRefreshing,
    required this.onRefreshStatus,
    required this.onEditResubmitKyc,
    required this.onSwitchToPilgrim,
    required this.onLogoutAgent,
  });

  @override
  Widget build(BuildContext context) {
    final status =
    (agencyData['verification_status'] ?? 'Pending_Review').toString();
    final isRejected = status == 'Rejected';
    final agencyName =
    (agencyData['agency_name'] ?? 'Partner Agency').toString();
    final remarks =
    (agencyData['rejection_reason'] ?? agencyData['kyc_remarks'] ?? '')
        .toString()
        .trim();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: const Color(0xFF064E3B),
        foregroundColor: Colors.white,
        title: const Text(
          'Agency KYC Verification',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            onPressed: onSwitchToPilgrim,
            icon: const Icon(
              Icons.swap_horiz_rounded,
              color: Color(0xFFD4AF37),
              size: 18,
            ),
            label: const Text(
              'Pilgrim Mode',
              style: TextStyle(
                color: Color(0xFFFDE68A),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: onLogoutAgent,
            icon: const Icon(Icons.logout_rounded, size: 20),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isRejected
                    ? const Color(0xFFFCA5A5)
                    : const Color(0xFFFDE68A),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: isRejected
                        ? const Color(0xFFFEE2E2)
                        : const Color(0xFFFEF3C7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isRejected
                        ? Icons.error_outline_rounded
                        : Icons.hourglass_top_rounded,
                    color: isRejected
                        ? const Color(0xFFDC2626)
                        : const Color(0xFFD97706),
                    size: 36,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isRejected
                      ? 'KYC Revision Required'
                      : 'KYC Under Super Admin Review',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  agencyName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF064E3B),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isRejected
                      ? (remarks.isNotEmpty
                      ? 'Super Admin Note: $remarks'
                      : 'Please update your mandatory KYC documents & office walkthrough video and resubmit.')
                      : 'Your 5 mandatory KYC documents and office walkthrough video have been received. Our verification team will approve your agency shortly.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: isRefreshing
                        ? null
                        : (isRejected ? onEditResubmitKyc : onRefreshStatus),
                    icon: isRefreshing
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
                      size: 19,
                    ),
                    label: Text(
                      isRejected
                          ? 'Edit & Resubmit KYC'
                          : 'Check Approval Status',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                if (!isRejected) ...[
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: onEditResubmitKyc,
                    child: const Text(
                      'Update Uploaded Documents / Video',
                      style: TextStyle(
                        color: Color(0xFF064E3B),
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}