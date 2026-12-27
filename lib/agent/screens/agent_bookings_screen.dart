import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

typedef JsonMap = Map<String, dynamic>;

class AgentBookingsScreen extends StatefulWidget {
  final JsonMap? userData;

  const AgentBookingsScreen({
    super.key,
    this.userData,
  });

  @override
  State<AgentBookingsScreen> createState() => _AgentBookingsScreenState();
}

class _AgentBookingsScreenState extends State<AgentBookingsScreen> {
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  List<JsonMap> _activePackages = <JsonMap>[];
  String _selectedPackageTitle = 'All Packages';
  String _selectedStatusFilter = 'All';
  String _selectedSourceFilter = 'All'; // All | App | Referral

  List<JsonMap> _allBookings = <JsonMap>[];
  final Map<int, bool> _updatingBookingMap = <int, bool>{};

  @override
  void initState() {
    super.initState();
    ApiService.agentCrmVersion.addListener(_onCrmChanged);
    _loadDataFromDb();
  }

  @override
  void dispose() {
    ApiService.agentCrmVersion.removeListener(_onCrmChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onCrmChanged() {
    if (mounted) _loadDataFromDb();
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

  String _formatReadableDate(String? rawIso) {
    if (rawIso == null || rawIso.trim().isEmpty || rawIso == 'null') {
      return 'Upcoming';
    }
    final clean = rawIso.trim();
    final parsed = DateTime.tryParse(
        clean.length >= 10 ? clean.substring(0, 10) : clean);
    if (parsed == null) return clean;

    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dd = parsed.day.toString().padLeft(2, '0');
    return '$dd ${months[parsed.month - 1]} ${parsed.year}';
  }

  String _normalizeBookingSource(dynamic rawSource) {
    final src = (rawSource ?? 'App').toString().trim().toLowerCase();
    if (src.contains('referral') ||
        src.contains('offline') ||
        src.contains('walk')) {
      return 'Referral';
    }
    return 'App';
  }

  JsonMap _normalizeBookingRow(JsonMap raw) {
    final bid = int.tryParse('${raw['booking_id'] ?? raw['id'] ?? 0}') ?? 0;
    final code =
    (raw['booking_code'] ?? (bid > 0 ? 'BKG${10000 + bid}' : 'BKG'))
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

    final seatsBooked = int.tryParse('${raw['seats_booked'] ?? 1}') ?? 1;
    final pkgPrice = double.tryParse('${raw['package_price'] ?? 0}') ?? 0;
    final city = (raw['city'] ?? raw['dept_city'] ?? 'Unspecified').toString();
    final depDate = _formatReadableDate(
        (raw['dept_date'] ?? raw['departure_date'])?.toString());
    final status = (raw['booking_status'] ?? 'Confirmed').toString();
    final source =
    _normalizeBookingSource(raw['source_label'] ?? raw['booking_source']);

    return <String, dynamic>{
      ...raw,
      'booking_id': bid,
      'id': bid,
      'booking_code': code,
      'pilgrim_name': pilgrimName.isEmpty ? 'Pilgrim' : pilgrimName,
      'whatsapp_digits': whatsappDigits,
      'mobile': mobileNoSpace,
      'raw_package_name': pkgName,
      'package_title': packageTitle,
      'seats_booked': seatsBooked,
      'total_amount_est': pkgPrice > 0 ? (pkgPrice * seatsBooked) : 0.0,
      'city_display': city,
      'departure_date_display': depDate,
      'booking_status': status,
      'booking_source': source,
      'source_label': source,
    };
  }

  Future<void> _loadDataFromDb() async {
    setState(() => _isLoading = true);

    try {
      final rawPkgs = await ApiService.fetchAgentOwnPackages();
      final rawBookings = await ApiService.fetchBookings();

      final List<JsonMap> activePkgs =
      rawPkgs.map((p) => JsonMap.from(p)).toList();
      final List<JsonMap> normalized = <JsonMap>[];
      for (final b in rawBookings) {
        if (b is Map) {
          normalized.add(_normalizeBookingRow(JsonMap.from(b)));
        }
      }

      if (!mounted) return;
      setState(() {
        _activePackages = activePkgs;
        _allBookings = normalized;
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
      String bookingCode,
      String pkgTitle,
      ) async {
    final cleanNoSpaceNumber = _normalizeWhatsAppDigits(whatsappDigits);
    if (cleanNoSpaceNumber.isEmpty) return;

    final greeting = Uri.encodeComponent(
      'Assalamu Alaikum $pilgrimName, reaching out regarding your confirmed UmrahaGo booking $bookingCode for "$pkgTitle".',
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

  Future<void> _changeBookingStatus(
      JsonMap booking,
      String nextStatus,
      ) async {
    final bid = booking['booking_id'] as int;
    final currentStatus = booking['booking_status'].toString();
    if (bid <= 0 || nextStatus == currentStatus) return;

    if (nextStatus == 'Cancelled') {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Cancel ${booking['booking_code']}?',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF991B1B),
            ),
          ),
          content: Text(
            'Cancelling this booking restores ${booking['seats_booked']} seat(s) back to "${booking['raw_package_name']}".',
            style: const TextStyle(fontSize: 12.5, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Keep Booking'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              child: const Text('Confirm Cancel'),
            ),
          ],
        ),
      );
      if (confirm != true) return;
    }

    setState(() => _updatingBookingMap[bid] = true);
    final ok = await ApiService.updateBookingStatus(bid, nextStatus);
    if (!mounted) return;
    setState(() => _updatingBookingMap[bid] = false);

    if (ok) {
      await _loadDataFromDb();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          content:
          Text('${booking['booking_code']} updated to "$nextStatus".'),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(ApiService.lastError.isNotEmpty
              ? ApiService.lastError
              : 'Could not update booking status.'),
        ),
      );
    }
  }

  List<JsonMap> get _filteredBookings {
    var list = _allBookings;

    if (_selectedPackageTitle != 'All Packages') {
      list = list.where((b) {
        final rawPkg = (b['raw_package_name'] ?? '').toString().toLowerCase();
        return rawPkg == _selectedPackageTitle.toLowerCase() ||
            rawPkg.contains(_selectedPackageTitle.toLowerCase());
      }).toList();
    }

    if (_selectedStatusFilter != 'All') {
      list = list
          .where((b) =>
      (b['booking_status'] ?? '').toString().toLowerCase() ==
          _selectedStatusFilter.toLowerCase())
          .toList();
    }

    if (_selectedSourceFilter != 'All') {
      list = list
          .where((b) =>
      (b['booking_source'] ?? '').toString().toLowerCase() ==
          _selectedSourceFilter.toLowerCase())
          .toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    final queryDigits = query.replaceAll(RegExp(r'[^0-9]'), '');
    if (query.isNotEmpty) {
      list = list.where((b) {
        final name = (b['pilgrim_name'] ?? '').toString().toLowerCase();
        final code = (b['booking_code'] ?? '').toString().toLowerCase();
        final digits = (b['whatsapp_digits'] ?? '').toString();
        final city = (b['city_display'] ?? '').toString().toLowerCase();
        return name.contains(query) ||
            code.contains(query) ||
            city.contains(query) ||
            (queryDigits.isNotEmpty && digits.contains(queryDigits));
      }).toList();
    }

    return list;
  }

  void _openStatusFilterSheet() {
    const List<String> statuses = <String>[
      'All',
      'Confirmed',
      'Completed',
      'Cancelled',
    ];
    const List<String> sources = <String>[
      'All',
      'App',
      'Referral',
    ];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter by Booking Source',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: sources.map((src) {
                  final selected = _selectedSourceFilter == src;
                  return ChoiceChip(
                    label: Text(
                      src == 'All' ? 'All Sources' : src,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : const Color(0xFF334155),
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.primary,
                    backgroundColor: const Color(0xFFF1F5F9),
                    onSelected: (_) {
                      setState(() => _selectedSourceFilter = src);
                      setSheetState(() {});
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                'Filter by Booking Status',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B),
                ),
              ),
              const SizedBox(height: 6),
              ...statuses.map(
                    (st) => ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    _selectedStatusFilter == st
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    st == 'All' ? 'All Bookings' : st,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  onTap: () {
                    setState(() => _selectedStatusFilter = st);
                    Navigator.pop(ctx);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBookingSourceBadge(String source) {
    final isReferral = source.toLowerCase() == 'referral';

    final Color bgColor =
    isReferral ? const Color(0xFFFEF3C7) : const Color(0xFFE0F2FE);
    final Color borderColor =
    isReferral ? const Color(0xFFFDE68A) : const Color(0xFF7DD3FC);
    final Color textColor =
    isReferral ? const Color(0xFFB45309) : const Color(0xFF0369A1);
    final IconData icon =
    isReferral ? Icons.group_add_rounded : Icons.smartphone_rounded;
    final String label = isReferral ? 'Referral' : 'App';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: textColor),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              color: textColor,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final confirmedCount =
        _allBookings.where((b) => b['booking_status'] == 'Confirmed').length;

    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopHeader(confirmedCount),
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFilterAndSearchRow(),
                      const SizedBox(height: 16),
                      if (_filteredBookings.isEmpty)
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
                                _allBookings.isEmpty
                                    ? 'No Confirmed Bookings Yet'
                                    : 'No Bookings Match Filter',
                                style: const TextStyle(
                                  color: Color(0xFF334155),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _allBookings.isEmpty
                                    ? 'Confirm a Lead (Full Docs + Full Paid) or add a New Referral Booking from Dashboard.'
                                    : 'Try resetting your package, source, or status filter.',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _filteredBookings.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            return _buildBookingCard(
                                _filteredBookings[index]);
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

  Widget _buildTopHeader(int confirmedCount) {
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
                'Bookings (${_allBookings.length})',
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterAndSearchRow() {
    final Set<String> titleSet = <String>{};
    for (final p in _activePackages) {
      final t = (p['pkg_name'] ?? p['title'] ?? '').toString().trim();
      if (t.isNotEmpty) titleSet.add(t);
    }
    for (final b in _allBookings) {
      final t = (b['raw_package_name'] ?? '').toString().trim();
      if (t.isNotEmpty) titleSet.add(t);
    }

    final List<String> packageTitlesList = <String>[
      'All Packages',
      ...titleSet,
    ];
    final hasActiveFilter =
        _selectedStatusFilter != 'All' || _selectedSourceFilter != 'All';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border:
                  Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: packageTitlesList.contains(_selectedPackageTitle)
                        ? _selectedPackageTitle
                        : 'All Packages',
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
                            const Icon(Icons.calendar_month_outlined,
                                color: Color(0xFF475569), size: 16),
                            const SizedBox(width: 8),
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
            const SizedBox(width: 8),
            InkWell(
              onTap: _openStatusFilterSheet,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: hasActiveFilter
                      ? const Color(0xFFDCFCE7)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: hasActiveFilter
                        ? const Color(0xFF16A34A)
                        : const Color(0xFFCBD5E1),
                    width: 1.2,
                  ),
                ),
                child: const Icon(Icons.filter_alt_outlined,
                    color: Color(0xFF0F172A), size: 20),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search by Name, Mobile, City or BKG ID...',
            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            prefixIcon:
            const Icon(Icons.search, color: Color(0xFF475569), size: 20),
            filled: true,
            fillColor: Colors.white,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookingCard(JsonMap booking) {
    final bid = booking['booking_id'] as int;
    final bookingCode = booking['booking_code'].toString();
    final pilgrimName = booking['pilgrim_name'].toString();
    final whatsappDigits = booking['whatsapp_digits'].toString();
    final mobileDisplay = booking['mobile'].toString();
    final pkgTitle = booking['package_title'].toString();
    final city = booking['city_display'].toString();
    final departureDate = booking['departure_date_display'].toString();
    final seatsBooked = booking['seats_booked'] as int;
    final source = booking['booking_source'].toString();
    final overallStatus = booking['booking_status'].toString();
    final isUpdating = _updatingBookingMap[bid] == true;

    Color statusColor = const Color(0xFF15803D);
    Color statusBg = const Color(0xFFDCFCE7);
    Color statusBorder = const Color(0xFF86EFAC);
    if (overallStatus == 'Cancelled') {
      statusColor = const Color(0xFFB91C1C);
      statusBg = const Color(0xFFFEE2E2);
      statusBorder = const Color(0xFFFCA5A5);
    } else if (overallStatus == 'Completed') {
      statusColor = const Color(0xFF0369A1);
      statusBg = const Color(0xFFE0F2FE);
      statusBorder = const Color(0xFF7DD3FC);
    }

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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left Column: Source Badge (Referral / App) ABOVE Booking ID
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildBookingSourceBadge(source),
                  const SizedBox(height: 5),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: statusBorder),
                    ),
                    child: Text(
                      bookingCode,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pilgrimName,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedWhatsapp,
                          color: Color(0xFF25D366),
                          size: 14,
                        ),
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
                    color: const Color(0xFF064E3B),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Icon(Icons.phone, color: Colors.white, size: 18),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => _launchWhatsAppChat(
                  whatsappDigits,
                  pilgrimName,
                  bookingCode,
                  pkgTitle,
                ),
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
                  text: 'Package Name : ',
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
                  text: 'Seats Booked : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: '$seatsBooked Seat${seatsBooked > 1 ? 's' : ''}',
                  style: const TextStyle(
                    color: Color(0xFF334155),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const TextSpan(
                  text: '   •   City : ',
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
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Travel Date : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: departureDate,
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(
                      text: 'Booking Status : ',
                      style: TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextSpan(
                      text: overallStatus,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              if (isUpdating)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              else
                PopupMenuButton<String>(
                  onSelected: (next) => _changeBookingStatus(booking, next),
                  itemBuilder: (_) => const <PopupMenuEntry<String>>[
                    PopupMenuItem<String>(
                      value: 'Confirmed',
                      child: Text('Mark Confirmed'),
                    ),
                    PopupMenuItem<String>(
                      value: 'Completed',
                      child: Text('Mark Journey Completed'),
                    ),
                    PopupMenuItem<String>(
                      value: 'Cancelled',
                      child: Text(
                        'Cancel Booking (Restore Seats)',
                        style: TextStyle(color: Color(0xFFDC2626)),
                      ),
                    ),
                  ],
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Update Status',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.more_horiz_rounded,
                            size: 15, color: Color(0xFF334155)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}