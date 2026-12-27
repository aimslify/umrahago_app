import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/umrah_app_bar.dart';

typedef JsonMap = Map<String, dynamic>;

class AgentAnalyticsScreen extends StatefulWidget {
  const AgentAnalyticsScreen({super.key});

  @override
  State<AgentAnalyticsScreen> createState() => _AgentAnalyticsScreenState();
}

class _AgentAnalyticsScreenState extends State<AgentAnalyticsScreen> {
  int _selectedDays = 30; // 1=Today, 7=7 Days, 30=30 Days, 0=All Time
  bool _isLoading = true;
  bool _hasError = false;

  JsonMap _funnel = {};
  JsonMap _inventory = {};
  int? _avgResponseMins;
  List<JsonMap> _topDemandCities = [];
  List<JsonMap> _ownPackages = [];

  static const List<JsonMap> _timeWindows = [
    {'label': 'Today', 'days': 1},
    {'label': '7 Days', 'days': 7},
    {'label': '30 Days', 'days': 30},
    {'label': 'All Time', 'days': 0},
  ];

  @override
  void initState() {
    super.initState();
    ApiService.agentCrmVersion.addListener(_onCrmChanged);
    _loadLiveAnalytics();
  }

  @override
  void dispose() {
    ApiService.agentCrmVersion.removeListener(_onCrmChanged);
    super.dispose();
  }

  void _onCrmChanged() {
    if (mounted) _loadLiveAnalytics();
  }

  Future<void> _loadLiveAnalytics() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    final results = await Future.wait([
      ApiService.fetchAgentProfile(),
      ApiService.fetchAgentAnalytics(days: _selectedDays),
      ApiService.fetchAgentOwnPackages(),
      ApiService.fetchAgentDashboardData(),
    ]);

    if (!mounted) return;

    final profile = results[0] as JsonMap?;
    final analyticsRes = results[1] as JsonMap?;
    final rawPkgs = results[2] as List<JsonMap>;
    final dashData = results[3] as JsonMap?;

    final int currentAgentId =
        int.tryParse('${profile?['agent_id'] ?? 0}') ?? 0;

    // Strict ownership filter: keep ONLY packages created by this logged-in agent
    final List<JsonMap> strictlyOwned = [];
    int totalSeatsSold = 0;
    int totalSeatsCapacity = 0;

    for (final p in rawPkgs) {
      final ownerId =
          int.tryParse('${p['agent_id'] ?? p['agency_id'] ?? 0}') ?? 0;
      if (currentAgentId <= 0 || ownerId == currentAgentId) {
        strictlyOwned.add(p);
        final booked = int.tryParse('${p['seats_booked'] ?? p['booked_seats'] ?? 0}') ?? 0;
        final avail = int.tryParse('${p['available_seats'] ?? p['seats_left'] ?? 0}') ?? 0;
        totalSeatsSold += booked;
        totalSeatsCapacity += (booked + avail);
      }
    }

    final List<JsonMap> cities = [];
    if (analyticsRes != null && analyticsRes['top_demand_cities'] is List) {
      for (final c in (analyticsRes['top_demand_cities'] as List)) {
        if (c is Map) cities.add(JsonMap.from(c));
      }
    }

    final JsonMap liveFunnel = analyticsRes?['funnel'] is Map
        ? JsonMap.from(analyticsRes!['funnel'] as Map)
        : <String, dynamic>{};

    final statsMap = (dashData?['stats'] as Map?) ?? const <String, dynamic>{};

    final int dashEnquiries = int.tryParse(
            '${dashData?['active_enquiries'] ?? statsMap['active_enquiries'] ?? statsMap['total_enquiries'] ?? 0}') ??
        0;
    final int dashLeads = int.tryParse(
            '${dashData?['total_leads'] ?? statsMap['total_leads'] ?? 0}') ??
        0;
    final int dashBookings = int.tryParse(
            '${dashData?['total_bookings'] ?? statsMap['total_bookings'] ?? 0}') ??
        0;

