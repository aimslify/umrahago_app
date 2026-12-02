import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_buttons.dart';
import '../../widgets/umrah_app_bar.dart';

class AgentLeadsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentLeadsScreen({
    super.key,
    this.userData,
  });

  @override
  State<AgentLeadsScreen> createState() => _AgentLeadsScreenState();
}

class _AgentLeadsScreenState extends State<AgentLeadsScreen> {
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _activePackages = [];
  String _selectedPackageTitle = 'All';

  List<Map<String, dynamic>> _allLeads = [];
  Map<int, String> _docStatusMap = {};
  Map<int, String> _paymentStatusMap = {};
  Map<int, String> _leadStatusMap = {};
  Map<int, bool> _isUpdatingMap = {};

  final List<String> _docOptions = const [
    'Not Submitted',
    'Partial Submitted',
    'Full Submitted',
  ];

  final List<String> _paymentOptions = const [
    'Not Paid',
    'Partial Paid',
    'Full Paid',
  ];

  final List<String> _leadStatusOptions = const [
    'Select',
    'Passport Expired',
    'Personal Reason',
    'Confirmed Booking',
  ];

  Map<String, Color> _getDocColorScheme(String status) {
    switch (status) {
      case 'Full Submitted':
        return {
          'bg': const Color(0xFFDCFCE7), // Soft Green Tint
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Partial Submitted':
        return {
          'bg': const Color(0xFFFEF3C7), // Soft Yellow Tint
          'border': const Color(0xFFFDE68A),
          'text': const Color(0xFFB45309),
        };
      case 'Not Submitted':
      default:
        return {
          'bg': const Color(0xFFFEE2E2), // Soft Red Tint
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
    }
  }

  Map<String, Color> _getPaymentColorScheme(String status) {
    switch (status) {
      case 'Full Paid':
        return {
          'bg': const Color(0xFFDCFCE7), // Soft Green Tint
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Partial Paid':
        return {
          'bg': const Color(0xFFFFEDD5), // Soft Amber/Orange Tint
          'border': const Color(0xFFFDBA74),
          'text': const Color(0xFFC2410C),
        };
      case 'Not Paid':
      default:
        return {
          'bg': const Color(0xFFFEE2E2), // Soft Red Tint
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
    }
  }

  Map<String, Color> _getLeadColorScheme(String status) {
    switch (status) {
      case 'Confirmed Booking':
      case 'Booking Confirmed':
        return {
          'bg': const Color(0xFFDCFCE7), // Soft Green Tint
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Personal Reason':
        return {
          'bg': const Color(0xFFFEF3C7), // Soft Yellow Tint
          'border': const Color(0xFFFDE68A),
          'text': const Color(0xFFB45309),
        };
      case 'Passport Expired':
        return {
          'bg': const Color(0xFFFEE2E2), // Soft Red Tint
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
      case 'Select':
      default:
        return {
          'bg': const Color(0xFFF1F5F9), // Soft Gray Tint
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

      // 2. Fetch Leads / Bookings for Agency
      final rawEnquiries = await ApiService.fetchEnquiries(agencyId: agencyId);
      final enquiriesList = rawEnquiries
          .where((e) => e is Map<String, dynamic>)
          .cast<Map<String, dynamic>>()
          .toList();

      // Mock/Format initial Lead Data if empty
      final list = enquiriesList.isNotEmpty
          ? enquiriesList
          : [
              {
                'id': 101,
                'pilgrim_name': 'Ahsan Ali',
                'mobile': '+91 98765 43210',
                'package_title': 'package name dfg – 12 Days',
                'departure_city': 'Mumbai',
                'doc_status': 'Not Submitted',
                'payment_status': 'Not Paid',
                'lead_status': 'Select',
                'time_text': 'Today, 10:24 AM',
              },
              {
                'id': 102,
                'pilgrim_name': 'Syed Farhan',
                'mobile': '+91 91234 56789',
                'package_title': 'package name abc – 15 Days',
                'departure_city': 'Bengaluru',
                'doc_status': 'Partial Submitted',
                'payment_status': 'Partial Paid',
                'lead_status': 'Select',
                'time_text': 'Yesterday, 04:15 PM',
              },
              {
                'id': 103,
                'pilgrim_name': 'Mohammed Rizwan',
                'mobile': '+91 99887 76655',
                'package_title': 'package name hjk – 10 Days',
                'departure_city': 'Hyderabad',
                'doc_status': 'Full Submitted',
                'payment_status': 'Full Paid',
                'lead_status': 'Confirmed Booking',
                'time_text': '24 Oct 2026',
              },
            ];

      // Populate initial statuses
      for (var lead in list) {
        final id = int.tryParse(lead['id']?.toString() ?? '0') ?? 0;
        if (id > 0) {
          _docStatusMap[id] =
              lead['doc_status']?.toString() ?? 'Not Submitted';
          _paymentStatusMap[id] =
              lead['payment_status']?.toString() ?? 'Not Paid';
          _leadStatusMap[id] =
              lead['lead_status']?.toString() ?? 'Select';
        }
      }

      setState(() {
        _activePackages = activePkgs;
        _allLeads = list;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handleDocSubmit(int leadId) async {
    final status = _docStatusMap[leadId] ?? 'Not Submitted';
    setState(() => _isUpdatingMap[leadId] = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => _isUpdatingMap[leadId] = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Document Status updated to $status for Lead #$leadId'),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handlePaymentSubmit(int leadId) async {
    final status = _paymentStatusMap[leadId] ?? 'Not Paid';
    setState(() => _isUpdatingMap[leadId] = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => _isUpdatingMap[leadId] = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Payment Status updated to $status for Lead #$leadId'),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _handleLeadStatusSubmit(int leadId) async {
    final status = _leadStatusMap[leadId] ?? 'Select';
    setState(() => _isUpdatingMap[leadId] = true);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() => _isUpdatingMap[leadId] = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Lead Status updated to $status for Lead #$leadId'),
          backgroundColor: const Color(0xFF16A34A),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  List<Map<String, dynamic>> get _filteredLeads {
    var list = _allLeads;

    // Package Filter
    if (_selectedPackageTitle != 'All') {
      list = list.where((lead) {
        final pkgTitle = (lead['package_title'] ?? '').toString();
        return pkgTitle.contains(_selectedPackageTitle) ||
            _selectedPackageTitle.contains(pkgTitle);
      }).toList();
    }

    // Search Filter
    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((lead) {
        final name = (lead['pilgrim_name'] ?? '').toString().toLowerCase();
        final phone = (lead['mobile'] ?? '').toString().toLowerCase();
        final city = (lead['departure_city'] ?? '').toString().toLowerCase();
        return name.contains(query) || phone.contains(query) || city.contains(query);
      }).toList();
    }

    return list;
  }

  Map<String, int> get _leadMetrics {
    final filtered = _filteredLeads;
    int total = filtered.length;
    int docsPending = 0;
    int paymentDue = 0;
    int fullPaid = 0;

    for (var lead in filtered) {
      final id = int.tryParse(lead['id']?.toString() ?? '0') ?? 0;
      final docStatus = _docStatusMap[id] ?? 'Not Submitted';
      final payStatus = _paymentStatusMap[id] ?? 'Not Paid';

      if (docStatus != 'Full Submitted') docsPending++;
      if (payStatus != 'Full Paid') paymentDue++;
      if (payStatus == 'Full Paid') fullPaid++;
    }

    return {
      'total': total,
      'docsPending': docsPending,
      'paymentDue': paymentDue,
      'fullPaid': fullPaid,
    };
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _leadMetrics;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2), // Warm Creamy Ivory
      body: SafeArea(
        child: Column(
          children: [
            // Top Header: Back Arrow + Leads (count) + Search & Notification Bell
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
                          // Search Bar TextField
                          if (_isSearching) ...[
                            TextField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              decoration: InputDecoration(
                                hintText: 'Search leads by name, mobile, or city...',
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

                          // 2. Packages Filter Dropdown Row
                          _buildPackageDropdownRow(),

                          const SizedBox(height: 14),

                          // 3. Summary Metric Cards
                          _buildSummaryMetricCards(metrics),

                          const SizedBox(height: 18),

                          // 4. Lead Cards List
                          if (_filteredLeads.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.folder_off_outlined,
                                      size: 42, color: Colors.grey.shade400),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'No Leads Found',
                                    style: TextStyle(
                                      color: Color(0xFF334155),
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Try selecting a different package filter.',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _filteredLeads.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                return _buildLeadCard(_filteredLeads[index]);
                              },
                            ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Top Header Widget: Back Arrow + Leads (count) + Search & Notification Bell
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
                'Leads (${_allLeads.length})',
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

  // 2. Packages Filter Dropdown Row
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

        // Flexible Dropdown
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF16A34A), width: 1.2),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: packageTitlesList.contains(_selectedPackageTitle)
                    ? _selectedPackageTitle
                    : 'All',
                icon: const Icon(Icons.keyboard_arrow_down_rounded,
                    color: Color(0xFF0F172A), size: 18),
                isDense: true,
                isExpanded: true,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
                items: packageTitlesList.map((pkgTitle) {
                  return DropdownMenuItem<String>(
                    value: pkgTitle,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.layers_outlined,
                            color: Color(0xFF0F172A), size: 14),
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

  // 3. Summary Metric Cards Row
  Widget _buildSummaryMetricCards(Map<String, int> metrics) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            'Total Leads',
            metrics['total'].toString(),
            const Color(0xFFEDE9FE), // Soft Lavender
            const Color(0xFFC084FC),
            const Color(0xFF6D28D9),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            'Docs Pending',
            metrics['docsPending'].toString(),
            const Color(0xFFFEF3C7), // Soft Yellow
            const Color(0xFFFDE68A),
            const Color(0xFFB45309),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            'Payment Due',
            metrics['paymentDue'].toString(),
            const Color(0xFFE0F2FE), // Soft Sky Blue
            const Color(0xFF7DD3FC),
            const Color(0xFF0369A1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            'Full Payment',
            metrics['fullPaid'].toString(),
            const Color(0xFFDCFCE7), // Soft Green
            const Color(0xFF86EFAC),
            const Color(0xFF15803D),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricTile(
    String title,
    String value,
    Color bgColor,
    Color borderColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textColor,
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // 4. Lead Card Component (Sleek Compact Dropdowns & Matching Right Submit Buttons)
  Widget _buildLeadCard(Map<String, dynamic> lead) {
    final leadId = int.tryParse(lead['id']?.toString() ?? '0') ?? 0;
    final pilgrimName = lead['pilgrim_name']?.toString() ?? 'Pilgrim User';
    final mobile = lead['mobile']?.toString() ?? '+91 98765 43210';
    final pkgTitle = lead['package_title']?.toString() ?? 'package name dfg – 12 Days';
    final city = lead['departure_city']?.toString() ?? 'Mumbai';

    final currentDocStatus = _docStatusMap[leadId] ?? 'Not Submitted';
    final currentPayStatus = _paymentStatusMap[leadId] ?? 'Not Paid';
    final currentLeadStatus = _leadStatusMap[leadId] ?? 'Select';
    final isUpdating = _isUpdatingMap[leadId] == true;

    final docScheme = _getDocColorScheme(currentDocStatus);
    final payScheme = _getPaymentColorScheme(currentPayStatus);
    final leadScheme = _getLeadColorScheme(currentLeadStatus);

    // Is Confirmed Booking allowed? (Requires Full Submitted Docs & Full Paid Payment)
    final canConfirmBooking =
        currentDocStatus == 'Full Submitted' && currentPayStatus == 'Full Paid';

    final availableLeadOptions = _leadStatusOptions.where((opt) {
      if (opt == 'Confirmed Booking' || opt == 'Booking Confirmed') {
        return canConfirmBooking;
      }
      return true;
    }).toList();

    // Initials for avatar
    final nameParts = pilgrimName.trim().split(' ');
    final initials = nameParts.length >= 2
        ? '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase()
        : (pilgrimName.isNotEmpty ? pilgrimName.substring(0, 1).toUpperCase() : 'AA');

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
          // Row 1: Initials Avatar + Name & Phone + Green Call Button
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

          // Line 2: Package : <package Name>
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Package : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: pkgTitle,
                  style: const TextStyle(
                    color: Color(0xFF15803D), // Islamic Green Accent
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Line 3: City : <user city>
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

          const SizedBox(height: 12),

          // Section 1: Passport/Document Status (Sleek Compact Row)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Passport/Document Status :',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 38,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 38,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        decoration: BoxDecoration(
                          color: docScheme['bg'],
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: docScheme['border']!, width: 1.2),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _docOptions.contains(currentDocStatus)
                                ? currentDocStatus
                                : 'Not Submitted',
                            icon: Icon(Icons.keyboard_arrow_down_rounded,
                                color: docScheme['text'], size: 18),
                            isDense: true,
                            isExpanded: true,
                            style: TextStyle(
                              color: docScheme['text'],
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            items: _docOptions.map((opt) {
                              final scheme = _getDocColorScheme(opt);
                              return DropdownMenuItem<String>(
                                value: opt,
                                child: Text(
                                  opt,
                                  style: TextStyle(
                                    color: scheme['text'],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _docStatusMap[leadId] = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 80,
                      height: 38,
                      child: AppButtons.primary(
                        text: 'Submit',
                        isLoading: isUpdating,
                        borderRadius: 10,
                        height: 38,
                        onPressed: () => _handleDocSubmit(leadId),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Section 2: Payment Status (Sleek Compact Row)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Payment Status :',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 38,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 38,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        decoration: BoxDecoration(
                          color: payScheme['bg'],
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: payScheme['border']!, width: 1.2),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _paymentOptions.contains(currentPayStatus)
                                ? currentPayStatus
                                : 'Not Paid',
                            icon: Icon(Icons.keyboard_arrow_down_rounded,
                                color: payScheme['text'], size: 18),
                            isDense: true,
                            isExpanded: true,
                            style: TextStyle(
                              color: payScheme['text'],
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            items: _paymentOptions.map((opt) {
                              final scheme = _getPaymentColorScheme(opt);
                              return DropdownMenuItem<String>(
                                value: opt,
                                child: Text(
                                  opt,
                                  style: TextStyle(
                                    color: scheme['text'],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _paymentStatusMap[leadId] = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 80,
                      height: 38,
                      child: AppButtons.primary(
                        text: 'Submit',
                        isLoading: isUpdating,
                        borderRadius: 10,
                        height: 38,
                        onPressed: () => _handlePaymentSubmit(leadId),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Section 3: Lead Status (Sleek Compact Row)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Lead Status :',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!canConfirmBooking)
                    const Text(
                      '(Full Docs & Payment required)',
                      style: TextStyle(
                        color: Color(0xFFD97706),
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 38,
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 38,
                        padding:
                            const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        decoration: BoxDecoration(
                          color: leadScheme['bg'],
                          borderRadius: BorderRadius.circular(10),
                          border:
                              Border.all(color: leadScheme['border']!, width: 1.2),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: availableLeadOptions.contains(currentLeadStatus)
                                ? currentLeadStatus
                                : 'Select',
                            icon: Icon(Icons.keyboard_arrow_down_rounded,
                                color: leadScheme['text'], size: 18),
                            isDense: true,
                            isExpanded: true,
                            style: TextStyle(
                              color: leadScheme['text'],
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                            items: availableLeadOptions.map((opt) {
                              final scheme = _getLeadColorScheme(opt);
                              return DropdownMenuItem<String>(
                                value: opt,
                                child: Text(
                                  opt,
                                  style: TextStyle(
                                    color: scheme['text'],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setState(() => _leadStatusMap[leadId] = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 80,
                      height: 38,
                      child: AppButtons.primary(
                        text: 'Submit',
                        isLoading: isUpdating,
                        borderRadius: 10,
                        height: 38,
                        onPressed: () => _handleLeadStatusSubmit(leadId),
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
