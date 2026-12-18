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

  List<JsonMap> _allLeads = <JsonMap>[];
  Map<int, String> _docStatusMap = <int, String>{};
  Map<int, String> _paymentStatusMap = <int, String>{};
  Map<int, String> _leadStatusMap = <int, String>{};
  Map<int, bool> _isUpdatingDocMap = <int, bool>{};
  Map<int, bool> _isUpdatingPayMap = <int, bool>{};
  Map<int, bool> _isUpdatingLeadMap = <int, bool>{};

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
    _loadDataFromDb();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
      'city_display': city,
      'ui_doc': uiDoc,
      'ui_pay': uiPay,
      'ui_lead': uiLead,
      'is_converted':
      (raw['lead_status'] ?? '').toString().toLowerCase() == 'converted',
    };
  }

  Future<void> _loadDataFromDb() async {
    setState(() => _isLoading = true);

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
    final leadId = lead['lead_id'] as int;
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
    final leadId = lead['lead_id'] as int;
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
    final leadId = lead['lead_id'] as int;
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
        await _loadDataFromDb();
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
      await _loadDataFromDb();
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

  List<JsonMap> get _filteredLeads {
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

  Map<String, int> get _leadMetrics {
    final filtered = _filteredLeads;
    final int total = filtered.length;
    int docsPending = 0;
    int paymentDue = 0;
    int fullPaid = 0;

    for (final lead in filtered) {
      final id = lead['lead_id'] as int;
      final docStatus = _docStatusMap[id] ?? 'Not Submitted';
      final payStatus = _paymentStatusMap[id] ?? 'Not Paid';

      if (docStatus != 'Full Submitted') docsPending++;
      if (payStatus != 'Full Paid') paymentDue++;
      if (payStatus == 'Full Paid') fullPaid++;
    }

    return <String, int>{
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
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(metrics['docsPending'] ?? 0),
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
                            'Search by LED ID, name, mobile, or city...',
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
                      const SizedBox(height: 14),
                      _buildSummaryMetricCards(metrics),
                      const SizedBox(height: 18),

                      if (_filteredLeads.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(26),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.folder_off_outlined,
                                  size: 42, color: Colors.grey.shade400),
                              const SizedBox(height: 10),
                              Text(
                                _allLeads.isEmpty
                                    ? 'No Active Leads Yet'
                                    : 'No Leads Match Selected Filter',
                                style: const TextStyle(
                                  color: Color(0xFF334155),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _allLeads.isEmpty
                                    ? 'Convert an enquiry using "Move to Lead" and it appears here immediately.'
                                    : 'Try selecting "All" in the package filter.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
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
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            return _buildLeadCard(_filteredLeads[index]);
                          },
                        ),

                      const SizedBox(height: 30),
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

  Widget _buildTopHeader(int pendingCount) {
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
                onTap: _loadDataFromDb,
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
                        Icons.notifications_none_rounded,
                        color: Color(0xFF064E3B),
                        size: 20,
                      ),
                    ),
                    if (pendingCount > 0)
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
                            '$pendingCount',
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

  Widget _buildSummaryMetricCards(Map<String, int> metrics) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(
            'Total Leads',
            metrics['total'].toString(),
            const Color(0xFFEDE9FE),
            const Color(0xFFC084FC),
            const Color(0xFF6D28D9),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            'Docs Pending',
            metrics['docsPending'].toString(),
            const Color(0xFFFEF3C7),
            const Color(0xFFFDE68A),
            const Color(0xFFB45309),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            'Payment Due',
            metrics['paymentDue'].toString(),
            const Color(0xFFE0F2FE),
            const Color(0xFF7DD3FC),
            const Color(0xFF0369A1),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(
            'Full Payment',
            metrics['fullPaid'].toString(),
            const Color(0xFFDCFCE7),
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

  Widget _buildLeadCard(JsonMap lead) {
    final leadId = lead['lead_id'] as int;
    final leadCode = lead['lead_code'].toString();
    final pilgrimName = lead['pilgrim_name'].toString();
    final whatsappDigits = lead['whatsapp_digits'].toString();
    final mobileDisplay = lead['mobile'].toString();
    final pkgTitle = lead['package_title'].toString();
    final city = lead['city_display'].toString();
    final seatsCount = lead['seats_count'] as int;
    final roomSharing = lead['room_sharing'].toString();
    final isConverted = lead['is_converted'] == true;

    final currentDocStatus = _docStatusMap[leadId] ?? 'Not Submitted';
    final currentPayStatus = _paymentStatusMap[leadId] ?? 'Not Paid';
    final currentLeadStatus = _leadStatusMap[leadId] ?? 'Select';

    final isUpdatingDoc = _isUpdatingDocMap[leadId] == true;
    final isUpdatingPay = _isUpdatingPayMap[leadId] == true;
    final isUpdatingLead = _isUpdatingLeadMap[leadId] == true;

    final docScheme = _getDocColorScheme(currentDocStatus);
    final payScheme = _getPaymentColorScheme(currentPayStatus);
    final leadScheme = _getLeadColorScheme(currentLeadStatus);

    final canConfirmBooking = isConverted ||
        (currentDocStatus == 'Full Submitted' &&
            currentPayStatus == 'Full Paid');

    final List<String> availableLeadOptions = _leadStatusOptions.where((opt) {
      if (opt == 'Confirmed Booking') {
        return canConfirmBooking;
      }
      return true;
    }).toList();

    final initials = ApiService.computeSmartInitials(pilgrimName);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color:
          isConverted ? const Color(0xFF86EFAC) : const Color(0xFFE2E8F0),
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
                            color: isConverted
                                ? const Color(0xFFDCFCE7)
                                : const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            leadCode,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isConverted
                                  ? const Color(0xFF15803D)
                                  : const Color(0xFF6D28D9),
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
                    color: Color(0xFF15803D),
                    fontSize: 12.5,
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
                  text: 'Seats & Room : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text:
                  '$seatsCount Seat${seatsCount > 1 ? 's' : ''} • $roomSharing',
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

          const SizedBox(height: 12),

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
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: docScheme['bg'],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: docScheme['border']!, width: 1.2),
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
                            onChanged: isConverted
                                ? null
                                : (val) {
                              if (val != null) {
                                setState(() {
                                  _docStatusMap[leadId] = val;
                                  if (val != 'Full Submitted' &&
                                      _leadStatusMap[leadId] ==
                                          'Confirmed Booking') {
                                    _leadStatusMap[leadId] = 'Select';
                                  }
                                });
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
                        isLoading: isUpdatingDoc,
                        borderRadius: 10,
                        height: 38,
                        onPressed:
                        isConverted ? () {} : () => _handleDocSubmit(lead),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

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
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: payScheme['bg'],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: payScheme['border']!, width: 1.2),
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
                            onChanged: isConverted
                                ? null
                                : (val) {
                              if (val != null) {
                                setState(() {
                                  _paymentStatusMap[leadId] = val;
                                  if (val != 'Full Paid' &&
                                      _leadStatusMap[leadId] ==
                                          'Confirmed Booking') {
                                    _leadStatusMap[leadId] = 'Select';
                                  }
                                });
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
                        isLoading: isUpdatingPay,
                        borderRadius: 10,
                        height: 38,
                        onPressed: isConverted
                            ? () {}
                            : () => _handlePaymentSubmit(lead),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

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
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: leadScheme['bg'],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: leadScheme['border']!, width: 1.2),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: availableLeadOptions
                                .contains(currentLeadStatus)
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
                            onChanged: isConverted
                                ? null
                                : (val) {
                              if (val != null) {
                                setState(
                                        () => _leadStatusMap[leadId] = val);
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 88,
                      height: 38,
                      child: AppButtons.primary(
                        text: isConverted ? 'Booked ✓' : 'Submit',
                        isLoading: isUpdatingLead,
                        borderRadius: 10,
                        height: 38,
                        onPressed: isConverted
                            ? () {}
                            : () => _handleLeadStatusSubmit(lead),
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