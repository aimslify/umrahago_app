import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_buttons.dart';

typedef JsonMap = Map<String, dynamic>;
typedef ColorSchemeMap = Map<String, Color>;

class AgentEnquiriesScreen extends StatefulWidget {
  final JsonMap? userData;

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

  List<JsonMap> _activePackages = <JsonMap>[];
  String _selectedPackageTitle = 'All';

  List<JsonMap> _allEnquiries = <JsonMap>[];
  Map<int, String> _selectedReasonsMap = <int, String>{};
  Map<int, String> _scheduledCallBackDisplayMap = <int, String>{};
  Map<int, String> _scheduledCallBackSqlMap = <int, String>{};
  Map<int, bool> _isUpdatingMap = <int, bool>{};

  final List<String> _presetReasons = const <String>[
    'Select',
    'Call Back Request',
    'Customer is Busy',
    'Not Interested',
    'Move to Lead',
  ];

  ColorSchemeMap _getReasonColorScheme(String reason) {
    switch (reason) {
      case 'Call Back Request':
        return <String, Color>{
          'bg': const Color(0xFFF3E8FF),
          'border': const Color(0xFFC084FC),
          'text': const Color(0xFF6B21A8),
        };
      case 'Customer is Busy':
        return <String, Color>{
          'bg': const Color(0xFFFEF3C7),
          'border': const Color(0xFFFDE68A),
          'text': const Color(0xFFB45309),
        };
      case 'Not Interested':
        return <String, Color>{
          'bg': const Color(0xFFFEE2E2),
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
      case 'Move to Lead':
        return <String, Color>{
          'bg': const Color(0xFFDCFCE7),
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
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

  String _dbSubstateToUiReason(String dbStatus, String dbSubstate) {
    final sub = dbSubstate.trim().toLowerCase();
    final st = dbStatus.trim().toLowerCase();
    if (sub == 'call_back_request' || sub == 'call back request') {
      return 'Call Back Request';
    }
    if (sub == 'customer_busy' || sub == 'customer is busy') {
      return 'Customer is Busy';
    }
    if (sub == 'moved_to_lead' || sub == 'move to lead') {
      return 'Move to Lead';
    }
    if (sub == 'not_interested' || sub == 'not interested' || st == 'closed') {
      return 'Not Interested';
    }
    return 'Select';
  }

  String _uiReasonToDbSubstate(String uiReason) {
    switch (uiReason) {
      case 'Call Back Request':
        return 'Call_Back_Request';
      case 'Customer is Busy':
        return 'Customer_Busy';
      case 'Not Interested':
        return 'Not_Interested';
      case 'Move to Lead':
        return 'Moved_To_Lead';
      default:
        return 'New';
    }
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

    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}, $timePart';
  }

  JsonMap _normalizeEnquiryRow(JsonMap raw) {
    final eid = int.tryParse('${raw['enquiry_id'] ?? raw['id'] ?? 0}') ?? 0;
    final code =
    (raw['enquiry_code'] ?? (eid > 0 ? 'ENQ${10000 + eid}' : 'ENQ'))
        .toString();
    final pilgrimName =
    (raw['pilgrim_name'] ?? raw['user_name'] ?? 'Pilgrim')
        .toString()
        .trim();

    final rawMobile = (raw['mobile'] ?? '').toString();
    final whatsappDigits = _normalizeWhatsAppDigits(rawMobile);
    final formattedMobileNoSpace = _formatCompactMobileNoSpaces(rawMobile);

    final pkgName =
    (raw['pkg_name'] ?? raw['raw_package_name'] ?? 'Umrah Package')
        .toString()
        .trim();
    final duration = int.tryParse('${raw['trip_duration'] ?? 0}') ?? 0;
    final packageTitle = duration > 0 ? '$pkgName – $duration Days' : pkgName;

    final seats =
        int.tryParse('${raw['seats_interested'] ?? raw['adults_count'] ?? 1}') ??
            1;
    final pkgPrice = double.tryParse('${raw['package_price'] ?? 0}') ?? 0;
    final notes = (raw['agent_notes'] ?? raw['message'] ?? '').toString().trim();

    String detailsSummary;
    if (notes.isNotEmpty && notes.toLowerCase() != 'null') {
      detailsSummary = '$seats Seat${seats > 1 ? 's' : ''} • $notes';
    } else if (pkgPrice > 0) {
      detailsSummary =
      '$seats Seat${seats > 1 ? 's' : ''} Interested • Est. ₹${(pkgPrice * seats).toInt()}';
    } else {
      detailsSummary = '$seats Seat${seats > 1 ? 's' : ''} Interested';
    }

    final dbStatus = (raw['status'] ?? 'Active').toString();
    final dbSubstate = (raw['substate'] ?? 'New').toString();
    final uiReason = _dbSubstateToUiReason(dbStatus, dbSubstate);

    return <String, dynamic>{
      ...raw,
      'enquiry_id': eid,
      'id': eid,
      'enquiry_code': code,
      'pilgrim_name': pilgrimName.isEmpty ? 'Pilgrim' : pilgrimName,
      'whatsapp_digits': whatsappDigits,
      'mobile': formattedMobileNoSpace,
      'raw_package_name': pkgName,
      'package_title': packageTitle,
      'seats_interested': seats,
      'details_text': detailsSummary,
      'time_text': _formatDbTimestamp(raw['created_at']?.toString()),
      'city_display':
      (raw['city'] ?? raw['dept_city'] ?? 'Unspecified').toString(),
      'db_status': dbStatus,
      'db_substate': dbSubstate,
      'ui_reason': uiReason,
    };
  }

  Future<void> _loadDataFromDb() async {
    setState(() => _isLoading = true);

    try {
      final rawPkgs = await ApiService.fetchAgentOwnPackages();
      final rawEnquiries = await ApiService.fetchEnquiries();

      final List<JsonMap> activePkgs =
      rawPkgs.map((p) => JsonMap.from(p)).toList();
      final List<JsonMap> normalizedList = <JsonMap>[];
      for (final e in rawEnquiries) {
        if (e is Map) {
          normalizedList.add(_normalizeEnquiryRow(JsonMap.from(e)));
        }
      }

      final Map<int, String> reasons = <int, String>{};
      final Map<int, String> callbackDisplay = <int, String>{};

      for (final e in normalizedList) {
        final id = e['enquiry_id'] as int;
        reasons[id] = e['ui_reason'] as String;
        final rawCb = (e['call_scheduled_on'] ?? '').toString().trim();
        if (rawCb.isNotEmpty && rawCb.toLowerCase() != 'null') {
          callbackDisplay[id] = _formatDbTimestamp(rawCb);
        }
      }

      if (!mounted) return;
      setState(() {
        _activePackages = activePkgs;
        _allEnquiries = normalizedList;
        _selectedReasonsMap = reasons;
        _scheduledCallBackDisplayMap = callbackDisplay;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  List<JsonMap> get _filteredEnquiries {
    final query = _searchController.text.trim().toLowerCase();
    final queryDigits = query.replaceAll(RegExp(r'[^0-9]'), '');

    return _allEnquiries.where((e) {
      final pkgName = (e['raw_package_name'] ?? '').toString().toLowerCase();
      final pilgrimName = (e['pilgrim_name'] ?? '').toString().toLowerCase();
      final mobileDigits = (e['whatsapp_digits'] ?? '').toString();
      final code = (e['enquiry_code'] ?? '').toString().toLowerCase();

      final matchesPackage = _selectedPackageTitle == 'All' ||
          pkgName == _selectedPackageTitle.toLowerCase() ||
          pkgName.contains(_selectedPackageTitle.toLowerCase());

      final matchesQuery = query.isEmpty ||
          pilgrimName.contains(query) ||
          code.contains(query) ||
          (queryDigits.isNotEmpty && mobileDigits.contains(queryDigits));

      return matchesPackage && matchesQuery;
    }).toList();
  }

  JsonMap get _calculatedMetrics {
    final list = _filteredEnquiries;
    final total = list.length;

    int countNew = 0;
    int countFollowUp = 0;
    int countClose = 0;

    for (final e in list) {
      final dbStatus = (e['db_status'] ?? 'Active').toString().toLowerCase();
      final dbSub = (e['db_substate'] ?? 'New').toString().toLowerCase();

      if (dbStatus == 'closed' ||
          dbSub == 'not_interested' ||
          dbSub == 'moved_to_lead') {
        countClose++;
      } else if (dbSub == 'call_back_request' || dbSub == 'customer_busy') {
        countFollowUp++;
      } else {
        countNew++;
      }
    }

    final newPct =
    total > 0 ? (countNew / total * 100).toStringAsFixed(1) : '0.0';
    final followPct =
    total > 0 ? (countFollowUp / total * 100).toStringAsFixed(1) : '0.0';
    final closePct =
    total > 0 ? (countClose / total * 100).toStringAsFixed(1) : '0.0';

    return <String, dynamic>{
      'total': total,
      'new': countNew,
      'newPct': newPct,
      'followUp': countFollowUp,
      'followPct': followPct,
      'close': countClose,
      'closePct': closePct,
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
      'Assalamu Alaikum $pilgrimName, reaching out regarding your UmrahaGo enquiry for "$pkgTitle".',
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
              primary: Color(0xFF064E3B),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null || !mounted) return;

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

    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final displayString =
        '${pickedDate.day} ${months[pickedDate.month - 1]} ${pickedDate.year} at $formattedHour:$minuteStr $period';

    final sqlDate =
        '${pickedDate.year.toString().padLeft(4, '0')}-${pickedDate.month.toString().padLeft(2, '0')}-${pickedDate.day.toString().padLeft(2, '0')} '
        '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}:00';

    setState(() {
      _selectedReasonsMap[enquiryId] = 'Call Back Request';
      _scheduledCallBackDisplayMap[enquiryId] = displayString;
      _scheduledCallBackSqlMap[enquiryId] = sqlDate;
    });
  }

  Future<void> _handleReasonSubmit(JsonMap enquiry) async {
    final enquiryId = enquiry['enquiry_id'] as int;
    final selectedReason = _selectedReasonsMap[enquiryId] ?? 'Select';

    if (selectedReason == 'Select') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB45309),
          content: Text('Please select an action from the dropdown first.'),
        ),
      );
      return;
    }

    if ((enquiry['db_substate'] ?? '').toString().toLowerCase() ==
        'moved_to_lead' &&
        selectedReason == 'Move to Lead') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF064E3B),
          content: Text('This enquiry has already been converted to a Lead.'),
        ),
      );
      return;
    }

