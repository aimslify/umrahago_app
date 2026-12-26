import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_buttons.dart';

typedef JsonMap = Map<String, dynamic>;
typedef ColorSchemeMap = Map<String, Color>;

class AgentCallbacksScreen extends StatefulWidget {
  final JsonMap? userData;

  const AgentCallbacksScreen({
    super.key,
    this.userData,
  });

  @override
  State<AgentCallbacksScreen> createState() => _AgentCallbacksScreenState();
}

class _AgentCallbacksScreenState extends State<AgentCallbacksScreen> {
  bool _isLoading = true;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  List<JsonMap> _activePackages = <JsonMap>[];
  String _selectedPackageTitle = 'All';

  /// Call-Back Queue Filter Tabs:
  /// 'actionable' (All Active Call-Backs)
  /// 'today'      (Scheduled Call-Backs Due Today / Overdue)
  /// 'closed'     (Closed / Not Interested Archive)
  String _activeQueueTab = 'actionable';

  List<JsonMap> _allEnquiries = <JsonMap>[];
  Map<int, String> _selectedReasonsMap = <int, String>{};
  Map<int, String> _scheduledCallBackDisplayMap = <int, String>{};
  final Map<int, String> _scheduledCallBackSqlMap = <int, String>{};
  final Map<int, bool> _isUpdatingMap = <int, bool>{};

  final List<String> _presetReasons = const [
    'Select',
    'Call Back Request',
    'Customer is Busy',
    'Not Interested',
    'Move to Lead',
  ];

