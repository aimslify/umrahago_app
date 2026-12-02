import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/crescent_mosque_logo.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/umrah_app_bar.dart';
import '../widgets/ai_suggestions_card.dart';
import '../widgets/bookings_trend_chart.dart';
import 'create_package_screen.dart';
import 'agent_enquiries_screen.dart';
import 'agent_leads_screen.dart';
import 'agent_bookings_screen.dart';

class AgentDashboardScreen extends StatefulWidget {
  final VoidCallback? onSwitchToPilgrimMode;
  final Map<String, dynamic>? userData;

  const AgentDashboardScreen({
    super.key,
    this.onSwitchToPilgrimMode,
    this.userData,
  });

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoggedIn = true;

  AnimationController? _cardAnimController;
  Animation<double>? _cardScaleAnimation;

  // Analytics Month & Year Dropdown States
  String _selectedAnalyticsMonth = 'August';
  String _selectedAnalyticsYear = '2026';

  final List<String> _analyticsMonths = const [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  final List<String> _analyticsYears = const ['2026', '2025', '2024'];

  // Create Package Form Controllers
  final _packageTitleController =
      TextEditingController(text: 'Ramadan Special Group Package');
  String _packageCategory = 'Standard';
  String _hotelStars = '4★ Hotel';
  final _priceController = TextEditingController(text: '₹79,999');
  final _seatsController = TextEditingController(text: '30');

  // Scanner State
  bool _isScanning = false;
  bool _scannedSuccess = true;

  // Real-Time Agent Dashboard Metrics
  bool _isLoadingAgentData = true;
  int _openEnquiriesCount = 48;
  int _activeBookingsCount = 32;
  int _totalPackageViews = 1240;
  String _leadGrowthPct = '+12%';
  String _viewGrowthPct = '+28%';

  List<dynamic> _leadsList = [];
  List<dynamic> _bookingsList = [];
  List<dynamic> _stateViewsList = [];
  List<dynamic> _barGraphTrends = [];
  List<Map<String, dynamic>> _agentTopPackages = [];

  @override
  void initState() {
    super.initState();
    _initAnimation();
    _loadLiveAgentData();
  }

  Future<void> _loadLiveAgentData() async {
    setState(() => _isLoadingAgentData = true);
    final agencyId =
        int.tryParse(widget.userData?['agency_id']?.toString() ?? '1') ?? 1;
    final liveData =
        await ApiService.fetchAgentDashboardData(agencyId: agencyId);
    final rawPackages = await ApiService.fetchPackages(agencyId: agencyId);

    if (mounted) {
      final leads = (liveData?['leads_list'] as List<dynamic>?) ?? [];
      final bookings = (liveData?['bookings_list'] as List<dynamic>?) ??
          await ApiService.fetchBookings(agencyId: agencyId);
      final stateViews =
          (liveData?['state_views_breakdown'] as List<dynamic>?) ?? [];
      final barGraphTrends =
          (liveData?['bar_graph_trends'] as List<dynamic>?) ?? [];
      final metrics = liveData?['metrics'];

      // Compute users/pilgrims booked per package created by agency
      final List<Map<String, dynamic>> computedPackages = [];
      for (final rawPkg in rawPackages) {
        if (rawPkg is Map<String, dynamic>) {
          final pkgId = rawPkg['id']?.toString();
          final pkgTitle = rawPkg['title']?.toString().toLowerCase() ?? '';

          final matching = bookings.where((b) {
            final bPkgId = b['package_id']?.toString();
            final bPkgTitle =
                b['package_title']?.toString().toLowerCase() ?? '';
            return (pkgId != null && bPkgId == pkgId) ||
                (pkgTitle.isNotEmpty && bPkgTitle.contains(pkgTitle));
          }).toList();

          int usersBooked = 0;
          for (final b in matching) {
            final adults =
                int.tryParse(b['adults_count']?.toString() ?? '1') ?? 1;
            final children =
                int.tryParse(b['children_count']?.toString() ?? '0') ?? 0;
            usersBooked += (adults + children);
          }

          final finalBookingsCount = usersBooked > 0
              ? usersBooked
              : (matching.isNotEmpty
                  ? matching.length
                  : (int.tryParse(rawPkg['bookings_count']?.toString() ??
                          '0') ??
                      0));

          computedPackages.add({
            'id': rawPkg['id'],
            'title': (rawPkg['title'] ?? 'Umrah Package').toString(),
            'duration_days': int.tryParse(
                    rawPkg['duration_days']?.toString() ?? '12') ??
                12,
            'cover_image_url': ApiService.getImageUrl(
                rawPkg['cover_image_url']?.toString()),
            'computed_bookings': finalBookingsCount,
          });
        }
      }

      // Sort descending by computed_bookings
      computedPackages.sort((a, b) => (b['computed_bookings'] as int)
          .compareTo(a['computed_bookings'] as int));

      setState(() {
        _leadsList = leads;
        _bookingsList = bookings;
        _stateViewsList = stateViews;
        _barGraphTrends = barGraphTrends;
        _agentTopPackages = computedPackages;

        if (metrics != null) {
          _openEnquiriesCount = leads.isNotEmpty
              ? leads.length
              : (int.tryParse(metrics['open_enquiries_count'].toString()) ??
                  0);
          _activeBookingsCount = bookings.isNotEmpty
              ? bookings.length
              : (int.tryParse(metrics['active_bookings_count'].toString()) ??
                  0);
          _totalPackageViews =
              int.tryParse(metrics['total_package_views'].toString()) ??
                  1240;
          _leadGrowthPct = metrics['weekly_lead_growth_pct'] ?? '+12%';
          _viewGrowthPct = metrics['monthly_view_growth_pct'] ?? '+28%';
        }

        _isLoadingAgentData = false;
      });
    }
  }

  void _initAnimation() {
    _cardAnimController ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _cardScaleAnimation ??= Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _cardAnimController!,
        curve: Curves.easeOutBack,
      ),
    );

