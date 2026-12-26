import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_buttons.dart';

typedef JsonMap = Map<String, dynamic>;
typedef ColorSchemeMap = Map<String, Color>;

class AgentLeadsScreen extends StatefulWidget {
  final JsonMap? userData;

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

  List<JsonMap> _activePackages = <JsonMap>[];
  String _selectedPackageTitle = 'All';

  /// Active Lead Queue Filter Tab:
  /// 'actionable'  (All Active Leads)
  /// 'docsPending' (Docs Pending)
  /// 'paymentDue'  (Payment Due)
  /// 'fullPaid'    (Full Paid / Ready)
  String _activeLeadTab = 'actionable';

  List<JsonMap> _allLeads = <JsonMap>[];
  Map<int, String> _docStatusMap = <int, String>{};
  Map<int, String> _paymentStatusMap = <int, String>{};
  Map<int, String> _leadStatusMap = <int, String>{};
  final Map<int, bool> _isUpdatingDocMap = <int, bool>{};
  final Map<int, bool> _isUpdatingPayMap = <int, bool>{};
  final Map<int, bool> _isUpdatingLeadMap = <int, bool>{};

  final List<String> _docOptions = const <String>[
    'Not Submitted',
    'Partial Submitted',
    'Full Submitted',
  ];

  final List<String> _paymentOptions = const <String>[
    'Not Paid',
    'Partial Paid',
    'Full Paid',
  ];

  final List<String> _leadStatusOptions = const <String>[
    'Select',
    'Passport Expired',
    'Personal Reason',
    'Confirmed Booking',
  ];

