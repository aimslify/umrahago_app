import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/staggered_animated_item.dart';
import '../widgets/agent_dashboard_header.dart';
import '../widgets/agent_glass_metric_card.dart';
import '../widgets/agent_new_booking_modal.dart';
import '../widgets/agent_quick_action_button.dart';
import '../widgets/agent_subscription_banner.dart';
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
import 'agent_registration_screen.dart';
import 'create_package_screen.dart';

typedef JsonMap = Map<String, dynamic>;

class AgentDashboardScreen extends StatefulWidget {
  final VoidCallback? onSwitchToPilgrimMode;
  final JsonMap? userData;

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
  AnimationController? _cardAnimController;
  late Razorpay _razorpay;

  bool _isLoadingAgentData = true;
  bool _isProcessingPayment = false;
  String? _pendingRazorpayOrderId;

  JsonMap? _agencyProfile;
  int _openEnquiriesCount = 0;
  int _totalLeadsCount = 0;
  int _activeBookingsCount = 0;
  int _totalPackagesCount = 0;
  int _activePackagesCount = 0;
  int _draftPackagesCount = 0;

  List<JsonMap> _agentTopPackages = <JsonMap>[];

  @override
  void initState() {
    super.initState();
    _agencyProfile = widget.userData;
    _initAnimation();
    _initRazorpay();
    _loadLiveAgentData();
  }

  void _initRazorpay() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handleRazorpaySuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handleRazorpayError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void _initAnimation() {
    _cardAnimController ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _razorpay.clear();
    _cardAnimController?.dispose();
    super.dispose();
  }

  bool get _isKycApproved =>
      (_agencyProfile?['verification_status'] ??
          widget.userData?['verification_status'] ??
          'Approved') ==
          'Approved';

  AgentPlanState get _planState =>
      AgentPlanState.fromAgencyJson(_agencyProfile ?? widget.userData);

  String get _liveAgentName {
    final agencyName = (_agencyProfile?['agency_name'] ??
        widget.userData?['agency_name'] ??
        '')
        .toString()
        .trim();
    if (agencyName.isNotEmpty) return agencyName;

    final ownerName =
    (_agencyProfile?['owner_name'] ?? widget.userData?['full_name'] ?? '')
        .toString()
        .trim();
    if (ownerName.isNotEmpty) return ownerName;

    return 'UmrahaGo Partner';
  }

  String get _agencyCode => (_agencyProfile?['agency_code'] ??
      widget.userData?['agency_code'] ??
      'UGA1001')
      .toString();

  Future<void> _loadLiveAgentData() async {
    setState(() => _isLoadingAgentData = true);

    final results = await Future.wait<dynamic>([
      ApiService.fetchAgentProfile(),
      ApiService.fetchAgentDashboardData(),
      ApiService.fetchAgentOwnPackages(),
      ApiService.fetchBookings(),
    ]);

    if (!mounted) return;

    final JsonMap? freshProfile =
    results[0] is Map ? JsonMap.from(results[0] as Map) : null;
    final JsonMap? dashboard =
    results[1] is Map ? JsonMap.from(results[1] as Map) : null;
    final List<dynamic> ownPackages =
    results[2] is List ? (results[2] as List<dynamic>) : const [];
    final List<dynamic> bookings =
    results[3] is List ? (results[3] as List<dynamic>) : const [];

    final rawDashAgency = dashboard?['agency'];
    final rawStats = dashboard?['stats'];
    final JsonMap? dashAgency =
    rawDashAgency is Map ? JsonMap.from(rawDashAgency) : null;
    final JsonMap? stats = rawStats is Map ? JsonMap.from(rawStats) : null;

    final JsonMap mergedAgency = <String, dynamic>{
      ...?widget.userData,
      ...?dashAgency,
      ...?freshProfile,
    };

    int computedActivePkgs = 0;
    int computedDraftPkgs = 0;
    final List<JsonMap> computedPackages = <JsonMap>[];

    for (final pkg in ownPackages) {
      if (pkg is! Map) continue;
      final pkgStatus =
      (pkg['status'] ?? pkg['package_status'] ?? '').toString();
      if (pkgStatus == 'Published') {
        computedActivePkgs++;
      } else if (pkgStatus == 'Draft') {
        computedDraftPkgs++;
      }

      final pkgId = pkg['package_id'] ?? pkg['id'];
      int seatsBooked = 0;
      for (final b in bookings) {
        if (b is Map &&
            b['package_id'] == pkgId &&
            b['booking_status'] != 'Cancelled') {
          seatsBooked += int.tryParse('${b['seats_booked'] ?? 1}') ?? 1;
        }
      }
      computedPackages.add(<String, dynamic>{
        'id': pkgId,
        'title':
        (pkg['pkg_name'] ?? pkg['title'] ?? 'Umrah Package').toString(),
        'duration_days': int.tryParse(
            '${pkg['trip_duration'] ?? pkg['duration_days'] ?? 15}') ??
            15,
        'cover_image_url':
        ApiService.getImageUrl(pkg['banner_image_url']?.toString()),
        'computed_bookings': seatsBooked,
      });
    }

    computedPackages.sort(
          (a, b) =>
          (b['computed_bookings'] as int).compareTo(a['computed_bookings'] as int),
    );

    setState(() {
      _agencyProfile = mergedAgency.isNotEmpty ? mergedAgency : widget.userData;
      _totalPackagesCount =
          int.tryParse('${stats?['total_packages'] ?? ownPackages.length}') ??
              ownPackages.length;
      _activePackagesCount = int.tryParse(
          '${stats?['active_packages'] ?? computedActivePkgs}') ??
          computedActivePkgs;
      _draftPackagesCount =
          int.tryParse('${stats?['draft_packages'] ?? computedDraftPkgs}') ??
              computedDraftPkgs;
      _openEnquiriesCount = int.tryParse(
          '${stats?['active_enquiries'] ?? stats?['total_enquiries'] ?? 0}') ??
          0;
      _totalLeadsCount = int.tryParse('${stats?['total_leads'] ?? 0}') ?? 0;
      _activeBookingsCount =
          int.tryParse('${stats?['total_bookings'] ?? bookings.length}') ?? 0;
      _agentTopPackages = computedPackages;
      _isLoadingAgentData = false;
    });
  }

