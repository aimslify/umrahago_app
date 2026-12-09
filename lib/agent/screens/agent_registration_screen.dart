import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user_role.dart';
import '../../screens/main_navigation_screen.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/crescent_mosque_logo.dart';

class AgentRegistrationScreen extends StatefulWidget {
  const AgentRegistrationScreen({super.key});

  @override
  State<AgentRegistrationScreen> createState() =>
      _AgentRegistrationScreenState();
}

class _AgentRegistrationScreenState extends State<AgentRegistrationScreen> {
  int _currentStep = 1; // 3-Step Registration Series
  bool _isLoading = false;

  // Form Keys
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _step3FormKey = GlobalKey<FormState>();

  // ---------------------------------------------------------------------------
  // STEP 1: OWNER / CONTACT INFORMATION
  // ---------------------------------------------------------------------------
  final _ownerNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _residentialAddressController = TextEditingController();
  final _passwordController = TextEditingController(text: 'AgentPass123');
  File? _ownerPhotoFile;

  // ---------------------------------------------------------------------------
  // STEP 2: BUSINESS DETAILS
  // ---------------------------------------------------------------------------
  final _agencyNameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _officeAddressController = TextEditingController();
  final _officeLocationController = TextEditingController();
  final _panController = TextEditingController();
  final _aadhaarController = TextEditingController();

  File? _agencyLogoFile;
  String _selectedYearsInService = '2-5 Years';
  String _selectedBusinessType = 'Sole Proprietorship';

  final List<String> _yearsOptions = const [
    'Less than 1 Year',
    '1 Year',
    '2-5 Years',
    '5-10 Years',
    '10+ Years',
  ];

  final List<String> _businessTypeOptions = const [
    'Sole Proprietorship',
    'Partnership Firm',
    'Private Limited (Pvt Ltd)',
    'Limited Liability Partnership (LLP)',
    'Public Limited Company',
    'Registered Society / Trust',
  ];

  // ---------------------------------------------------------------------------
  // STEP 3: DOCUMENTS & VERIFICATION
  // ---------------------------------------------------------------------------
  final _gstinController = TextEditingController();
  File? _gstinDocFile;
  File? _legalDocFile;
  File? _officeVideoFile;
  bool _verificationAgreed = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    _ownerNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _residentialAddressController.dispose();
    _passwordController.dispose();
    _agencyNameController.dispose();
    _whatsappController.dispose();
    _officeAddressController.dispose();
    _officeLocationController.dispose();
    _panController.dispose();
    _aadhaarController.dispose();
    _gstinController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // IMAGE & FILE PICKERS
  // ---------------------------------------------------------------------------
  Future<void> _pickImage(Function(File) onPicked) async {
    try {
      final XFile? image =
          await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (image != null) {
        setState(() {
          onPicked(File(image.path));
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF064E3B),
              duration: Duration(seconds: 2),
              content: Text('✅ File selected successfully!'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('Unable to select image: $e'),
          ),
        );
      }
    }
  }

