import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../screens/main_navigation_screen.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/agency_banner_card.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/three_d_dual_color_button.dart';
import '../../widgets/umrah_app_bar.dart';

typedef JsonMap = Map<String, dynamic>;

class BookingsScreen extends StatefulWidget {
  final bool isGuest;

  const BookingsScreen({
    super.key,
    this.isGuest = false,
  });

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _currentCategoryIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);
  final ScrollController _categoryScrollController = ScrollController();

  bool _isLoading = true;
  bool _isSyncingJourneys = false;
  bool _hasPilgrimToken = false;
  JsonMap _counters = <String, dynamic>{
    'total': 0,
    'in_progress': 0,
    'completed': 0,
    'cancelled': 0,
  };
  List<JsonMap> _journeys = <JsonMap>[];

  final List<JsonMap> _bookingCategories = const <JsonMap>[
    {
      'label': 'All Journeys',
      'bucket': 'All',
      'icon': Icons.confirmation_number_outlined,
    },
    {
      'label': 'In Progress',
      'bucket': 'In_Progress',
      'icon': Icons.timelapse_rounded,
    },
    {
      'label': 'Completed',
      'bucket': 'Completed',
      'icon': Icons.check_circle_outline_rounded,
    },
    {
      'label': 'Cancelled',
      'bucket': 'Cancelled',
      'icon': Icons.cancel_outlined,
    },
  ];

  @override
  void initState() {
    super.initState();
    ApiService.authStateVersion.addListener(_onGlobalAuthChanged);
    ApiService.pilgrimJourneysVersion.addListener(_onJourneysChanged);
    _syncAuthAndLoadJourneys();
  }

  @override
  void didUpdateWidget(covariant BookingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isGuest != widget.isGuest) {
      _syncAuthAndLoadJourneys();
    }
  }

  @override
  void dispose() {
    ApiService.authStateVersion.removeListener(_onGlobalAuthChanged);
    ApiService.pilgrimJourneysVersion.removeListener(_onJourneysChanged);
    _pageController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }

  void _onGlobalAuthChanged() {
    _syncAuthAndLoadJourneys();
  }

  void _onJourneysChanged() {
    if (!mounted || _isSyncingJourneys) return;
    _syncAuthAndLoadJourneys();
  }

  /// Checks real Pilgrim JWT in storage — even if parent passed a stale `widget.isGuest == true`!
  bool get _effectiveIsGuest => !_hasPilgrimToken;

  String? _resolveAgencyLogo(JsonMap item) {
    final raw = item['agency_logo_url'] ??
        item['agency_logo'] ??
        item['logo_url'] ??
        item['logo'] ??
        (item['agency'] is Map
            ? (item['agency']['agency_logo_url'] ??
            item['agency']['agency_logo'] ??
            item['agency']['logo_url'] ??
            item['agency']['logo'])
            : null) ??
        (item['package'] is Map
            ? (item['package']['agency_logo_url'] ??
            item['package']['agency_logo'] ??
            item['package']['logo_url'] ??
            item['package']['logo'])
            : null) ??
        (item['lead'] is Map
            ? (item['lead']['agency_logo_url'] ?? item['lead']['logo_url'])
            : null) ??
        (item['booking'] is Map
            ? (item['booking']['agency_logo_url'] ?? item['booking']['logo_url'])
            : null) ??
        (item['enquiry'] is Map
            ? (item['enquiry']['agency_logo_url'] ?? item['enquiry']['logo_url'])
            : null);
    final clean = (raw ?? '').toString().trim();
    if (clean.isEmpty || clean.startsWith('VERIFIED_PURGED')) return null;
    return clean;
  }

  String _resolveAgencyCity(JsonMap item, String fallbackCity) {
    final raw = item['agency_city'] ??
        item['city'] ??
        (item['agency'] is Map
            ? (item['agency']['city'] ?? item['agency']['agency_city'])
            : null) ??
        fallbackCity;
    final clean = raw.toString().trim();
    return clean.isNotEmpty ? clean : fallbackCity;
  }

  Future<void> _syncAuthAndLoadJourneys() async {
    if (_isSyncingJourneys) return;
    _isSyncingJourneys = true;
    try {
      final loggedIn = await ApiService.isLoggedIn(role: 'pilgrim');
      if (!mounted) return;

      if (!loggedIn) {
        setState(() {
          _hasPilgrimToken = false;
          _journeys = <JsonMap>[];
          _counters = <String, dynamic>{
            'total': 0,
            'in_progress': 0,
            'completed': 0,
            'cancelled': 0,
          };
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _hasPilgrimToken = true;
      });
      await _loadJourneys();
    } finally {
      _isSyncingJourneys = false;
    }
  }

  Future<void> _loadJourneys() async {
    final stillLoggedIn = await ApiService.isLoggedIn(role: 'pilgrim');
    if (!stillLoggedIn) {
      if (!mounted) return;
      setState(() {
        _hasPilgrimToken = false;
        _isLoading = false;
      });
      return;
    }

    if (mounted) setState(() => _isLoading = true);
    final res = await ApiService.fetchPilgrimJourneys();
    if (!mounted) return;

    // If token was invalidated (401) during the call, flip cleanly back to guest prompt
    final tokenAfterCall = await ApiService.isLoggedIn(role: 'pilgrim');
    if (!mounted) return;
    if (!tokenAfterCall) {
      setState(() {
        _hasPilgrimToken = false;
        _isLoading = false;
      });
      return;
    }

    final rawCounters = res['counters'];
    final rawList = res['journeys'];

    final List<JsonMap> parsedJourneys = <JsonMap>[];
    if (rawList is List) {
      for (final j in rawList) {
        if (j is Map) {
          parsedJourneys.add(JsonMap.from(j));
        }
      }
    }

    setState(() {
      _hasPilgrimToken = true;
      _counters = rawCounters is Map
          ? JsonMap.from(rawCounters)
          : <String, dynamic>{
        'total': 0,
        'in_progress': 0,
        'completed': 0,
        'cancelled': 0,
      };
      _journeys = parsedJourneys;
      _isLoading = false;
    });
  }

  Future<void> _handleGuestSignIn() async {
    final userObj = await MainNavigationScreen.showQuickOtpDialog(
      context,
      isAgentLogin: false,
    );
    if (userObj != null && mounted) {
      await _syncAuthAndLoadJourneys();
    }
  }

  String _normalizeWhatsAppDigits(String? rawPhone) {
    final digits = (rawPhone ?? '').replaceAll(RegExp(r'[^0-9]'), '').trim();
    if (digits.isEmpty) return '';
    if (digits.length == 10) return '91$digits';
    if (digits.length == 11 && digits.startsWith('0')) {
      return '91${digits.substring(1)}';
    }
    return digits;
  }

  Future<void> _contactAgency(
      String? phone, {
        required String ticketNumber,
        required String pkgName,
        bool viaWhatsApp = false,
      }) async {
    final waDigits = _normalizeWhatsAppDigits(phone);
    if (waDigits.isEmpty) return;

    if (!viaWhatsApp) {
      final telUri = Uri.parse('tel:+$waDigits');
      await launchUrl(telUri, mode: LaunchMode.externalApplication);
      return;
    }

    final greeting = Uri.encodeComponent(
      'Assalamu Alaikum, following up on my UmrahaGo journey ($ticketNumber) for "$pkgName".',
    );
    final nativeWaUri = Uri.parse(
      'whatsapp://send?phone=$waDigits&text=$greeting',
    );
    if (await canLaunchUrl(nativeWaUri)) {
      await launchUrl(nativeWaUri, mode: LaunchMode.externalApplication);
      return;
    }

    final webWaUri = Uri.parse('https://wa.me/$waDigits?text=$greeting');
    await launchUrl(webWaUri, mode: LaunchMode.externalApplication);
  }

  String _formatReadableDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty || rawDate == 'null') {
      return 'Upcoming';
    }
    final clean = rawDate.trim();
    final parsed = DateTime.tryParse(
      clean.length >= 10 ? clean.substring(0, 10) : clean,
    );
    if (parsed == null) return clean;

    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dd = parsed.day.toString().padLeft(2, '0');
    return '$dd ${months[parsed.month - 1]} ${parsed.year}';
  }

  String _formatTrackingTimestamp(String? rawIso) {
    if (rawIso == null || rawIso.trim().isEmpty || rawIso == 'null') {
      return '';
    }
    final parsed = DateTime.tryParse(rawIso.trim().replaceFirst(' ', 'T'));
    if (parsed == null) return rawIso;

    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final dd = parsed.day.toString().padLeft(2, '0');
    final mon = months[parsed.month - 1];
    final hour12 = parsed.hour % 12 == 0 ? 12 : parsed.hour % 12;
    final amPm = parsed.hour >= 12 ? 'PM' : 'AM';
    final minStr = parsed.minute.toString().padLeft(2, '0');
    return '$dd $mon ${parsed.year} • $hour12:$minStr $amPm';
  }

  String _resolveDocBadgeLabel(
      String stage, String? rawDoc, String? backendLbl) {
    if (backendLbl != null && backendLbl.trim().isNotEmpty) {
      return backendLbl.trim();
    }
    if (stage == 'ENQUIRY') {
      return 'Docs Pending';
    }
    final v = (rawDoc ?? 'Pending').trim().toLowerCase();
    if (v == 'verified' || v == 'full_submitted' || v == 'full submitted') {
      return 'Docs Verified';
    }
    if (v == 'partial_submitted' || v == 'partial submitted' || v == 'partial') {
      return 'Docs Partial';
    }
    return 'Docs Pending';
  }

  String _resolvePayBadgeLabel(
      String stage, String? rawPay, String? backendLbl) {
    if (backendLbl != null && backendLbl.trim().isNotEmpty) {
      return backendLbl.trim();
    }
    if (stage == 'ENQUIRY') {
      return 'Payment Pending';
    }
    final v = (rawPay ?? 'Pending').trim().toLowerCase();
    if (v == 'full_paid' || v == 'full paid' || v == 'paid') {
      return 'Full Paid';
    }
    if (v == 'advance_paid' || v == 'partial_paid' || v == 'partial paid') {
      return 'Partial Paid';
    }
    return 'Payment Pending';
  }

  List<JsonMap> _extractOrBuildTimeline(JsonMap item) {
    final rawTimeline = item['timeline'];
    if (rawTimeline is List && rawTimeline.isNotEmpty) {
      final List<JsonMap> list = <JsonMap>[];
      for (final step in rawTimeline) {
        if (step is Map) {
          list.add(JsonMap.from(step));
        }
      }
      if (list.isNotEmpty) return list;
    }

    final stage = (item['stage'] ?? 'ENQUIRY').toString();
    final ticket =
    (item['ticket_number'] ?? item['display_code'] ?? 'ENQ').toString();
    final badge = (item['status_badge'] ?? 'Active').toString();
    final pkgName = (item['pkg_name'] ?? 'Umrah Package').toString();
    final sortTs = item['sort_ts']?.toString();
    final isCancelled = (item['tab_bucket'] ?? '') == 'Cancelled';

    final docLabel = _resolveDocBadgeLabel(
      stage,
      item['document_status']?.toString(),
      item['document_label']?.toString(),
    );
    final payLabel = _resolvePayBadgeLabel(
      stage,
      item['payment_status']?.toString(),
      item['payment_label']?.toString(),
    );

    if (stage == 'BOOKING') {
      return <JsonMap>[
        {
          'step_key': 'ENQUIRY',
          'title': 'Enquiry Submitted',
          'subtitle': 'Package enquiry received by travel agency',
          'timestamp': null,
          'state': 'done',
        },
        {
          'step_key': 'LEAD',
          'title': 'Lead In Progress',
          'subtitle': '$docLabel • $payLabel',
          'timestamp': null,
          'state': 'done',
        },
        {
          'step_key': 'BOOKING',
          'title': '$badge ($ticket)',
          'subtitle': 'Seats confirmed for $pkgName',
          'timestamp': sortTs,
          'state': isCancelled ? 'cancelled' : 'current',
        },
      ];
    }

    if (stage == 'LEAD') {
      return <JsonMap>[
        {
          'step_key': 'ENQUIRY',
          'title': 'Enquiry Submitted',
          'subtitle': 'Agency reviewed your enquiry & opened your Lead file',
          'timestamp': null,
          'state': 'done',
        },
        {
          'step_key': 'LEAD',
          'title': '$badge ($ticket)',
          'subtitle': '$docLabel • $payLabel',
          'timestamp': sortTs,
          'state': isCancelled ? 'cancelled' : 'current',
        },
        if (!isCancelled)
          {
            'step_key': 'BOOKING',
            'title': 'Booking Confirmed',
            'subtitle':
            'Unlocks once Passport Docs & Full Payment are verified',
            'timestamp': null,
            'state': 'upcoming',
          },
      ];
    }

    return <JsonMap>[
      {
        'step_key': 'ENQUIRY',
        'title': '$badge ($ticket)',
        'subtitle': item['call_scheduled_on'] != null
            ? 'Scheduled Callback: ${_formatTrackingTimestamp(item['call_scheduled_on']?.toString())}'
            : 'Sent enquiry for $pkgName',
        'timestamp': sortTs,
        'state': isCancelled ? 'cancelled' : 'current',
      },
      if (!isCancelled)
        {
          'step_key': 'LEAD',
          'title': 'Lead In Progress (Docs & Payment)',
          'subtitle':
          'Direct Agency Support unlocks when the agent moves your enquiry to Lead',
          'timestamp': null,
          'state': 'upcoming',
        },
      if (!isCancelled)
        {
          'step_key': 'BOOKING',
          'title': 'Booking Confirmed',
          'subtitle': 'Seats reserved after document & payment verification',
          'timestamp': null,
          'state': 'upcoming',
        },
    ];
  }

  void _scrollToActiveCategoryChip(int index) {
    if (!_categoryScrollController.hasClients) return;
    const double itemExtent = 115.0;
    final double targetOffset = (index * itemExtent) - 90.0;
    final double maxScroll = _categoryScrollController.position.maxScrollExtent;
    final double minScroll = _categoryScrollController.position.minScrollExtent;

    _categoryScrollController.animateTo(
      targetOffset.clamp(minScroll, maxScroll),
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _onCategoryChipTap(int index) {
    setState(() => _currentCategoryIndex = index);
    _scrollToActiveCategoryChip(index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _openJourneyTrackingSheet(JsonMap item) {
    final stage = (item['stage'] ?? 'ENQUIRY').toString();
    final bucket = (item['tab_bucket'] ?? 'In_Progress').toString();
    final ticketNumber =
    (item['ticket_number'] ?? item['display_code'] ?? '').toString();
    final statusBadge = (item['status_badge'] ?? 'Active').toString();
    final pkgName = (item['pkg_name'] ?? 'Umrah Package').toString();
    final agencyName = (item['agency_name'] ?? 'Verified Agency').toString();
    final agencyLogoUrl = _resolveAgencyLogo(item);
    final deptCity = (item['dept_city'] ?? 'India').toString();
    final deptDate = _formatReadableDate(item['dept_date']?.toString());
    final seats = int.tryParse('${item['seats'] ?? 1}') ?? 1;

    final bool isUnlockedStage = stage == 'LEAD' || stage == 'BOOKING';
    final bool canContactAgency = isUnlockedStage &&
        bucket != 'Cancelled' &&
        (item['can_contact_agency'] != false);

    final agencyMobile = item['agency_mobile']?.toString();
    final agencyWhatsapp =
    (item['agency_whatsapp'] ?? agencyMobile)?.toString();

    final docLabel = _resolveDocBadgeLabel(
      stage,
      item['document_status']?.toString(),
      item['document_label']?.toString(),
    );
    final payLabel = _resolvePayBadgeLabel(
      stage,
      item['payment_status']?.toString(),
      item['payment_label']?.toString(),
    );

    final List<JsonMap> steps = _extractOrBuildTimeline(item);

    Color statusBg = const Color(0xFFFEF3C7);
    Color statusTextColor = const Color(0xFFB45309);
    if (bucket == 'Completed' ||
        statusBadge.toLowerCase().contains('confirmed') ||
        statusBadge.toLowerCase().contains('ready')) {
      statusBg = const Color(0xFFDCFCE7);
      statusTextColor = const Color(0xFF15803D);
    } else if (bucket == 'Cancelled' ||
        statusBadge.toLowerCase().contains('closed') ||
        statusBadge.toLowerCase().contains('cancelled')) {
      statusBg = const Color(0xFFFEE2E2);
      statusTextColor = const Color(0xFFDC2626);
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetCtx).size.height * 0.84,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCBD5E1),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.islamicMist,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.softGreen),
                          ),
                          child: Text(
                            ticketNumber,
                            style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusBg,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                statusBadge,
                                style: TextStyle(
                                  color: statusTextColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              onPressed: () => Navigator.pop(sheetCtx),
                              icon: const Icon(
                                Icons.close_rounded,
                                color: AppColors.textSecondary,
                                size: 20,
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      pkgName,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ValueListenableBuilder<int>(
                      valueListenable: ApiService.agencyLogoVersion,
                      builder: (_, version, __) {
                        final resolved = (agencyLogoUrl != null &&
                            agencyLogoUrl.isNotEmpty)
                            ? ApiService.getImageUrl(agencyLogoUrl)
                            : '';
                        final bustedUrl = resolved.isNotEmpty
                            ? (resolved.contains('?')
                            ? '$resolved&v=$version'
                            : '$resolved?v=$version')
                            : '';
                        return Row(
                          children: [
                            if (bustedUrl.isNotEmpty) ...[
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.primary
                                        .withValues(alpha: 0.35),
                                    width: 1,
                                  ),
                                ),
                                child: ClipOval(
                                  child: Image.network(
                                    bustedUrl,
                                    key: ValueKey('track_logo_$bustedUrl'),
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.storefront_outlined,
                                      size: 12,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            Expanded(
                              child: Text(
                                '$agencyName • Departs $deptDate from $deptCity • $seats ${seats == 1 ? "Seat" : "Seats"}',
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildDocPayStatusChip(
                          docLabel,
                          isComplete: docLabel == 'Docs Verified',
                          isPartial: docLabel == 'Docs Partial',
                        ),
                        _buildDocPayStatusChip(
                          payLabel,
                          isComplete: payLabel == 'Full Paid',
                          isPartial: payLabel == 'Partial Paid',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Divider(height: 1, color: AppColors.borderLight),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.timeline_rounded,
                            size: 17,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'LIVE JOURNEY TRACKING',
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      for (int i = 0; i < steps.length; i++)
                        _buildTimelineStepRow(
                          step: steps[i],
                          isLast: i == steps.length - 1,
                        ),
                    ],
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8FAFC),
                    border: Border(
                      top: BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  child: canContactAgency
                      ? Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Direct Agency Support',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              'Unlocked for Docs & Booking coordination',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (agencyMobile != null &&
                          agencyMobile.trim().isNotEmpty) ...[
                        OutlinedButton.icon(
                          onPressed: () => _contactAgency(
                            agencyMobile,
                            ticketNumber: ticketNumber,
                            pkgName: pkgName,
                            viaWhatsApp: false,
                          ),
                          icon:
                          const Icon(Icons.call_outlined, size: 15),
                          label: const Text(
                            'Call',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                              color: AppColors.primary,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (agencyWhatsapp != null &&
                          agencyWhatsapp.trim().isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: () => _contactAgency(
                            agencyWhatsapp,
                            ticketNumber: ticketNumber,
                            pkgName: pkgName,
                            viaWhatsApp: true,
                          ),
                          icon:
                          const Icon(Icons.chat_outlined, size: 15),
                          label: const Text(
                            'WhatsApp',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                    ],
                  )
                      : Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.hourglass_top_rounded,
                          size: 16,
                          color: Color(0xFFB45309),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          bucket == 'Cancelled'
                              ? 'This request has been closed.'
                              : 'The travel agency is reviewing your enquiry. Direct Call & WhatsApp support unlocks once your enquiry moves to Lead.',
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF475569),
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineStepRow({
    required JsonMap step,
    required bool isLast,
  }) {
    final state = (step['state'] ?? 'upcoming').toString().toLowerCase();
    final title = (step['title'] ?? 'Step').toString();
    final subtitle = (step['subtitle'] ?? '').toString();
    final rawTs = step['timestamp']?.toString();
    final formattedTs = _formatTrackingTimestamp(rawTs);

    Color dotBg;
    Color dotBorder;
    IconData dotIcon;
    Color dotIconColor;
    Color lineColor;
    Color titleColor;

    if (state == 'done') {
      dotBg = const Color(0xFF16A34A);
      dotBorder = const Color(0xFF16A34A);
      dotIcon = Icons.check_rounded;
      dotIconColor = Colors.white;
      lineColor = const Color(0xFF16A34A);
      titleColor = const Color(0xFF0F172A);
    } else if (state == 'current') {
      dotBg = const Color(0xFF064E3B);
      dotBorder = const Color(0xFFD4AF37);
      dotIcon = Icons.radio_button_checked_rounded;
      dotIconColor = const Color(0xFFD4AF37);
      lineColor = const Color(0xFFCBD5E1);
      titleColor = const Color(0xFF064E3B);
    } else if (state == 'cancelled') {
      dotBg = const Color(0xFFDC2626);
      dotBorder = const Color(0xFFDC2626);
      dotIcon = Icons.close_rounded;
      dotIconColor = Colors.white;
      lineColor = const Color(0xFFFCA5A5);
      titleColor = const Color(0xFFB91C1C);
    } else {
      dotBg = const Color(0xFFF1F5F9);
      dotBorder = const Color(0xFFCBD5E1);
      dotIcon = Icons.circle_outlined;
      dotIconColor = const Color(0xFF94A3B8);
      lineColor = const Color(0xFFE2E8F0);
      titleColor = const Color(0xFF64748B);
    }

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: dotBg,
                    shape: BoxShape.circle,
                    border: Border.all(color: dotBorder, width: 1.6),
                  ),
                  child: Icon(dotIcon, size: 14, color: dotIconColor),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2.2,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: lineColor,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 4 : 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: titleColor,
                      fontSize: 13.5,
                      fontWeight: state == 'upcoming'
                          ? FontWeight.w600
                          : FontWeight.w800,
                    ),
                  ),
                  if (formattedTs.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      formattedTs,
                      style: const TextStyle(
                        color: Color(0xFF047857),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: state == 'upcoming'
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF475569),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeProgressCount =
        int.tryParse('${_counters['in_progress'] ?? 0}') ?? 0;

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: _syncAuthAndLoadJourneys,
            notificationCount: _effectiveIsGuest ? 0 : activeProgressCount,
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: _isLoading && !_hasPilgrimToken
                  ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              )
                  : _effectiveIsGuest
                  ? Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(child: _buildGuestBookingsView(context)),
              )
                  : Column(
                children: [
                  const SizedBox(height: 12),
                  _buildElegantBookingStatsCard(),
                  const SizedBox(height: 12),
                  _buildCategoryFilters(),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                        : PageView.builder(
                      controller: _pageController,
                      itemCount: _bookingCategories.length,
                      onPageChanged: (index) {
                        setState(
                              () => _currentCategoryIndex = index,
                        );
                        _scrollToActiveCategoryChip(index);
                      },
                      itemBuilder: (context, index) {
                        final cat = _bookingCategories[index];
                        final bucket =
                        (cat['bucket'] ?? 'All').toString();
                        final label =
                        (cat['label'] ?? 'All').toString();

                        final List<JsonMap> filtered =
                        bucket == 'All'
                            ? _journeys
                            : _journeys
                            .where((j) =>
                        (j['tab_bucket'] ??
                            '') ==
                            bucket)
                            .toList();

                        if (filtered.isEmpty) {
                          return RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: _loadJourneys,
                            child: ListView(
                              physics:
                              const AlwaysScrollableScrollPhysics(),
                              children: [
                                SizedBox(
                                  height: MediaQuery.of(context)
                                      .size
                                      .height *
                                      0.42,
                                  child:
                                  _buildEmptyBookingsState(
                                    context,
                                    label,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return RefreshIndicator(
                          color: AppColors.primary,
                          onRefresh: _loadJourneys,
                          child: ListView.separated(
                            physics:
                            const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              4,
                              16,
                              90,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                            const SizedBox(height: 14),
                            itemBuilder: (context, idx) {
                              return _buildJourneyCard(
                                filtered[idx],
                              );
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuestBookingsView(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.royalGold.withValues(alpha: 0.40),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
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
            decoration: const BoxDecoration(
              color: AppColors.islamicMist,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.confirmation_number_outlined,
              color: AppColors.primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Track Your Umrah Journeys',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Sign in with your mobile number to track live enquiries, document & visa verification status, and confirmed package seats.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ThreeDDualColorButton(
            onPressed: _handleGuestSignIn,
            text: 'Quick Sign In via OTP',
            icon: Icons.login_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBookingsState(BuildContext context, String categoryLabel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.textSecondary,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'No $categoryLabel Yet',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Enquire on any verified Umrah package from the Home screen to start tracking your journey here.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildElegantBookingStatsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F5EC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.auto_graph_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'My Journeys Overview',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              InkWell(
                onTap: _loadJourneys,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.softGreen),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: 12,
                        color: AppColors.primary,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Live Sync',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                'Total',
                '${_counters['total'] ?? 0}',
                Icons.confirmation_number_outlined,
                const Color(0xFFD97706),
              ),
              _buildStatDivider(),
              _buildStatItem(
                'In Progress',
                '${_counters['in_progress'] ?? 0}',
                Icons.timelapse_rounded,
                const Color(0xFF10B981),
              ),
              _buildStatDivider(),
              _buildStatItem(
                'Completed',
                '${_counters['completed'] ?? 0}',
                Icons.check_circle_outline_rounded,
                const Color(0xFF0D9488),
              ),
              _buildStatDivider(),
              _buildStatItem(
                'Cancelled',
                '${_counters['cancelled'] ?? 0}',
                Icons.cancel_outlined,
                const Color(0xFFEF4444),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
      String label,
      String value,
      IconData icon,
      Color color,
      ) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(height: 30, width: 1, color: AppColors.borderLight);
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 38,
      child: ListView.builder(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _bookingCategories.length,
        itemBuilder: (context, index) {
          final cat = _bookingCategories[index];
          final isSelected = _currentCategoryIndex == index;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => _onCategoryChipTap(index),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.softGreen,
                    width: 1,
                  ),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.30),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                      : [],
                ),
                child: Row(
                  children: [
                    Icon(
                      (cat['icon'] as IconData? ?? Icons.receipt_long_outlined),
                      size: 16,
                      color:
                      isSelected ? Colors.white : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      (cat['label'] ?? '').toString(),
                      style: TextStyle(
                        color:
                        isSelected ? Colors.white : AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildJourneyCard(JsonMap item) {
    final stage = (item['stage'] ?? 'ENQUIRY').toString();
    final bucket = (item['tab_bucket'] ?? 'In_Progress').toString();
    final statusBadge = (item['status_badge'] ?? 'Enquiry Submitted').toString();
    final ticketNumber =
    (item['ticket_number'] ?? item['display_code'] ?? '').toString();
    final pkgName = (item['pkg_name'] ?? 'Umrah Package').toString();
    final deptCity = (item['dept_city'] ?? 'India').toString();
    final deptDate = _formatReadableDate(item['dept_date']?.toString());
    final seats = int.tryParse('${item['seats'] ?? 1}') ?? 1;
    final agencyName = (item['agency_name'] ?? 'Verified Agency').toString();
    final agencyCity = _resolveAgencyCity(item, deptCity);
    final agencyLogoUrl = _resolveAgencyLogo(item);

    final bool isUnlockedStage = stage == 'LEAD' || stage == 'BOOKING';
    final bool showDirectAgencySupport = isUnlockedStage &&
        bucket != 'Cancelled' &&
        (item['can_contact_agency'] != false);

    final agencyMobile = item['agency_mobile']?.toString();
    final agencyWhatsapp =
    (item['agency_whatsapp'] ?? agencyMobile)?.toString();

    final docLabel = _resolveDocBadgeLabel(
      stage,
      item['document_status']?.toString(),
      item['document_label']?.toString(),
    );
    final payLabel = _resolvePayBadgeLabel(
      stage,
      item['payment_status']?.toString(),
      item['payment_label']?.toString(),
    );

    Color statusBg = const Color(0xFFFEF3C7);
    Color statusTextColor = const Color(0xFFB45309);
    if (bucket == 'Completed' ||
        statusBadge.toLowerCase().contains('confirmed') ||
        statusBadge.toLowerCase().contains('ready')) {
      statusBg = const Color(0xFFDCFCE7);
      statusTextColor = const Color(0xFF15803D);
    } else if (bucket == 'Cancelled' ||
        statusBadge.toLowerCase().contains('closed') ||
        statusBadge.toLowerCase().contains('cancelled')) {
      statusBg = const Color(0xFFFEE2E2);
      statusTextColor = const Color(0xFFDC2626);
    } else if (stage == 'LEAD') {
      statusBg = const Color(0xFFE0F2FE);
      statusTextColor = const Color(0xFF0369A1);
    }

    return AnimatedTouchCard(
      onTap: () => _openJourneyTrackingSheet(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.9),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.islamicMist,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(color: AppColors.softGreen),
                    ),
                    child: Text(
                      ticketNumber,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      statusBadge,
                      style: TextStyle(
                        color: statusTextColor,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderLight),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pkgName,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 5,
                    children: [
                      _buildDocPayStatusChip(
                        docLabel,
                        isComplete: docLabel == 'Docs Verified',
                        isPartial: docLabel == 'Docs Partial',
                      ),
                      _buildDocPayStatusChip(
                        payLabel,
                        isComplete: payLabel == 'Full Paid',
                        isPartial: payLabel == 'Partial Paid',
                      ),
                    ],
                  ),
                  const SizedBox(height: 11),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 82,
                        height: 74,
                        child: AgencyBannerCard(
                          agencyName: agencyName,
                          agencyCity: agencyCity,
                          agencyLogoUrl: agencyLogoUrl,
                          compact: true,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.storefront_outlined,
                                  color: AppColors.primary,
                                  size: 13.5,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    agencyName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  color: AppColors.primary,
                                  size: 13,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    'Departs $deptDate • $deptCity',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                const Icon(
                                  Icons.people_outline_rounded,
                                  color: AppColors.primary,
                                  size: 13.5,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    '$seats ${seats == 1 ? 'Pilgrim Seat' : 'Pilgrim Seats'}',
                                    style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.borderLight),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: const BoxDecoration(
                color: AppColors.islamicMist,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: showDirectAgencySupport
                  ? Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(
                          Icons.support_agent_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 5),
                        Flexible(
                          child: Text(
                            'Direct Agency Support',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      if (agencyMobile != null &&
                          agencyMobile.trim().isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: () => _contactAgency(
                            agencyMobile,
                            ticketNumber: ticketNumber,
                            pkgName: pkgName,
                            viaWhatsApp: false,
                          ),
                          icon: const Icon(Icons.call_outlined, size: 13),
                          label: const Text(
                            'Call',
                            style: TextStyle(fontSize: 10.5),
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                              color: AppColors.primary,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      const SizedBox(width: 6),
                      if (agencyWhatsapp != null &&
                          agencyWhatsapp.trim().isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: () => _contactAgency(
                            agencyWhatsapp,
                            ticketNumber: ticketNumber,
                            pkgName: pkgName,
                            viaWhatsApp: true,
                          ),
                          icon: const Icon(Icons.chat_outlined, size: 13),
                          label: const Text(
                            'WhatsApp',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            minimumSize: Size.zero,
                            tapTargetSize:
                            MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.timeline_rounded,
                          size: 15,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item['call_scheduled_on'] != null
                                ? 'Callback: ${_formatTrackingTimestamp(item['call_scheduled_on']?.toString())}'
                                : 'Tap card to track live enquiry & status history',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocPayStatusChip(
      String label, {
        bool isComplete = false,
        bool isPartial = false,
      }) {
    Color bg = const Color(0xFFFEF3C7);
    Color border = const Color(0xFFFDE68A);
    Color text = const Color(0xFFB45309);
    IconData icon = Icons.schedule_rounded;

    if (isComplete) {
      bg = const Color(0xFFDCFCE7);
      border = const Color(0xFF86EFAC);
      text = const Color(0xFF15803D);
      icon = Icons.check_circle_outline_rounded;
    } else if (isPartial) {
      bg = const Color(0xFFE0F2FE);
      border = const Color(0xFF7DD3FC);
      text = const Color(0xFF0369A1);
      icon = Icons.timelapse_rounded;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: text),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: text,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}