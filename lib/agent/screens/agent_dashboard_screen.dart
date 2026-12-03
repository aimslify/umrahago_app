import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/crescent_mosque_logo.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/staggered_animated_item.dart';
import '../widgets/agent_dashboard_header.dart';
import '../widgets/agent_glass_metric_card.dart';
import '../widgets/agent_new_booking_modal.dart';
import '../widgets/agent_quick_action_button.dart';
import '../widgets/agent_task_banners.dart';
import '../widgets/agent_top_packages_card.dart';
import 'agent_action_docs_screen.dart';
import 'agent_action_required_screen.dart';
import 'agent_bookings_screen.dart';
import 'agent_callbacks_screen.dart';
import 'agent_enquiries_screen.dart';
import 'agent_leads_screen.dart';
import 'agent_overdue_screen.dart';
import 'agent_payment_due_screen.dart';
import 'agent_pending_followups_screen.dart';
import 'create_package_screen.dart';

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

  // Real-Time Agent Dashboard Metrics
  bool _isLoadingAgentData = true;
  int _openEnquiriesCount = 48;
  int _activeBookingsCount = 32;

  List<dynamic> _leadsList = [];
  List<dynamic> _bookingsList = [];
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
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    if (_cardAnimController == null) {
      _initAnimation();
    }

    if (!_isLoggedIn) {
      return _buildAgentLoginView();
    }

    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // 1. Collapsible & Sticky Glassmorphism Header Bar (Pushed below top safe area status bar)
          SliverPersistentHeader(
            pinned: true,
            delegate: AgentDashboardSliverHeaderDelegate(
              agentName: _liveAgentName,
              topPadding: topPadding,
              notificationCount: 3,
              onNotificationTap: () {},
            ),
          ),

          // 2. Dashboard Body Content
          SliverToBoxAdapter(
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Section Title: Active Package Overview + LIVE Tag
                  StaggeredAnimatedItem(
                    index: 0,
                    child: Row(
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
                        const Animated3DLiveTag(),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // 2. THREE Sleek Pastel Glass Metric Cards
                  StaggeredAnimatedItem(
                    index: 1,
                    child: _isLoadingAgentData
                        ? const AgentMetricsShimmer()
                        : Row(
                            children: [
                              // Card 1: Enquiries
                              Expanded(
                                child: AgentGlassMetricCard(
                                  title: 'Enquiries',
                                  value: _openEnquiriesCount.toString(),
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

                              // Card 2: Leads
                              Expanded(
                                child: AgentGlassMetricCard(
                                  title: 'Leads',
                                  value: _leadsList.isNotEmpty
                                      ? _leadsList.length.toString()
                                      : '86',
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

                              // Card 3: Bookings
                              Expanded(
                                child: AgentGlassMetricCard(
                                  title: 'Bookings',
                                  value: _bookingsList.isNotEmpty
                                      ? _bookingsList.length.toString()
                                      : _activeBookingsCount.toString(),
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
                  ),

                  const SizedBox(height: 14),

                  // 3. Today's Task Green Banner Card
                  StaggeredAnimatedItem(
                    index: 2,
                    child: TodaysTaskBannerCard(
                      onCallbacksTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgentCallbacksScreen(
                                userData: widget.userData),
                          ),
                        );
                      },
                      onActionDocsTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgentActionDocsScreen(
                                userData: widget.userData),
                          ),
                        );
                      },
                      onPaymentDueTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgentPaymentDueScreen(
                                userData: widget.userData),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4. Action Required Orange Banner Card
                  StaggeredAnimatedItem(
                    index: 3,
                    child: ActionRequiredBannerCard(
                      onPendingTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgentPendingFollowupsScreen(
                                userData: widget.userData),
                          ),
                        );
                      },
                      onActionTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgentActionRequiredScreen(
                                userData: widget.userData),
                          ),
                        );
                      },
                      onOverdueTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => AgentOverdueScreen(
                                userData: widget.userData),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 5. Create Package & New Booking Action Cards
                  StaggeredAnimatedItem(
                    index: 4,
                    child: Row(
                      children: [
                        // Action 1: Create Package
                        AgentQuickActionButton(
                          title: 'Create Package',
                          icon: Icons.add_rounded,
                          bgColor: const Color(0xFFE8F2EC),
                          textColor: const Color(0xFF064E3B),
                          iconColor: const Color(0xFF064E3B),
                          borderColor: const Color(0xFF86EFAC),
                          onTap: () => _showCreatePackageModal(context),
                        ),
                        const SizedBox(width: 10),

                        // Action 2: New Booking
                        AgentQuickActionButton(
                          title: 'New Booking',
                          icon: Icons.confirmation_number_rounded,
                          bgColor: const Color(0xFFFEF3C7),
                          textColor: const Color(0xFFB45309),
                          iconColor: const Color(0xFFD97706),
                          borderColor: const Color(0xFFFDE68A),
                          onTap: () => showAgentNewBookingModal(context),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  // 6. Top Packages Section
                  StaggeredAnimatedItem(
                    index: 5,
                    child: TopPackagesByBookingsSection(
                        agentTopPackages: _agentTopPackages),
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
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

  void _showCreatePackageModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreatePackageScreen(userData: widget.userData),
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
}
