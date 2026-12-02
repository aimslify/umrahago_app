import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/umrah_app_bar.dart';

class AgentEnquiriesScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentEnquiriesScreen({
    super.key,
    this.userData,
  });

  @override
  State<AgentEnquiriesScreen> createState() => _AgentEnquiriesScreenState();
}

class _AgentEnquiriesScreenState extends State<AgentEnquiriesScreen> {
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _activePackages = [];
  String _selectedPackageTitle = 'All';

  List<Map<String, dynamic>> _allEnquiries = [];
  Map<int, String> _selectedReasonsMap = {};
  Map<int, String> _scheduledCallBackMap = {};
  Map<int, bool> _isUpdatingMap = {};

  final List<String> _presetReasons = const [
    'Select',
    'Call Back Request',
    'Customer is Busy',
    'Not Interested',
    'Move to Lead',
  ];

  Map<String, Color> _getReasonColorScheme(String reason) {
    switch (reason) {
      case 'Call Back Request':
        return {
          'bg': const Color(0xFFF3E8FF), // Soft Purple Tint
          'border': const Color(0xFFC084FC),
          'text': const Color(0xFF6B21A8),
        };
      case 'Customer is Busy':
        return {
          'bg': const Color(0xFFFEF3C7), // Soft Yellow Tint
          'border': const Color(0xFFFDE68A),
          'text': const Color(0xFFB45309),
        };
      case 'Not Interested':
        return {
          'bg': const Color(0xFFFEE2E2), // Soft Red Tint
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
      case 'Move to Lead':
        return {
          'bg': const Color(0xFFDCFCE7), // Soft Green Tint
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Select':
      default:
        return {
          'bg': const Color(0xFFF1F5F9), // Soft Slate Gray
          'border': const Color(0xFFCBD5E1),
          'text': const Color(0xFF475569),
        };
    }
  }

  @override
  void initState() {
    super.initState();
    _loadDataFromDb();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDataFromDb() async {
    setState(() => _isLoading = true);
    final agencyId =
        int.tryParse(widget.userData?['agency_id']?.toString() ?? '1') ?? 1;

    try {
      // 1. Fetch Active Packages for Agency
      final pkgs = await ApiService.fetchPackages(agencyId: agencyId);
      final activePkgs = pkgs
          .where((p) => p is Map<String, dynamic>)
          .cast<Map<String, dynamic>>()
          .toList();

      // 2. Fetch Enquiries for Agency
      final enquiries = await ApiService.fetchEnquiries(agencyId: agencyId);
      final rawEnquiriesList = enquiries
          .where((e) => e is Map<String, dynamic>)
          .cast<Map<String, dynamic>>()
          .toList();

      // If DB returns empty list or offline, fallback to preset seed enquiries matching screenshot
      final finalEnquiriesList = rawEnquiriesList.isNotEmpty
          ? rawEnquiriesList
          : [
              {
                'id': 101,
                'pilgrim_name': 'Ahsan Ali',
                'mobile': '+91 98765 43210',
                'time_text': 'Today, 10:24 AM',
                'package_title': 'package name dfg – 12 Days',
                'raw_package_name': 'package name dfg',
                'adults_count': 2,
                'children_count': 1,
                'message': 'Travel in Jan 2027, hotel near Haram',
                'status': 'Call Back Request',
              },
              {
                'id': 102,
                'pilgrim_name': 'Suhail Farooq',
                'mobile': '+91 91234 56789',
                'time_text': 'Today, 09:58 AM',
                'package_title': 'package name dfg – 12 Days',
                'raw_package_name': 'package name dfg',
                'adults_count': 4,
                'children_count': 0,
                'message': 'Requires 4-star hotel close to Madinah Haram',
                'status': 'Customer is Busy',
              },
              {
                'id': 103,
                'pilgrim_name': 'Rashid Khan',
                'mobile': '+91 99887 76655',
                'time_text': 'Yesterday, 04:15 PM',
                'package_title': 'package name abc – 15 Days',
                'raw_package_name': 'package name abc',
                'adults_count': 2,
                'children_count': 2,
                'message': 'Inquiring about October 2026 group flight dates',
                'status': 'Move to Lead',
              },
              {
                'id': 104,
                'pilgrim_name': 'Zaid Shaikh',
                'mobile': '+91 97766 55443',
                'time_text': 'Yesterday, 01:30 PM',
                'package_title': 'package name hjk – 20 Days',
                'raw_package_name': 'package name hjk',
                'adults_count': 1,
                'children_count': 0,
                'message': 'Looking for single private room pricing',
                'status': 'Not Interested',
              },
            ];

      final Map<int, String> reasons = {};
      for (final e in finalEnquiriesList) {
        final id = int.tryParse(e['id']?.toString() ?? '0') ?? 0;
        final currentStatus = e['status']?.toString() ?? 'Call Back Request';
        reasons[id] = _presetReasons.contains(currentStatus)
            ? currentStatus
            : 'Call Back Request';
      }

      if (mounted) {
        setState(() {
          _activePackages = activePkgs;
          _allEnquiries = finalEnquiriesList;
          _selectedReasonsMap = reasons;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredEnquiries {
    final query = _searchController.text.trim().toLowerCase();

    return _allEnquiries.where((e) {
      final pkgName = (e['raw_package_name'] ?? e['package_title'] ?? '')
          .toString()
          .toLowerCase();
      final pilgrimName =
          (e['pilgrim_name'] ?? '').toString().toLowerCase();
      final mobile = (e['mobile'] ?? '').toString().toLowerCase();

      final matchesPackage = _selectedPackageTitle == 'All' ||
          pkgName.contains(_selectedPackageTitle.toLowerCase());

      final matchesQuery = query.isEmpty ||
          pilgrimName.contains(query) ||
          mobile.contains(query);

      return matchesPackage && matchesQuery;
    }).toList();
  }

  // Calculate 4 summary metrics for filtered enquiries
  Map<String, dynamic> get _calculatedMetrics {
    final list = _filteredEnquiries;
    final total = list.length;

    int countNew = 0;
    int countFollowUp = 0;
    int countClose = 0;

    for (final e in list) {
      final status = (e['status'] ?? 'Call Back Request').toString();
      if (status == 'New' || status == 'Call Back Request') {
        countNew++;
      } else if (status == 'Customer is Busy' ||
          status == 'Move to Lead' ||
          status == 'Follow Up') {
        countFollowUp++;
      } else if (status == 'Not Interested' ||
          status == 'Closed' ||
          status == 'Converted') {
        countClose++;
      } else {
        countFollowUp++;
      }
    }

    final newPct = total > 0 ? (countNew / total * 100).toStringAsFixed(1) : '0.0';
    final followPct =
        total > 0 ? (countFollowUp / total * 100).toStringAsFixed(1) : '0.0';
    final closePct =
        total > 0 ? (countClose / total * 100).toStringAsFixed(1) : '0.0';

    return {
      'total': total,
      'new': countNew,
      'newPct': newPct,
      'followUp': countFollowUp,
      'followPct': followPct,
      'close': countClose,
      'closePct': closePct,
    };
  }

  Future<void> _openCallBackDateTimePicker(int enquiryId) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF064E3B), // Deep Emerald
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) return;

    if (!mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 11, minute: 30),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF064E3B),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedTime == null) return;

    final formattedHour =
        pickedTime.hourOfPeriod == 0 ? 12 : pickedTime.hourOfPeriod;
    final period = pickedTime.period == DayPeriod.am ? 'AM' : 'PM';
    final minuteStr = pickedTime.minute.toString().padLeft(2, '0');

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final monthStr = months[pickedDate.month - 1];

    final formattedString =
        '${pickedDate.day} $monthStr ${pickedDate.year} at $formattedHour:$minuteStr $period';

    setState(() {
      _selectedReasonsMap[enquiryId] = 'Call Back Request';
      _scheduledCallBackMap[enquiryId] = formattedString;
    });
  }

  Future<void> _handleReasonSubmit(int enquiryId) async {
    final selectedReason = _selectedReasonsMap[enquiryId] ?? 'Call Back Request';

    setState(() => _isUpdatingMap[enquiryId] = true);

    final success = await ApiService.updateEnquiryStatus(enquiryId, selectedReason);

    if (mounted) {
      setState(() {
        _isUpdatingMap[enquiryId] = false;
        // Update local status in state for instant UI update
        final idx = _allEnquiries.indexWhere((e) => e['id'] == enquiryId);
        if (idx != -1) {
          _allEnquiries[idx]['status'] = selectedReason;
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFFD4AF37), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text('Enquiry status updated to "$selectedReason"'),
              ),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildAgentAvatarTile() {
    final firstName = widget.userData?['first_name']?.toString() ?? '';
    final agentInitials = firstName.isNotEmpty
        ? firstName.substring(0, 1).toUpperCase()
        : 'IS';

    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
        color: Color(0xFF064E3B),
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          agentInitials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _calculatedMetrics;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header: Back Arrow + Enquiries (count) + Search & Notification Bell
            _buildTopHeader(),

            // Main Body Content
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Search Bar TextField (Toggled by Search Button)
                          if (_isSearching) ...[
                            TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Search enquiry by name or mobile...',
                                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                                suffixIcon: IconButton(
                                  icon: const Icon(Icons.clear, color: Colors.grey),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() => _isSearching = false);
                                  },
                                ),
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          // 2. Package Name Dropdown Filter Row
                          _buildPackageDropdownRow(),

                          const SizedBox(height: 12),

                          // 3. Selected Package Banner (Makkah Graphic Overlay)
                          if (_selectedPackageTitle != 'All')
                            _buildSelectedPackageBanner(),

                          const SizedBox(height: 14),

                          // 4. Summary Metric Cards (Total, New, Follow Up, Close)
                          _buildSummaryMetricCards(metrics),

                          const SizedBox(height: 18),

                          // 5. Enquiry Lead Cards List
                          if (_filteredEnquiries.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                children: const [
                                  Icon(Icons.inbox_outlined, color: Colors.grey, size: 42),
                                  SizedBox(height: 8),
                                  Text(
                                    'No enquiries found matching filter',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            for (int i = 0; i < _filteredEnquiries.length; i++) ...[
                              _buildEnquiryLeadCard(_filteredEnquiries[i]),
                              const SizedBox(height: 12),
                            ],

                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Top Header Widget: Back Arrow + Enquiries (count) + Search & Notification Bell
  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFFFAF7F2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Color(0xFF064E3B), size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'Enquiries (${_allEnquiries.length})',
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // Search Button & Notification Bell with Red Badge
          Row(
            children: [
              InkWell(
                onTap: () {
                  setState(() => _isSearching = !_isSearching);
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF064E3B),
                    size: 20,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Icon(
                      Icons.notifications_none_rounded,
                      color: Color(0xFF064E3B),
                      size: 20,
                    ),
                  ),
                  Positioned(
                    right: -2,
                    top: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFDC2626), // Red Badge
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        '2',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 2. Packages Filter Dropdown Row (Real-Time Live DB Packages for Agent)
  Widget _buildPackageDropdownRow() {
    final dbPackageTitles = _activePackages
        .map((p) => (p['title'] ?? '').toString().trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final packageTitlesList = <String>[
      'All',
      if (dbPackageTitles.isEmpty) ...[
        'package name abc',
        'package name dfg',
        'package name hjk',
      ],
      ...dbPackageTitles,
    ].toSet().toList();

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          'Packages :',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(width: 10),

        // Flexible & Clean Dropdown Menu
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF16A34A), width: 1.2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: packageTitlesList.contains(_selectedPackageTitle)
                    ? _selectedPackageTitle
                    : 'All',
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF0F172A), size: 20),
                isDense: true,
                isExpanded: true,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
                items: packageTitlesList.map((pkgTitle) {
                  return DropdownMenuItem<String>(
                    value: pkgTitle,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.layers_outlined,
                            color: Color(0xFF0F172A), size: 15),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            pkgTitle,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedPackageTitle = val);
                  }
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  // 3. Selected Package Banner (Makkah Graphic Overlay)
  Widget _buildSelectedPackageBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B), // Deep Emerald
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background Makkah Image
          Positioned(
            right: -10,
            top: -10,
            bottom: -10,
            width: 140,
            child: Opacity(
              opacity: 0.25,
              child: Image.asset(
                'assets/images/makkah_hotel.jpg',
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.mosque, color: Colors.white),
              ),
            ),
          ),

          Row(
            children: [
              const Icon(Icons.inventory_2_outlined, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Package: ',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Expanded(
                child: Text(
                  _selectedPackageTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 4. Summary Metric Cards (Total, New, Follow Up, Close)
  Widget _buildSummaryMetricCards(Map<String, dynamic> metrics) {
    return Row(
      children: [
        // Card 1: Total Enquiries (Mint Green)
        Expanded(
          child: _buildMetricPillCard(
            title: 'Total',
            value: metrics['total'].toString(),
            footerText: 'Enquiries',
            icon: Icons.groups_rounded,
            badgeBg: const Color(0xFFDCFCE7),
            borderColor: const Color(0xFF86EFAC),
            textColor: const Color(0xFF15803D),
          ),
        ),
        const SizedBox(width: 6),

        // Card 2: New (Soft Blue)
        Expanded(
          child: _buildMetricPillCard(
            title: 'New',
            value: metrics['new'].toString(),
            footerText: '(${metrics['newPct']}%)',
            icon: Icons.auto_awesome_rounded,
            badgeBg: const Color(0xFFE0F2FE),
            borderColor: const Color(0xFF93C5FD),
            textColor: const Color(0xFF0369A1),
          ),
        ),
        const SizedBox(width: 6),

        // Card 3: Follow Up (Soft Amber)
        Expanded(
          child: _buildMetricPillCard(
            title: 'Follow Up',
            value: metrics['followUp'].toString(),
            footerText: '(${metrics['followPct']}%)',
            icon: Icons.event_note_rounded,
            badgeBg: const Color(0xFFFEF3C7),
            borderColor: const Color(0xFFFDE68A),
            textColor: const Color(0xFFB45309),
          ),
        ),
        const SizedBox(width: 6),

        // Card 4: Close (Soft Rose)
        Expanded(
          child: _buildMetricPillCard(
            title: 'Close',
            value: metrics['close'].toString(),
            footerText: '(${metrics['closePct']}%)',
            icon: Icons.check_circle_outline_rounded,
            badgeBg: const Color(0xFFFEE2E2),
            borderColor: const Color(0xFFFCA5A5),
            textColor: const Color(0xFFB91C1C),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricPillCard({
    required String title,
    required String value,
    required String footerText,
    required IconData icon,
    required Color badgeBg,
    required Color borderColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      decoration: BoxDecoration(
        color: badgeBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor, size: 18),
          const SizedBox(height: 3),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: TextStyle(
                color: textColor,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w900,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              footerText,
              style: TextStyle(
                color: textColor.withValues(alpha: 0.85),
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // 5. Enquiry Lead Card Component (Sleek 3D Layout)
  Widget _buildEnquiryLeadCard(Map<String, dynamic> enquiry) {
    final enquiryId = int.tryParse(enquiry['id']?.toString() ?? '0') ?? 0;
    final pilgrimName = enquiry['pilgrim_name']?.toString() ?? 'Pilgrim User';
    final mobile = enquiry['mobile']?.toString() ?? '+91 98765 43210';
    final timeText = enquiry['time_text']?.toString() ?? 'Today, 10:24 AM';
    final pkgTitle = enquiry['package_title']?.toString() ?? 'package name dfg – 12 Days';
    final message = enquiry['message']?.toString() ?? 'Travel in Jan 2027, hotel near Haram';

    final selectedReason = _selectedReasonsMap[enquiryId] ?? 'Select';
    final isUpdating = _isUpdatingMap[enquiryId] == true;
    final colorScheme = _getReasonColorScheme(selectedReason);
    final bgColor = colorScheme['bg'] ?? const Color(0xFFF1F5F9);
    final borderColor = colorScheme['border'] ?? const Color(0xFFCBD5E1);
    final textColor = colorScheme['text'] ?? const Color(0xFF475569);

    // Initials for avatar
    final nameParts = pilgrimName.trim().split(' ');
    final initials = nameParts.length >= 2
        ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
        : (pilgrimName.isNotEmpty ? pilgrimName.substring(0, 1).toUpperCase() : 'AA');

    final city = enquiry['departure_city']?.toString() ?? 'Mumbai';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Initials Avatar + Name & Mobile + Call Button
          Row(
            children: [
              // Glossy Initials Circle Avatar
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE9FE), // Soft Lavender
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: const TextStyle(
                      color: Color(0xFF6D28D9),
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // Pilgrim Name & Mobile Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pilgrimName,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.chat_bubble_outline_rounded,
                            color: Color(0xFF16A34A), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          mobile,
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Solid Green Phone Call Button
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Calling $pilgrimName ($mobile)...')),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A), // Solid Green
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF16A34A).withValues(alpha: 0.30),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.phone, color: Colors.white, size: 18),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // WhatsApp Chat Button
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Opening WhatsApp chat with $pilgrimName ($mobile)...')),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366), // WhatsApp Green
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF25D366).withValues(alpha: 0.30),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedWhatsapp,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Line 1: Details : <Budget and payment>
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Details : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: message,
                  style: const TextStyle(
                    color: Color(0xFF334155),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Line 2: Package : <package Name>
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Package : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: pkgTitle,
                  style: const TextStyle(
                    color: Color(0xFF15803D), // Islamic Green Accent
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Line 3: Enq Raised on : <date and time>
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Enq Raised on : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: timeText,
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Line 4: City : <user city> (Separate Line Below Enq Raised on)
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'City : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: city,
                  style: const TextStyle(
                    color: Color(0xFF0369A1), // Soft Blue Accent
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Section: Action Text Label + Full-Width Reason Dropdown + Full-Width Submit Button
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Action :',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),

              // 1. Full-Width Reason Dropdown Container (Dynamic Color-Coded)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: 1.2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _presetReasons.contains(selectedReason) ? selectedReason : 'Select',
                    icon: Icon(Icons.keyboard_arrow_down_rounded,
                        color: textColor, size: 20),
                    isExpanded: true,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    items: _presetReasons.map((reason) {
                      final itemScheme = _getReasonColorScheme(reason);
                      return DropdownMenuItem<String>(
                        value: reason,
                        child: Text(
                          reason,
                          style: TextStyle(
                            color: itemScheme['text'] ?? Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        if (val == 'Call Back Request') {
                          _openCallBackDateTimePicker(enquiryId);
                        } else {
                          setState(() {
                            _selectedReasonsMap[enquiryId] = val;
                          });
                        }
                      }
                    },
                  ),
                ),
              ),

              // Scheduled Call Back Note Banner
              if (selectedReason == 'Call Back Request' &&
                  _scheduledCallBackMap.containsKey(enquiryId)) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF), // Soft Purple Tint
                    borderRadius: BorderRadius.circular(10),
                    border:
                        Border.all(color: const Color(0xFFC084FC), width: 1.2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.event_note_rounded,
                          color: Color(0xFF6B21A8), size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '📅 Scheduled Call Back: ${_scheduledCallBackMap[enquiryId]}',
                          style: const TextStyle(
                            color: Color(0xFF6B21A8),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _openCallBackDateTimePicker(enquiryId),
                        child: const Icon(Icons.edit_calendar_rounded,
                            color: Color(0xFF6B21A8), size: 16),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 8),

              // 2. Full-Width Submit Button
              SizedBox(
                width: double.infinity,
                height: 42,
                child: AppButtons.primary(
                  text: 'Submit',
                  isLoading: isUpdating,
                  borderRadius: 14,
                  height: 42,
                  onPressed: () => _handleReasonSubmit(enquiryId),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Enquiries',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.all_inclusive, color: AppColors.primary),
                title: const Text('Show All Enquiries'),
                onTap: () {
                  setState(() => _selectedPackageTitle = 'All');
                  Navigator.pop(context);
                },
              ),
              for (final pkg in _activePackages)
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, color: AppColors.primary),
                  title: Text(pkg['title']?.toString() ?? 'Package'),
                  onTap: () {
                    setState(() => _selectedPackageTitle = pkg['title']?.toString() ?? 'All');
                    Navigator.pop(context);
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
