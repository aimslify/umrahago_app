import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/package_ai_bot_sheet.dart';
import '../../widgets/package_comparison_ai_sheet.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/umrah_app_bar.dart';
import 'package_detail_screen.dart';

class PackagesScreen extends StatefulWidget {
  final VoidCallback? onBackTap;
  final bool isGuest;
  final Map<String, dynamic>? userData;

  const PackagesScreen({
    super.key,
    this.onBackTap,
    this.isGuest = false,
    this.userData,
  });

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  int _currentCategoryIndex = 0;
  bool _isLoadingPackages = true;
  final PageController _pageController = PageController(initialPage: 0);
  final ScrollController _categoryScrollController = ScrollController();
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initLoggedInUserSearchCity();
    _loadLivePackages();
  }

  void _initLoggedInUserSearchCity() {
    if (widget.userData != null && widget.userData?['is_guest'] != true) {
      final cityVal = (widget.userData?['city'] ??
              widget.userData?['departure_city'] ??
              widget.userData?['cityVal'] ??
              '')
          .toString()
          .trim();
      if (cityVal.isNotEmpty) {
        _searchQuery = cityVal.toLowerCase();
        _searchController.text = cityVal;
      }
    }
  }

  Future<void> _loadLivePackages() async {
    setState(() => _isLoadingPackages = true);
    await ApiService.fetchPackages();
    if (mounted) {
      setState(() => _isLoadingPackages = false);
    }
  }

  final List<Map<String, dynamic>> _categories = [
    {'label': 'All Packages', 'icon': Icons.grid_view_rounded},
    {'label': 'Economy', 'icon': Icons.account_balance_wallet_outlined},
    {'label': 'Standard', 'icon': Icons.star_outline_rounded},
    {'label': 'Premium', 'icon': Icons.workspace_premium_outlined},
    {'label': 'Deluxe', 'icon': Icons.diamond_outlined},
  ];

  final List<Map<String, dynamic>> _packagesList = [
    {
      'title': 'Economy Umrah Package',
      'category': 'Economy',
      'badgeText': 'ECONOMY',
      'badgeBgColor': AppColors.secondary,
      'location': 'Makkah • Madinah',
      'departureCity': 'Mumbai',
      'departureState': 'Maharashtra',
      'availableSeatsCount': '10',
      'makkahNights': '3 Nights\nMakkah',
      'madinahNights': '3 Nights\nMadinah',
      'transport': 'Shared\nBus',
      'meals': 'Meals\nIncluded',
      'price': '₹48,999',
      'btnColor': AppColors.primary,
      'footerBg': AppColors.islamicMist,
      'imageUrl': 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
    {
      'title': 'Economy Super Saver Package',
      'category': 'Economy',
      'badgeText': 'ECONOMY',
      'badgeBgColor': AppColors.secondary,
      'location': 'Makkah • Madinah',
      'departureCity': 'Mumbai',
      'departureState': 'Maharashtra',
      'availableSeatsCount': '12',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '3 Nights\nMadinah',
      'transport': 'Shared\nBus',
      'meals': 'Meals\nIncluded',
      'price': '₹44,999',
      'btnColor': AppColors.primary,
      'footerBg': AppColors.islamicMist,
      'imageUrl': 'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?q=80&w=600',
    },
    {
      'title': 'Standard Umrah Package',
      'category': 'Standard',
      'badgeText': 'STANDARD',
      'badgeBgColor': const Color(0xFFE86A17),
      'location': 'Makkah • Madinah',
      'departureCity': 'Hyderabad',
      'departureState': 'Telangana',
      'availableSeatsCount': '15',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '4 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹54,500',
      'btnColor': AppColors.royalGold,
      'footerBg': const Color(0xFFFFFBEB),
      'imageUrl': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=600',
    },
    {
      'title': 'Chennai Special Umrah Package',
      'category': 'Standard',
      'badgeText': 'STANDARD',
      'badgeBgColor': const Color(0xFFE86A17),
      'location': 'Makkah • Madinah',
      'departureCity': 'Chennai',
      'departureState': 'Tamil Nadu',
      'availableSeatsCount': '14',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '4 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹56,999',
      'btnColor': AppColors.royalGold,
      'footerBg': AppColors.islamicMist,
      'imageUrl': 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
    {
      'title': 'Premium Umrah Package',
      'category': 'Premium',
      'badgeText': 'PREMIUM',
      'badgeBgColor': AppColors.primary,
      'location': 'Makkah • Madinah',
      'departureCity': 'Bengaluru',
      'departureState': 'Karnataka',
      'availableSeatsCount': '12',
      'makkahNights': '5 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹1,19,999',
      'btnColor': AppColors.primary,
      'footerBg': AppColors.islamicMist,
      'imageUrl': 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600',
    },
    {
      'title': 'Premium Executive Suite Package',
      'category': 'Premium',
      'badgeText': 'PREMIUM',
      'badgeBgColor': AppColors.primary,
      'location': 'Makkah • Madinah',
      'departureCity': 'Mumbai',
      'departureState': 'Maharashtra',
      'availableSeatsCount': '8',
      'makkahNights': '6 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nSUV',
      'meals': 'Full\nBoard',
      'price': '₹1,29,999',
      'btnColor': AppColors.primary,
      'footerBg': AppColors.islamicMist,
      'imageUrl': 'https://images.unsplash.com/photo-1542816417-0983cbe33553?q=80&w=600',
    },
    {
      'title': 'Deluxe Umrah Package',
      'category': 'Deluxe',
      'badgeText': 'DELUXE',
      'badgeBgColor': const Color(0xFF581C87),
      'location': 'Makkah • Madinah',
      'departureCity': 'New Delhi',
      'departureState': 'Delhi',
      'availableSeatsCount': '8',
      'makkahNights': '5 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹1,59,999',
      'btnColor': const Color(0xFF581C87),
      'footerBg': AppColors.islamicMist,
      'imageUrl': 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=600',
    },
    {
      'title': 'Deluxe Royal Kaaba View Package',
      'category': 'Deluxe',
      'badgeText': 'DELUXE',
      'badgeBgColor': const Color(0xFF581C87),
      'location': 'Makkah • Madinah',
      'departureCity': 'Hyderabad',
      'departureState': 'Telangana',
      'availableSeatsCount': '6',
      'makkahNights': '7 Nights\nMakkah',
      'madinahNights': '7 Nights\nMadinah',
      'transport': 'VIP GMC\nPrivate',
      'meals': 'Full\nBoard',
      'price': '₹1,75,000',
      'btnColor': const Color(0xFF581C87),
      'footerBg': AppColors.islamicMist,
      'imageUrl': 'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _categoryScrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openAiBotSheet() {
    PackageAiBotSheet.show(
      context,
      packagesList: _packagesList,
      onApplyFilter: (query, categoryIndex) {
        setState(() {
          _searchQuery = query.toLowerCase();
          _searchController.text = query;
          _currentCategoryIndex = categoryIndex;
        });
        _scrollToActiveCategoryChip(categoryIndex);
        if (_pageController.hasClients) {
          _pageController.animateToPage(
            categoryIndex,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      },
    );
  }

  void _openAiComparisonSheet() {
    PackageComparisonAiSheet.show(
      context,
      packagesList: _packagesList,
    );
  }

  // Auto-scroll top category chip bar to keep active tab centered & visible when swiping
  void _scrollToActiveCategoryChip(int index) {
    if (!_categoryScrollController.hasClients) return;
    double itemExtent = 110.0;
    double targetOffset = (index * itemExtent) - 90.0;
    double maxScroll = _categoryScrollController.position.maxScrollExtent;
    double minScroll = _categoryScrollController.position.minScrollExtent;

    double finalOffset = targetOffset.clamp(minScroll, maxScroll);
    _categoryScrollController.animateTo(
      finalOffset,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _onCategoryChipTap(int index) {
    setState(() {
      _currentCategoryIndex = index;
    });
    _scrollToActiveCategoryChip(index);
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Shared Modern Top App Bar
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
          ),

          // Body Container with Swipeable PageView
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),

                  // Full-Width City Search Bar for Pilgrim Users
                  _buildCitySearchBar(),

                  const SizedBox(height: 10),

                  // Category Filter Chips (Auto-scrolls when swiping!)
                  _buildCategoryFilters(),

                  const SizedBox(height: 10),

                  // Swipeable Left-to-Right PageView Content
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: _categories.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentCategoryIndex = index;
                        });
                        _scrollToActiveCategoryChip(index); // Auto-scrolls chip bar!
                      },
                      itemBuilder: (context, catIndex) {
                        final categoryLabel = (_categories[catIndex]['label'] ?? '').toString();
                        final filteredList = _packagesList.where((p) {
                          final matchesCategory = categoryLabel == 'All Packages' ||
                              (p['category'] ?? '').toString() == categoryLabel;

                          final departureCity = (p['departureCity'] ?? '').toString().toLowerCase();
                          final departureState = (p['departureState'] ?? '').toString().toLowerCase();
                          final title = (p['title'] ?? '').toString().toLowerCase();
                          final location = (p['location'] ?? '').toString().toLowerCase();

                          final matchesSearch = _searchQuery.isEmpty ||
                              departureCity.contains(_searchQuery) ||
                              departureState.contains(_searchQuery) ||
                              title.contains(_searchQuery) ||
                              location.contains(_searchQuery);

                          return matchesCategory && matchesSearch;
                        }).toList();

                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Column(
                            children: [
                              if (_isLoadingPackages) ...[
                                const PackageCardShimmer(),
                                const PackageCardShimmer(),
                                const PackageCardShimmer(),
                              ] else if (filteredList.isEmpty)
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  margin: const EdgeInsets.symmetric(vertical: 20),
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: AppColors.borderLight),
                                  ),
                                  child: Column(
                                    children: [
                                      const Icon(
                                        Icons.search_off_rounded,
                                        color: AppColors.textSecondary,
                                        size: 48,
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'No Packages Found',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'No packages match "$_searchQuery" under $categoryLabel.',
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      ElevatedButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {
                                            _searchQuery = '';
                                            _currentCategoryIndex = 0;
                                          });
                                          _scrollToActiveCategoryChip(0);
                                          if (_pageController.hasClients) {
                                            _pageController.animateToPage(
                                              0,
                                              duration: const Duration(milliseconds: 300),
                                              curve: Curves.easeInOut,
                                            );
                                          }
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: AppColors.primary,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Reset Search & Filters'),
                                      ),
                                    ],
                                  ),
                                )
                              else
                                ...filteredList.map((item) =>
                                    _buildPackageCard(item, screenWidth)),

                              const SizedBox(height: 12),

                              // Bottom Trust Guarantee Badges Row
                              _buildTrustBadgesRow(),

                              const SizedBox(height: 80), // Space for floating nav bar
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Modern Full-Width City Search Bar Widget for Pilgrim Users
  Widget _buildCitySearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.borderLight,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.06),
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
            hintText: 'Search packages by city (e.g. Mumbai, Bengaluru)...',
            hintStyle: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
            ),
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppColors.primary,
              size: 22,
            ),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded,
                        color: AppColors.textSecondary, size: 18),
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
      ),
    );
  }

  // Category Filters Row
  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 38,
      child: ListView.builder(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final cat = _categories[index];
          final isSelected = _currentCategoryIndex == index;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => _onCategoryChipTap(index),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.softGreen,
                    width: 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.30),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  children: [
                    Icon(
                      (cat['icon'] as IconData? ?? Icons.grid_view_rounded),
                      size: 16,
                      color: isSelected
                          ? Colors.white
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      (cat['label'] ?? '').toString(),
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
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
  }

  // Individual Package Card Widget
  Widget _buildPackageCard(Map<String, dynamic> item, double screenWidth) {
    final double imageWidth = (screenWidth * 0.31).clamp(100.0, 130.0);
    final badgeBgColor = item['badgeBgColor'] as Color? ?? AppColors.primary;
    final footerBg = item['footerBg'] as Color? ?? AppColors.islamicMist;

    return AnimatedTouchCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PackageDetailScreen(
              packageItem: item,
              allPackagesList: _packagesList,
              isGuest: widget.isGuest,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.9), width: 1.2),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            // Upper Content Split
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Image Container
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
                        child: Image.asset(
                          (item['imageAsset'] ?? '').toString(),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.network(
                              ApiService.getImageUrl(
                                  (item['cover_image_url'] ?? item['imageUrl'])
                                      ?.toString()),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: const Color(0xFF1E293B),
                                  child: const Center(
                                    child: Icon(
                                      Icons.mosque,
                                      color: Colors.white38,
                                      size: 36,
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                      ),

                      // Top Left Badge
                      Positioned(
                        top: 0,
                        left: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeBgColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              bottomRight: Radius.circular(8),
                            ),
                          ),
                          child: Text(
                            (item['badgeText'] ?? '').toString(),
                            style: const TextStyle(
                              color: Colors.white,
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

                // Right Details Column
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title + Heart Icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                (item['title'] ?? '').toString(),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const Icon(
                              Icons.favorite_border_rounded,
                              color: AppColors.textSecondary,
                              size: 18,
                            ),
                          ],
                        ),

                        const SizedBox(height: 2),

                        // Location & Departure City
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.primary,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item['departureCity'] ?? 'Mumbai'} • ${item['location'] ?? ''}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // 4 Golden Amenity Boxes
                        Row(
                          children: [
                            _buildGoldenAmenityBox(
                              icon: Icons.domain_rounded,
                              text: (item['makkahNights'] ?? '').toString(),
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenAmenityBox(
                              icon: Icons.mosque_outlined,
                              text: (item['madinahNights'] ?? '').toString(),
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenAmenityBox(
                              icon: Icons.directions_bus_outlined,
                              text: (item['transport'] ?? '').toString(),
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenAmenityBox(
                              icon: Icons.restaurant_outlined,
                              text: (item['meals'] ?? '').toString(),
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

            // Bottom Price & Action Footer Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: footerBg,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(18),
                  bottomRight: Radius.circular(18),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Starting From in 2 Lines with Large Price Font Size
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Starting From',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        (item['price'] ?? '').toString(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  // Right Side: Seats Badge + View Details Button
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Available Seats Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: AppColors.emerald.withOpacity(0.5)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.event_seat_rounded,
                              color: AppColors.primary,
                              size: 11,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              'Seats: ${item['availableSeatsCount'] ?? '10'}',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // 3D Elevated View Details Button
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF0B4D3A), Color(0xFF047857)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF0B4D3A).withOpacity(0.30),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => PackageDetailScreen(
                                    packageItem: item,
                                    allPackagesList: _packagesList,
                                    isGuest: widget.isGuest,
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'View Details',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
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
    );
  }

  Widget _buildGoldenAmenityBox({required IconData icon, required String text}) {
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
            Icon(icon, color: AppColors.primary, size: 14),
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

  // Trust Badges Footer
  Widget _buildTrustBadgesRow() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildTrustItem(
              icon: Icons.verified_user_outlined,
              title: '100% Safe & Secure\nBooking',
            ),
          ),
          Container(
            height: 24,
            width: 1,
            color: AppColors.borderLight,
          ),
          Expanded(
            child: _buildTrustItem(
              icon: Icons.volunteer_activism_outlined,
              title: 'Best Price\nGuarantee',
            ),
          ),
          Container(
            height: 24,
            width: 1,
            color: AppColors.borderLight,
          ),
          Expanded(
            child: _buildTrustItem(
              icon: Icons.headset_mic_outlined,
              title: '24/7 Customer\nSupport',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrustItem({
    required IconData icon,
    required String title,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 16,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            title,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 9,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}