  // ===========================================================================
  // SUBSCRIPTION RENEWAL FLOW (Uses ApiService with Auto-Host Fallback)
  // ===========================================================================
  void _openSubscriptionRenewalSheet() {
    final plan = _planState;
    final utrController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F2EC),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Partner Monthly License • ${plan.formattedPrice}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            plan.isExpired
                                ? 'Activates 1 full calendar month from today'
                                : 'Stacks +1 calendar month onto ${plan.formattedExpiryDate} (0 days lost)',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isProcessingPayment
                        ? null
                        : () {
                      Navigator.pop(sheetCtx);
                      _startOnlineSubscriptionCheckout();
                    },
                    icon: const Icon(Icons.bolt_rounded, size: 20),
                    label: Text(
                      'Pay ${plan.formattedPrice} Instant Online (UPI / Card)',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Row(
                  children: [
                    Expanded(child: Divider()),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        'OR SUBMIT OFFLINE UPI / BANK UTR',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    Expanded(child: Divider()),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: utrController,
                        decoration: InputDecoration(
                          hintText: 'Enter 12-digit UPI UTR / Bank Ref',
                          hintStyle: const TextStyle(fontSize: 12),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 13,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () {
                        final utr = utrController.text.trim();
                        if (utr.isEmpty) return;
                        Navigator.pop(sheetCtx);
                        _submitOfflineUtrReference(utr);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD97706),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Submit UTR',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _startOnlineSubscriptionCheckout() async {
    setState(() => _isProcessingPayment = true);
    try {
      // planId: 0 -> Backend auto-selects active monthly plan & applies custom_monthly_price_inr if set
      final data = await ApiService.createSubscriptionOrder(0);
      if (data == null || data['success'] != true) {
        if (!mounted) return;
        setState(() => _isProcessingPayment = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text(
              ApiService.lastError.isNotEmpty
                  ? ApiService.lastError
                  : 'Unable to initialize subscription order.',
            ),
          ),
        );
        return;
      }

      final orderId = (data['order_id'] ?? '').toString();
      _pendingRazorpayOrderId = orderId;

      if (data['mode'] == 'local_mock') {
        await _verifyOrderOnBackend(
          orderId: orderId,
          paymentId: 'pay_mock_${DateTime.now().millisecondsSinceEpoch}',
          signature: 'mock_hmac_verified',
        );
        return;
      }

      final options = <String, dynamic>{
        'key': data['razorpay_key_id'],
        'amount': data['amount_paise'],
        'name': 'UmrahaGo Partner',
        'description':
        (data['plan_name'] ?? 'Monthly Partner License').toString(),
        'order_id': orderId,
        'prefill': {
          'contact': (data['mobile'] ?? '').toString(),
          'name': (data['agency_name'] ?? _liveAgentName).toString(),
        },
        'theme': {'color': '#064E3B'},
      };
      _razorpay.open(options);
    } catch (_) {
      if (!mounted) return;
      setState(() => _isProcessingPayment = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFDC2626),
          content: Text('Network error starting payment. Please try again.'),
        ),
      );
    }
  }

