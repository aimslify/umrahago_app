import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/crescent_mosque_logo.dart';
import '../../widgets/umrah_app_bar.dart';
import '../widgets/ai_suggestions_card.dart';
import '../widgets/bookings_trend_chart.dart';
import 'create_package_screen.dart';

class AgentDashboardScreen extends StatefulWidget {
  final VoidCallback? onSwitchToPilgrimMode;

  const AgentDashboardScreen({super.key, this.onSwitchToPilgrimMode});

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

  @override
  void initState() {
    super.initState();
    _initAnimation();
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
            // Glassy Agent Agency Summary Card (Without Pilgrim View button)
            _buildAgencySummaryPill(),

            const SizedBox(height: 18),

            // Section Title Showing Current Month Name & Year (e.g. August 2026 Overview)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$currentMonthName $currentYear Overview',
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const _Animated3DLiveTag(),
              ],
            ),

            const SizedBox(height: 10),

            // 1. THREE Sleek Glassmorphism Metric Cards (Enquiries, Bookings & Package Views)
            Row(
              children: [
                // Card 1: Enquiries Count (Glass Golden Honey)
                Expanded(
                  child: _buildGlassMetricCard(
                    animation: _cardScaleAnimation,
                    badge: 'ENQUIRIES',
                    value: '48 Leads',
                    subtitle: '+12% this week',
                    icon: HugeIcons.strokeRoundedMail01,
                    accentColor: const Color(0xFFB45309), // Dark Golden Rod
                    glassGradientColors: [
                      const Color(0xFFFEF9C3).withOpacity(0.88),
                      const Color(0xFFFEF08A).withOpacity(0.60),
                    ],
                    borderColor: const Color(0xFFFDE047).withOpacity(0.85),
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 8),

                // Card 2: Bookings Count (Glass Indigo Mist)
                Expanded(
                  child: _buildGlassMetricCard(
                    animation: _cardScaleAnimation,
                    badge: 'BOOKINGS',
                    value: '32 Active',
                    subtitle: '28 Confirmed',
                    icon: HugeIcons.strokeRoundedCheckmarkSquare01,
                    accentColor: const Color(0xFF4338CA), // Deep Indigo Blue
                    glassGradientColors: [
                      const Color(0xFFEEF2FF).withOpacity(0.88),
                      const Color(0xFFE0E7FF).withOpacity(0.60),
                    ],
                    borderColor: const Color(0xFFC7D2FE).withOpacity(0.85),
                    onTap: () {},
                  ),
                ),
                const SizedBox(width: 8),

                // Card 3: Package Views (Glass Apricot Peach)
                Expanded(
                  child: _buildGlassMetricCard(
                    animation: _cardScaleAnimation,
                    badge: 'VIEWS',
                    value: '1,240 Views',
                    subtitle: '+28% this month',
                    icon: HugeIcons.strokeRoundedEye,
                    accentColor: const Color(0xFFEA580C), // Deep Apricot Orange
                    glassGradientColors: [
                      const Color(0xFFFFF3E0).withOpacity(0.88),
                      const Color(0xFFFFE0B2).withOpacity(0.60),
                    ],
                    borderColor: const Color(0xFFFFD8A8).withOpacity(0.85),
                    onTap: () {},
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // 2. Quick Actions Section with Unique Non-Repeating Acoustic Colors
            const Text(
              'Quick Actions',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                // Quick Action 1: Create Package (Soft Fresh Mint)
                _buildQuickActionCard(
                  icon: HugeIcons.strokeRoundedLuggage01,
                  title: 'Create\nPackage',
                  bgColor: const Color(0xFFE8F2EC),
                  iconColor: const Color(0xFF064E3B),
                  borderColor: const Color(0xFF86EFAC),
                  onTap: () {
                    _showCreatePackageModal(context);
                  },
                ),
                const SizedBox(width: 8),

                // Quick Action 2: Scan Passport (Soft Apricot Peach)
                _buildQuickActionCard(
                  icon: HugeIcons.strokeRoundedQrCode,
                  title: 'Scan\nPassport',
                  bgColor: const Color(0xFFFFF3E0),
                  iconColor: const Color(0xFFEA580C),
                  borderColor: const Color(0xFFFFD8A8),
                  onTap: () {
                    _showScanVisaModal(context);
                  },
                ),
                const SizedBox(width: 8),

                // Quick Action 3: New Booking (Soft Ice Sky Blue)
                _buildQuickActionCard(
                  icon: HugeIcons.strokeRoundedTicket01,
                  title: 'New\nBooking',
                  bgColor: const Color(0xFFE0F2FE),
                  iconColor: const Color(0xFF0284C7),
                  borderColor: const Color(0xFFBAE6FD),
                  onTap: () {
                    _showNewBookingModal(context);
                  },
                ),
              ],
            ),

            const SizedBox(height: 22),

            // 3. Performance Analytics Section Below Quick Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Analytics Spikes',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                // Month & Year Dropdown Filters
                Row(
                  children: [
                    // Month Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedAnalyticsMonth,
                          icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.primary),
                          isDense: true,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          items: _analyticsMonths.map((m) {
                            return DropdownMenuItem(
                                value: m, child: Text(m));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(
                                  () => _selectedAnalyticsMonth = val);
                            }
                          },
                        ),
                      ),
                    ),

                    const SizedBox(width: 6),

                    // Year Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedAnalyticsYear,
                          icon: const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.primary),
                          isDense: true,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                          ),
                          items: _analyticsYears.map((y) {
                            return DropdownMenuItem(
                                value: y, child: Text(y));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setState(
                                  () => _selectedAnalyticsYear = val);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Bookings Trend Chart (Soft Acoustic Royal Blue Tint Card)
            const BookingsTrendChart(),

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

  // Beautiful & Glassy Agent Agency Profile Card (Without Pilgrim View button)
  Widget _buildAgencySummaryPill() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFFE3F5EC).withOpacity(0.92),
                const Color(0xFFD1E7D5).withOpacity(0.68),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withOpacity(0.95),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                blurRadius: 4,
                offset: const Offset(-2, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Glossy Agency Sphere Icon with Gold Ring
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppColors.royalGold,
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.30),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.business_center_rounded,
                    color: AppColors.royalGold,
                    size: 26,
                  ),
                ),
              ),
              const SizedBox(width: 14),

              // Agency Name, ID & Verification Badges Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Text(
                          'Al-Hidayah Travels',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.1,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.verified_rounded,
                          color: Color(0xFF16A34A),
                          size: 18,
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    const Text(
                      'Agent ID: AGT-88219 • Verified Partner',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Status Badges Row
                    Row(
                      children: [
                        // Rating Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: const Color(0xFFFDE68A), width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.star_rounded,
                                color: Color(0xFFD97706),
                                size: 12,
                              ),
                              SizedBox(width: 3),
                              Text(
                                '4.9 (120+ Reviews)',
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 6),

                        // Active Status Pill
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: const Color(0xFF86EFAC), width: 1),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.circle,
                                color: Color(0xFF16A34A),
                                size: 7,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Active Partner',
                                style: TextStyle(
                                  color: Color(0xFF15803D),
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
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
            ],
          ),
        ),
      ),
    );
  }

  // Enhanced Glassmorphism Metric Card Widget
  Widget _buildGlassMetricCard({
    Animation<double>? animation,
    required String badge,
    required String value,
    required String subtitle,
    required dynamic icon,
    required Color accentColor,
    required List<Color> glassGradientColors,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    final cardWidget = AnimatedTouchCard(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: glassGradientColors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: borderColor, width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                BoxShadow(
                  color: Colors.white.withOpacity(0.7),
                  blurRadius: 3,
                  offset: const Offset(-1, -1),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Badge & Glossy Icon Sphere
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: accentColor.withOpacity(0.3),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.18),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: HugeIcon(icon: icon, color: accentColor, size: 15.0),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.75),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: accentColor.withOpacity(0.30)),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            badge,
                            style: TextStyle(
                              color: accentColor,
                              fontSize: 8.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Main Metric Value
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      height: 1.1,
                    ),
                  ),
                ),

                const SizedBox(height: 3),

                // Subtitle Line
                Row(
                  children: [
                    Icon(
                      Icons.trending_up_rounded,
                      color: accentColor,
                      size: 12,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        subtitle,
                        style: TextStyle(
                          color: accentColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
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
        ),
      ),
    );

    if (animation != null) {
      return ScaleTransition(
        scale: animation,
        child: cardWidget,
      );
    }
    return cardWidget;
  }

  // Quick Action Card with Acoustic Color Palette & HugeIcons
  Widget _buildQuickActionCard({
    required dynamic icon,
    required String title,
    required Color bgColor,
    required Color iconColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: AnimatedTouchCard(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: iconColor.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Clean Circular Icon Sphere
              Container(
                width: 38,
                height: 38,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: HugeIcon(
                    icon: icon,
                    color: iconColor,
                    size: 20.0,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    height: 1.15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCreatePackageModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreatePackageScreen(),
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
                'UmrahaGo Partner Portal',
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