    // Ensure live counts from dashboard database override 0s if present
    if ((liveFunnel['enquiries'] == null || liveFunnel['enquiries'] == 0) && dashEnquiries > 0) {
      liveFunnel['enquiries'] = dashEnquiries;
    }
    if ((liveFunnel['leads'] == null || liveFunnel['leads'] == 0) && dashLeads > 0) {
      liveFunnel['leads'] = dashLeads;
    }
    if ((liveFunnel['online_bookings'] == null || liveFunnel['online_bookings'] == 0) && dashBookings > 0) {
      liveFunnel['online_bookings'] = dashBookings;
    }
    if (liveFunnel['seats_sold'] == null || liveFunnel['seats_sold'] == 0) {
      liveFunnel['seats_sold'] = totalSeatsSold;
    }

    final double computedOccupancy = totalSeatsCapacity > 0
        ? ((totalSeatsSold / totalSeatsCapacity) * 100).clamp(0.0, 100.0)
        : (double.tryParse('${analyticsRes?['inventory']?['occupancy_pct'] ?? 0}') ?? 0.0);

    setState(() {
      _funnel = liveFunnel;
      _inventory = <String, dynamic>{
        'occupancy_pct': computedOccupancy,
        'total_capacity': totalSeatsCapacity,
        'seats_sold': totalSeatsSold,
      };
      _avgResponseMins =
          int.tryParse('${analyticsRes?['avg_first_response_minutes'] ?? ''}');
      _topDemandCities = cities;
      _ownPackages = strictlyOwned;
      _isLoading = false;
      _hasError = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final onlineBookings =
        int.tryParse('${_funnel['online_bookings'] ?? 0}') ?? 0;
    final referralBookings =
        int.tryParse('${_funnel['referral_bookings'] ?? 0}') ?? 0;
    final totalBookings = onlineBookings + referralBookings;
    final seatsSold = int.tryParse('${_funnel['seats_sold'] ?? 0}') ?? 0;
    final closeRate =
        double.tryParse('${_funnel['close_rate_pct'] ?? 0}') ?? 0.0;
    final occupancyPct =
        double.tryParse('${_inventory['occupancy_pct'] ?? 0}') ?? 0.0;

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          UmrahAppBar(
            currentLocation: 'Partner Analytics',
            onLocationTap: () {},
            onNotificationTap: _loadLiveAnalytics,
            notificationCount: 0,
            isAgentMode: true,
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadLiveAnalytics,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderAndTimePills(),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primary,
                            ),
                          ),
                        )
                      else if (_hasError)
                        _buildEmptyOrErrorCard(
                          icon: Icons.wifi_off_rounded,
                          title: 'Unable to Load Live Analytics',
                          subtitle:
                          'Pull down to retry connecting to the server. No fallback data is shown.',
                        )
                      else ...[
                          // 1. 4 Simple Live Metrics
                          _buildLiveMetricsGrid(
                            totalBookings: totalBookings,
                            onlineBookings: onlineBookings,
                            referralBookings: referralBookings,
                            seatsSold: seatsSold,
                            closeRate: closeRate,
                            occupancyPct: occupancyPct,
                          ),
                          const SizedBox(height: 18),

                          // 2. Simple Live Conversion Funnel
                          _buildConversionFunnelCard(),
                          const SizedBox(height: 20),

                          // 3. Top Pilgrim Enquiry Cities (only if real enquiries exist)
                          if (_topDemandCities.isNotEmpty) ...[
                            _buildTopDemandCitiesCard(),
                            const SizedBox(height: 20),
                          ],

                          // 4. Live Group Departures & Seat Fill (own packages only)
                          const Text(
                            'Live Group Departures & Seat Fill',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Real-time adult seat allocations across your packages',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_ownPackages.isEmpty)
                            _buildEmptyOrErrorCard(
                              icon: Icons.inventory_2_outlined,
                              title: 'No Packages Created Yet',
                              subtitle:
                              'Create your first Umrah package from the Dashboard to track live views, enquiries, and seat occupancy here.',
                            )
                          else
                            ..._ownPackages
                                .map((pkg) => _buildLiveOccupancyCard(pkg)),
                        ],
                      const SizedBox(height: 85),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyOrErrorCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Icon(icon, size: 34, color: AppColors.primary),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderAndTimePills() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFE3F5EC),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.softGreen),
          ),
          child: Row(
            children: [
              const HugeIcon(
                icon: HugeIcons.strokeRoundedAnalyticsUp,
                color: AppColors.primary,
                size: 22.0,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Live Conversion & Seat Insights',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _avgResponseMins != null
                          ? 'Avg First Enquiry Response: $_avgResponseMins mins'
                          : 'Real-time data from your enquiries, leads & bookings',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: _timeWindows.map((w) {
            final daysVal = w['days'] as int;
            final isSelected = _selectedDays == daysVal;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  onTap: () {
                    setState(() => _selectedDays = daysVal);
                    _loadLiveAnalytics();
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.softGreen,
                      ),
                    ),
                    child: Text(
                      w['label'] as String,
                      style: TextStyle(
                        color:
                        isSelected ? Colors.white : AppColors.textPrimary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLiveMetricsGrid({
    required int totalBookings,
    required int onlineBookings,
    required int referralBookings,
    required int seatsSold,
    required double closeRate,
    required double occupancyPct,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildMetricBox(
                title: 'Confirmed Bookings',
                value: '$totalBookings',
                subtext: '$onlineBookings Online • $referralBookings Ref',
                icon: HugeIcons.strokeRoundedTicket01,
                bgColor: const Color(0xFFEFF6FF),
                accentColor: const Color(0xFF2563EB),
                borderColor: const Color(0xFF93C5FD),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricBox(
                title: 'Pilgrim Seats Sold',
                value: '$seatsSold',
                subtext: '${occupancyPct.toStringAsFixed(0)}% Seat Fill',
                icon: HugeIcons.strokeRoundedUserGroup,
                bgColor: const Color(0xFFE3F5EC),
                accentColor: AppColors.primary,
                borderColor: AppColors.softGreen,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildMetricBox(
                title: 'Enquiry Close Rate',
                value: '${closeRate.toStringAsFixed(1)}%',
                subtext: '${_funnel['enquiries'] ?? 0} Enquiries',
                icon: HugeIcons.strokeRoundedAnalyticsUp,
                bgColor: const Color(0xFFFFF8EB),
                accentColor: const Color(0xFFD97706),
                borderColor: const Color(0xFFFDE68A),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildMetricBox(
                title: 'Wishlist Save Rate',
                value: '${_funnel['save_rate_pct'] ?? 0}%',
                subtext: '${_funnel['wishlists'] ?? 0} Saved',
                icon: HugeIcons.strokeRoundedFavourite,
                bgColor: const Color(0xFFF3E8FF),
                accentColor: const Color(0xFF7C3AED),
                borderColor: const Color(0xFFE9D5FF),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildConversionFunnelCard() {
    final views = int.tryParse('${_funnel['views'] ?? 0}') ?? 0;
    final wishlists = int.tryParse('${_funnel['wishlists'] ?? 0}') ?? 0;
    final enquiries = int.tryParse('${_funnel['enquiries'] ?? 0}') ?? 0;
    final leads = int.tryParse('${_funnel['leads'] ?? 0}') ?? 0;
    final bookings = (int.tryParse('${_funnel['online_bookings'] ?? 0}') ?? 0) +
        (int.tryParse('${_funnel['referral_bookings'] ?? 0}') ?? 0);
    final smartTip = (_funnel['smart_tip'] ?? '').toString().trim();

    final int maxStage = [views, wishlists, enquiries, leads, bookings]
        .fold<int>(0, (prev, el) => el > prev ? el : prev);
    final int denom = maxStage > 0 ? maxStage : 1;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pilgrim Conversion Funnel',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 15.5,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          _buildFunnelBar(
            '1. Package Views',
            views,
            maxStage > 0 ? (views / denom).clamp(0.0, 1.0) : 0.0,
            const Color(0xFF0284C7),
          ),
          const SizedBox(height: 10),
          _buildFunnelBar(
            '2. Wishlist Saves',
            wishlists,
            maxStage > 0 ? (wishlists / denom).clamp(0.0, 1.0) : 0.0,
            const Color(0xFF7C3AED),
          ),
          const SizedBox(height: 10),
          _buildFunnelBar(
            '3. Enquiries',
            enquiries,
            maxStage > 0 ? (enquiries / denom).clamp(0.0, 1.0) : 0.0,
            const Color(0xFFD97706),
          ),
          const SizedBox(height: 10),
          _buildFunnelBar(
            '4. Qualified Leads',
            leads,
            maxStage > 0 ? (leads / denom).clamp(0.0, 1.0) : 0.0,
            const Color(0xFF0D9488),
          ),
          const SizedBox(height: 10),
          _buildFunnelBar(
            '5. Confirmed Bookings',
            bookings,
            maxStage > 0 ? (bookings / denom).clamp(0.0, 1.0) : 0.0,
            const Color(0xFF16A34A),
          ),
          if (smartTip.isNotEmpty) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF8EB),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    color: Color(0xFFD97706),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      smartTip,
                      style: const TextStyle(
                        color: Color(0xFF92400E),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFunnelBar(String label, int count, double pct, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '$count',
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 7,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildTopDemandCitiesCard() {
    final maxCount = _topDemandCities.fold<int>(
      1,
          (prev, c) => (int.tryParse('${c['enquiry_count'] ?? 0}') ?? 0) > prev
          ? (int.tryParse('${c['enquiry_count']}') ?? 1)
          : prev,
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              HugeIcon(
                icon: HugeIcons.strokeRoundedGlobe,
                color: Color(0xFFD97706),
                size: 20.0,
              ),
              SizedBox(width: 8),
              Text(
                'Top Pilgrim Enquiry Cities',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._topDemandCities.map((c) {
            final city = (c['city'] ?? 'India').toString();
            final cnt = int.tryParse('${c['enquiry_count'] ?? 0}') ?? 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildFunnelBar(
                city,
                cnt,
                (cnt / maxCount).clamp(0.0, 1.0),
                const Color(0xFFD97706),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildMetricBox({
    required String title,
    required String value,
    required String subtext,
    required dynamic icon,
    required Color bgColor,
    required Color accentColor,
    required Color borderColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: HugeIcon(icon: icon, color: accentColor, size: 16.0),
              ),
              Flexible(
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    subtext,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accentColor,
                      fontSize: 8.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveOccupancyCard(JsonMap pkg) {
    final totalSeats = int.tryParse('${pkg['total_seats'] ?? 40}') ?? 40;
    final availSeats = int.tryParse('${pkg['available_seats'] ?? 0}') ?? 0;
    final bookedSeats = (totalSeats - availSeats).clamp(0, totalSeats);
    final double rate =
    totalSeats > 0 ? (bookedSeats / totalSeats).clamp(0.0, 1.0) : 0.0;
    final isFull = availSeats <= 0 || pkg['status'] == 'SoldOut';

    final title = (pkg['pkg_name'] ?? pkg['title'] ?? 'Umrah Package').toString();
    final city =
    (pkg['dept_city'] ?? pkg['departure_city'] ?? 'India').toString();
    final deptDate = (pkg['dept_date'] ?? '').toString();
    final status = (pkg['status'] ?? 'Published').toString();
    final views = pkg['views_count'] ?? pkg['total_views'] ?? 0;
    final enquiries = pkg['enquiry_count'] ?? pkg['total_enquiries'] ?? 0;

    return AnimatedTouchCard(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isFull ? const Color(0xFFF3F4F6) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isFull ? const Color(0xFFD1D5DB) : const Color(0xFFD1E7D5),
            width: 1.2,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: TextStyle(
                              color: isFull
                                  ? const Color(0xFF6B7280)
                                  : const Color(0xFF173B2B),
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isFull
                                ? const Color(0xFFE5E7EB)
                                : const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isFull
                                ? '100% SOLD OUT'
                                : '$bookedSeats/$totalSeats Seats ($status)',
                            style: TextStyle(
                              color: isFull
                                  ? const Color(0xFF4B5563)
                                  : const Color(0xFF15803D),
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'From $city • Departs $deptDate • $views Views • $enquiries Enq',
                      style: const TextStyle(
                        color: Color(0xFF64756A),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Seat Occupancy: ${(rate * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                        Text(
                          '$availSeats Seats Available',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFB45309),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: rate,
                        minHeight: 7,
                        backgroundColor: const Color(0xFFE8F2EC),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          isFull
                              ? const Color(0xFF9CA3AF)
                              : const Color(0xFF064E3B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isFull)
                Positioned(
                  top: 18,
                  right: 16,
                  child: Transform.rotate(
                    angle: -0.2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFDC2626),
                          width: 2.0,
                        ),
                      ),
                      child: const Text(
                        'SOLD OUT',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.8,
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
}