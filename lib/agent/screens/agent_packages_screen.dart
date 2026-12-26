import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/agency_banner_card.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/umrah_app_bar.dart';
import 'create_package_screen.dart';

typedef JsonMap = Map<String, dynamic>;

class AgentPackagesScreen extends StatefulWidget {
  final JsonMap? userData;

  const AgentPackagesScreen({super.key, this.userData});

  @override
  State<AgentPackagesScreen> createState() => _AgentPackagesScreenState();
}

class _AgentPackagesScreenState extends State<AgentPackagesScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  int? _loggedInAgentId;
  JsonMap? _agentProfile;
  List<JsonMap> _agentDbPackages = <JsonMap>[];

  @override
  void initState() {
    super.initState();
    _agentProfile = widget.userData;
    _loggedInAgentId = _extractAgentId(widget.userData);
    ApiService.agentCrmVersion.addListener(_onCrmChanged);
    _loadAgentPackages();
  }

  @override
  void didUpdateWidget(covariant AgentPackagesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    final incomingId = _extractAgentId(widget.userData);
    if (incomingId != null && incomingId != _loggedInAgentId) {
      _loggedInAgentId = incomingId;
      _agentProfile = widget.userData;
      _loadAgentPackages();
    }
  }

  @override
  void dispose() {
    ApiService.agentCrmVersion.removeListener(_onCrmChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onCrmChanged() {
    if (mounted) {
      _loadAgentPackages();
    }
  }

  int? _extractAgentId(JsonMap? data) {
    if (data == null) return null;
    final raw = data['agent_id'] ?? data['agency_id'] ?? data['id'];
    final parsed = int.tryParse('${raw ?? ''}');
    return (parsed != null && parsed > 0) ? parsed : null;
  }

  /// Strictly fetches ONLY packages created by this logged-in Travel Agent.
  /// Also fetches the latest agency profile so agency_logo_url is always live.
  Future<void> _loadAgentPackages() async {
    setState(() => _isLoading = true);

    // Ensure we have an authenticated agent session; never show public packages
    final hasAgentToken = await ApiService.isLoggedIn(role: 'agent');
    if (!hasAgentToken) {
      if (!mounted) return;
      setState(() {
        _agentDbPackages = <JsonMap>[];
        _isLoading = false;
      });
      return;
    }

    // Always fetch fresh agency profile to ensure agency_logo_url, name & city are present
    final profile = await ApiService.fetchAgentProfile();
    int? currentAgentId = _loggedInAgentId ??
        _extractAgentId(widget.userData) ??
        _extractAgentId(profile);

    final rawPkgs = await ApiService.fetchAgentOwnPackages();
    if (!mounted) return;

    // Strict ownership verification: keep ONLY rows matching currentAgentId
    final List<JsonMap> strictlyOwned = <JsonMap>[];
    for (final item in rawPkgs) {
      final mapItem = JsonMap.from(item);
      final pkgOwnerId =
          int.tryParse('${mapItem['agent_id'] ?? mapItem['agency_id'] ?? 0}') ??
              0;

      if (currentAgentId != null && currentAgentId > 0) {
        if (pkgOwnerId == currentAgentId) {
          strictlyOwned.add(mapItem);
        }
      } else if (pkgOwnerId > 0) {
        strictlyOwned.add(mapItem);
      }
    }

    setState(() {
      _agentProfile = profile ?? widget.userData;
      _loggedInAgentId = currentAgentId;
      _agentDbPackages = strictlyOwned;
      _isLoading = false;
    });
  }

  /// Normalizes backend status ('Published'/'Active' -> 'Active', 'Draft'/'Unpublished' -> 'Draft', 'Expired'/'SoldOut' -> 'Expired')
  String _normalizedStatus(JsonMap pkg) {
    final raw = (pkg['package_status'] ?? pkg['status'] ?? 'Published')
        .toString()
        .trim();
    if (raw == 'Published' || raw == 'Active') return 'Active';
    if (raw == 'Draft' || raw == 'Unpublished') return 'Draft';
    if (raw == 'Expired' || raw == 'SoldOut') return 'Expired';
    return raw;
  }

  void _openCreatePackageScreen(
      BuildContext context, {
        JsonMap? existingPkg,
        bool isDuplicate = false,
      }) {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => CreatePackageScreen(
          userData: _agentProfile ?? widget.userData,
          existingPackageData: existingPkg,
          isDuplicate: isDuplicate,
        ),
      ),
    )
        .then((_) => _loadAgentPackages());
  }

  Future<void> _updatePackageStatus(
      JsonMap item,
      String newStatus,
      String msg,
      ) async {
    final pkgId = int.tryParse('${item['package_id'] ?? item['id'] ?? 0}') ?? 0;
    if (pkgId <= 0) return;

    final ok = await ApiService.updateAgentPackage(pkgId, {'status': newStatus});
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: ok ? AppColors.primary : const Color(0xFFDC2626),
        content: Text(
          ok
              ? msg
              : (ApiService.lastError.isNotEmpty
              ? ApiService.lastError
              : 'Could not update package status.'),
        ),
      ),
    );
    if (ok) _loadAgentPackages();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final agencyCity =
    (_agentProfile?['city'] ?? widget.userData?['city'] ?? '')
        .toString()
        .trim();
    final agencyState =
    (_agentProfile?['state'] ?? widget.userData?['state'] ?? '')
        .toString()
        .trim();
    final locationLabel = agencyCity.isNotEmpty
        ? '$agencyCity${agencyState.isNotEmpty ? ", $agencyState" : ""}'
        : 'Partner Portal';

    // Dynamic counts strictly from this agent's DB rows
    final int totalCount = _agentDbPackages.length;
    final int activeCount =
        _agentDbPackages.where((p) => _normalizedStatus(p) == 'Active').length;
    final int draftCount =
        _agentDbPackages.where((p) => _normalizedStatus(p) == 'Draft').length;
    final int expiredCount =
        _agentDbPackages.where((p) => _normalizedStatus(p) == 'Expired').length;

    final List<JsonMap> filteredPackages = _agentDbPackages.where((p) {
      final normStatus = _normalizedStatus(p);
      final matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Active' && normStatus == 'Active') ||
          (_selectedFilter == 'Draft' && normStatus == 'Draft') ||
          (_selectedFilter == 'Expired' && normStatus == 'Expired');

      final title =
      (p['pkg_name'] ?? p['title'] ?? '').toString().toLowerCase();
      final city =
      (p['dept_city'] ?? p['departure_city'] ?? p['departureCity'] ?? '')
          .toString()
          .toLowerCase();
      final state =
      (p['dept_state'] ?? p['departure_state'] ?? p['departureState'] ?? '')
          .toString()
          .toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          title.contains(_searchQuery) ||
          city.contains(_searchQuery) ||
          state.contains(_searchQuery);

      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 64),
          child: AnimatedTouchCard(
            onTap: () => _openCreatePackageScreen(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedAddCircle,
                    color: AppColors.royalGold,
                    size: 22.0,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Create Package',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          UmrahAppBar(
            currentLocation: locationLabel,
            onLocationTap: () {},
            onNotificationTap: _loadAgentPackages,
            notificationCount: 0,
            isAgentMode: true,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _loadAgentPackages,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: ResponsiveBox(
                    maxWidth: 720,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildAgencySearchBar(),
                        const SizedBox(height: 12),
                        _buildFilterPillsRow(
                          total: totalCount,
                          active: activeCount,
                          draft: draftCount,
                          expired: expiredCount,
                        ),
                        const SizedBox(height: 16),
                        if (_isLoading) ...[
                          const PackageCardShimmer(),
                          const PackageCardShimmer(),
                        ] else if (filteredPackages.isEmpty)
                          _buildEmptyPackagesState(
                            hasAnyPackages: _agentDbPackages.isNotEmpty,
                          )
                        else
                          ...filteredPackages.map(
                                (item) => _buildEnhancedAgentPackageCard(
                              context,
                              item,
                              screenWidth,
                            ),
                          ),
                        const SizedBox(height: 110),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPackagesState({required bool hasAnyPackages}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      margin: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          HugeIcon(
            icon: hasAnyPackages
                ? HugeIcons.strokeRoundedSearch01
                : HugeIcons.strokeRoundedLuggage01,
            color: AppColors.primary,
            size: 42.0,
          ),
          const SizedBox(height: 12),
          Text(
            hasAnyPackages
                ? 'No Matching Packages Found'
                : 'No Packages Created Yet',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            hasAnyPackages
                ? 'No packages created by your agency match the selected filter or search query.'
                : 'You have not created any Umrah packages yet. Tap the floating "+ Create Package" button below to publish your first package.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          if (hasAnyPackages) ...[
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _selectedFilter = 'All';
                });
              },
              icon: const Icon(
                Icons.refresh_rounded,
                color: Colors.white,
                size: 18,
              ),
              label: const Text(
                'Reset Filter',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding:
                const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAgencySearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val.trim().toLowerCase();
          });
        },
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Search your packages by title or departure city...',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12.5,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.all(12.0),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              color: AppColors.primary,
              size: 20.0,
            ),
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
            icon: const Icon(
              Icons.clear_rounded,
              color: AppColors.textSecondary,
              size: 18,
            ),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
              });
            },
          )
              : null,
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  Widget _buildFilterPillsRow({
    required int total,
    required int active,
    required int draft,
    required int expired,
  }) {
    final pillSpecs = [
      {'key': 'All', 'label': 'All ($total)'},
      {'key': 'Active', 'label': 'Live ($active)'},
      {'key': 'Draft', 'label': 'Draft ($draft)'},
      {'key': 'Expired', 'label': 'Expired ($expired)'},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: pillSpecs.map((spec) {
          final key = spec['key']!;
          final label = spec['label']!;
          final isSelected = _selectedFilter == key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => setState(() => _selectedFilter = key),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.softGreen,
                  ),
                  boxShadow: isSelected
                      ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                      : [],
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEnhancedAgentPackageCard(
      BuildContext context,
      JsonMap item,
      double screenWidth,
      ) {
    final title =
    (item['pkg_name'] ?? item['title'] ?? 'Umrah Package').toString();
    final normStatus = _normalizedStatus(item);
    final rawStatusLabel =
    (item['package_status'] ?? item['status'] ?? 'Published').toString();
    final isDraft = normStatus == 'Draft';
    final isExpired = normStatus == 'Expired';

    final cityDisplay =
    (item['dept_city'] ?? item['departure_city'] ?? item['departureCity'] ?? '')
        .toString()
        .trim();
    final durationVal = item['trip_duration'] ?? item['duration_days'];
    final durationDisplay = durationVal != null
        ? '$durationVal Days'
        : (item['duration'] ?? '15 Days').toString();

    final makkahNightsRaw = (item['makkah_nights'] ?? '').toString().trim();
    final makkahNights = makkahNightsRaw.isNotEmpty
        ? '${makkahNightsRaw}N Makkah'
        : 'Makkah';

    final madinahNightsRaw = (item['madinah_nights'] ?? '').toString().trim();
    final madinahNights = madinahNightsRaw.isNotEmpty
        ? '${madinahNightsRaw}N Madinah'
        : 'Madinah';

    Color badgeBg = const Color(0xFF16A34A);
    Color badgeText = Colors.white;
    if (isDraft) {
      badgeBg = const Color(0xFFFEF3C7);
      badgeText = const Color(0xFFD97706);
    } else if (isExpired) {
      badgeBg = const Color(0xFFFEE2E2);
      badgeText = const Color(0xFFDC2626);
    }

    final double imageWidth = (screenWidth * 0.31).clamp(100.0, 130.0);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: imageWidth,
                height: 110,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(18),
                      ),
                      child: AgencyBannerCard(
                        agencyName: (_agentProfile?['agency_name'] ??
                            widget.userData?['agency_name'] ??
                            item['agency_name'] ??
                            'UmrahaGo Partner')
                            .toString(),
                        agencyCity: (_agentProfile?['city'] ??
                            widget.userData?['city'] ??
                            item['agency_city'] ??
                            item['dept_city'] ??
                            '')
                            .toString(),
                        agencyLogoUrl: (_agentProfile?['agency_logo_url'] ??
                            _agentProfile?['agency_logo'] ??
                            _agentProfile?['logo_url'] ??
                            _agentProfile?['logo'] ??
                            widget.userData?['agency_logo_url'] ??
                            widget.userData?['agency_logo'] ??
                            widget.userData?['logo_url'] ??
                            widget.userData?['logo'] ??
                            item['agency_logo_url'] ??
                            item['agency_logo'] ??
                            item['logo_url'])
                            ?.toString(),
                        compact: true,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(18),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                        child: Text(
                          rawStatusLabel,
                          style: TextStyle(
                            color: badgeText,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const HugeIcon(
                            icon: HugeIcons.strokeRoundedClock01,
                            color: AppColors.primary,
                            size: 13.0,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            durationDisplay,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (cityDisplay.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedLocation01,
                              color: AppColors.primary,
                              size: 13.0,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                cityDisplay,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildGoldenHugeAmenityBox(
                            icon: HugeIcons.strokeRoundedHotel01,
                            text: makkahNights,
                          ),
                          const SizedBox(width: 4),
                          _buildGoldenHugeAmenityBox(
                            icon: HugeIcons.strokeRoundedMosque01,
                            text: madinahNights,
                          ),
                          const SizedBox(width: 4),
                          _buildGoldenHugeAmenityBox(
                            icon: HugeIcons.strokeRoundedBus01,
                            text: (item['transport_type'] ??
                                item['transport'] ??
                                'Bus')
                                .toString(),
                          ),
                          const SizedBox(width: 4),
                          _buildGoldenHugeAmenityBox(
                            icon: HugeIcons.strokeRoundedRestaurant,
                            text: (item['meals_plan'] ??
                                item['meal_plan'] ??
                                item['meals'] ??
                                'Meals')
                                .toString(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 1, color: AppColors.borderLight),

          // Bottom Action Bar: Edit (Yellow Glass) + Share (Blue Glass) + Overflow Menu
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(18),
                bottomRight: Radius.circular(18),
              ),
            ),
            child: Row(
              children: [
                // Column 1: Edit Button (Light Yellow Glassmorphism)
                Expanded(
                  child: _buildGlassmorphicActionButton(
                    icon: HugeIcons.strokeRoundedEdit02,
                    label: 'Edit',
                    color: const Color(0xFFB45309),
                    bgColor: const Color(0xFFFEF9C3),
                    borderColor: const Color(0xFFFDE68A),
                    onTap: () => _openCreatePackageScreen(
                      context,
                      existingPkg: item,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Column 2: Share Button (Light Blue Glassmorphism)
                Expanded(
                  child: _buildGlassmorphicActionButton(
                    icon: HugeIcons.strokeRoundedShare01,
                    label: 'Share',
                    color: const Color(0xFF0284C7),
                    bgColor: const Color(0xFFE0F2FE),
                    borderColor: const Color(0xFF7DD3FC),
                    onTap: () => _sharePackageDetails(item),
                  ),
                ),
                const SizedBox(width: 8),
                // Column 3: Secondary Actions Overflow Menu
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: const Color(0xFFCBD5E1),
                      width: 1.2,
                    ),
                  ),
                  child: PopupMenuButton<String>(
                    tooltip: 'More actions',
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.textPrimary,
                      size: 20,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    onSelected: (value) {
                      if (value == 'duplicate') {
                        _openCreatePackageScreen(
                          context,
                          existingPkg: item,
                          isDuplicate: true,
                        );
                      } else if (value == 'toggle_publish') {
                        final next = normStatus == 'Active'
                            ? 'Unpublished'
                            : 'Published';
                        final msg = next == 'Published'
                            ? 'Package is now live on the market.'
                            : 'Package paused & hidden from pilgrims.';
                        _updatePackageStatus(item, next, msg);
                      } else if (value == 'archive') {
                        _updatePackageStatus(
                          item,
                          'Unpublished',
                          'Package archived.',
                        );
                      } else if (value == 'restore') {
                        _updatePackageStatus(
                          item,
                          'Draft',
                          'Package restored to Draft.',
                        );
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'duplicate',
                        child: Row(
                          children: [
                            Icon(
                              Icons.copy_rounded,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 10),
                            Text('Duplicate Package'),
                          ],
                        ),
                      ),
                      if (!isExpired)
                        PopupMenuItem(
                          value: 'toggle_publish',
                          child: Row(
                            children: [
                              Icon(
                                normStatus == 'Active'
                                    ? Icons.pause_circle_outline_rounded
                                    : Icons.publish_rounded,
                                size: 18,
                                color: normStatus == 'Active'
                                    ? const Color(0xFFD97706)
                                    : const Color(0xFF16A34A),
                              ),
                              const SizedBox(width: 10),
                              Text(
                                normStatus == 'Active'
                                    ? 'Pause Listing'
                                    : 'Publish Live',
                              ),
                            ],
                          ),
                        ),
                      if (normStatus != 'Draft')
                        const PopupMenuItem(
                          value: 'restore',
                          child: Row(
                            children: [
                              Icon(
                                Icons.restore_rounded,
                                size: 18,
                                color: Color(0xFF0284C7),
                              ),
                              SizedBox(width: 10),
                              Text('Move to Draft'),
                            ],
                          ),
                        ),
                      const PopupMenuItem(
                        value: 'archive',
                        child: Row(
                          children: [
                            Icon(
                              Icons.archive_outlined,
                              size: 18,
                              color: Color(0xFFDC2626),
                            ),
                            SizedBox(width: 10),
                            Text('Archive'),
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
    );
  }

  Widget _buildGlassmorphicActionButton({
    required dynamic icon,
    required String label,
    required Color color,
    required Color bgColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 42,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: bgColor.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: borderColor, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            HugeIcon(icon: icon, color: color, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sharePackageDetails(JsonMap item) async {
    final title =
    (item['pkg_name'] ?? item['title'] ?? 'Umrah Package').toString();
    final price = _formatIndianCurrency(
      item['package_price'] ?? item['price'] ?? 0,
    );
    final duration =
        '${item['trip_duration'] ?? item['duration_days'] ?? 15} Days';
    final city =
    (item['dept_city'] ?? item['departure_city'] ?? 'India').toString();
    final shareText =
        '$title ($duration from $city) — $price per pilgrim on UmrahaGo!';

    await Clipboard.setData(ClipboardData(text: shareText));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Package link & details copied! Ready to share.'),
      ),
    );
  }

  String _formatIndianCurrency(dynamic val) {
    final double amount = double.tryParse('$val') ?? 0.0;
    if (amount <= 0) return '₹ 0';
    final String digits = amount.round().toString();
    if (digits.length <= 3) return '₹ $digits';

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

  Widget _buildGoldenHugeAmenityBox({
    required dynamic icon,
    required String text,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8EB),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFFDE68A)),
        ),
        child: Column(
          children: [
            HugeIcon(icon: icon, color: AppColors.primary, size: 14.0),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  height: 1.1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}