    setState(() => _isUpdatingMap[enquiryId] = true);

    bool ok = false;
    String toastMessage = 'Enquiry updated to "$selectedReason"';

    if (selectedReason == 'Move to Lead') {
      final seats = int.tryParse('${enquiry['seats_interested'] ?? 1}') ?? 1;
      final res = await ApiService.convertEnquiryToLead(
        enquiryId,
        seatsCount: seats,
      );
      ok = res != null && res['success'] == true;
      if (ok) {
        final leadCode = (res['lead_code'] ?? 'Lead').toString();
        toastMessage =
        'Converted to $leadCode! View it in your Leads pipeline.';
      }
    } else {
      final dbSubstate = _uiReasonToDbSubstate(selectedReason);
      final sqlCallback = _scheduledCallBackSqlMap[enquiryId];
      ok = await ApiService.updateEnquiryStatus(
        enquiryId,
        dbSubstate,
        callScheduledOn:
        selectedReason == 'Call Back Request' ? sqlCallback : null,
      );
    }

    if (!mounted) return;
    setState(() => _isUpdatingMap[enquiryId] = false);

    if (ok) {
      await _loadDataFromDb();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFFD4AF37), size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(toastMessage)),
            ],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Could not update enquiry. Please check server connection.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _calculatedMetrics;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(metrics['new'] as int),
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
                            'Search by ENQ ID, pilgrim name or mobile...',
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

                      _buildSummaryMetricCards(metrics),
                      const SizedBox(height: 18),

                      if (_filteredEnquiries.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            children: [
                              const Icon(Icons.inbox_outlined,
                                  color: Colors.grey, size: 42),
                              const SizedBox(height: 10),
                              Text(
                                _allEnquiries.isEmpty
                                    ? 'No Pilgrim Enquiries Yet'
                                    : 'No enquiries match the selected filter',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _allEnquiries.isEmpty
                                    ? 'When pilgrims enquire on your published packages, they appear here live.'
                                    : 'Try switching the package dropdown back to "All".',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        for (int i = 0;
                        i < _filteredEnquiries.length;
                        i++) ...[
                          _buildEnquiryLeadCard(_filteredEnquiries[i]),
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

  Widget _buildTopHeader(int newCount) {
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
                    if (newCount > 0)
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
                            '$newCount',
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
    for (final e in _allEnquiries) {
      final t = (e['raw_package_name'] ?? '').toString().trim();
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

  Widget _buildEnquiryLeadCard(JsonMap enquiry) {
    final enquiryId = enquiry['enquiry_id'] as int;
    final enquiryCode = enquiry['enquiry_code'].toString();
    final pilgrimName = enquiry['pilgrim_name'].toString();
    final whatsappDigits = enquiry['whatsapp_digits'].toString();
    final mobileDisplay = enquiry['mobile'].toString();
    final timeText = enquiry['time_text'].toString();
    final pkgTitle = enquiry['package_title'].toString();
    final detailsText = enquiry['details_text'].toString();
    final city = enquiry['city_display'].toString();
    final isAlreadyLead =
        (enquiry['db_substate'] ?? '').toString().toLowerCase() ==
            'moved_to_lead';

    final selectedReason = _selectedReasonsMap[enquiryId] ?? 'Select';
    final isUpdating = _isUpdatingMap[enquiryId] == true;
    final colorScheme = _getReasonColorScheme(selectedReason);
    final bgColor = colorScheme['bg'] ?? const Color(0xFFF1F5F9);
    final borderColor = colorScheme['border'] ?? const Color(0xFFCBD5E1);
    final textColor = colorScheme['text'] ?? const Color(0xFF475569);

    final initials = ApiService.computeSmartInitials(pilgrimName);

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
                            enquiryCode,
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
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor, width: 1.2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _presetReasons.contains(selectedReason)
                        ? selectedReason
                        : 'Select',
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
                    onChanged: isAlreadyLead
                        ? null
                        : (val) {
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
              if (selectedReason == 'Call Back Request' &&
                  _scheduledCallBackDisplayMap.containsKey(enquiryId)) ...[
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF),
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
                          'Scheduled Call Back: ${_scheduledCallBackDisplayMap[enquiryId]}',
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
              SizedBox(
                width: double.infinity,
                height: 42,
                child: AppButtons.primary(
                  text: isAlreadyLead
                      ? 'Converted to Lead ✓'
                      : (selectedReason == 'Move to Lead'
                      ? 'Convert to Lead'
                      : 'Submit'),
                  isLoading: isUpdating,
                  borderRadius: 14,
                  height: 42,
                  onPressed: isAlreadyLead
                      ? () {}
                      : () => _handleReasonSubmit(enquiry),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}