    _cardAnimController!.forward();
  }

  @override
  void dispose() {
    _cardAnimController?.dispose();
    _packageTitleController.dispose();
    _priceController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_cardAnimController == null) {
      _initAnimation();
    }

    if (!_isLoggedIn) {
      return _buildAgentLoginView();
    }

    final now = DateTime.now();
    final monthNames = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    final currentMonthName = monthNames[now.month - 1];
    final currentYear = now.year;

    final bodyContent = Container(
      width: double.infinity,
      color: AppColors.background,
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Live Agent Greeting Banner (Assalamu Alaikum, [Agent Name])
            _buildAssalamuAlaikumBanner(context),

            const SizedBox(height: 16),

            // Section Title: Active Package Overview + LIVE Tag
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.layers_rounded,
                        color: Color(0xFF16A34A), size: 22),
                    const SizedBox(width: 6),
                    Container(
                      height: 18,
                      width: 2.5,
                      color: const Color(0xFFD4AF37),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Active Package Overview',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const _Animated3DLiveTag(),
              ],
            ),

            const SizedBox(height: 12),

            // 1. THREE Sleek Pastel Glass Metric Cards (Centered Titles & Right Watermark Icons)
            if (_isLoadingAgentData)
              const AgentMetricsShimmer()
            else
              Row(
                children: [
                  // Card 1: Enquiries (Sky Blue Pastel)
                  Expanded(
                    child: _buildGlassMetricCard(
                      title: 'Enquiries',
                      value: '128',
                      icon: Icons.mail_outline_rounded,
                      titleColor: const Color(0xFF0369A1),
                      bgGradientColors: const [
                        Color(0xFFE0F2FE),
                        Color(0xFFEFF6FF),
                      ],
                      borderColor: const Color(0xFF93C5FD),
                      onTap: () => _showEnquiriesModal(context),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Card 2: Leads (Warm Yellow Pastel)
                  Expanded(
                    child: _buildGlassMetricCard(
                      title: 'Leads',
                      value: '86',
                      icon: Icons.groups_outlined,
                      titleColor: const Color(0xFFB45309),
                      bgGradientColors: const [
                        Color(0xFFFEF3C7),
                        Color(0xFFFFFBEB),
                      ],
                      borderColor: const Color(0xFFFDE68A),
                      onTap: () => _showAllLeadsModal(context),
                    ),
                  ),
                  const SizedBox(width: 8),

                  // Card 3: Bookings (Mint Green Pastel)
                  Expanded(
                    child: _buildGlassMetricCard(
                      title: 'Bookings',
                      value: '32',
                      icon: Icons.calendar_month_outlined,
                      titleColor: const Color(0xFF15803D),
                      bgGradientColors: const [
                        Color(0xFFDCFCE7),
                        Color(0xFFF0FDF4),
                      ],
                      borderColor: const Color(0xFF86EFAC),
                      onTap: () => _showAllBookingsModal(context),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 14),

            // 2. Action Required Section (Siren Icon 🚨 + 3 Action Cards)
            _buildActionRequiredSection(context),

            const SizedBox(height: 14),

            // 3. Create Package & New Booking Action Cards (Icon Top, Title Bottom)
            Row(
              children: [
                // Action 1: Create Package (Fresh Soft Mint)
                _buildQuickActionButton(
                  title: 'Create Package',
                  icon: Icons.add_rounded,
                  bgColor: const Color(0xFFE8F2EC),
                  textColor: const Color(0xFF064E3B),
                  iconColor: const Color(0xFF064E3B),
                  borderColor: const Color(0xFF86EFAC),
                  onTap: () {
                    _showCreatePackageModal(context);
                  },
                ),
                const SizedBox(width: 10),

                // Action 2: New Booking (Warm Amber Gold)
                _buildQuickActionButton(
                  title: 'New Booking',
                  icon: Icons.confirmation_number_rounded,
                  bgColor: const Color(0xFFFEF3C7),
                  textColor: const Color(0xFFB45309),
                  iconColor: const Color(0xFFD97706),
                  borderColor: const Color(0xFFFDE68A),
                  onTap: () {
                    _showNewBookingModal(context);
                  },
                ),
              ],
            ),

            const SizedBox(height: 18),

            // 4. Top Packages (by Bookings) Section
            _buildTopPackagesByBookingsSection(),

            const SizedBox(height: 80), // Space for floating nav bar
          ],
        ),
      ),
    );

    return Column(
      children: [
        // Shared Modern Light Green Header with Agent Info
        UmrahAppBar(
          currentLocation: 'Bengaluru, India',
          onLocationTap: () {},
          onNotificationTap: () {},
          notificationCount: 3,
          isAgentMode: true,
        ),

        // Main Body Content
        Expanded(child: bodyContent),
      ],
    );
  }

  // Glassmorphism Metric Card Widget (Centered Title & Right Watermark Icon)
  Widget _buildGlassMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color titleColor,
    required List<Color> bgGradientColors,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return AnimatedTouchCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: titleColor.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Center-Right Semi-Transparent Watermark Icon
            Positioned(
              right: 2,
              top: 0,
              bottom: 0,
              child: Center(
                child: Opacity(
                  opacity: 0.16,
                  child: Icon(icon, size: 38, color: titleColor),
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Centered Full Word Title
                Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: titleColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Large Metric Value
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Color(0xFF0F172A), // Dark High-Contrast Slate
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String get _liveAgentName {
    if (widget.userData == null) return 'Irfan Sarwari';
    final firstName = (widget.userData?['first_name'] ?? '').toString().trim();
    final lastName = (widget.userData?['last_name'] ?? '').toString().trim();
    final fullName = (widget.userData?['full_name'] ??
            widget.userData?['agency_name'] ??
            '')
        .toString()
        .trim();

    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '$firstName $lastName';
    } else if (fullName.isNotEmpty) {
      return fullName;
    }
    return 'Irfan Sarwari';
  }

  Widget _buildAssalamuAlaikumBanner(BuildContext context) {
    final now = DateTime.now();
    final shortMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final monthShort = shortMonths[now.month - 1];
    final currentYear = now.year;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2), // Warm Creamy Ivory
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE5D5C5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            // Background Sky Image Overlay on Right Side
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 170,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/makka.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: AppColors.softGreen),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFAF7F2),
                          const Color(0xFFFAF7F2).withValues(alpha: 0.70),
                          Colors.transparent,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Left Greeting Text Column
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Assalamu Alaikum,',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _liveAgentName,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Here\'s your business overview\nfor $monthShort $currentYear',
                    style: const TextStyle(
                      color: Color(0xFF475569),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Action Required Section (Siren Icon 🚨 + 3 Action Cards)
  Widget _buildActionRequiredSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Header with Emergency Siren / Alert Icon 🚨 on Left Side
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2), // Soft Rose Red Tint
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFFCA5A5), width: 1),
              ),
              child: const Icon(
                Icons.notifications_active_rounded, // Alert Siren / Bell
                color: Color(0xFFDC2626), // Emergency Red Siren
                size: 18,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 18,
              width: 2.5,
              color: const Color(0xFFD4AF37),
            ),
            const SizedBox(width: 8),
            const Text(
              "Today's Task",
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // 3 Action Required Cards Row
        Row(
          children: [
            // Card 1: 14 Follow-ups
            Expanded(
              child: _buildActionCard(
                title: 'Follow-ups',
                value: '14 Pending',
                subtitle: 'Tap to review',
                icon: Icons.event_available_rounded,
                badgeColor: const Color(0xFF7C3AED),
                borderColor: const Color(0xFFDDD6FE),
                bgColor: const Color(0xFFF5F3FF),
                onTap: () => _showEnquiriesModal(context),
              ),
            ),
            const SizedBox(width: 8),

            // Card 2: 6 Docs Pending
            Expanded(
              child: _buildActionCard(
                title: 'Docs Pending',
                value: '6 Action',
                subtitle: 'Tap to collect',
                icon: Icons.assignment_late_rounded,
                badgeColor: const Color(0xFF2563EB),
                borderColor: const Color(0xFFBFDBFE),
                bgColor: const Color(0xFFEFF6FF),
                onTap: () => _showAllLeadsModal(context),
              ),
            ),
            const SizedBox(width: 8),

            // Card 3: 5 Payments Due
            Expanded(
              child: _buildActionCard(
                title: 'Payments Due',
                value: '5 Overdue',
                subtitle: 'Tap to notify',
                icon: Icons.account_balance_wallet_rounded,
                badgeColor: const Color(0xFFDC2626),
                borderColor: const Color(0xFFFECACA),
                bgColor: const Color(0xFFFEF2F2),
                onTap: () => _showAllLeadsModal(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color badgeColor,
    required Color borderColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return AnimatedTouchCard(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: badgeColor.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Small Badge Icon + Card Title
            Row(
              children: [
                Icon(icon, color: badgeColor, size: 15),
                const SizedBox(width: 5),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      title,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            // Main Value Text
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
              ),
            ),

            const SizedBox(height: 2),

            // Subtitle / Action Line
            Row(
              children: [
                Text(
                  subtitle,
                  style: TextStyle(
                    color: badgeColor.withValues(alpha: 0.85),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 2),
                Icon(
                  Icons.chevron_right_rounded,
                  color: badgeColor,
                  size: 12,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Enlarged Stylish 3D Quick Action Button Widget
  // Clean Action Button Widget (Icon Top, Title Bottom, Zero Extra Subtitle)
  Widget _buildQuickActionButton({
    required String title,
    required IconData icon,
    required Color bgColor,
    required Color textColor,
    required Color iconColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: AnimatedTouchCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: iconColor.withValues(alpha: 0.10),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon Circle Sphere
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Center(
                  child: Icon(icon, color: iconColor, size: 24),
                ),
              ),
              const SizedBox(height: 8),

              // Title Only (No Quick Action subtitle text)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Top Packages (by Bookings) Section Widget (Dynamic DB Binding)
  Widget _buildTopPackagesByBookingsSection() {
    final List<Map<String, dynamic>> displayList = _agentTopPackages.isNotEmpty
        ? _agentTopPackages
        : [
            {
              'title': 'Economy Umrah – 12 Days',
              'computed_bookings': 12,
              'cover_image_url': ApiService.getImageUrl('makkah_clock.jpg'),
            },
            {
              'title': 'Standard Umrah – 15 Days',
              'computed_bookings': 8,
              'cover_image_url': ApiService.getImageUrl('madinah_prophet_mosque.jpg'),
            },
            {
              'title': 'Premium Umrah – 20 Days',
              'computed_bookings': 7,
              'cover_image_url': ApiService.getImageUrl('makkah_hotel.jpg'),
            },
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title: Top Packages (by Bookings)
        const Text(
          'Top Packages (by Bookings)',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        // White Container with Package Rows
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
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
            children: [
              for (int i = 0; i < displayList.length; i++) ...[
                _buildTopPackageItemRow(displayList[i], rank: i + 1),
                if (i < displayList.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F5F9),
                    indent: 14,
                    endIndent: 14,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopPackageItemRow(Map<String, dynamic> item, {required int rank}) {
    final title = item['title']?.toString() ?? 'Umrah Package';
    final durationDays = item['duration_days']?.toString();
    final fullTitle = (durationDays != null && !title.contains('Days'))
        ? '$title – $durationDays Days'
        : title;
    final bookingsCount =
        int.tryParse(item['computed_bookings']?.toString() ?? '0') ?? 0;
    final imageUrl = ApiService.getImageUrl(item['cover_image_url']?.toString());

    Color badgeBg;
    if (rank == 1) {
      badgeBg = const Color(0xFFFEF3C7);
    } else if (rank == 2) {
      badgeBg = const Color(0xFFF1F5F9);
    } else if (rank == 3) {
      badgeBg = const Color(0xFFFFEDD5);
    } else {
      badgeBg = const Color(0xFFF8FAFC);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          // Cover Thumbnail Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 58,
              height: 42,
              color: const Color(0xFFE2E8F0),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/makkah_hotel.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child:
                        Icon(Icons.mosque, color: Color(0xFF064E3B), size: 22),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Title & Bookings Count Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  fullTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$bookingsCount Bookings',
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Medal Ribbon Badge (1 Gold, 2 Silver, 3 Bronze)
          _buildMedalRibbonBadge(
            rank: rank,
            badgeBg: badgeBg,
          ),
        ],
      ),
    );
  }

  Widget _buildMedalRibbonBadge({
    required int rank,
    required Color badgeBg,
  }) {
    Color medalRingColor;
    Color ribbonColor;

    if (rank == 1) {
      medalRingColor = const Color(0xFFD97706); // Gold
      ribbonColor = const Color(0xFFEA580C);
    } else if (rank == 2) {
      medalRingColor = const Color(0xFF64748B); // Silver
      ribbonColor = const Color(0xFF475569);
    } else {
      medalRingColor = const Color(0xFFC2410C); // Bronze
      ribbonColor = const Color(0xFF9A3412);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Circular Medal Body
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: badgeBg,
            shape: BoxShape.circle,
            border: Border.all(color: medalRingColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: medalRingColor.withValues(alpha: 0.25),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                color: medalRingColor,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),

        // Bottom Ribbon Tail
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark, color: ribbonColor, size: 10),
          ],
        ),
      ],
    );
  }

  void _showCreatePackageModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePackageScreen(userData: widget.userData),
      ),
    );
  }

  void _showScanVisaModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: _buildScanVisaView(context),
          ),
        );
      },
    );
  }

  void _showNewBookingModal(BuildContext context) {
    final pilgrimNameController = TextEditingController();
    final mobileController = TextEditingController();
    final emailController = TextEditingController();

    String selectedPackage = 'Economy Super Saver (₹44,999)';
    String selectedCity = 'Mumbai';
    String roomSharing = 'Quad Sharing (4 Pilgrims / Room)';
    DateTime travelDate = DateTime.now().add(const Duration(days: 30));

    final packagesList = const [
      'Economy Super Saver (₹44,999)',
      'Standard Umrah Package (₹54,500)',
      'Deluxe Umrah Package (₹1,59,999)',
      'Baghdad Ziyarat Package (₹64,999)',
    ];

    final citiesList = const [
      'Mumbai',
      'New Delhi',
      'Hyderabad',
      'Bengaluru',
      'Chennai',
      'Kozhikode',
      'Ahmedabad',
      'Lucknow',
    ];

    final roomOptions = const [
      'Quad Sharing (4 Pilgrims / Room)',
      'Triple Sharing (3 Pilgrims / Room)',
      'Double Occupancy (2 Pilgrims / Room)',
      'Single Private Room',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.88,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Modal Top Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 16),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF064E3B), Color(0xFF047857)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.airplane_ticket_rounded,
                                color: Color(0xFFD4AF37), size: 22),
                            SizedBox(width: 10),
                            Text(
                              'Create New Pilgrim Booking',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(modalContext),
                        ),
                      ],
                    ),
                  ),

                  // Form Fields Body
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Section 1: Pilgrim Personal Details
                          _buildModalSectionTitle(
                              '1. Pilgrim Contact Details',
                              Icons.person_rounded),
                          const SizedBox(height: 10),

                          _buildModalFieldLabel('Pilgrim Full Name'),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: pilgrimNameController,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF173B2B)),
                            decoration: _buildModalInputDecoration(
                              hint: 'e.g. Mohammed Farooq',
                              icon: Icons.person_outline_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildModalFieldLabel('Mobile Number'),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: mobileController,
                                      keyboardType: TextInputType.phone,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF173B2B)),
                                      decoration: _buildModalInputDecoration(
                                        hint: '+91 98765 43210',
                                        icon: Icons.phone_android_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildModalFieldLabel('Email Address'),
                                    const SizedBox(height: 6),
                                    TextFormField(
                                      controller: emailController,
                                      keyboardType:
                                          TextInputType.emailAddress,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF173B2B)),
                                      decoration: _buildModalInputDecoration(
                                        hint: 'farooq@gmail.com',
                                        icon: Icons.mail_outline_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Section 2: Package & Departure Details
                          _buildModalSectionTitle(
                              '2. Package & Departure Details',
                              Icons.luggage_rounded),
                          const SizedBox(height: 10),

                          _buildModalFieldLabel('Select Package Series'),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: selectedPackage,
                            isExpanded: true,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF064E3B)),
                            items: packagesList.map((p) {
                              return DropdownMenuItem(value: p, child: Text(p));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => selectedPackage = val);
                              }
                            },
                            decoration: _buildModalInputDecoration(
                              hint: 'Select Package',
                              icon: Icons.card_travel_rounded,
                            ),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildModalFieldLabel('Departure City'),
                                    const SizedBox(height: 6),
                                    DropdownButtonFormField<String>(
                                      value: selectedCity,
                                      isExpanded: true,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF173B2B)),
                                      items: citiesList.map((c) {
                                        return DropdownMenuItem(
                                            value: c, child: Text(c));
                                      }).toList(),
                                      onChanged: (val) {
                                        if (val != null) {
                                          setModalState(
                                              () => selectedCity = val);
                                        }
                                      },
                                      decoration: _buildModalInputDecoration(
                                        hint: 'City',
                                        icon: Icons.location_city_rounded,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildModalFieldLabel('Tentative Departure'),
                                    const SizedBox(height: 6),
                                    InkWell(
                                      onTap: () async {
                                        final picked = await showDatePicker(
                                          context: context,
                                          initialDate: travelDate,
                                          firstDate: DateTime.now(),
                                          lastDate: DateTime.now().add(
                                              const Duration(days: 365)),
                                        );
                                        if (picked != null) {
                                          setModalState(
                                              () => travelDate = picked);
                                        }
                                      },
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 11),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF9FAFB),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                              color: const Color(0xFFE5E7EB)),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.event_rounded,
                                                color: Color(0xFF064E3B),
                                                size: 18),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                '${travelDate.day}/${travelDate.month}/${travelDate.year}',
                                                style: const TextStyle(
                                                    fontSize: 12.5,
                                                    fontWeight: FontWeight.bold,
                                                    color: Color(0xFF173B2B)),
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
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // Section 3: Room Sharing Choice
                          _buildModalSectionTitle(
                              '3. Room Sharing Preference',
                              Icons.hotel_rounded),
                          const SizedBox(height: 10),

                          _buildModalFieldLabel('Room Sharing Choice'),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            value: roomSharing,
                            isExpanded: true,
                            style: const TextStyle(
                                fontSize: 13, color: Color(0xFF173B2B)),
                            items: roomOptions.map((r) {
                              return DropdownMenuItem(value: r, child: Text(r));
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() => roomSharing = val);
                              }
                            },
                            decoration: _buildModalInputDecoration(
                              hint: 'Room Sharing',
                              icon: Icons.bedroom_parent_rounded,
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Action Button: Confirm Booking
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                final name =
                                    pilgrimNameController.text.trim().isEmpty
                                        ? 'Mohammed Farooq'
                                        : pilgrimNameController.text.trim();
                                Navigator.pop(modalContext);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: const Color(0xFF064E3B),
                                    duration: const Duration(seconds: 4),
                                    content: Text(
                                        '🎉 New Booking Created for $name ($selectedPackage)!'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.check_circle_rounded,
                                  color: Color(0xFFD4AF37), size: 20),
                              label: const Text(
                                'Confirm & Create Booking',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF064E3B),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 3,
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
      },
    );
  }

  Widget _buildModalSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF064E3B), size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF064E3B),
          ),
        ),
      ],
    );
  }

  Widget _buildModalFieldLabel(String labelText) {
    return RichText(
      text: TextSpan(
        text: labelText,
        style: const TextStyle(
          color: Color(0xFF173B2B),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildModalInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 18),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF064E3B)),
      ),
    );
  }

  // Tab 1: Create Package Studio View
  Widget _buildCreatePackageView(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.add_circle_outline,
                  color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Text(
                'Package Creator Studio',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Text('Package Title',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          TextFormField(
            controller: _packageTitleController,
            decoration: InputDecoration(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.borderLight),
              ),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Category',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _packageCategory,
                      isExpanded: true,
                      items: ['Economy', 'Standard', 'Premium', 'Deluxe']
                          .map((c) =>
                              DropdownMenuItem(value: c, child: Text(c)))
                          .toList(),
                      onChanged: (val) =>
                          setState(() => _packageCategory = val!),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Hotel Category',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _hotelStars,
                      isExpanded: true,
                      items: ['3★ Hotel', '4★ Hotel', '5★ Luxury Hotel']
                          .map((h) =>
                              DropdownMenuItem(value: h, child: Text(h)))
                          .toList(),
                      onChanged: (val) => setState(() => _hotelStars = val!),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Price per Pilgrim',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _priceController,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Group Seats',
                        style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _seatsController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          const Text('Inclusions Included',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: const [
              Chip(label: Text('✈ Flight Included'), backgroundColor: AppColors.islamicMist),
              Chip(label: Text('📄 E-Visa Processing'), backgroundColor: AppColors.islamicMist),
              Chip(label: Text('🏨 Hotel Stay'), backgroundColor: AppColors.islamicMist),
              Chip(label: Text('🍱 3 Meals Daily'), backgroundColor: AppColors.islamicMist),
              Chip(label: Text('🕌 Guided Ziyarat'), backgroundColor: AppColors.islamicMist),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    backgroundColor: AppColors.primary,
                    content:
                        Text('Package Published Successfully to UmrahaGo Marketplace!'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Publish Package to Market',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Tab 2: AI Visa & Passport Scanner View
  Widget _buildScanVisaView(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.document_scanner_outlined,
                  color: AppColors.primary, size: 22),
              SizedBox(width: 8),
              Text(
                'AI Passport & Visa Scanner',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Simulated Viewfinder Scanner Frame
          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              color: const Color(0xFF071F17),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.royalGold, width: 2),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.crop_free_rounded,
                        color: AppColors.royalGold, size: 56),
                    SizedBox(height: 8),
                    Text(
                      'Align Pilgrim Passport Inside Frame',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),

                if (_isScanning)
                  const Positioned(
                    top: 20,
                    left: 20,
                    right: 20,
                    child: LinearProgressIndicator(
                      color: AppColors.royalGold,
                      backgroundColor: Colors.white12,
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _isScanning = true;
                });
                Future.delayed(const Duration(milliseconds: 1500), () {
                  if (mounted) {
                    setState(() {
                      _isScanning = false;
                      _scannedSuccess = true;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF16A34A),
                        content: Text('Passport Extracted Successfully!'),
                      ),
                    );
                  }
                });
              },
              icon: const Icon(Icons.camera_alt_outlined, color: AppColors.primary),
              label: const Text(
                'Capture & Scan Passport',
                style: TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),

          if (_scannedSuccess) ...[
            const SizedBox(height: 18),
            const Text(
              'Extracted Pilgrim Details',
              style: TextStyle(
                color: AppColors.primary,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            _buildScannedDetailRow('Pilgrim Name', 'Farhan Ahmed Qureshi'),
            _buildScannedDetailRow('Passport Number', 'Z8921043'),
            _buildScannedDetailRow('Date of Birth', '14 May 1988'),
            _buildScannedDetailRow('Passport Expiry', '12 Oct 2032'),
            _buildScannedDetailRow('Nationality', 'Indian'),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: AppColors.primary,
                      content:
                          Text('E-Visa Application Submitted for Processing!'),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  'Submit Pilgrim for E-Visa',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildScannedDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5)),
          Text(value,
              style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // Agent Login / Onboarding Starter View
  Widget _buildAgentLoginView() {
    return Container(
      color: AppColors.primary,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CrescentMosqueLogo(size: 80),
              const SizedBox(height: 16),
              const Text(
                'UmrahaGo Agent Portal',
                style: TextStyle(
                    color: AppColors.royalGold,
                    fontSize: 26,
                    fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                'Grow your agency & manage group Umrah bookings.',
                style: TextStyle(color: Colors.white70, fontSize: 13),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isLoggedIn = true;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.royalGold,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Demo Login as Verified Agent',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEnquiriesModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentEnquiriesScreen(userData: widget.userData),
      ),
    );
  }

  void _showAllLeadsModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentLeadsScreen(userData: widget.userData),
      ),
    );
  }

  void _showAllBookingsModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentBookingsScreen(userData: widget.userData),
      ),
    );
  }

  void _showStateViewsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      HugeIcon(
                        icon: HugeIcons.strokeRoundedEye,
                        color: Color(0xFFEA580C),
                        size: 22.0,
                      ),
                      SizedBox(width: 8),
                      Text(
                        'State-Wise Package Views',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: Color(0xFF6B7280), size: 20),
                    onPressed: () => Navigator.pop(modalContext),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _stateViewsList.isEmpty
                  ? const Center(
                      child: Text('No state views data available yet.',
                          style: TextStyle(color: Color(0xFF64756A))),
                    )
                  : Column(
                      children: _stateViewsList.map((st) {
                        final stateName = st['state_name'] ?? 'State';
                        final views =
                            int.tryParse(st['views_count'].toString()) ?? 0;
                        final pct = _totalPackageViews > 0
                            ? (views / _totalPackageViews * 100)
                                .toStringAsFixed(1)
                            : '0.0';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFFD8A8)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.map_rounded,
                                      color: Color(0xFFEA580C), size: 18),
                                  const SizedBox(width: 10),
                                  Text(
                                    stateName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF173B2B),
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    '$views Views',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFEA580C),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                          color: const Color(0xFFFFD8A8)),
                                    ),
                                    child: Text(
                                      '$pct%',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFB45309),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
            ],
          ),
        );
      },
    );
  }
}

// 3D Animated Live Tag (Black background, White text, Pulsing 3D Red Dot)
class _Animated3DLiveTag extends StatefulWidget {
  const _Animated3DLiveTag();

  @override
  State<_Animated3DLiveTag> createState() => _Animated3DLiveTagState();
}

class _Animated3DLiveTagState extends State<_Animated3DLiveTag>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black, // Background in Black
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white.withOpacity(0.22),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.40),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 3D Red Colored Dot Animating
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0xFFFF5252), // Bright 3D Red core
                    Color(0xFFDC2626), // Dark Red edge
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF4444).withOpacity(0.85),
                    blurRadius: 6,
                    spreadRadius: 1.5,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white, // Text in White
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