  Future<void> _submitOfflineUtrReference(String utr) async {
    final ok = await ApiService.submitOfflineSubscriptionUtr(
      planId: 0,
      transactionRef: utr,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ok ? AppColors.primary : const Color(0xFFDC2626),
        content: Text(
          ok
              ? 'Payment reference submitted! Super Admin will verify and activate shortly.'
              : (ApiService.lastError.isNotEmpty
              ? ApiService.lastError
              : 'Could not submit UTR reference. Check connection.'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
      ),
    );
  }

  Future<void> _verifyOrderOnBackend({
    required String orderId,
    required String paymentId,
    required String signature,
  }) async {
    setState(() => _isProcessingPayment = true);
    final verified = await ApiService.verifySubscriptionPayment(
      razorpayOrderId: orderId,
      razorpayPaymentId: paymentId,
      razorpaySignature: signature,
    );
    if (!mounted) return;
    setState(() => _isProcessingPayment = false);

    if (verified != null && verified['success'] == true) {
      await _loadLiveAgentData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          content: Text(
            'Subscription Active until ${verified['subscription_expiry']}! Package creation unlocked.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Payment verification pending. Webhook will sync shortly.',
          ),
        ),
      );
    }
  }

  Future<void> _handleRazorpaySuccess(PaymentSuccessResponse response) async {
    await _verifyOrderOnBackend(
      orderId: response.orderId ?? _pendingRazorpayOrderId ?? '',
      paymentId: response.paymentId ?? '',
      signature: response.signature ?? '',
    );
  }

  void _handleRazorpayError(PaymentFailureResponse response) {
    if (!mounted) return;
    setState(() => _isProcessingPayment = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFDC2626),
        content: Text(
          'Payment failed or cancelled: ${response.message ?? 'Please try again'}',
        ),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Selected wallet: ${response.walletName ?? ''}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;
    final plan = _planState;
    final isCreateLocked = _isKycApproved && plan.isPackageCreationLocked;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadLiveAgentData,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          slivers: [
            SliverPersistentHeader(
              pinned: true,
              delegate: AgentDashboardSliverHeaderDelegate(
                agentName: '$_liveAgentName ($_agencyCode)',
                topPadding: topPadding,
                notificationCount: _openEnquiriesCount,
                onNotificationTap: _loadLiveAgentData,
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_isLoadingAgentData && !_isKycApproved) ...[
                      _buildKycStatusBanner(),
                      const SizedBox(height: 12),
                    ],
                    if (!_isLoadingAgentData && _isKycApproved)
                      AgentSubscriptionBanner(
                        agencyData: _agencyProfile ?? widget.userData,
                        onRenewTap: _openSubscriptionRenewalSheet,
                      ),
                    StaggeredAnimatedItem(
                      index: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.layers_rounded,
                                color: Color(0xFF16A34A),
                                size: 22,
                              ),
                              const SizedBox(width: 6),
                              Container(
                                height: 18,
                                width: 2.5,
                                color: const Color(0xFFD4AF37),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Overview ($_activePackagesCount Live • $_draftPackagesCount Draft)',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 15.5,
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
                    StaggeredAnimatedItem(
                      index: 1,
                      child: _isLoadingAgentData
                          ? const AgentMetricsShimmer()
                          : Row(
                        children: [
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
                          Expanded(
                            child: AgentGlassMetricCard(
                              title: 'Leads',
                              value: _totalLeadsCount.toString(),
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
                          Expanded(
                            child: AgentGlassMetricCard(
                              title: 'Bookings',
                              value: _activeBookingsCount.toString(),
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
                    StaggeredAnimatedItem(
                      index: 2,
                      child: TodaysTaskBannerCard(
                        onCallbacksTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgentCallbacksScreen(
                                userData: _agencyProfile,
                              ),
                            ),
                          );
                        },
                        onActionDocsTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgentActionDocsScreen(
                                userData: _agencyProfile,
                              ),
                            ),
                          );
                        },
                        onPaymentDueTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgentPaymentDueScreen(
                                userData: _agencyProfile,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    StaggeredAnimatedItem(
                      index: 3,
                      child: ActionRequiredBannerCard(
                        onPendingTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgentPendingFollowupsScreen(
                                userData: _agencyProfile,
                              ),
                            ),
                          );
                        },
                        onActionTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgentActionRequiredScreen(
                                userData: _agencyProfile,
                              ),
                            ),
                          );
                        },
                        onOverdueTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => AgentOverdueScreen(
                                userData: _agencyProfile,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 14),
                    StaggeredAnimatedItem(
                      index: 4,
                      child: Row(
                        children: [
                          AgentQuickActionButton(
                            title: isCreateLocked
                                ? 'Unlock Packages'
                                : 'Create Package',
                            icon: isCreateLocked
                                ? Icons.lock_open_rounded
                                : Icons.add_rounded,
                            bgColor: isCreateLocked
                                ? const Color(0xFFFEF2F2)
                                : const Color(0xFFE8F2EC),
                            textColor: isCreateLocked
                                ? const Color(0xFF991B1B)
                                : const Color(0xFF064E3B),
                            iconColor: isCreateLocked
                                ? const Color(0xFFDC2626)
                                : const Color(0xFF064E3B),
                            borderColor: isCreateLocked
                                ? const Color(0xFFFCA5A5)
                                : const Color(0xFF86EFAC),
                            onTap: () => _handleCreatePackageTap(context),
                          ),
                          const SizedBox(width: 10),
                          AgentQuickActionButton(
                            title: 'New Referral Booking',
                            icon: Icons.confirmation_number_rounded,
                            bgColor: const Color(0xFFFEF3C7),
                            textColor: const Color(0xFFB45309),
                            iconColor: const Color(0xFFD97706),
                            borderColor: const Color(0xFFFDE68A),
                            onTap: () async {
                              showAgentNewBookingModal(context);
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    StaggeredAnimatedItem(
                      index: 5,
                      child: TopPackagesByBookingsSection(
                        agentTopPackages: List.from(_agentTopPackages),
                      ),
                    ),
                    const SizedBox(height: 90),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKycStatusBanner() {
    final status =
    (_agencyProfile?['verification_status'] ?? 'Draft').toString();
    final isPending = status == 'Pending_Review';
    final reason = (_agencyProfile?['rejection_reason'] ?? '').toString();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFCD34D), width: 1.2),
      ),
      child: Row(
        children: [
          Icon(
            isPending
                ? Icons.hourglass_top_rounded
                : Icons.verified_user_outlined,
            color: const Color(0xFFB45309),
            size: 26,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPending
                      ? 'Agency KYC Under Super Admin Review'
                      : (status == 'Rejected'
                      ? 'KYC Revision Needed'
                      : (reason.isNotEmpty
                      ? 'Additional Information Requested'
                      : 'Complete 3-Step Agency KYC')),
                  style: const TextStyle(
                    color: Color(0xFF92400E),
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isPending
                      ? 'We are verifying your documents & office video. Pull down to refresh status.'
                      : (reason.isNotEmpty
                      ? reason
                      : 'Upload agency details, GST/legal doc & office video to publish packages.'),
                  style: const TextStyle(
                    color: Color(0xFFB45309),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          if (!isPending) ...[
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AgentRegistrationScreen(),
                  ),
                ).then((_) => _loadLiveAgentData());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFB45309),
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                minimumSize: Size.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Complete KYC',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _handleCreatePackageTap(BuildContext context) {
    if (!_isKycApproved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB45309),
          content: Text(
            'Agency KYC must be Approved by Super Admin before publishing packages.',
          ),
        ),
      );
      return;
    }

    if (_planState.isPackageCreationLocked) {
      _openSubscriptionRenewalSheet();
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            CreatePackageScreen(userData: _agencyProfile ?? widget.userData),
      ),
    ).then((_) => _loadLiveAgentData());
  }

  void _showEnquiriesModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentEnquiriesScreen(userData: _agencyProfile),
      ),
    ).then((_) => _loadLiveAgentData());
  }

  void _showAllLeadsModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentLeadsScreen(userData: _agencyProfile),
      ),
    ).then((_) => _loadLiveAgentData());
  }

  void _showAllBookingsModal(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AgentBookingsScreen(userData: _agencyProfile),
      ),
    ).then((_) => _loadLiveAgentData());
  }
}