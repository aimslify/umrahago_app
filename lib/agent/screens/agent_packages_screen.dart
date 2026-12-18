import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/umrah_app_bar.dart';
import 'create_package_screen.dart';

class AgentPackagesScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentPackagesScreen({super.key, this.userData});

  @override
  State<AgentPackagesScreen> createState() => _AgentPackagesScreenState();
}

class _AgentPackagesScreenState extends State<AgentPackagesScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  List _agentDbPackages = [];

  @override
  void initState() {
    super.initState();
    _loadAgentPackages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Fetches live packages owned by this logged-in Travel Agent (Published + Draft + Expired)
  Future<void> _loadAgentPackages() async {
    setState(() => _isLoading = true);
    final rawPkgs = await ApiService.fetchAgentOwnPackages();
    if (!mounted) return;

    final parsed = rawPkgs
        .whereType()
        .map((m) => Map<String, dynamic>.from(m))
        .toList();

    setState(() {
      _agentDbPackages = parsed;
      _isLoading = false;
    });
  }

  /// Normalizes backend status ('Published'/'Active' -> 'Active', 'Draft', 'Expired', 'SoldOut')
  String _normalizedStatus(Map<String, dynamic> pkg) {
    final raw = (pkg['package_status'] ?? pkg['status'] ?? 'Published')
        .toString()
        .trim();
    if (raw == 'Published' || raw == 'Active') return 'Active';
    if (raw == 'Draft' || raw == 'Unpublished') return 'Draft';
    if (raw == 'Expired' || raw == 'SoldOut') return 'Expired';
    return raw;
  }

  void _openCreatePackageScreen(BuildContext context,
      {Map<String, dynamic>? existingPkg}) {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => CreatePackageScreen(
          userData: widget.userData,
        ),
      ),
    )
        .then((_) => _loadAgentPackages());
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final agencyCity = (widget.userData?['city'] ?? '').toString().trim();
    final agencyState = (widget.userData?['state'] ?? '').toString().trim();
    final locationLabel = agencyCity.isNotEmpty
        ? '$agencyCity${agencyState.isNotEmpty ? ", $agencyState" : ""}'
        : 'Bengaluru, India';

    // Dynamic counts from real DB rows
    final int totalCount = _agentDbPackages.length;
    final int activeCount =
        _agentDbPackages.where((p) => _normalizedStatus(p) == 'Active').length;
    final int draftCount =
        _agentDbPackages.where((p) => _normalizedStatus(p) == 'Draft').length;
    final int expiredCount =
        _agentDbPackages.where((p) => _normalizedStatus(p) == 'Expired').length;

    final filteredPackages = _agentDbPackages.where((p) {
      final normStatus = _normalizedStatus(p);
      final matchesFilter = _selectedFilter == 'All' ||
          (_selectedFilter == 'Active' && normStatus == 'Active') ||
          (_selectedFilter == 'Draft' && normStatus == 'Draft') ||
          (_selectedFilter == 'Expired' && normStatus == 'Expired');

      final title =
      (p['pkg_name'] ?? p['title'] ?? '').toString().toLowerCase();
      final city = (p['departure_city'] ?? p['departureCity'] ?? '')
          .toString()
          .toLowerCase();
      final state = (p['departure_state'] ?? p['departureState'] ?? '')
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

      // Floating + Create Package Capsule Button (Always Open for Approved Agent!)
      floatingActionButton: Padding(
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
                : 'Publish Your First Umrah Package',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            hasAnyPackages
                ? 'No packages match your current filter or search query.'
                : 'Your agency is approved and ready! Create your first Umrah package so nearby pilgrims can discover and enquire.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              if (hasAnyPackages) {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _selectedFilter = 'All';
                });
              } else {
                _openCreatePackageScreen(context);
              }
            },
            icon: Icon(
              hasAnyPackages ? Icons.refresh_rounded : Icons.add_rounded,
              color: Colors.white,
              size: 18,
            ),
            label: Text(
              hasAnyPackages ? 'Reset Filter' : 'Create First Package',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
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
          hintText: 'Search packages by title or departure city...',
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
                    color:
                    isSelected ? AppColors.primary : AppColors.softGreen,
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
      Map<String, dynamic> item,
      double screenWidth,
      ) {
    final title =
    (item['pkg_name'] ?? item['title'] ?? 'Umrah Package').toString();
    final normStatus = _normalizedStatus(item);
    final rawStatusLabel =
    (item['package_status'] ?? item['status'] ?? 'Published').toString();
    final isDraft = normStatus == 'Draft';
    final isExpired = normStatus == 'Expired';

    final rawPriceVal = item['lowest_price'] ??
        item['quad_sharing_price'] ??
        item['price'] ??
        '84999';
    final numericPrice = double.tryParse('$rawPriceVal');
    final priceDisplay = numericPrice != null
        ? '₹${numericPrice.round()}'
        : (rawPriceVal.toString().startsWith('₹')
        ? rawPriceVal.toString()
        : '₹$rawPriceVal');

    final cityDisplay =
    (item['departure_city'] ?? item['departureCity'] ?? 'Bengaluru')
        .toString();
    final durationVal = item['trip_duration'] ?? item['duration_days'];
    final durationDisplay = durationVal != null
        ? '$durationVal Days'
        : (item['duration'] ?? '15 Days').toString();

    final makkahNights = item['makkah_nights'] != null
        ? '${item['makkah_nights']}N Makkah'
        : (item['makkahNights'] ?? 'Makkah').toString();
    final madinahNights = item['madinah_nights'] != null
        ? '${item['madinah_nights']}N Madinah'
        : (item['madinahNights'] ?? 'Madinah').toString();

    final rawImageUrl = (item['banner_image_url'] ??
        item['cover_image_url'] ??
        item['imageUrl'] ??
        '')
        .toString();
    final imageUrl = ApiService.getImageUrl(rawImageUrl);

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

    return AnimatedTouchCard(
      onTap: () => _openCreatePackageScreen(context, existingPkg: item),
      child: Container(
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
                        child: imageUrl.isNotEmpty
                            ? Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: AppColors.primary),
                        )
                            : Container(
                          color: AppColors.primary,
                          child: const Icon(
                            Icons.mosque_rounded,
                            color: AppColors.royalGold,
                            size: 32,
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
                              text: (item['meal_plan'] ??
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
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: AppColors.islamicMist,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      text: 'Price: ',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      children: [
                        TextSpan(
                          text: priceDisplay,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _buildHugeActionButton(
                        icon: HugeIcons.strokeRoundedEdit02,
                        label: 'Edit',
                        color: AppColors.primary,
                        onTap: () => _openCreatePackageScreen(
                          context,
                          existingPkg: item,
                        ),
                      ),
                      const SizedBox(width: 4),
                      _buildHugeActionButton(
                        icon: HugeIcons.strokeRoundedCopy01,
                        label: 'Copy',
                        color: AppColors.secondary,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.primary,
                              content: Text('Duplicating $title...'),
                            ),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      _buildHugeActionButton(
                        icon: HugeIcons.strokeRoundedShare01,
                        label: 'Share',
                        color: const Color(0xFF0284C7),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: AppColors.primary,
                              content: Text('Sharing $title...'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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

  Widget _buildHugeActionButton({
    required dynamic icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(icon: icon, color: color, size: 12.0),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}