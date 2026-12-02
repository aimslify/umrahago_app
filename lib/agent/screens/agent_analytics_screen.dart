import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/umrah_app_bar.dart';
import '../widgets/ai_suggestions_card.dart';
import '../widgets/bookings_trend_chart.dart';

class AgentAnalyticsScreen extends StatefulWidget {
  const AgentAnalyticsScreen({super.key});

  @override
  State<AgentAnalyticsScreen> createState() => _AgentAnalyticsScreenState();
}

class _AgentAnalyticsScreenState extends State<AgentAnalyticsScreen> {
  String _selectedMonth = 'August';
  String _selectedYear = '2026';

  final List<String> _months = const [
    'August',
    'July',
    'June',
    'May',
    'April',
    'March',
  ];

  final List<Map<String, dynamic>> _departureOccupancyList = const [
    {
      'title': 'Ramadan Special Group',
      'dates': '20 Aug – 28 Aug 2026',
      'city': 'Mumbai Departure',
      'bookedSeats': 30,
      'totalSeats': 30,
      'occupancyRate': 1.0,
      'hotelMakkah': 'Pullman Zamzam (5★)',
      'hotelMadinah': 'Frontel Al Harithia (5★)',
    },
    {
      'title': 'Standard August Group',
      'dates': '10 Sep – 17 Sep 2026',
      'city': 'Bengaluru Departure',
      'bookedSeats': 22,
      'totalSeats': 25,
      'occupancyRate': 0.88,
      'hotelMakkah': 'Le Meridien Makkah (4★)',
      'hotelMadinah': 'Madinah Hilton (4★)',
    },
    {
      'title': 'Economy Saver Group',
      'dates': '25 Sep – 05 Oct 2026',
      'city': 'Hyderabad Departure',
      'bookedSeats': 14,
      'totalSeats': 20,
      'occupancyRate': 0.70,
      'hotelMakkah': 'Kiswah Towers (3★)',
      'hotelMadinah': 'Al Ansar Palace (3★)',
    },
  ];

