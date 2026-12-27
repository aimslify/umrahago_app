import 'dart:ui';
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../widgets/agent_subscription_banner.dart';

typedef JsonMap = Map<String, dynamic>;

class AgentDashboardScreen extends StatefulWidget {
  final JsonMap? userData;
  final VoidCallback? onMenuTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onOpenPackages;
  final VoidCallback? onOpenEnquiries;
  final VoidCallback? onOpenLeads;
  final VoidCallback? onOpenBookings;
  final VoidCallback? onOpenCreatePackage;

  const AgentDashboardScreen({
    super.key,
    this.userData,
    this.onMenuTap,
    this.onNotificationTap,
    this.onOpenPackages,
    this.onOpenEnquiries,
    this.onOpenLeads,
    this.onOpenBookings,
    this.onOpenCreatePackage,
  });

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> {
  // Exact Palette matching the UmrahaGO Agent Dashboard Mockup
  static const Color _bgCream = Color(0xFFFCF8F0);
  static const Color _emeraldDark = Color(0xFF064E3B);
  static const Color _emeraldMid = Color(0xFF047857);
  static const Color _goldPrimary = Color(0xFFD97706);
  static const Color _goldDark = Color(0xFF92400E);
  static const Color _textInk = Color(0xFF0F172A);
  static const Color _textMuted = Color(0xFF64748B);

  bool _isLoading = true;
  JsonMap _agency = {};
  JsonMap _stats = {};
  List<JsonMap> _packages = [];
  List<JsonMap> _topPackages = [];

  @override
  void initState() {
    super.initState();
    ApiService.agentCrmVersion.addListener(_onCrmUpdated);
    _loadDashboard();
  }

  @override
  void dispose() {
    ApiService.agentCrmVersion.removeListener(_onCrmUpdated);
    super.dispose();
  }

  void _onCrmUpdated() {
    if (mounted) _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    if (_agency.isEmpty && mounted) {
      setState(() => _isLoading = true);
    }

    final data = await ApiService.fetchAgentDashboardData();
    if (!mounted) return;

    if (data != null && data['success'] == true) {
      final rawPkgs = (data['packages'] as List?) ?? [];
      final rawTop = (data['top_packages'] as List?) ?? [];
      setState(() {
        _agency = JsonMap.from((data['agency'] as Map?) ?? {});
        _stats = JsonMap.from((data['stats'] as Map?) ?? {});
        _packages =
            rawPkgs.whereType().map((e) => JsonMap.from(e)).toList();
        _topPackages =
            rawTop.whereType().map((e) => JsonMap.from(e)).toList();
        if (_topPackages.isEmpty && _packages.isNotEmpty) {
          _topPackages = _packages.take(3).toList();
        }
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  String _currentMonthYear() {
    const months = [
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
    final now = DateTime.now();
    return '${months[now.month - 1]} ${now.year}';
  }

  String _formatINR(dynamic rawPrice) {
    final amount = double.tryParse('$rawPrice') ?? 0;
    if (amount <= 0) return '₹0';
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

  Future<void> _openReferralBookingSheet() async {
    final bookablePackages = _packages.where((p) {
      final avail = int.tryParse('${p['available_seats'] ?? 0}') ?? 0;
      return avail > 0;
    }).toList();

    final listForDropdown =
    bookablePackages.isNotEmpty ? bookablePackages : _packages;

    if (listForDropdown.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFB45309),
          content:
          Text('Create a live package first to add a referral booking.'),
        ),
      );
      return;
    }

    int selectedPkgId = int.tryParse(
        '${listForDropdown.first['package_id'] ?? listForDropdown.first['id'] ?? 0}') ??
        0;
    final nameCtrl = TextEditingController();
    final mobileCtrl = TextEditingController();
    final seatsCtrl = TextEditingController(text: '1');
    bool isSaving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          return Padding(
            padding:
            EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Icon(Icons.confirmation_number_rounded,
                          color: _goldPrimary, size: 22),
                      SizedBox(width: 8),
                      Text(
                        'New Referral Booking',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: _emeraldDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Saved directly to your bookings with a Referral badge.',
                    style: TextStyle(fontSize: 12, color: _textMuted),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Select Package',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _textInk),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<int>(
                        value: selectedPkgId,
                        isExpanded: true,
                        items: listForDropdown.map((p) {
                          final pid = int.tryParse(
                              '${p['package_id'] ?? p['id'] ?? 0}') ??
                              0;
                          final name =
                          (p['pkg_name'] ?? p['title'] ?? 'Umrah Package')
                              .toString();
                          final avail = p['available_seats'] ?? 0;
                          return DropdownMenuItem<int>(
                            value: pid,
                            child: Text(
                              '$name ($avail left)',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (v) {
                          if (v != null) setSheetState(() => selectedPkgId = v);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Pilgrim Full Name',
                      prefixIcon:
                      const Icon(Icons.person_outline_rounded, size: 19),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12)),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: mobileCtrl,
                          keyboardType: TextInputType.phone,
                          maxLength: 10,
                          decoration: InputDecoration(
                            labelText: '10-Digit Mobile',
                            counterText: '',
                            prefixIcon:
                            const Icon(Icons.phone_outlined, size: 19),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: seatsCtrl,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            labelText: 'Seats',
                            prefixIcon: const Icon(Icons.event_seat_outlined,
                                size: 19),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12)),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                        final name = nameCtrl.text.trim();
                        final mob = mobileCtrl.text
                            .replaceAll(RegExp(r'[^0-9]'), '');
                        final seats =
                            int.tryParse(seatsCtrl.text.trim()) ?? 0;
                        if (name.isEmpty ||
                            mob.length != 10 ||
                            seats <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Color(0xFFDC2626),
                              content: Text(
                                  'Enter pilgrim name, 10-digit mobile & valid seats.'),
                            ),
                          );
                          return;
                        }

                        setSheetState(() => isSaving = true);
                        final res =
                        await ApiService.createReferralBooking(
                          packageId: selectedPkgId,
                          pilgrimName: name,
                          mobile: mob,
                          seatsBooked: seats,
                        );
                        if (!ctx.mounted) return;
                        setSheetState(() => isSaving = false);

                        if (res != null && res['success'] == true) {
                          Navigator.pop(ctx);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: _emeraldDark,
                              content: Text(
                                'Referral booking confirmed (${res['booking_code'] ?? ''})!',
                              ),
                            ),
                          );
                        } else {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: const Color(0xFFDC2626),
                              content: Text(
                                ApiService.lastError.isNotEmpty
                                    ? ApiService.lastError
                                    : 'Could not save referral booking.',
                              ),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _emeraldDark,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                      child: isSaving
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                          : const Text(
                        'Confirm Referral Booking',
                        style: TextStyle(
                            fontSize: 14.5, fontWeight: FontWeight.w800),
                      ),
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

    nameCtrl.dispose();
    mobileCtrl.dispose();
    seatsCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final agencyName = (_agency['agency_name'] ??
        widget.userData?['agency_name'] ??
        'Isaq Travels')
        .toString();
    final agencyCode = (_agency['agency_code'] ??
        widget.userData?['agency_code'] ??
        'UGA1015')
        .toString();

    final totalPkgs =
        int.tryParse('${_stats['total_packages'] ?? _packages.length}') ?? 0;
    final livePkgs = int.tryParse('${_stats['active_packages'] ?? 0}') ?? 0;
    final draftPkgs = int.tryParse('${_stats['draft_packages'] ?? 0}') ?? 0;

    final enquiriesCount = int.tryParse(
        '${_stats['active_enquiries'] ?? _stats['total_enquiries'] ?? 0}') ??
        0;
    final leadsCount = int.tryParse('${_stats['total_leads'] ?? 0}') ?? 0;
    final bookingsCount =
        int.tryParse('${_stats['total_bookings'] ?? 0}') ?? 0;

    final rawLogoPath = (_agency['agency_logo_url'] ??
            _agency['logo_url'] ??
            widget.userData?['agency_logo_url'] ??
            widget.userData?['logo_url'] ??
            '')
        .toString()
        .trim();
    final logoUrl =
        rawLogoPath.isNotEmpty ? ApiService.getImageUrl(rawLogoPath) : '';

    final plan = AgentPlanState.fromAgencyJson(
      _agency.isNotEmpty ? _agency : widget.userData,
    );
    final subStatus = plan.isTrial
        ? 'Free Launch Trial'
        : (plan.rawStatus.isNotEmpty ? plan.rawStatus : 'Active Partner');
    final subExpiry = plan.formattedExpiryDate;

    return Scaffold(
      backgroundColor: _bgCream,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(),
            Expanded(
              child: _isLoading
                  ? const Center(
                  child: CircularProgressIndicator(color: _emeraldDark))
                  : RefreshIndicator(
                color: _emeraldDark,
                onRefresh: _loadDashboard,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeroBanner(
                        agencyName: agencyName,
                        agencyCode: agencyCode,
                        totalPkgs: totalPkgs,
                        livePkgs: livePkgs,
                        draftPkgs: draftPkgs,
                        agencyLogo: logoUrl,
                        subStatus: subStatus,
                        subExpiry: subExpiry,
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildKpiCard(
                              title: 'Enquiries',
                              value: '$enquiriesCount',
                              pillText: enquiriesCount > 0
                                  ? '+$enquiriesCount active'
                                  : '0 active',
                              icon: Icons.mail_outline_rounded,
                              bgColor: const Color(0xFFEFF6FF),
                              borderColor: const Color(0xFFBFDBFE),
                              accentColor: const Color(0xFF1D4ED8),
                              pillBg: const Color(0xFFDBEAFE),
                              onTap: widget.onOpenEnquiries,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildKpiCard(
                              title: 'Leads',
                              value: '$leadsCount',
                              pillText: leadsCount > 0
                                  ? '+$leadsCount open'
                                  : '0 open',
                              icon: Icons.groups_outlined,
                              bgColor: const Color(0xFFFFFBEB),
                              borderColor: const Color(0xFFFDE68A),
                              accentColor: const Color(0xFFB45309),
                              pillBg: const Color(0xFFFEF3C7),
                              onTap: widget.onOpenLeads,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildKpiCard(
                              title: 'Bookings',
                              value: '$bookingsCount',
                              pillText: 'confirmed',
                              icon: Icons.calendar_today_outlined,
                              bgColor: const Color(0xFFECFDF5),
                              borderColor: const Color(0xFFA7F3D0),
                              accentColor: const Color(0xFF047857),
                              pillBg: const Color(0xFFD1FAE5),
                              onTap: widget.onOpenBookings,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionTile(
                              title: 'Create Package',
                              subtitle: 'Publish new Umrah batch',
                              icon: Icons.add_rounded,
                              bgGradient: const [
                                Color(0xFFF0FDF4),
                                Color(0xFFFFFFFF)
                              ],
                              borderColor: const Color(0xFFBBF7D0),
                              iconColor: _emeraldDark,
                              titleColor: _emeraldDark,
                              onTap: widget.onOpenCreatePackage,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionTile(
                              title: 'New Referral Booking',
                              subtitle: 'Add walk-in pilgrims',
                              icon: Icons.confirmation_number_outlined,
                              bgGradient: const [
                                Color(0xFFFEF3C7),
                                Color(0xFFFFFBEB)
                              ],
                              borderColor: const Color(0xFFFCD34D),
                              iconColor: _goldPrimary,
                              titleColor: _goldDark,
                              onTap: _openReferralBookingSheet,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Top Packages (by Bookings)',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w900,
                              color: _textInk,
                              letterSpacing: -0.2,
                            ),
                          ),
                          InkWell(
                            onTap: widget.onOpenPackages,
                            borderRadius: BorderRadius.circular(8),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 2),
                              child: Row(
                                children: [
                                  Text(
                                    'View All',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                  SizedBox(width: 3),
                                  Icon(Icons.arrow_forward_rounded,
                                      size: 15, color: Color(0xFF334155)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_topPackages.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                                color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Text(
                            'No packages published yet. Tap "Create Package" to launch your first batch.',
                            style: TextStyle(
                                fontSize: 12.5, color: _textMuted),
                            textAlign: TextAlign.center,
                          ),
                        )
                      else
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _topPackages.length > 3
                              ? 3
                              : _topPackages.length,
                          separatorBuilder: (_, __) =>
                          const SizedBox(height: 11),
                          itemBuilder: (_, index) => _buildTopPackageCard(
                            pkg: _topPackages[index],
                            rank: index + 1,
                          ),
                        ),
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

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo1.png',
              height: 36,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.mosque_rounded,
                color: _emeraldDark,
                size: 28,
              ),
            ),
            const SizedBox(width: 8),
            RichText(
              text: const TextSpan(
                children: [
                  TextSpan(
                    text: 'UmrahaGo ',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                      color: _emeraldDark,
                      letterSpacing: -0.3,
                    ),
                  ),
                  TextSpan(
                    text: 'Agent',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: _goldPrimary,
                      letterSpacing: -0.3,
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

  Widget _buildAgencyLogoAvatar(String? logoUrl, String agencyName) {
    final hasLogo = logoUrl != null && logoUrl.trim().isNotEmpty;
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: _emeraldDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: _emeraldDark.withValues(alpha: 0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: hasLogo
          ? ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ValueListenableBuilder<int>(
                valueListenable: ApiService.agencyLogoVersion,
                builder: (_, version, __) {
                  final bustedUrl = logoUrl.contains('?')
                      ? '$logoUrl&v=$version'
                      : '$logoUrl?v=$version';
                  return Image.network(
                    bustedUrl,
                    key: ValueKey('dash_hero_logo_$bustedUrl'),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildFallbackLogo(agencyName),
                  );
                },
              ),
            )
          : _buildFallbackLogo(agencyName),
    );
  }

  Widget _buildFallbackLogo(String agencyName) {
    final clean = agencyName.trim();
    String initials = 'A';
    if (clean.isNotEmpty) {
      final parts = clean.split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else {
        initials = clean.substring(0, clean.length >= 2 ? 2 : 1).toUpperCase();
      }
    }
    return Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: Color(0xFFD4AF37),
          fontSize: 18,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildHeroBanner({
    required String agencyName,
    required String agencyCode,
    required int totalPkgs,
    required int livePkgs,
    required int draftPkgs,
    String? agencyLogo,
    String? subStatus,
    String? subExpiry,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.95),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: _emeraldDark.withValues(alpha: 0.10),
            blurRadius: 20,
            spreadRadius: 1,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Stack(
            children: [
              Positioned.fill(
                child: Row(
                  children: [
                    const Expanded(flex: 3, child: SizedBox()),
                    Expanded(
                      flex: 5,
                      child: Image.asset(
                        'assets/images/kaaba_hero.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFFFFFFFF), Color(0xFFDCFCE7)],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      stops: const [0.0, 0.52, 0.78, 1.0],
                      colors: [
                        Colors.white.withValues(alpha: 0.96),
                        Colors.white.withValues(alpha: 0.88),
                        Colors.white.withValues(alpha: 0.35),
                        Colors.white.withValues(alpha: 0.05),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDCFCE7),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: const Color(0xFF86EFAC)
                                        .withValues(alpha: 0.6),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle_rounded,
                                        color: _emeraldMid, size: 13),
                                    SizedBox(width: 5),
                                    Text(
                                      'Verified Agency Partner',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: _emeraldDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Assalamu Alaikum,',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF334155),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$agencyName ($agencyCode)',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: _emeraldDark,
                                  letterSpacing: -0.3,
                                ),
                                maxLines: 2,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        _buildAgencyLogoAvatar(agencyLogo, agencyName),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Full, Un-truncated Subscription Details Subtext
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2),
                          child: Icon(Icons.workspace_premium_rounded,
                              color: Color(0xFFB45309), size: 14),
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            'Subscription: ${subStatus ?? "Launch Trial"} • Valid till ${subExpiry ?? "Launch Access"}',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF475569),
                              height: 1.3,
                            ),
                            softWrap: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Here's your business overview for ${_currentMonthYear()}",
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.92),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.04),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '$totalPkgs Pkgs • $livePkgs Live • $draftPkgs Draft',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                              color: _textInk,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2.5),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEE2E2),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.circle,
                                    color: Color(0xFFEF4444), size: 7),
                                SizedBox(width: 4),
                                Text(
                                  'LIVE',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFFB91C1C),
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String pillText,
    required IconData icon,
    required Color bgColor,
    required Color borderColor,
    required Color accentColor,
    required Color pillBg,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.fromLTRB(11, 12, 10, 12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: accentColor.withValues(alpha: 0.07),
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
                Flexible(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: accentColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(icon,
                    color: accentColor.withValues(alpha: 0.78), size: 17),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: _textInk,
                    height: 1.0,
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 2.5),
                    decoration: BoxDecoration(
                      color: pillBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      pillText,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: accentColor,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> bgGradient,
    required Color borderColor,
    required Color iconColor,
    required Color titleColor,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradient,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: borderColor, width: 1.3),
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
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: titleColor,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: _textMuted,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopPackageCard({required JsonMap pkg, required int rank}) {
    final name =
    (pkg['pkg_name'] ?? pkg['title'] ?? 'Umrah Package').toString();
    final dur =
        int.tryParse('${pkg['trip_duration'] ?? pkg['duration_days'] ?? 0}') ??
            0;
    final displayTitle = dur > 0 ? '$name - $dur Days' : name;
    final bookingCount = int.tryParse('${pkg['booking_count'] ?? 0}') ?? 0;
    final price = _formatINR(pkg['package_price'] ?? pkg['price']);

    Color bg = const Color(0xFFFFFBEB);
    Color border = const Color(0xFFFCD34D);
    Color subText = const Color(0xFFB45309);
    Color medalBg = const Color(0xFFFEF3C7);
    Color medalColor = const Color(0xFFD97706);

    if (rank == 2) {
      bg = const Color(0xFFF0F9FF);
      border = const Color(0xFFBAE6FD);
      subText = const Color(0xFF0369A1);
      medalBg = const Color(0xFFE0F2FE);
      medalColor = const Color(0xFF0284C7);
    } else if (rank >= 3) {
      bg = const Color(0xFFECFDF5);
      border = const Color(0xFFA7F3D0);
      subText = const Color(0xFF047857);
      medalBg = const Color(0xFFD1FAE5);
      medalColor = const Color(0xFF059669);
    }

    return InkWell(
      onTap: widget.onOpenBookings ?? widget.onOpenPackages,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border, width: 1.3),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayTitle,
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: _textInk,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$bookingCount Booking${bookingCount == 1 ? '' : 's'} • $price/p',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: subText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (rank <= 2)
                  Positioned(
                    bottom: -6,
                    child: Icon(
                      Icons.bookmark_rounded,
                      size: 16,
                      color: medalColor.withValues(alpha: 0.75),
                    ),
                  ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: medalBg,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: medalColor.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$rank',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: medalColor,
                      ),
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
}