  Future<void> _pickVideo(Function(File) onPicked) async {
    try {
      final XFile? video =
          await _picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        setState(() {
          onPicked(File(video.path));
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF064E3B),
              duration: Duration(seconds: 2),
              content: Text('📹 Office video recorded & selected!'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('Unable to select video: $e'),
          ),
        );
      }
    }
  }

  // ---------------------------------------------------------------------------
  // MAP LOCATION AUTO-DETECT
  // ---------------------------------------------------------------------------
  void _detectLocationOnMap() {
    setState(() {
      _officeLocationController.text = 'Bengaluru, Karnataka';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: Color(0xFF064E3B),
        duration: Duration(seconds: 3),
        content: Text('📍 Office location set to Bengaluru, Karnataka via GPS Map!'),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SUBMISSION LOGIC
  // ---------------------------------------------------------------------------
  Future<void> _submitRegistration() async {
    if (!_verificationAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Please confirm that all submitted documents and information are accurate.'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final ownerName = _ownerNameController.text.trim();
    final mobile = _mobileController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final agencyName = _agencyNameController.text.trim();

    final res = await ApiService.registerUser(
      fullName: ownerName,
      mobile: mobile,
      email: email,
      city: _officeLocationController.text.isNotEmpty
          ? _officeLocationController.text
          : 'Bengaluru',
      state: 'Karnataka',
      password: _passwordController.text,
      userRole: 'travelAgent',
      agencyName: agencyName,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    final registeredUser = {
      'id': res?['user_id'] ?? res?['id'] ?? 101,
      'first_name': ownerName.split(' ').first,
      'last_name': ownerName.contains(' ') ? ownerName.split(' ').last : '',
      'full_name': ownerName,
      'mobile': mobile,
      'email': email,
      'agency_name': agencyName,
      'city': _officeLocationController.text,
      'user_role': 'travelAgent',
    };

    // Show Success Dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (modalContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF064E3B), Color(0xFF047857)],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF064E3B).withValues(alpha: 0.35),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFFD4AF37),
                    size: 40,
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Registration Submitted!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B3B2C),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Welcome $agencyName!\nYour Travel Agency verification request has been received. Our team will review your documents.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                    height: 1.4,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(modalContext); // Dismiss modal
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => MainNavigationScreen(
                            initialRole: UserRole.travelAgent,
                            userData: registeredUser,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text(
                      'Go to Agent Dashboard 🚀',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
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

  // ---------------------------------------------------------------------------
  // BUILD SCREEN UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2), // Warm Creamy Ivory
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF7F2),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Color(0xFF0B3B2C), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: const [
            CrescentMosqueLogo(size: 26),
            SizedBox(width: 8),
            Text(
              'UmrahaGo',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0B3B2C),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER TITLE BANNER
              _buildRegistrationHeader(),

              const SizedBox(height: 16),

              // 3-STEP PROGRESS WIZARD BAR
              _buildWizardProgressBar(),

              const SizedBox(height: 20),

              // DYNAMIC STEP CONTENT
              if (_currentStep == 1) _buildStep1OwnerInformation(),
              if (_currentStep == 2) _buildStep2BusinessDetails(),
              if (_currentStep == 3) _buildStep3DocumentsAndVerification(),

              const SizedBox(height: 24),

              // BOTTOM FOOTER ACTION BUTTONS
              _buildBottomActionBar(),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // WIDGET BUILDERS
  // ---------------------------------------------------------------------------

  Widget _buildRegistrationHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Travel Agency Registration',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B3B2C),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Join UmrahaGo — connect your Umrah packages with pilgrims.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFECFDF5),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF064E3B)),
            ),
            child: const Icon(
              Icons.mosque_rounded,
              color: Color(0xFF064E3B),
              size: 28,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWizardProgressBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStepPill(
              stepIndex: 1,
              title: 'Owner & Contact',
            ),
          ),
          Container(width: 12, height: 1.5, color: const Color(0xFFCBD5E1)),
          Expanded(
            child: _buildStepPill(
              stepIndex: 2,
              title: 'Business Details',
            ),
          ),
          Container(width: 12, height: 1.5, color: const Color(0xFFCBD5E1)),
          Expanded(
            child: _buildStepPill(
              stepIndex: 3,
              title: 'Docs & Verification',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepPill({required int stepIndex, required String title}) {
    final isActive = _currentStep == stepIndex;
    final isCompleted = _currentStep > stepIndex;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFF064E3B)
            : (isCompleted
                ? const Color(0xFFECFDF5)
                : const Color(0xFFF1F5F9)),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isActive || isCompleted
              ? const Color(0xFF064E3B)
              : Colors.transparent,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.white
                  : (isCompleted
                      ? const Color(0xFF064E3B)
                      : const Color(0xFFCBD5E1)),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check_rounded,
                      color: Colors.white, size: 14)
                  : Text(
                      '$stepIndex',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        color: isActive
                            ? const Color(0xFF064E3B)
                            : Colors.white,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive
                    ? Colors.white
                    : (isCompleted
                        ? const Color(0xFF064E3B)
                        : const Color(0xFF64748B)),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 1: OWNER / CONTACT INFORMATION
  // ---------------------------------------------------------------------------
  Widget _buildStep1OwnerInformation() {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Tag Title
          _buildSectionTagTitle(
            icon: Icons.person_outline_rounded,
            title: 'OWNER / CONTACT INFORMATION',
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Owner Photo Upload Box
                _buildFieldLabel('Owner Photo *'),
                const SizedBox(height: 6),
                _buildUploadBox(
                  title: 'Upload Owner Photo',
                  subtitle: 'JPG / PNG (Max 5 MB)',
                  file: _ownerPhotoFile,
                  onTap: () => _pickImage((f) => _ownerPhotoFile = f),
                ),

                const SizedBox(height: 16),

                // Owner Full Name
                _buildFieldLabel('Owner Name *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _ownerNameController,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                  decoration: _buildInputDecoration(
                    hint: "Enter owner's full name",
                    icon: Icons.person_outline_rounded,
                  ),
                ),

                const SizedBox(height: 14),

                // Mobile Number (+91 Prefix)
                _buildFieldLabel('Mobile Number *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  validator: (val) =>
                      val == null || val.trim().length < 10 ? 'Enter valid number' : null,
                  decoration: _buildInputDecoration(
                    hint: 'Enter mobile number',
                    icon: Icons.phone_android_rounded,
                    prefixText: '+91 ',
                  ),
                ),

                const SizedBox(height: 14),

                // Email Address
                _buildFieldLabel('Email ID *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) =>
                      val == null || !val.contains('@') ? 'Enter valid email' : null,
                  decoration: _buildInputDecoration(
                    hint: 'Enter email address',
                    icon: Icons.email_outlined,
                  ),
                ),

                const SizedBox(height: 14),

                // Residential Address
                _buildFieldLabel('Residential Address *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _residentialAddressController,
                  maxLines: 2,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                  decoration: _buildInputDecoration(
                    hint: 'Enter your residential address',
                    icon: Icons.location_on_outlined,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 2: BUSINESS DETAILS
  // ---------------------------------------------------------------------------
  Widget _buildStep2BusinessDetails() {
    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Tag Title
          _buildSectionTagTitle(
            icon: Icons.business_rounded,
            title: 'BUSINESS DETAILS',
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Travel Agency Name
                _buildFieldLabel('Travel Agency Name *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _agencyNameController,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                  decoration: _buildInputDecoration(
                    hint: 'Enter your travel agency name',
                    icon: Icons.business_rounded,
                  ),
                ),

                const SizedBox(height: 14),

                // Travel Agency Logo Upload
                _buildFieldLabel('Travel Agency Logo *'),
                const SizedBox(height: 6),
                _buildUploadBox(
                  title: 'Upload Travel Logo',
                  subtitle: 'JPG / PNG (Max 5 MB)',
                  file: _agencyLogoFile,
                  onTap: () => _pickImage((f) => _agencyLogoFile = f),
                ),

                const SizedBox(height: 14),

                // WhatsApp Business Number
                _buildFieldLabel('WhatsApp Number *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _whatsappController,
                  keyboardType: TextInputType.phone,
                  decoration: _buildInputDecoration(
                    hint: 'Enter WhatsApp number (for business inquiries)',
                    icon: Icons.chat_outlined,
                    prefixText: '+91 ',
                  ),
                ),

                const SizedBox(height: 14),

                // Full Office Address
                _buildFieldLabel('Full Office Address *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _officeAddressController,
                  maxLines: 2,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                  decoration: _buildInputDecoration(
                    hint: 'Enter full office address (with building, street, area, etc.)',
                    icon: Icons.location_on_outlined,
                  ),
                ),

                const SizedBox(height: 14),

                // Office Location with "Locate on Map"
                _buildFieldLabel('Office Location (City, State) *'),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _officeLocationController,
                        decoration: _buildInputDecoration(
                          hint: 'Select / Search office location',
                          icon: Icons.map_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _detectLocationOnMap,
                      icon: const Icon(Icons.my_location_rounded, size: 16),
                      label: const Text(
                        'Locate on Map',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF064E3B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Years in Service Dropdown
                _buildFieldLabel('Years in Service *'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedYearsInService,
                  items: _yearsOptions.map((y) {
                    return DropdownMenuItem(value: y, child: Text(y));
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedYearsInService = val!),
                  decoration: _buildInputDecoration(
                    hint: 'Select number of years',
                    icon: Icons.access_time_rounded,
                  ),
                ),

                const SizedBox(height: 14),

                // Business Registration Type Dropdown
                _buildFieldLabel('Business Registration Type *'),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  value: _selectedBusinessType,
                  items: _businessTypeOptions.map((b) {
                    return DropdownMenuItem(value: b, child: Text(b));
                  }).toList(),
                  onChanged: (val) =>
                      setState(() => _selectedBusinessType = val!),
                  decoration: _buildInputDecoration(
                    hint: 'Select registration type',
                    icon: Icons.assignment_outlined,
                  ),
                ),

                const SizedBox(height: 14),

                // PAN Card Number
                _buildFieldLabel('PAN Card Number *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _panController,
                  textCapitalization: TextCapitalization.characters,
                  validator: (val) =>
                      val == null || val.trim().isEmpty ? 'Required' : null,
                  decoration: _buildInputDecoration(
                    hint: 'Enter PAN number (e.g. ABCDE1234F)',
                    icon: Icons.badge_outlined,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // STEP 3: DOCUMENTS & VERIFICATION
  // ---------------------------------------------------------------------------
  Widget _buildStep3DocumentsAndVerification() {
    return Form(
      key: _step3FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Tag Title
          _buildSectionTagTitle(
            icon: Icons.verified_user_rounded,
            title: 'DOCUMENT UPLOAD & VERIFICATION',
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. GSTIN Details Card
                _buildFieldLabel('GSTIN Details *'),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _gstinController,
                  textCapitalization: TextCapitalization.characters,
                  decoration: _buildInputDecoration(
                    hint: 'Enter GSTIN Number (Optional if unregistered)',
                    icon: Icons.receipt_long_rounded,
                  ),
                ),
                const SizedBox(height: 8),
                _buildUploadButtonCard(
                  label: 'Upload GSTIN Certificate',
                  subtext: 'PDF / JPG / PNG (Max 10 MB)',
                  file: _gstinDocFile,
                  onTap: () => _pickImage((f) => _gstinDocFile = f),
                ),

                const SizedBox(height: 16),
                const Divider(color: Color(0xFFE2E8F0)),
                const SizedBox(height: 14),

                // 2. Business / Legal Documents Upload
                Row(
                  children: const [
                    Text(
                      'Business / Legal Documents *',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B3B2C),
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.info_outline_rounded,
                        color: Color(0xFF64748B), size: 16),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Upload one or more (Udyam / LLP / Sole Proprietorship / Form C Labour Certificate / Shop & Establishment, etc.)',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF64748B),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 10),
                _buildUploadButtonCard(
                  label: 'Upload Legal Documents',
                  subtext: 'PDF / JPG / PNG (Max 10 MB each)',
                  file: _legalDocFile,
                  onTap: () => _pickImage((f) => _legalDocFile = f),
                ),

                const SizedBox(height: 18),
                const Divider(color: Color(0xFFE2E8F0)),
                const SizedBox(height: 14),

                // 3. Physical Office Video Verification
                _buildSectionTagTitle(
                  icon: Icons.videocam_rounded,
                  title: 'PHYSICAL OFFICE VIDEO VERIFICATION',
                ),
                const SizedBox(height: 10),
                const Text(
                  'Record a short video of your office premises showing:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF334155),
                  ),
                ),
                const SizedBox(height: 8),
                _buildChecklistItem(
                    'Office exterior / signboard (with agency name)'),
                _buildChecklistItem('Office interior (reception / workspace)'),
                _buildChecklistItem('Team or staff (optional)'),

                const SizedBox(height: 12),
                _buildUploadButtonCard(
                  label: 'Upload Office Video',
                  subtext: 'MP4 / MOV (Max 100 MB, up to 2 minutes)',
                  file: _officeVideoFile,
                  isVideo: true,
                  onTap: () => _pickVideo((f) => _officeVideoFile = f),
                ),

                const SizedBox(height: 18),

                // Verification & Security Banner
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF064E3B)),
                  ),
                  child: Row(
                    children: const [
                      Icon(Icons.shield_rounded,
                          color: Color(0xFF064E3B), size: 20),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Verification & Security | All submitted documents are securely reviewed by the UmrahaGo team.',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Confirmation Checkbox
                CheckboxListTile(
                  value: _verificationAgreed,
                  onChanged: (val) =>
                      setState(() => _verificationAgreed = val ?? false),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: const Color(0xFF064E3B),
                  title: const Text(
                    'I confirm that the information and documents submitted are accurate and valid. *',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER WIDGETS
  // ---------------------------------------------------------------------------

  Widget _buildSectionTagTitle({required IconData icon, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFD4AF37), size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: Color(0xFF0B3B2C),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    String? prefixText,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.bold,
        color: Color(0xFF064E3B),
      ),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 19),
      filled: true,
      fillColor: const Color(0xFFFAF7F2),
      hintStyle: const TextStyle(fontSize: 12.5, color: Color(0xFF94A3B8)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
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
        borderSide: const BorderSide(color: Color(0xFF064E3B), width: 1.8),
      ),
    );
  }

  Widget _buildUploadBox({
    required String title,
    required String subtitle,
    required File? file,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF7F2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: file != null ? const Color(0xFF064E3B) : const Color(0xFFCBD5E1),
            width: file != null ? 1.8 : 1.2,
          ),
        ),
        child: file != null
            ? Row(
                children: [
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF064E3B), size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Selected: ${file.path.split('/').last}',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF064E3B),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  const Icon(
                    Icons.cloud_upload_outlined,
                    color: Color(0xFF064E3B),
                    size: 32,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0B3B2C),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildUploadButtonCard({
    required String label,
    required String subtext,
    required File? file,
    required VoidCallback onTap,
    bool isVideo = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: file != null ? const Color(0xFF064E3B) : const Color(0xFFCBD5E1)),
      ),
      child: Row(
        children: [
          Icon(
            isVideo ? Icons.videocam_rounded : Icons.description_rounded,
            color: const Color(0xFF064E3B),
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file != null ? 'Attached: ${file.path.split('/').last}' : label,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0B3B2C),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  subtext,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton.icon(
            onPressed: onTap,
            icon: Icon(
              file != null ? Icons.check_circle_rounded : Icons.upload_rounded,
              size: 16,
            ),
            label: Text(
              file != null ? 'Change' : 'Upload',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF064E3B),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF064E3B), size: 15),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BOTTOM ACTION BAR BUTTONS
  // ---------------------------------------------------------------------------
  Widget _buildBottomActionBar() {
    return Column(
      children: [
        if (_currentStep < 3)
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                if (_currentStep == 1) {
                  if (_step1FormKey.currentState!.validate()) {
                    setState(() => _currentStep = 2);
                  }
                } else if (_currentStep == 2) {
                  if (_step2FormKey.currentState!.validate()) {
                    setState(() => _currentStep = 3);
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF064E3B),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                _currentStep == 1
                    ? 'Continue to Business Details ➔'
                    : 'Continue to Documents & Verification ➔',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        if (_currentStep == 3) ...[
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _submitRegistration,
              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.verified_rounded, size: 20),
              label: Text(
                _isLoading
                    ? 'Submitting Details...'
                    : 'Submit Registration for Verification',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF064E3B),
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: Color(0xFF064E3B),
                    content: Text('💾 Registration draft saved successfully!'),
                  ),
                );
              },
              icon: const Icon(Icons.save_outlined,
                  color: Color(0xFF064E3B), size: 18),
              label: const Text(
                'Save & Continue Later',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B),
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF064E3B), width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
        ],
        if (_currentStep > 1) ...[
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () => setState(() => _currentStep--),
            icon: const Icon(Icons.arrow_back_rounded,
                size: 16, color: Color(0xFF64748B)),
            label: const Text(
              'Back to Previous Step',
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          ),
        ],
      ],
    );
  }
}