  ColorSchemeMap _getReasonColorScheme(String reason) {
    switch (reason) {
      case 'Call Back Request':
        return {
          'bg': const Color(0xFFF0FDF4),
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF064E3B),
        };
      case 'Customer is Busy':
        return {
          'bg': const Color(0xFFFEF3C7),
          'border': const Color(0xFFFDE68A),
          'text': const Color(0xFFB45309),
        };
      case 'Not Interested':
        return {
          'bg': const Color(0xFFFEE2E2),
          'border': const Color(0xFFFCA5A5),
          'text': const Color(0xFFB91C1C),
        };
      case 'Move to Lead':
        return {
          'bg': const Color(0xFFDCFCE7),
          'border': const Color(0xFF86EFAC),
          'text': const Color(0xFF15803D),
        };
      case 'Select':
      default:
        return {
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

  String _resolveQueueCategory(JsonMap raw) {
    final dbStatus = (raw['status'] ?? raw['db_status'] ?? 'Active')
        .toString()
        .trim()
        .toLowerCase();
    final dbSub = (raw['substate'] ?? raw['db_substate'] ?? 'New')
        .toString()
        .trim()
        .toLowerCase();

    if (dbSub == 'moved_to_lead' || raw['lead_id'] != null) {
      return 'converted_lead';
    }
    if (dbStatus == 'closed' ||
        dbSub == 'not_interested' ||
        (raw['queue_bucket'] ?? '').toString().toLowerCase() == 'closed') {
      return 'closed';
    }
    return 'active';
  }

  String _formatDbTimestamp(String? rawIso) {
    if (rawIso == null || rawIso.trim().isEmpty || rawIso == 'null') {
      return 'Scheduled Call-Back';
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

    if (diffDays == 0) return 'Today at $timePart';
    if (diffDays == 1) return 'Overdue (Yesterday at $timePart)';
    if (diffDays > 1) {
      const List<String> months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return 'Overdue (${parsed.day} ${months[parsed.month - 1]}, $timePart)';
    }

    const List<String> months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${parsed.day} ${months[parsed.month - 1]}, $timePart';
  }

  bool _isScheduledTodayOrOverdue(String? rawIso) {
    if (rawIso == null || rawIso.trim().isEmpty || rawIso == 'null') {
      return true;
    }
    final parsed = DateTime.tryParse(rawIso.replaceFirst(' ', 'T'));
    if (parsed == null) return true;

    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    return parsed.isBefore(todayEnd) || parsed.isAtSameMomentAs(todayEnd);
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

    final seats = int.tryParse(
        '${raw['seats_interested'] ?? raw['adults_count'] ?? 1}') ??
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
    final dbSubstate = (raw['substate'] ?? 'Call_Back_Request').toString();
    final uiReason = _dbSubstateToUiReason(dbStatus, dbSubstate);
    final queueCat = _resolveQueueCategory(raw);
    final schedRaw = (raw['call_scheduled_on'] ?? '').toString().trim();

    return {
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
      'time_text': _formatDbTimestamp(schedRaw),
      'is_today': _isScheduledTodayOrOverdue(schedRaw),
      'city_display':
      (raw['city'] ?? raw['pkg_dept_city'] ?? raw['dept_city'] ?? 'Unspecified')
          .toString(),
      'db_status': dbStatus,
      'db_substate': dbSubstate,
      'ui_reason': uiReason,
      'queue_category': queueCat,
    };
  }

  Future<void> _loadDataFromDb({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() => _isLoading = true);
    }

    try {
      final rawPkgs = await ApiService.fetchAgentOwnPackages();
      final rawEnquiries = await ApiService.fetchEnquiries();

      final List<JsonMap> activePkgs =
      rawPkgs.map((p) => JsonMap.from(p)).toList();
      final List<JsonMap> normalizedList = [];

      for (final e in rawEnquiries) {
        if (e is Map) {
          final norm = _normalizeEnquiryRow(JsonMap.from(e));
          if (norm['queue_category'] != 'converted_lead') {
            normalizedList.add(norm);
          }
        }
      }

      final Map<int, String> reasons = {};
      final Map<int, String> callbackDisplay = {};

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

  List<JsonMap> get _packageAndSearchScopedList {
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

  List<JsonMap> get _visibleQueueEnquiries {
    final base = _packageAndSearchScopedList;
    return base.where((e) {
      final cat = (e['queue_category'] ?? 'active').toString();
      if (_activeQueueTab == 'closed') {
        return cat == 'closed';
      }
      if (_activeQueueTab == 'today') {
        return cat == 'active' && e['is_today'] == true;
      }
      return cat == 'active';
    }).toList();
  }

  JsonMap get _calculatedMetrics {
    final list = _packageAndSearchScopedList;
    int countActive = 0;
    int countToday = 0;
    int countClosed = 0;

    for (final e in list) {
      final cat = (e['queue_category'] ?? 'active').toString();
      if (cat == 'closed') {
        countClosed++;
      } else {
        countActive++;
        if (e['is_today'] == true) {
          countToday++;
        }
      }
    }

    final totalAll = countActive + countClosed;
    final activePct = totalAll > 0
        ? (countActive / totalAll * 100).toStringAsFixed(0)
        : '0';
    final todayPct = countActive > 0
        ? (countToday / countActive * 100).toStringAsFixed(0)
        : '0';
    final closePct = totalAll > 0
        ? (countClosed / totalAll * 100).toStringAsFixed(0)
        : '0';

    return {
      'active': countActive,
      'activePct': activePct,
      'today': countToday,
      'todayPct': todayPct,
      'closed': countClosed,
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
      'Assalamu Alaikum $pilgrimName, following up on your scheduled Umrah call-back for "$pkgTitle".',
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

    const List<String> months = [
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

  Future<void> _convertCardDirectlyToLead(JsonMap enquiry) async {
    final enquiryId = enquiry['enquiry_id'] as int;
    final seats = int.tryParse('${enquiry['seats_interested'] ?? 1}') ?? 1;

    setState(() => _isUpdatingMap[enquiryId] = true);
    final res = await ApiService.convertEnquiryToLead(
      enquiryId,
      seatsCount: seats,
    );
    if (!mounted) return;
    setState(() => _isUpdatingMap[enquiryId] = false);

    final ok = res != null && res['success'] == true;
    if (ok) {
      final leadCode = (res['lead_code'] ?? 'Lead').toString();
      setState(() {
        _allEnquiries.removeWhere((e) => (e['enquiry_id'] as int) == enquiryId);
        _selectedReasonsMap.remove(enquiryId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded,
                  color: Color(0xFFD4AF37), size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Moved to $leadCode! Converted from Call-Backs into active Lead.',
                ),
              ),
            ],
          ),
        ),
      );
      await _loadDataFromDb(silent: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Could not convert call-back enquiry to Lead.',
          ),
        ),
      );
    }
  }

  Future<void> _handleReopenEnquiry(JsonMap enquiry) async {
    final enquiryId = enquiry['enquiry_id'] as int;
    final enquiryCode = enquiry['enquiry_code'].toString();

    setState(() => _isUpdatingMap[enquiryId] = true);
    final ok = await ApiService.reopenEnquiry(enquiryId);
    if (!mounted) return;
    setState(() => _isUpdatingMap[enquiryId] = false);

    if (ok) {
      setState(() {
        for (final item in _allEnquiries) {
          if (item['enquiry_id'] == enquiryId) {
            item['db_status'] = 'Active';
            item['db_substate'] = 'Call_Back_Request';
            item['ui_reason'] = 'Call Back Request';
            item['queue_category'] = 'active';
          }
        }
        _selectedReasonsMap[enquiryId] = 'Call Back Request';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
          content: Text(
            '$enquiryCode reopened and moved back to Active Call-Backs!',
          ),
        ),
      );
      await _loadDataFromDb(silent: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Could not reopen call-back enquiry.',
          ),
        ),
      );
    }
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

    if (selectedReason == 'Move to Lead') {
      await _convertCardDirectlyToLead(enquiry);
      return;
    }

    setState(() => _isUpdatingMap[enquiryId] = true);

    final dbSubstate = _uiReasonToDbSubstate(selectedReason);
    final sqlCallback = _scheduledCallBackSqlMap[enquiryId];
    final ok = await ApiService.updateEnquiryStatus(
      enquiryId,
      dbSubstate,
      callScheduledOn:
      selectedReason == 'Call Back Request' ? sqlCallback : null,
    );

    if (!mounted) return;
    setState(() => _isUpdatingMap[enquiryId] = false);

    if (ok) {
      setState(() {
        for (final item in _allEnquiries) {
          if (item['enquiry_id'] == enquiryId) {
            if (selectedReason == 'Not Interested') {
              item['db_status'] = 'Closed';
              item['db_substate'] = 'Not_Interested';
              item['queue_category'] = 'closed';
            } else {
              item['db_status'] = 'Active';
              item['db_substate'] = dbSubstate;
              item['queue_category'] = 'active';
            }
          }
        }
      });

      final toastMsg = selectedReason == 'Not Interested'
          ? 'Moved to Closed Enquiries. Tap Closed tab anytime to reopen.'
          : 'Call-back updated to "$selectedReason"';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          behavior: SnackBarBehavior.floating,
          content: Text(toastMsg),
        ),
      );
      await _loadDataFromDb(silent: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Could not update call-back action.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = _calculatedMetrics;
    final visibleList = _visibleQueueEnquiries;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar Header
            Container(
              color: Colors.white,
              padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Color(0xFF0F172A)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Scheduled Call-backs',
                          style: TextStyle(
                            color: Color(0xFF0F172A),
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${visibleList.length} scheduled call-back${visibleList.length == 1 ? '' : 's'}',
                          style: const TextStyle(
                            color: Color(0xFF064E3B),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_activePackages.isNotEmpty) ...[
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.filter_list_rounded,
                          color: Color(0xFF0F172A)),
                      tooltip: 'Filter by Package',
                      onSelected: (val) =>
                          setState(() => _selectedPackageTitle = val),
                      itemBuilder: (context) {
                        return [
                          const PopupMenuItem<String>(
                            value: 'All',
                            child: Text('All Packages'),
                          ),
                          ..._activePackages.map((pkg) {
                            final title =
                            (pkg['pkg_name'] ?? pkg['title'] ?? 'Package')
                                .toString();
                            return PopupMenuItem<String>(
                              value: title,
                              child: Text(title),
                            );
                          }),
                        ];
                      },
                    ),
                  ],
                  IconButton(
                    icon: Icon(
                      _isSearching ? Icons.close_rounded : Icons.search_rounded,
                      color: const Color(0xFF0F172A),
                    ),
                    onPressed: () {
                      setState(() {
                        _isSearching = !_isSearching;
                        if (!_isSearching) _searchController.clear();
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded,
                        color: Color(0xFF0F172A)),
                    onPressed: () => _loadDataFromDb(),
                  ),
                ],
              ),
            ),

            // Package Selector Banner (if active package filter applied)
            if (_selectedPackageTitle != 'All') ...[
              Container(
                width: double.infinity,
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: const Color(0xFF064E3B),
                child: Row(
                  children: [
                    const Icon(Icons.filter_alt_rounded,
                        color: Color(0xFFD4AF37), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Filtered by: $_selectedPackageTitle',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    InkWell(
                      onTap: () =>
                          setState(() => _selectedPackageTitle = 'All'),
                      child: const Text(
                        'Clear',
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Search Bar
            if (_isSearching) ...[
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.white,
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search pilgrim name, mobile, or code...',
                    hintStyle: const TextStyle(fontSize: 12.5),
                    prefixIcon:
                    const Icon(Icons.search, color: Color(0xFF064E3B)),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                ),
              ),
            ],

            // Queue Metric Summary Pill Cards
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: _buildQueuePillCard(
                      tabKey: 'actionable',
                      title: 'All Call-backs',
                      value: '${metrics['active']}',
                      footerText: '${metrics['activePct']}% Total',
                      icon: Icons.phone_callback_rounded,
                      textColor: const Color(0xFF064E3B),
                      bgColor: const Color(0xFFF0FDF4),
                      borderColor: const Color(0xFF86EFAC),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildQueuePillCard(
                      tabKey: 'today',
                      title: 'Due Today',
                      value: '${metrics['today']}',
                      footerText: '${metrics['todayPct']}% Active',
                      icon: Icons.today_rounded,
                      textColor: const Color(0xFFB45309),
                      bgColor: const Color(0xFFFFFBEB),
                      borderColor: const Color(0xFFFDE68A),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildQueuePillCard(
                      tabKey: 'closed',
                      title: 'Closed / Archived',
                      value: '${metrics['closed']}',
                      footerText: '${metrics['closePct']}% Total',
                      icon: Icons.archive_outlined,
                      textColor: const Color(0xFFB91C1C),
                      bgColor: const Color(0xFFFEF2F2),
                      borderColor: const Color(0xFFFCA5A5),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Enquiry Cards List
            Expanded(
              child: _isLoading
                  ? const Center(
                child: CircularProgressIndicator(
                    color: AppColors.primary),
              )
                  : visibleList.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.phone_disabled_rounded,
                        size: 48, color: Color(0xFF94A3B8)),
                    const SizedBox(height: 12),
                    Text(
                      _activeQueueTab == 'closed'
                          ? 'No closed call-back enquiries found.'
                          : (_activeQueueTab == 'today'
                          ? 'No call-backs due today!'
                          : 'No scheduled call-backs active.'),
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              )
                  : RefreshIndicator(
                color: AppColors.primary,
                onRefresh: () => _loadDataFromDb(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(14),
                  itemCount: visibleList.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final enquiry = visibleList[index];
                    return _buildEnquiryLeadCard(enquiry);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueuePillCard({
    required String tabKey,
    required String title,
    required String value,
    required String footerText,
    required IconData icon,
    required Color textColor,
    required Color bgColor,
    required Color borderColor,
  }) {
    final isSelected = _activeQueueTab == tabKey;

    return InkWell(
      onTap: () => setState(() => _activeQueueTab = tabKey),
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? bgColor : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(14),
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

  Widget _buildEnquiryLeadCard(JsonMap enquiry) {
    final enquiryId = enquiry['enquiry_id'] as int;
    final enquiryCode = enquiry['enquiry_code'].toString();
    final pilgrimName = enquiry['pilgrim_name'].toString();
    final whatsappDigits = enquiry['whatsapp_digits'].toString();
    final mobileDisplay = enquiry['mobile'].toString();
    final timeText = enquiry['time_text'].toString();
    final pkgTitle = enquiry['package_title'].toString();
    final detailsText = enquiry['details_text'].toString();
    final isClosedCard = (enquiry['queue_category'] ?? '') == 'closed';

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
        border: Border.all(
          color: isClosedCard
              ? const Color(0xFFFECACA)
              : const Color(0xFF86EFAC),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Smart Avatar + Pilgrim Name & Code + Call / WA Action Buttons
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isClosedCard
                      ? const Color(0xFFFEE2E2)
                      : const Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: isClosedCard
                          ? const Color(0xFFB91C1C)
                          : const Color(0xFF064E3B),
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
              // Call Button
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
              // WhatsApp Chat Button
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
                  child: Center(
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

          const SizedBox(height: 12),

          // Scheduled Call-Back Badge Row
          Row(
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border:
                  Border.all(color: const Color(0xFF86EFAC), width: 1.1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.schedule_rounded,
                        color: Color(0xFF064E3B), size: 14),
                    const SizedBox(width: 6),
                    Text(
                      timeText,
                      style: const TextStyle(
                        color: Color(0xFF064E3B),
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Package & Notes Details Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pkgTitle,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  detailsText,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Action Section: Reopen button for closed items OR Dropdown + Submit button
          if (isClosedCard) ...[
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 42,
                    child: AppButtons.primary(
                      text: 'Reopen Call-Back Enquiry',
                      icon: Icons.unarchive_rounded,
                      isLoading: isUpdating,
                      borderRadius: 13,
                      height: 42,
                      onPressed: () => _handleReopenEnquiry(enquiry),
                    ),
                  ),
                ),
              ],
            ),
          ] else ...[
            // Stacked Action Section: Dropdown on Left, Submit Button on Right
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Call-Back Action :',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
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
                if (selectedReason == 'Call Back Request' &&
                    _scheduledCallBackDisplayMap.containsKey(enquiryId)) ...[
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0FDF4),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: const Color(0xFF86EFAC), width: 1.2),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event_note_rounded,
                            color: Color(0xFF064E3B), size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Rescheduled Call-Back: ${_scheduledCallBackDisplayMap[enquiryId]}',
                            style: const TextStyle(
                              color: Color(0xFF064E3B),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _openCallBackDateTimePicker(enquiryId),
                          child: const Icon(Icons.edit_calendar_rounded,
                              color: Color(0xFF064E3B), size: 16),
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
                    text: selectedReason == 'Move to Lead'
                        ? 'Convert to Lead'
                        : (selectedReason == 'Call Back Request'
                        ? 'Save Rescheduled Call-Back'
                        : 'Submit Action'),
                    isLoading: isUpdating,
                    borderRadius: 14,
                    height: 42,
                    onPressed: () => _handleReasonSubmit(enquiry),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
