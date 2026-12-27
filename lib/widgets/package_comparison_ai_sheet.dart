import 'package:flutter/material.dart';
import '../pilgrim/screens/package_detail_screen.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'agency_banner_card.dart';

typedef JsonMap = Map<String, dynamic>;

class PackageComparisonAiSheet extends StatefulWidget {
  final List<JsonMap> packagesList;
  final List<JsonMap> initialSelectedPackages;
  final String categoryFilterName;

  const PackageComparisonAiSheet({
    super.key,
    this.packagesList = const [],
    this.initialSelectedPackages = const [],
    this.categoryFilterName = 'Umrah',
  });

  static void show(
      BuildContext context, {
        required List<JsonMap> packagesList,
        List<JsonMap>? initialSelectedPackages,
      }) {
    final selectedPkg = (initialSelectedPackages != null &&
        initialSelectedPackages.isNotEmpty)
        ? initialSelectedPackages.first
        : (packagesList.isNotEmpty ? packagesList.first : <String, dynamic>{});

    showForCategory(
      context,
      selectedPackage: selectedPkg,
      allPackages: packagesList,
    );
  }

  static void showForCategory(
      BuildContext context, {
        required JsonMap selectedPackage,
        required List<JsonMap> allPackages,
      }) {
    final category = _resolveCategory(selectedPackage);
    final match = _pickBestLiveMatch(selectedPackage, allPackages);
    final List<JsonMap> comparisonPair = [
      selectedPackage,
      if (match != null) match,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PackageComparisonAiSheet(
        packagesList: allPackages,
        initialSelectedPackages: comparisonPair,
        categoryFilterName: category.isNotEmpty ? category : 'Umrah',
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LIVE ELIGIBILITY & VALUE-SCORING HELPERS
  // ---------------------------------------------------------------------------

  static int? _extractPkgId(JsonMap p) {
    final raw = p['package_id'] ?? p['id'];
    if (raw == null) return null;
    final id = int.tryParse(raw.toString());
    return (id != null && id > 0) ? id : null;
  }

  static String _resolveTitle(JsonMap p) =>
      (p['pkg_name'] ?? p['title'] ?? p['package_name'] ?? 'Umrah Package')
          .toString()
          .trim();

  static String _resolveCategory(JsonMap p) =>
      (p['pkg_cat'] ?? p['category'] ?? '').toString().trim();

  static String _resolveCity(JsonMap p) =>
      (p['dept_city'] ?? p['departure_city'] ?? p['departureCity'] ?? '')
          .toString()
          .trim();

  static String _resolveAgencyName(JsonMap p) =>
      (p['agency_name'] ??
          p['agencyName'] ??
          (p['agency'] is Map ? p['agency']['agency_name'] : null) ??
          'Verified Partner')
          .toString()
          .trim();

  static String _resolveAgencyCity(JsonMap p) =>
      (p['agency_city'] ??
          (p['agency'] is Map ? p['agency']['city'] : null) ??
          _resolveCity(p))
          .toString()
          .trim();

  static String? _resolveAgencyLogo(JsonMap p) {
    final raw = p['agency_logo_url'] ??
        p['agency_logo'] ??
        p['logo_url'] ??
        p['logo'] ??
        (p['agency'] is Map
            ? (p['agency']['agency_logo_url'] ??
            p['agency']['agency_logo'] ??
            p['agency']['logo_url'] ??
            p['agency']['logo'])
            : null);
    final clean = (raw ?? '').toString().trim();
    if (clean.isEmpty || clean.startsWith('VERIFIED_PURGED')) return null;
    return clean;
  }

  static double _parsePrice(JsonMap p) {
    final raw = p['package_price'] ?? p['price'];
    if (raw == null) return 0;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
  }

  static int _parseDuration(JsonMap p) {
    final raw = p['trip_duration'] ?? p['duration_days'] ?? p['duration'];
    return int.tryParse(
        (raw ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
  }

  static int _parseSeats(JsonMap p) {
    final raw =
        p['available_seats'] ?? p['availableSeats'] ?? p['availableSeatsCount'];
    return int.tryParse(
        (raw ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
  }

  static int _parseDistanceMeters(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 999999;
    final lower = raw.toLowerCase();
    final match = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(lower);
    if (match == null) return 999999;
    final val = double.tryParse(match.group(1)!) ?? 999999;
    if (lower.contains('km')) return (val * 1000).round();
    return val.round();
  }

  static bool _isSamePackage(JsonMap a, JsonMap b) {
    final idA = _extractPkgId(a);
    final idB = _extractPkgId(b);
    if (idA != null && idB != null) return idA == idB;
    return _resolveTitle(a).toLowerCase() == _resolveTitle(b).toLowerCase();
  }

  /// Ensures candidate is a real database row with a valid agency and duration.
  static bool _isRealDbPackage(JsonMap p) {
    final id = _extractPkgId(p);
    if (id == null || id <= 0) return false;

    final agency = (p['agency_name'] ??
        p['agencyName'] ??
        (p['agency'] is Map ? p['agency']['agency_name'] : null) ??
        '')
        .toString()
        .trim();
    if (agency.isEmpty || agency.toLowerCase() == 'verified partner') {
      return false;
    }

    if (_parseDuration(p) <= 0) return false;
    if (_parsePrice(p) <= 0) return false;

    return true;
  }

  static bool _isLiveEligible(JsonMap p) {
    if (!_isRealDbPackage(p)) return false;

    final status = (p['package_status'] ?? p['status'] ?? 'Published')
        .toString()
        .trim()
        .toLowerCase();
    if (status == 'draft' ||
        status == 'unpublished' ||
        status == 'expired' ||
        status == 'soldout') {
      return false;
    }

    if (p.containsKey('available_seats') ||
        p.containsKey('availableSeats') ||
        p.containsKey('availableSeatsCount')) {
      if (_parseSeats(p) <= 0) return false;
    }

    final rawDep =
    (p['dept_date'] ?? p['departure_date'] ?? p['departureDate'] ?? '')
        .toString()
        .trim();
    if (rawDep.isNotEmpty && rawDep.toLowerCase() != 'null') {
      final parsed = DateTime.tryParse(
          rawDep.length >= 10 ? rawDep.substring(0, 10) : rawDep);
      if (parsed != null) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final depDay = DateTime(parsed.year, parsed.month, parsed.day);
        if (depDay.isBefore(today)) return false;
      }
    }
    return true;
  }

  static double _scoreCandidate(JsonMap selected, JsonMap candidate) {
    double score = 0;
    final selType =
    (selected['pilgrimage_type'] ?? selected['destination_type'] ?? '')
        .toString()
        .toLowerCase();
    final candType =
    (candidate['pilgrimage_type'] ?? candidate['destination_type'] ?? '')
        .toString()
        .toLowerCase();
    if (selType.isNotEmpty && selType == candType) score += 100;

    final selCat = _resolveCategory(selected).toLowerCase();
    final candCat = _resolveCategory(candidate).toLowerCase();
    if (selCat.isNotEmpty && selCat == candCat) score += 50;

    final selCity = _resolveCity(selected).toLowerCase();
    final candCity = _resolveCity(candidate).toLowerCase();
    if (selCity.isNotEmpty && selCity == candCity) score += 40;

    final selPrice = _parsePrice(selected);
    final candPrice = _parsePrice(candidate);
    if (selPrice > 0 && candPrice > 0) {
      final diffRatio = ((candPrice - selPrice).abs() / selPrice).clamp(0.0, 1.0);
      score += (1.0 - diffRatio) * 25;
      if (candPrice < selPrice) score += 5;
    }

    final makMeters = _parseDistanceMeters(
        (candidate['makkah_distance'] ?? candidate['makkahDistance'])
            ?.toString());
    if (makMeters < 999999) {
      score += (1.0 - (makMeters.clamp(0, 2000) / 2000)) * 12;
    }

    final rating = double.tryParse('${candidate['trust_rating'] ?? 4.5}') ?? 4.5;
    score += rating;
    return score;
  }

  static JsonMap? _pickBestLiveMatch(
      JsonMap selected,
      List<JsonMap> allPackages,
      ) {
    final eligible = allPackages
        .where((p) => !_isSamePackage(selected, p) && _isLiveEligible(p))
        .toList();
    if (eligible.isEmpty) return null;

    eligible.sort(
          (a, b) =>
          _scoreCandidate(selected, b).compareTo(_scoreCandidate(selected, a)),
    );
    return eligible.first;
  }

  @override
  State<PackageComparisonAiSheet> createState() =>
      _PackageComparisonAiSheetState();
}

class _PackageComparisonAiSheetState extends State<PackageComparisonAiSheet> {
  late List<JsonMap> _liveCatalog;
  JsonMap? _selectedPkg;
  JsonMap? _matchedPkg;
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    _liveCatalog = List<JsonMap>.from(widget.packagesList);
    if (widget.initialSelectedPackages.isNotEmpty) {
      _selectedPkg = widget.initialSelectedPackages.first;
    }
    if (widget.initialSelectedPackages.length > 1) {
      final candidate = widget.initialSelectedPackages[1];
      if (PackageComparisonAiSheet._isLiveEligible(candidate)) {
        _matchedPkg = candidate;
      }
    }
    // Always re-fetch live marketplace data so fake/stale packages are never shown.
    if (_selectedPkg != null) {
      _refreshLiveMatchIfNeeded();
    }
  }

  Future<void> _refreshLiveMatchIfNeeded() async {
    final sel = _selectedPkg;
    if (sel == null) return;

    setState(() => _isRefreshing = true);
    final rawLive = await ApiService.fetchPackages(forcePublicMarketplace: true);
    final liveList = rawLive
        .whereType()
        .map((e) => JsonMap.from(e))
        .toList();

    if (!mounted) return;
    final match = PackageComparisonAiSheet._pickBestLiveMatch(sel, liveList);
    setState(() {
      if (liveList.isNotEmpty) _liveCatalog = liveList;
      _matchedPkg = match;
      _isRefreshing = false;
    });
  }

  String _formatINR(double amount) {
    if (amount <= 0) return 'On Request';
    final digits = amount.round().toString();
    if (digits.length <= 3) return '₹$digits';
    final lastThree = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);
    String out = '';
    while (rest.length > 2) {
      out = ',${rest.substring(rest.length - 2)}$out';
      rest = rest.substring(0, rest.length - 2);
    }
    return '₹$rest$out,$lastThree';
  }

  String _formatDeparture(JsonMap p) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final raw =
    (p['dept_date'] ?? p['departure_date'] ?? p['departureDate'] ?? '')
        .toString()
        .trim();
    if (raw.isEmpty || raw.toLowerCase() == 'null') return 'Upcoming Batch';
    final parsed =
    DateTime.tryParse(raw.length >= 10 ? raw.substring(0, 10) : raw);
    if (parsed == null) return raw;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final depDay = DateTime(parsed.year, parsed.month, parsed.day);
    final diff = depDay.difference(today).inDays;
    final dateStr =
        '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}';
    if (diff == 0) return '$dateStr\nDeparts Today';
    if (diff == 1) return '$dateStr\nTomorrow';
    if (diff > 1) return '$dateStr\nIn $diff days';
    return dateStr;
  }

  String _hotelStayText(JsonMap p, String cityKey, String dist) {
    final nights = (p['${cityKey}_nights'] ?? p['${cityKey}Nights'] ?? '')
        .toString()
        .trim();
    final hotel =
    (p['${cityKey}_hotel'] ?? p['${cityKey}Hotel'] ?? '').toString().trim();
    final nightsLabel = nights.isNotEmpty
        ? (RegExp(r'^\d+$').hasMatch(nights) ? '$nights Nights' : nights)
        : '';
    final parts = [
      if (nightsLabel.isNotEmpty) nightsLabel,
      if (hotel.isNotEmpty) hotel,
      if (dist.isNotEmpty && dist != '—') dist,
    ];
    return parts.isNotEmpty ? parts.join('\n') : '—';
  }

  void _openPackageDetail(JsonMap pkg) {
    Navigator.pop(context);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PackageDetailScreen(
          packageItem: pkg,
          allPackagesList: _liveCatalog,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.90;
    final p1 = _selectedPkg;
    final p2 = _matchedPkg;

    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: Color(0xFFF6F8F7),
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          _buildDragHandle(),
          _buildHeader(context),
          const Divider(height: 1, color: AppColors.borderLight),
          Expanded(child: _buildBody(p1, p2)),
          if (!_isRefreshing && p1 != null && p2 != null)
            _buildStickyBottomActions(p1, p2),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      width: 44,
      height: 4.5,
      margin: const EdgeInsets.only(top: 10, bottom: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFCBD5E1),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final city = _selectedPkg != null
        ? PackageComparisonAiSheet._resolveCity(_selectedPkg!)
        : '';
    final subtitle = city.isNotEmpty
        ? '${widget.categoryFilterName} • Live Marketplace • $city'
        : '${widget.categoryFilterName} • Live Marketplace';

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 12, 12),
      decoration: const BoxDecoration(
        color: Color(0xFFF6F8F7),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/bot.png',
              width: 24,
              height: 24,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.royalGold,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Text(
                      'AI Package Comparison',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.royalGold,
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderLight),
              ),
              child: const Icon(
                Icons.close_rounded,
                color: AppColors.textSecondary,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(JsonMap? p1, JsonMap? p2) {
    if (_isRefreshing) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: AppColors.primary),
            SizedBox(height: 14),
            Text(
              'Analyzing live packages...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    if (p1 == null || p2 == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: AppColors.islamicMist,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.inventory_2_outlined,
                  color: AppColors.primary,
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'No Other Live Packages Available',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'There are currently no other verified live packages with available seats to compare right now. Please check back soon.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    final price1 = PackageComparisonAiSheet._parsePrice(p1);
    final price2 = PackageComparisonAiSheet._parsePrice(p2);
    final dur1 = PackageComparisonAiSheet._parseDuration(p1);
    final dur2 = PackageComparisonAiSheet._parseDuration(p2);
    final seats1 = PackageComparisonAiSheet._parseSeats(p1);
    final seats2 = PackageComparisonAiSheet._parseSeats(p2);

    final perDayVal1 = (price1 > 0 && dur1 > 0) ? (price1 / dur1) : 0.0;
    final perDayVal2 = (price2 > 0 && dur2 > 0) ? (price2 / dur2) : 0.0;

    final makDist1 =
    (p1['makkah_distance'] ?? p1['makkahDistance'] ?? '—').toString();
    final makDist2 =
    (p2['makkah_distance'] ?? p2['makkahDistance'] ?? '—').toString();
    final madDist1 =
    (p1['madinah_distance'] ?? p1['madinahDistance'] ?? '—').toString();
    final madDist2 =
    (p2['madinah_distance'] ?? p2['madinahDistance'] ?? '—').toString();

    final makMeters1 = PackageComparisonAiSheet._parseDistanceMeters(makDist1);
    final makMeters2 = PackageComparisonAiSheet._parseDistanceMeters(makDist2);
    final madMeters1 = PackageComparisonAiSheet._parseDistanceMeters(madDist1);
    final madMeters2 = PackageComparisonAiSheet._parseDistanceMeters(madDist2);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAiVerdictCard(
            price1: price1,
            price2: price2,
            makMeters1: makMeters1,
            makMeters2: makMeters2,
            dur1: dur1,
            dur2: dur2,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _buildPackageHeaderCard(
                  pkg: p1,
                  badgeLabel: 'YOUR PICK',
                  badgeBg: AppColors.primary,
                  badgeText: AppColors.royalGold,
                  borderColor: AppColors.primary,
                  isWinnerPrice: price1 > 0 && price2 > 0 && price1 < price2,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildPackageHeaderCard(
                  pkg: p2,
                  badgeLabel: 'LIVE MATCH',
                  badgeBg: AppColors.royalGold,
                  badgeText: AppColors.primary,
                  borderColor: AppColors.royalGold,
                  isWinnerPrice: price1 > 0 && price2 > 0 && price2 < price1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildSectionHeader(
            icon: Icons.payments_rounded,
            title: 'Pricing & Value',
            subtitle: 'Side-by-side cost breakdown',
          ),
          _buildMatrixRow(
            label: 'Total Price (Per Person)',
            v1: _formatINR(price1),
            v2: _formatINR(price2),
            leftWins: price1 > 0 && price2 > 0 && price1 < price2,
            rightWins: price1 > 0 && price2 > 0 && price2 < price1,
            winTag: 'Lower',
          ),
          _buildMatrixRow(
            label: 'Approx. Cost Per Day',
            v1: perDayVal1 > 0 ? '${_formatINR(perDayVal1)}/day' : '—',
            v2: perDayVal2 > 0 ? '${_formatINR(perDayVal2)}/day' : '—',
            leftWins: perDayVal1 > 0 && perDayVal2 > 0 && perDayVal1 < perDayVal2,
            rightWins:
            perDayVal1 > 0 && perDayVal2 > 0 && perDayVal2 < perDayVal1,
            winTag: 'Better Value',
          ),
          _buildMatrixRow(
            label: 'Available Seats Left',
            v1: '$seats1 Seats',
            v2: '$seats2 Seats',
            leftWins: seats1 > seats2,
            rightWins: seats2 > seats1,
            winTag: 'More Open',
          ),
          const SizedBox(height: 14),
          _buildSectionHeader(
            icon: Icons.flight_takeoff_rounded,
            title: 'Schedule & Route',
            subtitle: 'Departure dates & trip length',
          ),
          _buildMatrixRow(
            label: 'Departure Date',
            v1: _formatDeparture(p1),
            v2: _formatDeparture(p2),
          ),
          _buildMatrixRow(
            label: 'Departure City',
            v1: PackageComparisonAiSheet._resolveCity(p1).isNotEmpty
                ? PackageComparisonAiSheet._resolveCity(p1)
                : '—',
            v2: PackageComparisonAiSheet._resolveCity(p2).isNotEmpty
                ? PackageComparisonAiSheet._resolveCity(p2)
                : '—',
          ),
          _buildMatrixRow(
            label: 'Category',
            v1: PackageComparisonAiSheet._resolveCategory(p1).isNotEmpty
                ? PackageComparisonAiSheet._resolveCategory(p1)
                : '—',
            v2: PackageComparisonAiSheet._resolveCategory(p2).isNotEmpty
                ? PackageComparisonAiSheet._resolveCategory(p2)
                : '—',
          ),
          _buildMatrixRow(
            label: 'Total Duration',
            v1: dur1 > 0 ? '$dur1 Days' : '—',
            v2: dur2 > 0 ? '$dur2 Days' : '—',
            leftWins: dur1 > dur2,
            rightWins: dur2 > dur1,
            winTag: 'Longer Stay',
          ),
          const SizedBox(height: 14),
          _buildSectionHeader(
            icon: Icons.mosque_rounded,
            title: 'Sacred Stay Proximity',
            subtitle: 'Distance to Haram & Masjid an-Nabawi',
          ),
          _buildMatrixRow(
            label: 'Makkah Hotel & Distance',
            v1: _hotelStayText(p1, 'makkah', makDist1),
            v2: _hotelStayText(p2, 'makkah', makDist2),
            leftWins: makMeters1 < makMeters2,
            rightWins: makMeters2 < makMeters1,
            winTag: 'Closer',
          ),
          _buildMatrixRow(
            label: 'Madinah Hotel & Distance',
            v1: _hotelStayText(p1, 'madinah', madDist1),
            v2: _hotelStayText(p2, 'madinah', madDist2),
            leftWins: madMeters1 < madMeters2,
            rightWins: madMeters2 < madMeters1,
            winTag: 'Closer',
          ),
          const SizedBox(height: 14),
          _buildSectionHeader(
            icon: Icons.verified_outlined,
            title: 'Inclusions & Comfort',
            subtitle: 'Ground transfers & dining',
          ),
          _buildMatrixRow(
            label: 'Transport',
            v1: (p1['transport_type'] ?? p1['transport'] ?? '—')
                .toString()
                .replaceAll('\n', ' '),
            v2: (p2['transport_type'] ?? p2['transport'] ?? '—')
                .toString()
                .replaceAll('\n', ' '),
          ),
          _buildMatrixRow(
            label: 'Meals Plan',
            v1: (p1['meals_plan'] ?? p1['meals'] ?? '—')
                .toString()
                .replaceAll('\n', ' '),
            v2: (p2['meals_plan'] ?? p2['meals'] ?? '—')
                .toString()
                .replaceAll('\n', ' '),
          ),
        ],
      ),
    );
  }

  Widget _buildAiVerdictCard({
    required double price1,
    required double price2,
    required int makMeters1,
    required int makMeters2,
    required int dur1,
    required int dur2,
  }) {
    final List<String> chips = [];
    if (price1 > 0 && price2 > 0) {
      final diff = (price1 - price2).abs();
      if (diff >= 1) {
        chips.add(price2 < price1
            ? 'Live Match saves ${_formatINR(diff)}'
            : 'Your Pick saves ${_formatINR(diff)}');
      } else {
        chips.add('Same Price');
      }
    }
    if (makMeters1 < 999999 && makMeters2 < 999999 && makMeters1 != makMeters2) {
      chips.add(makMeters2 < makMeters1
          ? 'Live Match closer in Makkah'
          : 'Your Pick closer in Makkah');
    }
    if (dur1 > 0 && dur2 > 0 && dur1 != dur2) {
      chips.add(dur2 > dur1
          ? 'Live Match +${dur2 - dur1}d longer'
          : 'Your Pick +${dur1 - dur2}d longer');
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF047857)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.insights_rounded,
                  color: AppColors.royalGold, size: 17),
              SizedBox(width: 6),
              Text(
                'AI QUICK VERDICT',
                style: TextStyle(
                  color: AppColors.royalGold,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.7,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            chips.isNotEmpty
                ? 'Here are the standout differences between these two live packages:'
                : 'Both packages offer closely matched value and itinerary details.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              height: 1.35,
            ),
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: chips
                  .map(
                    (text) => Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.24),
                    ),
                  ),
                  child: Text(
                    text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPackageHeaderCard({
    required JsonMap pkg,
    required String badgeLabel,
    required Color badgeBg,
    required Color badgeText,
    required Color borderColor,
    required bool isWinnerPrice,
  }) {
    final price = PackageComparisonAiSheet._parsePrice(pkg);
    final city = PackageComparisonAiSheet._resolveCity(pkg);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.7),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: borderColor.withValues(alpha: 0.10),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 112,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AgencyBannerCard(
                  agencyName: PackageComparisonAiSheet._resolveAgencyName(pkg),
                  agencyCity: PackageComparisonAiSheet._resolveAgencyCity(pkg),
                  agencyLogoUrl:
                  PackageComparisonAiSheet._resolveAgencyLogo(pkg),
                  compact: true,
                  borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                Positioned(
                  top: 7,
                  left: 7,
                  child: Container(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        color: badgeText,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PackageComparisonAiSheet._resolveTitle(pkg),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _formatINR(price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isWinnerPrice) ...[
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.verified_rounded,
                        color: Color(0xFF16A34A),
                        size: 14,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  city.isNotEmpty ? '📍 $city' : 'Verified Hub',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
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
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 2, bottom: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F2EC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.primary, size: 15),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMatrixRow({
    required String label,
    required String v1,
    required String v2,
    bool leftWins = false,
    bool rightWins = false,
    String winTag = 'Best',
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _buildValueCell(
                  text: v1,
                  isWinner: leftWins,
                  winTag: winTag,
                  isLeft: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildValueCell(
                  text: v2,
                  isWinner: rightWins,
                  winTag: winTag,
                  isLeft: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildValueCell({
    required String text,
    required bool isWinner,
    required String winTag,
    required bool isLeft,
  }) {
    final bgColor = isWinner
        ? const Color(0xFFECFDF5)
        : (isLeft ? const Color(0xFFF8FAFC) : const Color(0xFFFFFBEB));
    final borderColor = isWinner
        ? const Color(0xFF10B981)
        : (isLeft ? const Color(0xFFE2E8F0) : const Color(0xFFFDE68A));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor, width: isWinner ? 1.3 : 1.0),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: isWinner ? FontWeight.w800 : FontWeight.w700,
              color: isWinner ? const Color(0xFF065F46) : AppColors.textPrimary,
              height: 1.28,
            ),
          ),
          if (isWinner) ...[
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF059669),
                  size: 11,
                ),
                const SizedBox(width: 3),
                Text(
                  winTag,
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF059669),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStickyBottomActions(JsonMap p1, JsonMap p2) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () => _openPackageDetail(p1),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'View Your Pick',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: () => _openPackageDetail(p2),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.royalGold,
                    foregroundColor: AppColors.primary,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'View Live Match',
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}