  ColorSchemeMap _getDocColorScheme(String status) {
    switch (status) {
      case 'Full Submitted':
        return <String, Color>{
          'bg': const Color(0xFFDCFCE7),
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Partial Submitted':
        return <String, Color>{
          'bg': const Color(0xFFFEF3C7),
          'border': const Color(0xFFFDE68A),
          'text': const Color(0xFFB45309),
        };
      case 'Not Submitted':
      default:
        return <String, Color>{
          'bg': const Color(0xFFFEE2E2),
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
    }
  }

  ColorSchemeMap _getPaymentColorScheme(String status) {
    switch (status) {
      case 'Full Paid':
        return <String, Color>{
          'bg': const Color(0xFFDCFCE7),
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Partial Paid':
        return <String, Color>{
          'bg': const Color(0xFFFFEDD5),
          'border': const Color(0xFFFDBA74),
          'text': const Color(0xFFC2410C),
        };
      case 'Not Paid':
      default:
        return <String, Color>{
          'bg': const Color(0xFFFEE2E2),
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
    }
  }

  ColorSchemeMap _getLeadColorScheme(String status) {
    switch (status) {
      case 'Confirmed Booking':
      case 'Booking Confirmed':
        return <String, Color>{
          'bg': const Color(0xFFDCFCE7),
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Personal Reason':
        return <String, Color>{
          'bg': const Color(0xFFFEF3C7),
          'border': const Color(0xFFFDE68A),
          'text': const Color(0xFFB45309),
        };
      case 'Passport Expired':
        return <String, Color>{
          'bg': const Color(0xFFFEE2E2),
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
      case 'Select':
      default:
        return <String, Color>{
          'bg': const Color(0xFFF1F5F9),
          'border': const Color(0xFFCBD5E1),
          'text': const Color(0xFF475569),
        };
    }
  }

  @override
  void initState() {
    super.initState();
    ApiService.agentCrmVersion.addListener(_onCrmChangedExternally);
    _loadDataFromDb();
  }

  @override
  void dispose() {
    ApiService.agentCrmVersion.removeListener(_onCrmChangedExternally);
    _searchController.dispose();
    super.dispose();
  }

  void _onCrmChangedExternally() {
    if (mounted && !_isLoading) {
      _loadDataFromDb(silent: true);
    }
  }

  String _normalizeWhatsAppDigits(String? rawMobile) {
    final digitsOnly =
    (rawMobile ?? '').replaceAll(RegExp(r'[^0-9]'), '').trim();
    if (digitsOnly.isEmpty) return '';
    if (digitsOnly.length == 10) return '91$digitsOnly';
    if (digitsOnly.length == 11 && digitsOnly.startsWith('0')) {
      return '91${digitsOnly.substring(1)}';
    }
    return digitsOnly;
  }

  String _formatCompactMobileNoSpaces(String? rawMobile) {
    final waDigits = _normalizeWhatsAppDigits(rawMobile);
    return waDigits.isEmpty ? '—' : '+$waDigits';
  }

  String _formatDbTimestamp(String? rawIso) {
    if (rawIso == null || rawIso.trim().isEmpty || rawIso == 'null') {
      return 'Just now';
    }
    final parsed = DateTime.tryParse(rawIso.replaceFirst(' ', 'T'));
    if (parsed == null) return rawIso;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final targetDay = DateTime(parsed.year, parsed.month, parsed.day);
    final diffDays = today.difference(targetDay).inDays;

    final hour12 = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
    final amPm = parsed.hour >= 12 ? 'PM' : 'AM';
    final minStr = parsed.minute.toString().padLeft(2, '0');
    final timePart = '$hour12:$minStr $amPm';

    if (diffDays == 0) return 'Today, $timePart';
    if (diffDays == 1) return 'Yesterday, $timePart';

    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}, $timePart';
  }

  String _dbDocToUi(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();
    if (v == 'verified' || v == 'full_submitted' || v == 'full submitted') {
      return 'Full Submitted';
    }
    if (v == 'partial_submitted' || v == 'partial submitted' || v == 'partial') {
      return 'Partial Submitted';
    }
    return 'Not Submitted';
  }

  String _uiDocToDb(String ui) {
    switch (ui) {
      case 'Full Submitted':
        return 'Verified';
      case 'Partial Submitted':
        return 'Partial_Submitted';
      default:
        return 'Pending';
    }
  }

  String _dbPayToUi(String? raw) {
    final v = (raw ?? '').trim().toLowerCase();
    if (v == 'full_paid' || v == 'full paid' || v == 'paid') {
      return 'Full Paid';
    }
    if (v == 'advance_paid' || v == 'partial_paid' || v == 'partial paid') {
      return 'Partial Paid';
    }
    return 'Not Paid';
  }

  String _uiPayToDb(String ui) {
    switch (ui) {
      case 'Full Paid':
        return 'Full_Paid';
      case 'Partial Paid':
        return 'Advance_Paid';
      default:
        return 'Pending';
    }
  }

  String _dbLeadStatusToUi(String? rawStatus, String? rawRemarks) {
    final st = (rawStatus ?? '').trim().toLowerCase();
    final rem = (rawRemarks ?? '').trim().toLowerCase();
    if (st == 'converted' || st == 'confirmed booking') {
      return 'Confirmed Booking';
    }
    if (st == 'dropped') {
      if (rem.contains('passport')) return 'Passport Expired';
      return 'Personal Reason';
    }
    return 'Select';
  }

  JsonMap _normalizeLeadRow(JsonMap raw) {
    final lid = int.tryParse('${raw['lead_id'] ?? raw['id'] ?? 0}') ?? 0;
    final leadCode =
    (raw['lead_code'] ?? (lid > 0 ? 'LED${10000 + lid}' : 'LED'))
        .toString();
    final pilgrimName = (raw['pilgrim_name'] ?? 'Pilgrim').toString().trim();

    final rawMobile = (raw['mobile'] ?? '').toString();
    final whatsappDigits = _normalizeWhatsAppDigits(rawMobile);
    final mobileNoSpace = _formatCompactMobileNoSpaces(rawMobile);

    final pkgName =
    (raw['pkg_name'] ?? raw['raw_package_name'] ?? 'Umrah Package')
        .toString()
        .trim();
    final duration = int.tryParse('${raw['trip_duration'] ?? 0}') ?? 0;
    final packageTitle = duration > 0 ? '$pkgName – $duration Days' : pkgName;

    final seats = int.tryParse('${raw['seats_count'] ?? 1}') ?? 1;
    final roomSharing = (raw['room_sharing'] ?? 'Quad Sharing').toString();
    final city = (raw['city'] ?? raw['dept_city'] ?? 'Unspecified').toString();

    final uiDoc = _dbDocToUi(raw['document_status']?.toString());
    final uiPay = _dbPayToUi(raw['payment_status']?.toString());
    final uiLead = _dbLeadStatusToUi(
      raw['lead_status']?.toString(),
      raw['remarks']?.toString(),
    );

    return <String, dynamic>{
      ...raw,
      'lead_id': lid,
      'id': lid,
      'lead_code': leadCode,
      'pilgrim_name': pilgrimName.isEmpty ? 'Pilgrim' : pilgrimName,
      'whatsapp_digits': whatsappDigits,
      'mobile': mobileNoSpace,
      'raw_package_name': pkgName,
      'package_title': packageTitle,
      'seats_count': seats,
      'room_sharing': roomSharing,
      'details_text': '$seats Seat${seats > 1 ? 's' : ''} • $roomSharing',
      'time_text': _formatDbTimestamp(raw['created_at']?.toString()),
      'city_display': city,
      'ui_doc': uiDoc,
      'ui_pay': uiPay,
      'ui_lead': uiLead,
      'is_converted':
      (raw['lead_status'] ?? '').toString().toLowerCase() == 'converted',
    };
  }

  Future<void> _loadDataFromDb({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final rawPkgs = await ApiService.fetchAgentOwnPackages();
      final rawLeads = await ApiService.fetchAgentLeads();

      final List<JsonMap> activePkgs = rawPkgs
          .map((p) => JsonMap.from(p))
          .toList();
      final List<JsonMap> normalizedLeads = rawLeads
          .map((l) => _normalizeLeadRow(JsonMap.from(l)))
          .toList();

      final Map<int, String> docMap = <int, String>{};
      final Map<int, String> payMap = <int, String>{};
      final Map<int, String> leadMap = <int, String>{};

      for (final lead in normalizedLeads) {
        final id = lead['lead_id'] as int;
        if (id > 0) {
          docMap[id] = lead['ui_doc'] as String;
          payMap[id] = lead['ui_pay'] as String;
          leadMap[id] = lead['ui_lead'] as String;
        }
      }

      if (!mounted) return;
      setState(() {
        _activePackages = activePkgs;
        _allLeads = normalizedLeads;
        _docStatusMap = docMap;
        _paymentStatusMap = payMap;
        _leadStatusMap = leadMap;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<JsonMap> get _packageAndSearchScopedLeads {
    var list = _allLeads;

    if (_selectedPackageTitle != 'All') {
      list = list.where((lead) {
        final rawPkg =
        (lead['raw_package_name'] ?? '').toString().toLowerCase();
        return rawPkg == _selectedPackageTitle.toLowerCase() ||
            rawPkg.contains(_selectedPackageTitle.toLowerCase());
      }).toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    final queryDigits = query.replaceAll(RegExp(r'[^0-9]'), '');
    if (query.isNotEmpty) {
      list = list.where((lead) {
        final name = (lead['pilgrim_name'] ?? '').toString().toLowerCase();
        final digits = (lead['whatsapp_digits'] ?? '').toString();
        final city = (lead['city_display'] ?? '').toString().toLowerCase();
        final code = (lead['lead_code'] ?? '').toString().toLowerCase();
        return name.contains(query) ||
            city.contains(query) ||
            code.contains(query) ||
            (queryDigits.isNotEmpty && digits.contains(queryDigits));
      }).toList();
    }

    return list;
  }

  List<JsonMap> get _visibleQueueLeads {
    final base = _packageAndSearchScopedLeads;
    return base.where((lead) {
      final id = lead['lead_id'] as int;
      final docStatus = _docStatusMap[id] ?? 'Not Submitted';
      final payStatus = _paymentStatusMap[id] ?? 'Not Paid';

      if (_activeLeadTab == 'docsPending') {
        return docStatus != 'Full Submitted';
      }
      if (_activeLeadTab == 'paymentDue') {
        return payStatus != 'Full Paid';
      }
      if (_activeLeadTab == 'fullPaid') {
        return payStatus == 'Full Paid';
      }
      // Default 'actionable' -> shows all active leads
      return true;
    }).toList();
  }

  JsonMap get _calculatedMetrics {
    final list = _packageAndSearchScopedLeads;
    final int total = list.length;
    int docsPending = 0;
    int paymentDue = 0;
    int fullPaid = 0;

    for (final lead in list) {
      final id = lead['lead_id'] as int;
      final docStatus = _docStatusMap[id] ?? 'Not Submitted';
      final payStatus = _paymentStatusMap[id] ?? 'Not Paid';

      if (docStatus != 'Full Submitted') docsPending++;
      if (payStatus != 'Full Paid') paymentDue++;
      if (payStatus == 'Full Paid') fullPaid++;
    }

    final docsPct =
    total > 0 ? (docsPending / total * 100).toStringAsFixed(0) : '0';
    final payPct =
    total > 0 ? (paymentDue / total * 100).toStringAsFixed(0) : '0';
    final readyPct =
    total > 0 ? (fullPaid / total * 100).toStringAsFixed(0) : '0';

    return <String, dynamic>{
      'actionable': total,
      'docsPending': docsPending,
      'docsPct': docsPct,
      'paymentDue': paymentDue,
      'payPct': payPct,
      'fullPaid': fullPaid,
      'readyPct': readyPct,
    };
  }

  Future<void> _launchPhoneCall(
      String whatsappDigits, String pilgrimName) async {
    final cleanDigits = _normalizeWhatsAppDigits(whatsappDigits);
    if (cleanDigits.isEmpty) return;

    final dialNumber = '+$cleanDigits';
    final uri = Uri.parse('tel:$dialNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Dialing $pilgrimName ($dialNumber)...')),
      );
    }
  }

  Future<void> _launchWhatsAppChat(
      String whatsappDigits,
      String pilgrimName,
      String pkgTitle,
      ) async {
    final cleanNoSpaceNumber = _normalizeWhatsAppDigits(whatsappDigits);
    if (cleanNoSpaceNumber.isEmpty) return;

    final greeting = Uri.encodeComponent(
      'Assalamu Alaikum $pilgrimName, following up on your Umrah documentation & booking for "$pkgTitle".',
    );

    final nativeWaUri = Uri.parse(
      'whatsapp://send?phone=$cleanNoSpaceNumber&text=$greeting',
    );
    if (await canLaunchUrl(nativeWaUri)) {
      await launchUrl(nativeWaUri, mode: LaunchMode.externalApplication);
      return;
    }

    final webWaUri = Uri.parse(
      'https://wa.me/$cleanNoSpaceNumber?text=$greeting',
    );
    await launchUrl(webWaUri, mode: LaunchMode.externalApplication);
  }

  Future<void> _handleDocSubmit(JsonMap lead) async {
    final leadId = int.tryParse('${lead['lead_id'] ?? 0}') ?? 0;
    final uiStatus = _docStatusMap[leadId] ?? 'Not Submitted';

    setState(() => _isUpdatingDocMap[leadId] = true);
    final ok = await ApiService.updateLeadBadges(
      leadId: leadId,
      documentStatus: _uiDocToDb(uiStatus),
    );
    if (!mounted) return;
    setState(() => _isUpdatingDocMap[leadId] = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Document status saved as "$uiStatus" for ${lead['lead_code']}'),
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadDataFromDb(silent: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ApiService.lastError.isNotEmpty
              ? ApiService.lastError
              : 'Failed to update document status.'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _handlePaymentSubmit(JsonMap lead) async {
    final leadId = int.tryParse('${lead['lead_id'] ?? 0}') ?? 0;
    final uiStatus = _paymentStatusMap[leadId] ?? 'Not Paid';

    setState(() => _isUpdatingPayMap[leadId] = true);
    final ok = await ApiService.updateLeadBadges(
      leadId: leadId,
      paymentStatus: _uiPayToDb(uiStatus),
    );
    if (!mounted) return;
    setState(() => _isUpdatingPayMap[leadId] = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Payment status saved as "$uiStatus" for ${lead['lead_code']}'),
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await _loadDataFromDb(silent: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ApiService.lastError.isNotEmpty
              ? ApiService.lastError
              : 'Failed to update payment status.'),
          backgroundColor: const Color(0xFFDC2626),
        ),
      );
    }
  }

  Future<void> _handleLeadStatusSubmit(JsonMap lead) async {
    final leadId = int.tryParse('${lead['lead_id'] ?? 0}') ?? 0;
    final selectedLeadStatus = _leadStatusMap[leadId] ?? 'Select';
    final currentDoc = _docStatusMap[leadId] ?? 'Not Submitted';
    final currentPay = _paymentStatusMap[leadId] ?? 'Not Paid';

    if (selectedLeadStatus == 'Select') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB45309),
          content: Text('Please select a Lead Status first.'),
        ),
      );
      return;
    }

    setState(() => _isUpdatingLeadMap[leadId] = true);

    if (selectedLeadStatus == 'Confirmed Booking') {
      if (currentDoc != 'Full Submitted' || currentPay != 'Full Paid') {
        setState(() => _isUpdatingLeadMap[leadId] = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Color(0xFFB45309),
            content: Text(
                'Both Full Submitted Documents & Full Paid Payment are required to confirm booking.'),
          ),
        );
        return;
      }

      await ApiService.updateLeadBadges(
        leadId: leadId,
        documentStatus: 'Verified',
        paymentStatus: 'Full_Paid',
      );

      final seats = int.tryParse('${lead['seats_count'] ?? 1}') ?? 1;
      final res = await ApiService.confirmLeadToBooking(
        leadId,
        seatsBooked: seats,
      );

      if (!mounted) return;
      setState(() => _isUpdatingLeadMap[leadId] = false);

      if (res != null && res['success'] == true) {
        final bkgCode = (res['booking_code'] ?? 'Booking').toString();
        await _loadDataFromDb(silent: true);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF064E3B),
            behavior: SnackBarBehavior.floating,
            content: Text(
                'Booking Confirmed ($bkgCode)! $seats seat(s) reserved & moved to Bookings.'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text(ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Could not confirm booking. Check available package seats.'),
          ),
        );
      }
      return;
    }

    final ok = await ApiService.updateLeadBadges(
      leadId: leadId,
      documentStatus: _uiDocToDb(currentDoc),
      paymentStatus: _uiPayToDb(currentPay),
      leadStatus: 'Dropped',
      remarks: 'Dropped: $selectedLeadStatus',
    );

    if (!mounted) return;
    setState(() => _isUpdatingLeadMap[leadId] = false);

    if (ok) {
      await _loadDataFromDb(silent: true);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
          content:
          Text('${lead['lead_code']} marked Closed ($selectedLeadStatus).'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(ApiService.lastError.isNotEmpty
              ? ApiService.lastError
              : 'Failed to update lead status.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _calculatedMetrics;
    final visibleCards = _visibleQueueLeads;
    final actionableCount = metrics['actionable'] as int;
    final docsPendingCount = metrics['docsPending'] as int;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(
              actionableCount: actionableCount,
              docsPendingCount: docsPendingCount,
            ),
            Expanded(
              child: _isLoading
                  ? const Center(
                child:
                CircularProgressIndicator(color: AppColors.primary),
              )
                  : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadDataFromDb,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isSearching) ...[
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText:
                            'Search by LED ID, pilgrim name or mobile...',
                            prefixIcon: const Icon(Icons.search,
                                color: AppColors.primary),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear,
                                  color: Colors.grey),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _isSearching = false);
                              },
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                  color: Color(0xFFCBD5E1)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      _buildPackageDropdownRow(),
                      const SizedBox(height: 12),

                      if (_selectedPackageTitle != 'All') ...[
                        _buildSelectedPackageBanner(),
                        const SizedBox(height: 14),
                      ],

                      // Tappable Metric Cards (Filter Queue on Tap)
                      _buildSummaryMetricCards(metrics),
                      const SizedBox(height: 14),

                      if (visibleCards.isEmpty)
                        _buildQueueEmptyState(metrics)
                      else
                        for (int i = 0;
                        i < visibleCards.length;
                        i++) ...[
                          _buildLeadCard(visibleCards[i]),
                          const SizedBox(height: 12),
                        ],

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopHeader({
    required int actionableCount,
    required int docsPendingCount,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFFFAF7F2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Row(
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
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Leads ($actionableCount)',
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        'Qualified leads pipeline • Track documents & payments',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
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
              InkWell(
                onTap: () => _loadDataFromDb(),
                borderRadius: BorderRadius.circular(12),
                child: Stack(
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
                        Icons.refresh_rounded,
                        color: Color(0xFF064E3B),
                        size: 20,
                      ),
                    ),
                    if (docsPendingCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFFDC2626),
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$docsPendingCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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

  Widget _buildQueueEmptyState(JsonMap metrics) {
    String heading;
    String subtext;
    IconData icon;

    if (_activeLeadTab == 'docsPending') {
      icon = Icons.assignment_outlined;
      heading = 'No Docs Pending';
      subtext = 'All active leads have submitted their required travel documents.';
    } else if (_activeLeadTab == 'paymentDue') {
      icon = Icons.payment_rounded;
      heading = 'No Payment Due';
      subtext = 'All active leads have completed their payment milestones.';
    } else if (_activeLeadTab == 'fullPaid') {
      icon = Icons.verified_user_rounded;
      heading = 'No Ready Bookings';
      subtext = 'Leads with Full Payment will appear here ready to confirm.';
    } else {
      icon = Icons.folder_off_outlined;
      heading = 'Zero Active Leads in Pipeline';
      subtext = _allLeads.isEmpty
          ? 'Convert an enquiry using "Move to Lead" and it will appear here live.'
          : 'No leads match your current package selection or search criteria.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF064E3B), size: 42),
          const SizedBox(height: 10),
          Text(
            heading,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtext,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          if (_selectedPackageTitle != 'All') ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => setState(() => _selectedPackageTitle = 'All'),
              icon: const Icon(Icons.layers_clear_outlined, size: 16),
              label: const Text('Show All Packages'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPackageDropdownRow() {
    final Set<String> titleSet = <String>{};
    for (final p in _activePackages) {
      final t = (p['pkg_name'] ?? p['title'] ?? '').toString().trim();
      if (t.isNotEmpty) titleSet.add(t);
    }
    for (final l in _allLeads) {
      final t = (l['raw_package_name'] ?? '').toString().trim();
      if (t.isNotEmpty) titleSet.add(t);
    }

    final List<String> packageTitlesList = <String>['All', ...titleSet];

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

  Widget _buildSelectedPackageBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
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
    );
  }

  Widget _buildSummaryMetricCards(JsonMap metrics) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricPillCard(
            title: 'Active',
            value: metrics['actionable'].toString(),
            footerText: 'Total Pipeline',
            icon: Icons.bolt_rounded,
            badgeBg: const Color(0xFFEDE9FE),
            borderColor: const Color(0xFFC084FC),
            textColor: const Color(0xFF6D28D9),
            isSelected: _activeLeadTab == 'actionable',
            onTap: () => setState(() => _activeLeadTab = 'actionable'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildMetricPillCard(
            title: 'Docs Pend.',
            value: metrics['docsPending'].toString(),
            footerText: '(${metrics['docsPct']}%)',
            icon: Icons.assignment_outlined,
            badgeBg: const Color(0xFFFEF3C7),
            borderColor: const Color(0xFFFDE68A),
            textColor: const Color(0xFFB45309),
            isSelected: _activeLeadTab == 'docsPending',
            onTap: () => setState(() => _activeLeadTab = 'docsPending'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildMetricPillCard(
            title: 'Pay Due',
            value: metrics['paymentDue'].toString(),
            footerText: '(${metrics['payPct']}%)',
            icon: Icons.payments_outlined,
            badgeBg: const Color(0xFFE0F2FE),
            borderColor: const Color(0xFF93C5FD),
            textColor: const Color(0xFF0369A1),
            isSelected: _activeLeadTab == 'paymentDue',
            onTap: () => setState(() => _activeLeadTab = 'paymentDue'),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _buildMetricPillCard(
            title: 'Full Paid',
            value: metrics['fullPaid'].toString(),
            footerText: '(${metrics['readyPct']}%)',
            icon: Icons.verified_user_rounded,
            badgeBg: const Color(0xFFDCFCE7),
            borderColor: const Color(0xFF86EFAC),
            textColor: const Color(0xFF15803D),
            isSelected: _activeLeadTab == 'fullPaid',
            onTap: () => setState(() => _activeLeadTab = 'fullPaid'),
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
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: badgeBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? textColor : borderColor,
            width: isSelected ? 2.0 : 1.2,
          ),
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
      ),
    );
  }

  Widget _buildLeadCard(JsonMap lead) {
    final leadId = lead['lead_id'] as int;
    final leadCode = lead['lead_code'].toString();
    final pilgrimName = lead['pilgrim_name'].toString();
    final whatsappDigits = lead['whatsapp_digits'].toString();
    final mobileDisplay = lead['mobile'].toString();
    final timeText = lead['time_text'].toString();
    final pkgTitle = lead['package_title'].toString();
    final detailsText = lead['details_text'].toString();
    final city = lead['city_display'].toString();

    final currentDoc = _docStatusMap[leadId] ?? 'Not Submitted';
    final currentPay = _paymentStatusMap[leadId] ?? 'Not Paid';
    final currentLeadStatus = _leadStatusMap[leadId] ?? 'Select';

    final isUpdatingDoc = _isUpdatingDocMap[leadId] == true;
    final isUpdatingPay = _isUpdatingPayMap[leadId] == true;
    final isUpdatingLead = _isUpdatingLeadMap[leadId] == true;

    final docScheme = _getDocColorScheme(currentDoc);
    final payScheme = _getPaymentColorScheme(currentPay);
    final leadScheme = _getLeadColorScheme(currentLeadStatus);

    final initials = ApiService.computeSmartInitials(pilgrimName);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
          width: 1.2,
        ),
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
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Color(0xFFEDE9FE),
                  shape: BoxShape.circle,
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
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            pilgrimName,
                            style: const TextStyle(
                              color: Color(0xFF0F172A),
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            leadCode,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.phone_iphone_rounded,
                            color: Color(0xFF16A34A), size: 14),
                        const SizedBox(width: 4),
                        Text(
                          mobileDisplay,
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
              InkWell(
                onTap: () => _launchPhoneCall(whatsappDigits, pilgrimName),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(Icons.phone, color: Colors.white, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () =>
                    _launchWhatsAppChat(whatsappDigits, pilgrimName, pkgTitle),
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366),
                    borderRadius: BorderRadius.circular(12),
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
                  text: detailsText,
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
                    color: Color(0xFF15803D),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Lead Created : ',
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
                    color: Color(0xFF0369A1),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 1. DOCS STATUS (Dropdown on Left, Submit on Right)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Docs Status :',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: docScheme['bg'],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: docScheme['border']!, width: 1.2),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _docOptions.contains(currentDoc)
                              ? currentDoc
                              : 'Not Submitted',
                          icon: Icon(Icons.keyboard_arrow_down_rounded,
                              color: docScheme['text'], size: 18),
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
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: isUpdatingDoc
                              ? null
                              : (val) {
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
                    height: 38,
                    child: AppButtons.primary(
                      text: 'Submit',
                      isLoading: isUpdatingDoc,
                      borderRadius: 10,
                      height: 38,
                      onPressed: () => _handleDocSubmit(lead),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 2. PAYMENT STATUS (Dropdown on Left, Submit on Right)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Payment Status :',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: payScheme['bg'],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: payScheme['border']!, width: 1.2),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _paymentOptions.contains(currentPay)
                              ? currentPay
                              : 'Not Paid',
                          icon: Icon(Icons.keyboard_arrow_down_rounded,
                              color: payScheme['text'], size: 18),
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
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: isUpdatingPay
                              ? null
                              : (val) {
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
                    height: 38,
                    child: AppButtons.primary(
                      text: 'Submit',
                      isLoading: isUpdatingPay,
                      borderRadius: 10,
                      height: 38,
                      onPressed: () => _handlePaymentSubmit(lead),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 12),

          // 3. LEAD ACTION (Dropdown on Left, Submit/Confirm on Right)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Lead Action :',
                style: TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 2),
                      decoration: BoxDecoration(
                        color: leadScheme['bg'],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: leadScheme['border']!, width: 1.2),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _leadStatusOptions.contains(currentLeadStatus)
                              ? currentLeadStatus
                              : 'Select',
                          icon: Icon(Icons.keyboard_arrow_down_rounded,
                              color: leadScheme['text'], size: 18),
                          isExpanded: true,
                          style: TextStyle(
                            color: leadScheme['text'],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                          items: _leadStatusOptions.map((opt) {
                            final itemScheme = _getLeadColorScheme(opt);
                            return DropdownMenuItem<String>(
                              value: opt,
                              child: Text(
                                opt,
                                style: TextStyle(
                                  color: itemScheme['text'],
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _leadStatusMap[leadId] = val;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 40,
                    child: AppButtons.primary(
                      text: currentLeadStatus == 'Confirmed Booking'
                          ? 'Confirm Booking'
                          : 'Submit',
                      isLoading: isUpdatingLead,
                      borderRadius: 12,
                      height: 40,
                      onPressed: () => _handleLeadStatusSubmit(lead),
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
}
