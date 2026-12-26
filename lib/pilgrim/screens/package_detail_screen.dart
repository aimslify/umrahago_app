import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../screens/main_navigation_screen.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/package_comparison_ai_sheet.dart';
import 'bookings_screen.dart';

typedef JsonMap = Map<String, dynamic>;

class PackageDetailScreen extends StatefulWidget {
  final JsonMap packageItem;
  final List<JsonMap>? allPackagesList;
  final bool isGuest;

  const PackageDetailScreen({
    super.key,
    required this.packageItem,
    this.allPackagesList,
    this.isGuest = false,
  });

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  bool _isFavorite = false;
  JsonMap? _activeJourney;
  JsonMap? _liveDetailMap;
  JsonMap? _cachedPilgrimProfile;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.packageItem['is_wishlisted'] == true;
    final rawAj = widget.packageItem['active_journey'];
    if (rawAj is Map) {
      _activeJourney = JsonMap.from(rawAj);
    }
    ApiService.authStateVersion.addListener(_onGlobalAuthChanged);
    _loadFullDetail();
  }

  @override
  void dispose() {
    ApiService.authStateVersion.removeListener(_onGlobalAuthChanged);
    super.dispose();
  }

  void _onGlobalAuthChanged() {
    _loadFullDetail();
  }

  int? _resolvePackageId([JsonMap? source]) {
    final map = source ??
        (_liveDetailMap != null
            ? <String, dynamic>{...widget.packageItem, ..._liveDetailMap!}
            : widget.packageItem);
    final rawId = map['package_id'] ?? map['id'];
    if (rawId == null) return null;
    return int.tryParse(rawId.toString());
  }

  /// Ensures Pilgrim is signed in via Quick OTP Dialog (NOT Agent Login!)
  Future<bool> _ensurePilgrimSignedInViaQuickOtp(BuildContext ctx) async {
    final alreadyLoggedIn = await ApiService.isLoggedIn(role: 'pilgrim');
    if (alreadyLoggedIn) {
      final profile =
          _cachedPilgrimProfile ?? await ApiService.fetchPilgrimProfileOnly();
      if (profile != null) {
        _cachedPilgrimProfile = JsonMap.from(profile);
        return true;
      }
    }

    if (!ctx.mounted) return false;

    final userObj = await MainNavigationScreen.showQuickOtpDialog(
      ctx,
      isAgentLogin: false,
    );

    if (userObj == null || !mounted) return false;

    final freshProfile = await ApiService.fetchPilgrimProfileOnly();
    if (freshProfile != null && mounted) {
      setState(() {
        _cachedPilgrimProfile = JsonMap.from(freshProfile);
      });
    }
    await _loadFullDetail();
    return await ApiService.isLoggedIn(role: 'pilgrim');
  }

  Future<void> _loadFullDetail() async {
    final intId = _resolvePackageId(widget.packageItem);
    final localWishIds = await ApiService.getLocalWishlistIds();
    final profile = await ApiService.fetchPilgrimProfileOnly();

    JsonMap? detail;
    if (intId != null && intId > 0) {
      final fetched = await ApiService.fetchPackageDetail(intId);
      if (fetched != null) {
        detail = JsonMap.from(fetched);
      }
    }

    if (!mounted) return;
    setState(() {
      if (profile != null) {
        _cachedPilgrimProfile = JsonMap.from(profile);
      } else {
        _cachedPilgrimProfile = null;
      }
      if (detail != null) {
        _liveDetailMap = detail;
        final aj = detail['active_journey'];
        if (aj is Map) {
          _activeJourney = JsonMap.from(aj);
        } else if (detail['has_active_enquiry'] == true) {
          _activeJourney = <String, dynamic>{
            'has_active_thread': true,
            'stage': (detail['active_pipeline_stage'] ?? 'ENQUIRY').toString(),
            'ticket_code': (detail['active_enquiry_code'] ?? 'ENQ').toString(),
            'status_label':
            (detail['active_status_label'] ?? 'Enquiry Submitted')
                .toString(),
          };
        } else {
          _activeJourney = null;
        }
      }
      if (intId != null) {
        _isFavorite =
            (detail?['is_wishlisted'] == true) || localWishIds.contains(intId);
      }
    });
  }

  String _formatReadableDate(String? rawDate, {DateTime? fallbackDate}) {
    const List<String> months = <String>[
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    if (rawDate != null &&
        rawDate.trim().isNotEmpty &&
        rawDate.trim().toLowerCase() != 'null') {
      final clean = rawDate.trim();
      final parsed = DateTime.tryParse(
          clean.length >= 10 ? clean.substring(0, 10) : clean);
      if (parsed != null) {
        final dd = parsed.day.toString().padLeft(2, '0');
        return '$dd ${months[parsed.month - 1]} ${parsed.year}';
      }
      return clean;
    }
    if (fallbackDate != null) {
      final dd = fallbackDate.day.toString().padLeft(2, '0');
      return '$dd ${months[fallbackDate.month - 1]} ${fallbackDate.year}';
    }
    return 'Upcoming Batch';
  }

  String _calculateDaysRemaining(String? rawDate) {
    if (rawDate == null ||
        rawDate.trim().isEmpty ||
        rawDate.trim().toLowerCase() == 'null') {
      return '';
    }
    try {
      final clean = rawDate.trim();
      final parsed = DateTime.parse(
        clean.length >= 10 ? clean.substring(0, 10) : clean,
      );
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final depDay = DateTime(parsed.year, parsed.month, parsed.day);
      final diff = depDay.difference(today).inDays;

      if (diff > 1) return 'Departs in $diff Days';
      if (diff == 1) return 'Departs Tomorrow';
      if (diff == 0) return 'Departs Today';
      return 'Departed';
    } catch (_) {
      return '';
    }
  }

  final List<JsonMap> _fallbackPackagesList = const <JsonMap>[
    {
      'title': 'Economy Umrah Package',
      'category': 'Economy',
      'departureCity': 'Mumbai',
      'availableSeatsCount': '10',
      'makkahNights': '3 Nights\nMakkah',
      'madinahNights': '3 Nights\nMadinah',
      'transport': 'Shared\nBus',
      'meals': 'Meals\nIncluded',
      'price': '₹48,999',
      'imageUrl':
      'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
    {
      'title': 'Standard Umrah Package',
      'category': 'Standard',
      'departureCity': 'Hyderabad',
      'availableSeatsCount': '15',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '4 Nights\nMadinah',
      'transport': 'Private\nLuxury',
      'meals': 'Meals\nIncluded',
      'price': '₹54,500',
      'imageUrl':
      'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=600',
    },
    {
      'title': 'Premium Umrah Package',
      'category': 'Premium',
      'departureCity': 'Bengaluru',
      'availableSeatsCount': '12',
      'makkahNights': '5 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹1,19,999',
      'imageUrl':
      'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600',
    },
  ];

  IconData _bottomButtonIcon() {
    if (_activeJourney == null) {
      return Icons.assignment_turned_in_rounded;
    }
    final stage = (_activeJourney?['stage'] ?? 'ENQUIRY').toString();
    if (stage == 'BOOKING') {
      return Icons.verified_rounded;
    }
    if (stage == 'LEAD') {
      return Icons.timeline_rounded;
    }
    return Icons.hourglass_top_rounded;
  }

  void _openMyJourneysTrackerScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: SafeArea(
            child: BookingsScreen(isGuest: false),
          ),
        ),
      ),
    ).then((_) => _loadFullDetail());
  }

  void _showActivePipelineLockSheet(
      BuildContext parentContext,
      JsonMap item,
      String formattedPrice,
      ) {
    final aj = _activeJourney;
    if (aj == null) return;

    final stage = (aj['stage'] ?? 'ENQUIRY').toString();
    final code = (aj['ticket_code'] ?? '').toString();
    final statusLabel = (aj['status_label'] ?? 'In Progress').toString();
    final seats = int.tryParse('${aj['seats'] ?? 1}') ?? 1;
    final pkgTitle =
    (item['pkg_name'] ?? item['title'] ?? 'Umrah Package').toString();
    final agencyName = (item['agency_name'] ??
        (item['agency'] is Map ? item['agency']['agency_name'] : null) ??
        'Verified Partner')
        .toString();

    String explanation;
    if (stage == 'BOOKING') {
      explanation =
      'You already have a Confirmed Booking ($code) for $seats seat(s) on this package. Open My Journeys to view your live tracking timeline or contact $agencyName directly via Call or WhatsApp.';
    } else if (stage == 'LEAD') {
      final docLbl = (aj['document_label'] ?? 'Docs Pending').toString();
      final payLbl = (aj['payment_label'] ?? 'Payment Pending').toString();
      explanation =
      'Your request is actively in Lead stage ($code • $docLbl • $payLbl). New duplicate enquiries are locked while your booking is being processed—use Direct Agency Support in My Journeys to coordinate documents or seat changes.';
    } else {
      explanation =
      'Your enquiry ($code) is active and queued with $agencyName. To prevent duplicate requests, only one active enquiry is allowed per package until completed or closed.';
    }

    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCBD5E1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.islamicMist,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.softGreen),
                    ),
                    child: Text(
                      code,
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: stage == 'BOOKING'
                          ? const Color(0xFFDCFCE7)
                          : (stage == 'LEAD'
                          ? const Color(0xFFE0F2FE)
                          : const Color(0xFFFEF3C7)),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      statusLabel,
                      style: TextStyle(
                        color: stage == 'BOOKING'
                            ? const Color(0xFF15803D)
                            : (stage == 'LEAD'
                            ? const Color(0xFF0369A1)
                            : const Color(0xFFB45309)),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                pkgTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                explanation,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF475569),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(sheetCtx);
                    _openMyJourneysTrackerScreen();
                  },
                  icon: const Icon(Icons.timeline_rounded, size: 19),
                  label: const Text(
                    'Track Live Status in My Journeys',
                    style: TextStyle(
                      fontSize: 13.5,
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
              if (stage == 'ENQUIRY') ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetCtx);
                      _openEnquirySubmissionSheet(
                        parentContext,
                        item,
                        formattedPrice,
                        isPreferenceUpdate: true,
                      );
                    },
                    icon: const Icon(Icons.edit_note_rounded, size: 18),
                    label: Text(
                      'Update Seats or Note on $code',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF064E3B),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleBottomCtaTap(
      BuildContext parentContext,
      JsonMap item,
      String formattedPrice,
      ) async {
    final signedIn = await _ensurePilgrimSignedInViaQuickOtp(parentContext);
    if (!signedIn || !parentContext.mounted) return;

    await _loadFullDetail();
    if (!parentContext.mounted) return;

    if (_activeJourney != null) {
      _showActivePipelineLockSheet(parentContext, item, formattedPrice);
      return;
    }

    await _openEnquirySubmissionSheet(parentContext, item, formattedPrice);
  }

  @override
  Widget build(BuildContext context) {
    final JsonMap item = _liveDetailMap != null
        ? <String, dynamic>{...widget.packageItem, ..._liveDetailMap!}
        : widget.packageItem;
    final List<JsonMap> catalogList = (widget.allPackagesList != null &&
        widget.allPackagesList!.isNotEmpty)
        ? widget.allPackagesList!
        : _fallbackPackagesList;

    final String title = (item['pkg_name'] ??
        item['title'] ??
        item['package_name'] ??
        'Umrah Package')
        .toString();
    final String agencyName = (item['agency_name'] ??
        item['agencyName'] ??
        (item['agency'] is Map ? item['agency']['agency_name'] : null) ??
        'Verified Partner')
        .toString();
    final String? agencyLogoUrl = (item['agency_logo_url'] ??
        item['agency_logo'] ??
        item['logo_url'] ??
        item['logo'] ??
        (item['agency'] is Map
            ? (item['agency']['agency_logo_url'] ??
            item['agency']['agency_logo'] ??
            item['agency']['logo_url'] ??
            item['agency']['logo'])
            : null))
        ?.toString();

    final String agencyCity = (item['agency_city'] ??
        item['dept_city'] ??
        item['departure_city'] ??
        item['departureCity'] ??
        (item['agency'] is Map ? item['agency']['city'] : null) ??
        '')
        .toString();

    final String durationDays = (item['trip_duration'] ??
        item['duration_days'] ??
        item['durationDays'] ??
        item['duration'] ??
        '15')
        .toString()
        .replaceAll(RegExp(r'[^0-9]'), '');
    final int totalDays = int.tryParse(durationDays) ?? 15;

    final int makDays = int.tryParse((item['makkah_nights'] ??
        item['makkah_days'] ??
        item['makkahDays'] ??
        item['makkahNights'] ??
        '')
        .toString()
        .replaceAll(RegExp(r'[^0-9]'), '')) ??
        (totalDays ~/ 2);
    final int madDays = int.tryParse((item['madinah_nights'] ??
        item['madinah_days'] ??
        item['madinahDays'] ??
        item['madinahNights'] ??
        '')
        .toString()
        .replaceAll(RegExp(r'[^0-9]'), '')) ??
        (totalDays - makDays);

    final rawDepIso = (item['dept_date'] ??
        item['departure_date'] ??
        item['departureDate'] ??
        '')
        .toString();
    final parsedDep = rawDepIso.length >= 10
        ? DateTime.tryParse(rawDepIso.substring(0, 10))
        : null;
    final String depDate = _formatReadableDate(rawDepIso);
    final String departsText = _calculateDaysRemaining(rawDepIso);
    final String retDate = _formatReadableDate(
      (item['return_date'] ?? item['returnDate'])?.toString(),
      fallbackDate: parsedDep?.add(Duration(days: totalDays)),
    );

    final String seats = (item['available_seats'] ??
        item['availableSeats'] ??
        item['availableSeatsCount'] ??
        '20')
        .toString();

    final String city = (item['dept_city'] ??
        item['departureCity'] ??
        item['departure_city'] ??
        'Bengaluru')
        .toString();
    final String state = (item['dept_state'] ??
        item['departureState'] ??
        item['departure_state'] ??
        'Karnataka')
        .toString();
    final String category =
    (item['pkg_cat'] ?? item['category'] ?? 'Standard').toString();

    String formatIndianCurrency(dynamic priceVal) {
      if (priceVal == null) return '₹ 75,000';
      double numVal = 0.0;
      if (priceVal is num) {
        numVal = priceVal.toDouble();
      } else {
        numVal = double.tryParse(
            priceVal.toString().replaceAll(RegExp(r'[^0-9.]'), '')) ??
            75000.0;
      }

      final int valInt = numVal.round();
      final String digits = valInt.toString();

      if (digits.length <= 3) {
        return '₹ $digits';
      }

      final String lastThree = digits.substring(digits.length - 3);
      String otherDigits = digits.substring(0, digits.length - 3);

      String formattedOther = '';
      while (otherDigits.length > 2) {
        formattedOther =
        ',${otherDigits.substring(otherDigits.length - 2)}$formattedOther';
        otherDigits = otherDigits.substring(0, otherDigits.length - 2);
      }
      formattedOther = '$otherDigits$formattedOther';

      return '₹ $formattedOther,$lastThree';
    }

    final String priceStr =
    formatIndianCurrency(item['package_price'] ?? item['price']);

    final rawMakkahStay =
    (item['makkah_nights'] ?? item['makkahNights'] ?? '').toString().trim();
    final makkahBadgeText = RegExp(r'^\d+$').hasMatch(rawMakkahStay)
        ? '$rawMakkahStay Nights • Makkah'
        : (rawMakkahStay.isNotEmpty
        ? rawMakkahStay
        : '$makDays Nights • Makkah');

    final rawMadinahStay = (item['madinah_nights'] ?? item['madinahNights'] ?? '')
        .toString()
        .trim();
    final madinahBadgeText = RegExp(r'^\d+$').hasMatch(rawMadinahStay)
        ? '$rawMadinahStay Nights • Madinah'
        : (rawMadinahStay.isNotEmpty
        ? rawMadinahStay
        : '$madDays Nights • Madinah');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Static AppBar Title: "Package Details"
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background,
            surfaceTintColor: Colors.transparent,
            scrolledUnderElevation: 0,
            elevation: 0,
            title: const Text(
              'Package Details',
              style: TextStyle(
                color: Color(0xFF064E3B),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back,
                  color: Color(0xFF064E3B), size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined,
                    color: Color(0xFF064E3B), size: 20),
                onPressed: () async {
                  await Clipboard.setData(
                    ClipboardData(
                      text:
                      '$title by $agencyName ($totalDays Days from $city) — $priceStr on UmrahaGo',
                    ),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Color(0xFF064E3B),
                      content: Text(
                        'Package details copied to clipboard! Share with family & friends.',
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  _isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _isFavorite
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF064E3B),
                  size: 20,
                ),
                onPressed: () async {
                  final signedIn =
                  await _ensurePilgrimSignedInViaQuickOtp(context);
                  if (!signedIn || !mounted) return;

                  final pkgId = _resolvePackageId(item);
                  if (pkgId != null && pkgId > 0) {
                    final nowSaved = await ApiService.toggleWishlist(pkgId);
                    if (mounted) {
                      setState(() => _isFavorite = nowSaved);
                    }
                  } else {
                    setState(() => _isFavorite = !_isFavorite);
                  }
                },
              ),
            ],
          ),

          // Dynamic Full Package Title & Verified Agency Name
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                  left: 16.0, right: 16.0, top: 16.0, bottom: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  ValueListenableBuilder<int>(
                    valueListenable: ApiService.agencyLogoVersion,
                    builder: (_, version, __) {
                      final rawLogo = (agencyLogoUrl ?? '').trim();
                      final hasLogo = rawLogo.isNotEmpty &&
                          !rawLogo.startsWith('VERIFIED_PURGED');
                      final resolved =
                      hasLogo ? ApiService.getImageUrl(rawLogo) : '';
                      final bustedUrl = resolved.isNotEmpty
                          ? (resolved.contains('?')
                          ? '$resolved&v=$version'
                          : '$resolved?v=$version')
                          : '';
                      return Row(
                        children: [
                          if (bustedUrl.isNotEmpty) ...[
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                    color: const Color(0xFF2563EB), width: 1.2),
                              ),
                              child: ClipOval(
                                child: Image.network(
                                  bustedUrl,
                                  key: ValueKey('hdr_logo_$bustedUrl'),
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => const Icon(
                                    Icons.home_work_rounded,
                                    color: Color(0xFF064E3B),
                                    size: 13,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                          ],
                          Flexible(
                            child: Text(
                              'by $agencyName',
                              style: const TextStyle(
                                color: Color(0xFF334155),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            color: Color(0xFF2563EB),
                            size: 16,
                          ),
                        ],
                      );
                    },
                  ),
                  if (departsText.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE4E6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        '🚀 $departsText',
                        style: const TextStyle(
                          color: Color(0xFF881337),
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border:
                  Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3E8FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: Color(0xFF6D28D9),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Duration',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '$totalDays Days',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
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
                        Container(
                            height: 26,
                            width: 1,
                            color: const Color(0xFFE2E8F0)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.mosque_rounded,
                                  color: Color(0xFFD97706),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Makkah',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '$makDays Days',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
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
                        Container(
                            height: 26,
                            width: 1,
                            color: const Color(0xFFE2E8F0)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD1FAE5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.location_city_rounded,
                                  color: Color(0xFF059669),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Madina',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '$madDays Days',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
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
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.0),
                      child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.flight_takeoff_rounded,
                                  color: Color(0xFFD97706),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Departure',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      depDate,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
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
                        Container(
                            height: 26,
                            width: 1,
                            color: const Color(0xFFE2E8F0)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD1FAE5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.flight_land_rounded,
                                  color: Color(0xFF059669),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Arrival',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      retDate,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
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
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                  left: 16.0, right: 16.0, top: 12.0, bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        priceStr,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '/ per person',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFBBF7D0), width: 1.2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.airline_seat_recline_normal_rounded,
                          color: Color(0xFF15803D),
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$seats seats left',
                          style: const TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Makkah Hotel Accommodation',
                    style: TextStyle(
                      color: Color(0xFF0B3B2C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildHotelCard(
                    hotelName: ((item['makkah_hotel'] ?? item['makkahHotel'] ?? '')
                        .toString()
                        .trim()
                        .isNotEmpty
                        ? (item['makkah_hotel'] ?? item['makkahHotel'])
                        : 'Pullman Zamzam Makkah')
                        .toString(),
                    stayDuration: makkahBadgeText,
                    imageAsset: 'assets/images/makka.jpg',
                    imageUrl: ApiService.getImageUrl(
                        (item['makkah_image_url'] ?? item['cover_image_url'])
                            ?.toString()),
                    distanceLabel: 'Distance to Kaaba (Masjid Al-Haram)',
                    distanceText:
                    '📍 ${((item['makkah_distance'] ?? item['makkahDistance'] ?? '').toString().trim().isNotEmpty ? (item['makkah_distance'] ?? item['makkahDistance']) : '300m to Haram')}',
                    distanceBg: const Color(0xFFDCFCE7),
                    distanceColor: const Color(0xFF166534),
                    amenities: const <String>[
                      'Direct Haram Access',
                      'AC Rooms',
                      'Free Wi-Fi',
                      'Indian Meals'
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Madinah Hotel Accommodation',
                    style: TextStyle(
                      color: Color(0xFF0B3B2C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildHotelCard(
                    hotelName: ((item['madinah_hotel'] ??
                        item['madinahHotel'] ??
                        '')
                        .toString()
                        .trim()
                        .isNotEmpty
                        ? (item['madinah_hotel'] ?? item['madinahHotel'])
                        : 'Anwar Al Madinah Mövenpick')
                        .toString(),
                    stayDuration: madinahBadgeText,
                    imageAsset: 'assets/images/madina.jpg',
                    imageUrl: ApiService.getImageUrl(
                        (item['madinah_image_url'] ?? item['cover_image_url'])
                            ?.toString()),
                    distanceLabel:
                    'Distance to Roza Mubarak (Masjid An-Nabawi)',
                    distanceText:
                    '📍 ${((item['madinah_distance'] ?? item['madinahDistance'] ?? '').toString().trim().isNotEmpty ? (item['madinah_distance'] ?? item['madinahDistance']) : '250m to Masjid an-Nabawi')}',
                    distanceBg: const Color(0xFFFEF3C7),
                    distanceColor: const Color(0xFFD97706),
                    amenities: const <String>[
                      'Masjid Proximity',
                      'Ladies Gate Access',
                      'Free Wi-Fi',
                      'Buffet Dining'
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'Key Inclusions & Highlights',
                    style: TextStyle(
                      color: Color(0xFF0B3B2C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildInclusionRow(
                      '✈ Round-Trip Flight Tickets Included (From $city, $state)'),
                  _buildInclusionRow(
                      '📄 Saudi E-Visa & Medical Insurance Processing Included'),
                  _buildInclusionRow('🏨 Hotel Accommodation Included'),
                  _buildInclusionRow(
                      '🚌 Transport: ${(item['transport_type'] ?? item['transport'] ?? 'Private Bus Transfer')}'),
                  _buildInclusionRow(
                      '🍽 Meals: ${(item['meals_plan'] ?? item['meals'] ?? 'Indian Buffet Meals')}'),
                  _buildInclusionRow(
                      '🕌 Guided Historic Ziyarat Tours in Makkah & Madinah'),
                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: <Color>[Color(0xFFFFFDF5), Color(0xFFFEFCE8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: const Color(0xFFFDE68A), width: 1.4),
                      boxShadow: [
                        BoxShadow(
                          color:
                          const Color(0xFFD97706).withValues(alpha: 0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF064E3B),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.stars_rounded,
                                    color: Color(0xFFD4AF37),
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'FREE ZIYARAT & EXCURSIONS',
                                  style: TextStyle(
                                    color: Color(0xFF92400E),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFBBF7D0), width: 1),
                              ),
                              child: const Text(
                                '100% FREE',
                                style: TextStyle(
                                  color: Color(0xFF15803D),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.landscape_rounded,
                                    iconColor: const Color(0xFFD97706),
                                    bgColor: const Color(0xFFFEF3C7),
                                    title: 'Taif Excursion',
                                    subtext: 'Mountain & Rose Farm Tour',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.terrain_rounded,
                                    iconColor: const Color(0xFF7C3AED),
                                    bgColor: const Color(0xFFF3E8FF),
                                    title: 'Cave of Hira',
                                    subtext: 'Jabal al-Nour Historic Visit',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.mosque_rounded,
                                    iconColor: const Color(0xFF059669),
                                    bgColor: const Color(0xFFD1FAE5),
                                    title: 'Masjid Quba',
                                    subtext: 'First Mosque in Islam',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.shield_rounded,
                                    iconColor: const Color(0xFF2563EB),
                                    bgColor: const Color(0xFFDBEAFE),
                                    title: 'Mount Uhud',
                                    subtext: 'Martyrs Battlefield Tour',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.park_rounded,
                                    iconColor: const Color(0xFF166534),
                                    bgColor: const Color(0xFFDCFCE7),
                                    title: 'Date Palms Farm',
                                    subtext: 'Madinah Dates Tasting',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.water_drop_rounded,
                                    iconColor: const Color(0xFF0284C7),
                                    bgColor: const Color(0xFFE0F2FE),
                                    title: '5L Zamzam Can',
                                    subtext: 'Sealed Blessed Water',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFFBBF7D0), width: 1),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                color: Color(0xFF15803D),
                                size: 16,
                              ),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Includes luxury AC bus transfers & Islamic scholar guide',
                                  style: TextStyle(
                                    color: Color(0xFF166534),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Confused Between Packages?',
                        style: TextStyle(
                          color: Color(0xFF0B3B2C),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Let UmrahaGo AI match & compare the best value deals for you in seconds.',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFD1E7D5), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF064E3B)
                                  .withValues(alpha: 0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/bot.png',
                              width: 32,
                              height: 32,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                              const Icon(
                                Icons.auto_awesome_rounded,
                                color: Color(0xFF064E3B),
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'AI Package Comparison',
                                    style: TextStyle(
                                      color: Color(0xFF173B2B),
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Compare with similar $category options',
                                    style: const TextStyle(
                                      color: Color(0xFF64756A),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    Color(0xFF2563EB),
                                    Color(0xFF1D4ED8)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1D4ED8)
                                        .withValues(alpha: 0.40),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    _showAiFindingLoader(
                                      context,
                                      item,
                                      catalogList,
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    child: Text(
                                      'Compare',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Liquid Glassmorphism Agency Profile Card (Live Agent Logo + Name + City)
                  _buildLiquidGlassAgencyCard(
                    agencyName: agencyName,
                    agencyCity: agencyCity,
                    agencyLogoUrl: agencyLogoUrl,
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      extendBody: true,
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(right: 18, bottom: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF064E3B),
                          Color(0xFF047857),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: const Color(0xFF34D399).withValues(alpha: 0.60),
                        width: 1.3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF064E3B)
                              .withValues(alpha: 0.35),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () =>
                            _handleBottomCtaTap(context, item, priceStr),
                        borderRadius: BorderRadius.circular(28),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 22, vertical: 12),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _bottomButtonIcon(),
                                color: Colors.white,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _activeJourney != null
                                    ? 'View Status'
                                    : 'Book Now',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Liquid Glassmorphism Agency Card displaying the live agency logo, name, verified badge, and city.
  Widget _buildLiquidGlassAgencyCard({
    required String agencyName,
    required String agencyCity,
    required String? agencyLogoUrl,
  }) {
    return ValueListenableBuilder<int>(
      valueListenable: ApiService.agencyLogoVersion,
      builder: (context, version, _) {
        final rawLogo = (agencyLogoUrl ?? '').trim();
        final hasLogo =
            rawLogo.isNotEmpty && !rawLogo.startsWith('VERIFIED_PURGED');
        final baseResolved = hasLogo ? ApiService.getImageUrl(rawLogo) : '';
        final bustedLogoUrl = baseResolved.isNotEmpty
            ? (baseResolved.contains('?')
            ? '$baseResolved&v=$version'
            : '$baseResolved?v=$version')
            : '';

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              children: [
                // 1. Subtle Ambient Logo Backdrop behind the frosted glass
                if (bustedLogoUrl.isNotEmpty)
                  Positioned.fill(
                    child: Opacity(
                      opacity: 0.22,
                      child: Image.network(
                        bustedLogoUrl,
                        key: ValueKey('btm_bg_$bustedLogoUrl'),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),

                // 2. Frosted Liquid Glass Layer
                BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.white.withValues(alpha: 0.78),
                          const Color(0xFFECFDF5).withValues(alpha: 0.62),
                          const Color(0xFFE0F2FE).withValues(alpha: 0.56),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.92),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                          const Color(0xFF0F172A).withValues(alpha: 0.08),
                          blurRadius: 22,
                          spreadRadius: 0,
                          offset: const Offset(0, 8),
                        ),
                        BoxShadow(
                          color: Colors.white.withValues(alpha: 0.95),
                          blurRadius: 12,
                          spreadRadius: -3,
                          offset: const Offset(-2, -2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        // Left Side: Circular Liquid Glass Ring with Live Agency Logo
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF2563EB),
                                Color(0xFF0D9488),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2563EB)
                                    .withValues(alpha: 0.28),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(2.2),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: bustedLogoUrl.isNotEmpty
                                  ? Image.network(
                                bustedLogoUrl,
                                key: ValueKey('btm_fg_$bustedLogoUrl'),
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    _buildAgencyInitials(agencyName),
                              )
                                  : _buildAgencyInitials(agencyName),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Right Side: Label + Agency Name + Verified Badge + City
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'PACKAGE OFFERED BY',
                                style: TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      agencyName,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: -0.2,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  const Icon(
                                    Icons.verified_rounded,
                                    color: Color(0xFF2563EB),
                                    size: 16,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on_rounded,
                                    color: Color(0xFFD97706),
                                    size: 12.5,
                                  ),
                                  const SizedBox(width: 3),
                                  Expanded(
                                    child: Text(
                                      agencyCity.trim().isNotEmpty
                                          ? agencyCity.trim()
                                          : 'Verified Partner City',
                                      style: const TextStyle(
                                        color: Color(0xFF475569),
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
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

  void _showAiFindingLoader(
      BuildContext context,
      JsonMap item,
      List<JsonMap> catalogList,
      ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD1E7D5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 72,
                      height: 72,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.5,
                        color: Color(0xFF064E3B),
                        backgroundColor: Color(0xFFE8F2EC),
                      ),
                    ),
                    Image.asset(
                      'assets/images/bot.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFF064E3B),
                        size: 36,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Finding Best Matched Package...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B2B),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                const Text(
                  'Analyzing hotel distances to Kaaba & transparent pricing for you.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64756A),
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F9F6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD1E7D5)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.auto_awesome_rounded,
                          color: Color(0xFFD4AF37), size: 14),
                      SizedBox(width: 6),
                      Text(
                        'UmrahaGo AI Engine Active',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    Future.delayed(const Duration(milliseconds: 1600), () {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop();
        PackageComparisonAiSheet.showForCategory(
          context,
          selectedPackage: item,
          allPackages: catalogList,
        );
      }
    });
  }

  Widget _buildZiyaratTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtext,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  subtext,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgencyInitials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    final initials = parts.isEmpty
        ? 'U'
        : (parts.length == 1
        ? parts.first[0].toUpperCase()
        : '${parts.first[0]}${parts.last[0]}'.toUpperCase());
    return Container(
      color: const Color(0xFF064E3B),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }

  Widget _buildInclusionRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF16A34A), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF374151),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotelCard({
    required String hotelName,
    required String stayDuration,
    required String imageAsset,
    required String imageUrl,
    required String distanceLabel,
    required String distanceText,
    required Color distanceBg,
    required Color distanceColor,
    required List<String> amenities,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: double.infinity,
            height: 140,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.asset(
                    imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: const Color(0xFF0B3B2C)),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      stayDuration,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hotelName,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Row(
                      children: [
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: distanceBg,
                    borderRadius: BorderRadius.circular(10),
                    border:
                    Border.all(color: distanceColor.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        distanceLabel,
                        style: TextStyle(
                          color: distanceColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        distanceText,
                        style: TextStyle(
                          color: distanceColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: amenities
                      .map(
                        (a) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '• $a',
                        style: const TextStyle(
                          color: Color(0xFF4B5563),
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEnquirySubmissionSheet(
      BuildContext parentContext,
      JsonMap item,
      String formattedPrice, {
        bool isPreferenceUpdate = false,
      }) async {
    JsonMap? profile = _cachedPilgrimProfile;
    if (profile == null) {
      final fetched = await ApiService.fetchPilgrimProfileOnly();
      if (fetched != null) {
        profile = JsonMap.from(fetched);
      }
    }
    if (!parentContext.mounted) return;

    if (profile == null) {
      final reauthed = await _ensurePilgrimSignedInViaQuickOtp(parentContext);
      if (!reauthed || !parentContext.mounted) return;
      profile = _cachedPilgrimProfile;
      if (profile == null) return;
    }
    _cachedPilgrimProfile = profile;
    final activeProfile = profile;

    final pkgId = _resolvePackageId(item);
    if (pkgId == null || pkgId <= 0) {
      ScaffoldMessenger.of(parentContext).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB45309),
          content: Text(
            'This is a sample preview card. Open a live published agency package to send an enquiry.',
          ),
        ),
      );
      return;
    }

    final pkgTitle =
    (item['pkg_name'] ?? item['title'] ?? 'Umrah Package').toString();
    final agencyName = (item['agency_name'] ??
        (item['agency'] is Map ? item['agency']['agency_name'] : null) ??
        'Verified Partner')
        .toString();
    final agentId = int.tryParse(
        '${item['agent_id'] ?? item['agency_id'] ?? (item['agency'] is Map ? item['agency']['agent_id'] : 1)}') ??
        1;
    final maxSeats = int.tryParse(
        '${item['available_seats'] ?? item['availableSeatsCount'] ?? 20}') ??
        20;

    final verifiedName =
    (activeProfile['full_name'] ?? 'Pilgrim').toString().trim();
    final rawProfileMobile =
    (activeProfile['mobile'] ?? '').toString().trim();
    final cleanDigits = rawProfileMobile.replaceAll(RegExp(r'[^0-9]'), '');
    final verifiedMobile10 = cleanDigits.length >= 10
        ? cleanDigits.substring(cleanDigits.length - 10)
        : cleanDigits;
    final defaultCity = (activeProfile['city'] ??
        item['dept_city'] ??
        item['departure_city'] ??
        item['departureCity'] ??
        '')
        .toString()
        .trim();

    final cityCtrl = TextEditingController(text: defaultCity);
    final customNotesController = TextEditingController();

    final initialSeats = int.tryParse('${_activeJourney?['seats'] ?? 2}') ?? 2;
    int seatsInterested =
    initialSeats > maxSeats && maxSeats > 0 ? 1 : initialSeats;
    String selectedTopic = "I'm interested";
    String? inlineError;

    final List<String> presetOptions = <String>[
      "I'm interested",
      'Package Price & Discounts (Base: $formattedPrice)',
      'Hotel Accommodation Upgrade (5-Star / Kaaba View)',
      'Flight Departure Dates & Customization',
      'Visa & Passport Assistance',
      'Group & Family Special Deals',
      'General Enquiry / Custom Questions',
    ];

    showModalBottomSheet(
      context: parentContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 16,
                top: 16,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[Color(0xFF064E3B), Color(0xFF047857)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFFD4AF37), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.assignment_turned_in_rounded,
                              color: Color(0xFFD4AF37),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isPreferenceUpdate
                                      ? 'Update Preference (${_activeJourney?['ticket_code'] ?? ''})'
                                      : 'Send Enquiry to $agencyName',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$pkgTitle • $formattedPrice',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFD4AF37),
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white70, size: 20),
                            onPressed: () => Navigator.pop(sheetCtx),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 9),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBBF7D0)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.verified_user_rounded,
                              color: Color(0xFF15803D), size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '$verifiedName • +91$verifiedMobile10',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF166534),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Your City',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF064E3B),
                                ),
                              ),
                              const SizedBox(height: 5),
                              TextField(
                                controller: cityCtrl,
                                style: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w600),
                                decoration: InputDecoration(
                                  hintText: 'e.g. Bengaluru',
                                  isDense: true,
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAFC),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 11),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFCBD5E1)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pilgrims / Seats',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF064E3B),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                Border.all(color: const Color(0xFFCBD5E1)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove_rounded,
                                        size: 18, color: Color(0xFF064E3B)),
                                    constraints: const BoxConstraints(
                                        minWidth: 32, minHeight: 34),
                                    padding: EdgeInsets.zero,
                                    onPressed: seatsInterested > 1
                                        ? () => setModalState(
                                            () => seatsInterested--)
                                        : null,
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Text(
                                      '$seatsInterested',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w900,
                                        color: Color(0xFF064E3B),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.add_rounded,
                                        size: 18, color: Color(0xFF064E3B)),
                                    constraints: const BoxConstraints(
                                        minWidth: 32, minHeight: 34),
                                    padding: EdgeInsets.zero,
                                    onPressed: (maxSeats <= 0 ||
                                        seatsInterested < maxSeats)
                                        ? () => setModalState(
                                            () => seatsInterested++)
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'General Enquiry / Interest Topic *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF064E3B),
                      ),
                    ),
                    const SizedBox(height: 5),
                    DropdownButtonFormField<String>(
                      value: selectedTopic,
                      isExpanded: true,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                              color: Color(0xFF064E3B), width: 1.8),
                        ),
                      ),
                      items: presetOptions.map((topic) {
                        return DropdownMenuItem<String>(
                          value: topic,
                          child: Text(
                            topic,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF173B2B),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setModalState(() => selectedTopic = val);
                        }
                      },
                    ),

                    const SizedBox(height: 10),

                    TextField(
                      controller: customNotesController,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 12.5),
                      decoration: InputDecoration(
                        hintText:
                        'Optional note (e.g. room sharing preference, elderly support, dates)...',
                        hintStyle: const TextStyle(fontSize: 11.5),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          const BorderSide(color: Color(0xFFCBD5E1)),
                        ),
                      ),
                    ),

                    if (inlineError != null) ...[
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Text(
                          inlineError!,
                          style: const TextStyle(
                            color: Color(0xFFB91C1C),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    _SlideToConfirmBookingBar(
                      labelText: isPreferenceUpdate
                          ? 'Swipe to Update Enquiry'
                          : 'Swipe to Submit Enquiry',
                      onConfirmed: () async {
                        final pCity = cityCtrl.text.trim();
                        final extraNote = customNotesController.text.trim();
                        final combinedMessage = extraNote.isNotEmpty
                            ? '$selectedTopic — $extraNote'
                            : selectedTopic;

                        final ok = await ApiService.createEnquiry(
                          packageId: pkgId,
                          agencyId: agentId,
                          pilgrimName: verifiedName,
                          mobile: verifiedMobile10,
                          email: activeProfile['email']?.toString(),
                          city: pCity,
                          pilgrimsCount: seatsInterested,
                          message: combinedMessage,
                        );

                        if (!ok) {
                          if (!(await ApiService.isLoggedIn(role: 'pilgrim'))) {
                            if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                            if (parentContext.mounted) {
                              await MainNavigationScreen.showQuickOtpDialog(
                                parentContext,
                                isAgentLogin: false,
                              );
                            }
                            return false;
                          }

                          await _loadFullDetail();
                          setModalState(() {
                            inlineError = ApiService.lastError.isNotEmpty
                                ? ApiService.lastError
                                : 'Could not send enquiry. Check server connection.';
                          });
                          return false;
                        }

                        await _loadFullDetail();
                        if (sheetCtx.mounted) {
                          Navigator.pop(sheetCtx);
                        }
                        if (parentContext.mounted) {
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFF064E3B),
                              duration: const Duration(seconds: 4),
                              content: Text(
                                isPreferenceUpdate
                                    ? 'Preferences updated on ${_activeJourney?['ticket_code'] ?? 'your enquiry'}!'
                                    : 'Enquiry sent to $agencyName! Track live status in My Journeys.',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                            ),
                          );
                        }
                        return true;
                      },
                    ),

                    const SizedBox(height: 10),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _SlideToConfirmBookingBar extends StatefulWidget {
  final String labelText;
  final Future<bool> Function() onConfirmed;

  const _SlideToConfirmBookingBar({
    this.labelText = 'Slide to Confirm',
    required this.onConfirmed,
  });

  @override
  State<_SlideToConfirmBookingBar> createState() =>
      __SlideToConfirmBookingBarState();
}

class __SlideToConfirmBookingBarState extends State<_SlideToConfirmBookingBar> {
  double _dragPosition = 0.0;
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final sliderWidth = constraints.maxWidth * 0.94;
        const handleSize = 46.0;
        const marginPadding = 5.0;
        final maxDrag = sliderWidth - handleSize - (marginPadding * 2);
        final progress =
        maxDrag > 0 ? (_dragPosition / maxDrag).clamp(0.0, 1.0) : 0.0;

        return Center(
          child: Container(
            width: sliderWidth,
            height: 56,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: <Color>[Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                if (_dragPosition > 0)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 50),
                    width: _dragPosition + handleSize + (marginPadding * 2),
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[
                          const Color(0xFFD4AF37).withValues(alpha: 0.35),
                          const Color(0xFFFFF0A5).withValues(alpha: 0.55),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(32),
                    ),
                  ),
                Center(
                  child: Opacity(
                    opacity: _isSubmitting
                        ? 0.9
                        : (1.0 - (progress * 1.4)).clamp(0.0, 1.0),
                    child: _ShimmerSlideText(
                      labelText: _isSubmitting
                          ? 'Submitting Enquiry...'
                          : widget.labelText,
                    ),
                  ),
                ),
                Positioned(
                  left: marginPadding + _dragPosition,
                  child: GestureDetector(
                    onHorizontalDragUpdate: _isSubmitting
                        ? null
                        : (details) {
                      setState(() {
                        _dragPosition = (_dragPosition + details.delta.dx)
                            .clamp(0.0, maxDrag);
                      });
                    },
                    onHorizontalDragEnd: _isSubmitting
                        ? null
                        : (details) async {
                      if (_dragPosition >= maxDrag * 0.78) {
                        setState(() {
                          _dragPosition = maxDrag;
                          _isSubmitting = true;
                        });
                        final ok = await widget.onConfirmed();
                        if (!ok && mounted) {
                          setState(() {
                            _isSubmitting = false;
                            _dragPosition = 0.0;
                          });
                        }
                      } else {
                        setState(() {
                          _dragPosition = 0.0;
                        });
                      }
                    },
                    child: Transform.scale(
                      scale: 1.0 + (progress * 0.08),
                      child: Container(
                        width: handleSize,
                        height: handleSize,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: <Color>[
                              Color(0xFFFFF0A5),
                              Color(0xFFEAA72A),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: _isSubmitting
                            ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: CircularProgressIndicator(
                            strokeWidth: 2.3,
                            color: Color(0xFF064E3B),
                          ),
                        )
                            : Transform.rotate(
                          angle: progress * 0.4,
                          child: Icon(
                            progress >= 0.78
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            color: const Color(0xFF064E3B),
                            size: 24,
                          ),
                        ),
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
}

class _ShimmerSlideText extends StatefulWidget {
  final String labelText;

  const _ShimmerSlideText({this.labelText = 'Slide to Confirm'});

  @override
  State<_ShimmerSlideText> createState() => _ShimmerSlideTextState();
}

class _ShimmerSlideTextState extends State<_ShimmerSlideText>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        final progress = _shimmerController.value;

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const <Color>[
                Color(0xFFB48310),
                Color(0xFFFDE68A),
                Colors.white,
                Color(0xFFFDE68A),
                Color(0xFFB48310),
              ],
              stops: const <double>[0.0, 0.35, 0.5, 0.65, 1.0],
              begin: Alignment(-2.0 + (progress * 4.0), 0.0),
              end: Alignment(-1.0 + (progress * 4.0), 0.0),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.labelText,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.3,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.double_arrow_rounded,
            size: 16,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}