  final List<Map<String, dynamic>> _growthActions = const [
    {
      'title': 'Broadcast Ramadan Early Bird Offer',
      'desc': 'Send 1-tap WhatsApp broadcast to 450+ past pilgrims in your database.',
      'tag': '📢 FAST REACH',
      'tagBg': Color(0xFFE3F5EC),
      'tagColor': AppColors.primary,
      'actionText': 'Broadcast on WhatsApp',
      'icon': HugeIcons.strokeRoundedNotification01,
    },
    {
      'title': 'Optimize Google Business Map Profile',
      'desc': 'Claim top ranking for "Best Umrah Agent Near Me" in Bengaluru & Mumbai.',
      'tag': '📍 GOOGLE RANK',
      'tagBg': Color(0xFFFFF8EB),
      'tagColor': Color(0xFFD97706),
      'actionText': 'Rank Agency',
      'icon': HugeIcons.strokeRoundedLocation01,
    },
    {
      'title': 'Launch Family Group Referral Incentive',
      'desc': 'Offer complimentary Taif Ziyarat for family groups of 4+ pilgrims.',
      'tag': '👥 3.2X CONVERSION',
      'tagBg': Color(0xFFE0F2FE),
      'tagColor': Color(0xFF0284C7),
      'actionText': 'Activate Incentive',
      'icon': HugeIcons.strokeRoundedUserGroup,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Same Standard Top App Bar
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
            isAgentMode: true,
          ),

          // Main Analytics Scrollable Body
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Month & Year Filter Bar
                    _buildMonthYearHeaderBar(),

                    const SizedBox(height: 16),

                    // 1. Current Month 4 Key Operational Metrics (No Money)
                    _buildCurrentMonthMetricsGrid(),

                    const SizedBox(height: 20),

                    // 2. Performance Analytics Spikes Chart Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Analytics Spikes',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Bookings Trend Chart
                    const BookingsTrendChart(),

                    const SizedBox(height: 20),

                    // 3. Current Month Departure Groups & Seat Fill Occupancy
                    const Text(
                      'Current Month Group Departures',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Flight block allocations & hotel room fills',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 12),

                    ..._departureOccupancyList
                        .map((item) => _buildOccupancyCard(item)),

                    const SizedBox(height: 80), // Space for floating nav bar
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Clean Analytics Spikes Header Bar (Without Month/Year Dropdown)
  Widget _buildMonthYearHeaderBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F5EC), // Soft Acoustic Mint
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.softGreen),
      ),
      child: Row(
        children: const [
          HugeIcon(
            icon: HugeIcons.strokeRoundedAnalyticsUp,
            color: AppColors.primary,
            size: 22.0,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pilgrim Growth & Booking Analytics',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2),
                Text(
                  'Real-time pilgrim reach, channel acquisition & visa status',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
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

  // 4 Key Operational Metrics Grid for Current Month (No Money)
  Widget _buildCurrentMonthMetricsGrid() {
    return Column(
      children: [
        Row(
          children: [
            // Metric 1: Current Month Bookings
            Expanded(
              child: _buildMetricBox(
                title: 'Current Month Bookings',
                value: '32 Bookings',
                subtext: '+14% vs July',
                icon: HugeIcons.strokeRoundedTicket01,
                bgColor: const Color(0xFFEFF6FF), // Soft Blue
                accentColor: const Color(0xFF2563EB),
                borderColor: const Color(0xFF93C5FD),
              ),
            ),
            const SizedBox(width: 10),

            // Metric 2: Pilgrim Count
            Expanded(
              child: _buildMetricBox(
                title: 'Pilgrim Passengers',
                value: '128 Pilgrims',
                subtext: 'Avg 4 per group',
                icon: HugeIcons.strokeRoundedUserGroup,
                bgColor: const Color(0xFFE3F5EC), // Soft Mint Green
                accentColor: AppColors.primary,
                borderColor: AppColors.softGreen,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            // Metric 3: Enquiry Conversion Rate
            Expanded(
              child: _buildMetricBox(
                title: 'Lead Conversion Rate',
                value: '88.5%',
                subtext: 'High Agency Score',
                icon: HugeIcons.strokeRoundedAnalyticsUp,
                bgColor: const Color(0xFFFFF8EB), // Soft Gold
                accentColor: const Color(0xFFD97706),
                borderColor: const Color(0xFFFDE68A),
              ),
            ),
            const SizedBox(width: 10),

            // Metric 4: Repeat Pilgrim & Referral Rate
            Expanded(
              child: _buildMetricBox(
                title: 'Repeat & Referral Rate',
                value: '42.8%',
                subtext: '54 Organic Referrals',
                icon: HugeIcons.strokeRoundedFavourite,
                bgColor: const Color(0xFFF3E8FF), // Soft Purple
                accentColor: const Color(0xFF7C3AED),
                borderColor: const Color(0xFFE9D5FF),
              ),
            ),
          ],
        ),
      ],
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
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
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
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  subtext,
                  style: TextStyle(
                    color: accentColor,
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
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

  // Pilgrim Acquisition & Channel Reach Card (How to Reach More People)
  Widget _buildPilgrimReachChannelsCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 10,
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
                children: const [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedShare01,
                    color: AppColors.primary,
                    size: 20.0,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Pilgrim Channel Reach',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '128 Leads Reached',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          _buildReachChannelRow('💬 WhatsApp Direct Enquiries', '45% Reach (58 Leads)', 0.45, AppColors.primary),
          const SizedBox(height: 10),
          _buildReachChannelRow('🔍 Google Search & Maps Listing', '30% Reach (38 Leads)', 0.30, const Color(0xFF0284C7)),
          const SizedBox(height: 10),
          _buildReachChannelRow('🤝 Pilgrim Word-of-Mouth Referrals', '15% Reach (19 Leads)', 0.15, const Color(0xFFD97706)),
          const SizedBox(height: 10),
          _buildReachChannelRow('📲 Social Media & Community Ads', '10% Reach (13 Leads)', 0.10, const Color(0xFF7C3AED)),
        ],
      ),
    );
  }

  Widget _buildReachChannelRow(String channel, String reachText, double pct, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(channel, style: const TextStyle(color: AppColors.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600)),
            Text(reachText, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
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

  // AI Agency Growth & Expansion Action Levers
  Widget _buildGrowthActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: const [
            HugeIcon(
              icon: HugeIcons.strokeRoundedRocket,
              color: AppColors.primary,
              size: 20.0,
            ),
            SizedBox(width: 8),
            Text(
              'Business Scaling Levers',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Actionable steps to reach more pilgrims & double agency bookings',
          style: TextStyle(
            color: AppColors.textSecondary,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 12),

        ..._growthActions.map((action) => _buildGrowthActionCard(action)),
      ],
    );
  }

  Widget _buildGrowthActionCard(Map<String, dynamic> action) {
    final tagBg = action['tagBg'] as Color;
    final tagColor = action['tagColor'] as Color;

    return AnimatedTouchCard(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('Executing: ${action['title']}'),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: tagBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    action['tag'] as String,
                    style: TextStyle(
                      color: tagColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                HugeIcon(
                  icon: action['icon'] as dynamic,
                  color: tagColor,
                  size: 18.0,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              action['title'] as String,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              action['desc'] as String,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                height: 1.35,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    action['actionText'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // E-Visa & Passport Processing Pipeline Status Card
  Widget _buildVisaPipelineCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 10,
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
                children: const [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedPassport,
                    color: AppColors.primary,
                    size: 20.0,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'E-Visa Processing Pipeline',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  '128 Total Visas',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          _buildPipelineProgressItem(
            label: 'Approved & Issued Visas',
            countStr: '94 Visas (73%)',
            progress: 0.73,
            barColor: const Color(0xFF10B981),
          ),

          const SizedBox(height: 12),

          _buildPipelineProgressItem(
            label: 'Under Ministry Review',
            countStr: '26 Visas (20%)',
            progress: 0.20,
            barColor: const Color(0xFFF59E0B),
          ),

          const SizedBox(height: 12),

          _buildPipelineProgressItem(
            label: 'Pending Passport Scan',
            countStr: '8 Passports (7%)',
            progress: 0.07,
            barColor: const Color(0xFFEF4444),
          ),
        ],
      ),
    );
  }

  Widget _buildPipelineProgressItem({
    required String label,
    required String countStr,
    required double progress,
    required Color barColor,
  }) {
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
              countStr,
              style: TextStyle(
                color: barColor,
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: const Color(0xFFF1F5F9),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }

  // High-Demand Cities Expansion Opportunities Card
  Widget _buildHighDemandCitiesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EB), // Acoustic Gold
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFFDE68A), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD97706).withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              HugeIcon(
                icon: HugeIcons.strokeRoundedGlobe,
                color: Color(0xFFD97706),
                size: 20.0,
              ),
              SizedBox(width: 8),
              Text(
                'High-Demand Cities to Expand To',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),
          const Text(
            'Pilgrims searching for Umrah packages in unfulfilled cities',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10.5,
            ),
          ),

          const SizedBox(height: 14),

          _buildCityExpansionRow('Kolkata Departure', '+55% Search Spike (18 Open Leads)', 0.55),
          const SizedBox(height: 8),
          _buildCityExpansionRow('Ahmedabad Departure', '+42% Search Spike (14 Open Leads)', 0.42),
          const SizedBox(height: 8),
          _buildCityExpansionRow('Lucknow Departure', '+35% Search Spike (11 Open Leads)', 0.35),
        ],
      ),
    );
  }

  Widget _buildCityExpansionRow(String city, String spikeText, double pct) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(city, style: const TextStyle(color: AppColors.textPrimary, fontSize: 11.5, fontWeight: FontWeight.w600)),
            Text(spikeText, style: const TextStyle(color: Color(0xFFD97706), fontSize: 10.5, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 6,
            backgroundColor: Colors.white,
            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFD97706)),
          ),
        ),
      ],
    );
  }

  // Departure Occupancy Card Item (Enhanced UI with Diagonal Stamp for Sold Out)
  Widget _buildOccupancyCard(Map<String, dynamic> item) {
    final double rate = (item['occupancyRate'] as double? ?? 1.0);
    final isFull = rate >= 1.0;
    final title = item['title'] as String;
    final city = item['city'] as String;
    final dates = item['dates'] as String;
    final bookedSeats = item['bookedSeats'] as int;
    final totalSeats = item['totalSeats'] as int;
    final hotelMakkah = item['hotelMakkah'] as String;
    final hotelMadinah = item['hotelMadinah'] as String;

    return AnimatedTouchCard(
      onTap: () {},
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: isFull ? const Color(0xFFF3F4F6) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isFull ? const Color(0xFFD1D5DB) : const Color(0xFFD1E7D5),
            width: isFull ? 1.0 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isFull
                  ? Colors.black.withOpacity(0.02)
                  : const Color(0xFF064E3B).withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            children: [
              // Main Card Body
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Title & Seats Status Pill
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
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: isFull
                                ? const Color(0xFFE5E7EB)
                                : const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isFull
                                  ? const Color(0xFF9CA3AF)
                                  : const Color(0xFF86EFAC),
                            ),
                          ),
                          child: Text(
                            isFull ? '100% SOLD OUT' : '$bookedSeats/$totalSeats Seats',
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

                    // City & Dates
                    Text(
                      '$city • $dates',
                      style: TextStyle(
                        color: isFull
                            ? const Color(0xFF9CA3AF)
                            : const Color(0xFF64756A),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Seat Fill Ratio Progress Indicator Bar
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isFull ? 'Occupancy: 100%' : 'Seat Occupancy: ${(rate * 100).toInt()}%',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: isFull
                                    ? const Color(0xFF9CA3AF)
                                    : const Color(0xFF064E3B),
                              ),
                            ),
                            Text(
                              isFull ? '0 Seats Left' : '${totalSeats - bookedSeats} Seats Available',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: isFull
                                    ? const Color(0xFF9CA3AF)
                                    : const Color(0xFFB45309),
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
                            backgroundColor: isFull
                                ? const Color(0xFFE5E7EB)
                                : const Color(0xFFE8F2EC),
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isFull
                                  ? const Color(0xFF9CA3AF)
                                  : const Color(0xFF064E3B),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Makkah & Madinah Hotel Allocations Bar
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isFull
                                  ? const Color(0xFFE5E7EB)
                                  : const Color(0xFFFFF8EB),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isFull
                                    ? const Color(0xFFD1D5DB)
                                    : const Color(0xFFFDE68A),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.domain_rounded,
                                  color: isFull
                                      ? const Color(0xFF6B7280)
                                      : const Color(0xFF064E3B),
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    hotelMakkah,
                                    style: TextStyle(
                                      color: isFull
                                          ? const Color(0xFF6B7280)
                                          : const Color(0xFF173B2B),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: isFull
                                  ? const Color(0xFFE5E7EB)
                                  : const Color(0xFFFFF8EB),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isFull
                                    ? const Color(0xFFD1D5DB)
                                    : const Color(0xFFFDE68A),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.mosque_rounded,
                                  color: isFull
                                      ? const Color(0xFF6B7280)
                                      : const Color(0xFF064E3B),
                                  size: 14,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    hotelMadinah,
                                    style: TextStyle(
                                      color: isFull
                                          ? const Color(0xFF6B7280)
                                          : const Color(0xFF173B2B),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 3D Diagonal "SOLD OUT" Stamp Overlay for 100% Full Cards
              if (isFull)
                Positioned(
                  top: 22,
                  right: 18,
                  child: Transform.rotate(
                    angle: -0.22,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDC2626).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: const Color(0xFFDC2626),
                          width: 2.2,
                        ),
                      ),
                      child: const Text(
                        'SOLD OUT',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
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
