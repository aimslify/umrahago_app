import 'package:flutter/material.dart';
import '../../screens/login_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/three_d_dual_color_button.dart';
import '../../widgets/umrah_app_bar.dart';
import 'package_detail_screen.dart';

class WishlistScreen extends StatefulWidget {
  final VoidCallback? onExplorePackagesTap;
  final bool isGuest;

  const WishlistScreen({
    super.key,
    this.onExplorePackagesTap,
    this.isGuest = false,
  });

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  int _currentCategoryIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);
  final ScrollController _categoryScrollController = ScrollController();

  final List<Map<String, dynamic>> _wishlistCategories = [
    {'label': 'All Wishlist (4)', 'categoryKey': 'All', 'icon': Icons.favorite_border_rounded},
    {'label': 'Economy (1)', 'categoryKey': 'Economy', 'icon': Icons.account_balance_wallet_outlined},
    {'label': 'Standard (1)', 'categoryKey': 'Standard', 'icon': Icons.star_outline_rounded},
    {'label': 'Premium (1)', 'categoryKey': 'Premium', 'icon': Icons.workspace_premium_outlined},
    {'label': 'Deluxe (1)', 'categoryKey': 'Deluxe', 'icon': Icons.diamond_outlined},
  ];

  final List<Map<String, dynamic>> _wishlistItems = [
    {
      'id': '1',
      'title': 'Standard Umrah Package',
      'category': 'Standard',
      'badgeText': 'STANDARD',
      'badgeBg': const Color(0xFFE86A17),
      'location': 'Makkah • Madinah',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '4 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹54,500',
      'savedDate': 'Saved on 20 May 2026',
      'imageAsset': 'assets/images/makka.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
    {
      'id': '2',
      'title': 'Economy Umrah Package',
      'category': 'Economy',
      'badgeText': 'ECONOMY',
      'badgeBg': const Color(0xFF16A34A),
      'location': 'Makkah • Madinah',
      'makkahNights': '3 Nights\nMakkah',
      'madinahNights': '3 Nights\nMadinah',
      'transport': 'Shared\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹48,999',
      'savedDate': 'Saved on 18 May 2026',
      'imageAsset': 'assets/images/madina.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1564769625905-50e93615e769?q=80&w=600',
    },
    {
      'id': '3',
      'title': 'Premium Umrah Package',
      'category': 'Premium',
      'badgeText': 'PREMIUM',
      'badgeBg': const Color(0xFFD97706),
      'location': 'Makkah • Madinah',
      'makkahNights': '5 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹1,19,999',
      'savedDate': 'Saved on 15 May 2026',
      'imageAsset': 'assets/images/ghouse.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600',
    },
    {
      'id': '4',
      'title': 'Deluxe Umrah Package',
      'category': 'Deluxe',
      'badgeText': 'DELUXE',
      'badgeBg': const Color(0xFF581C87),
      'location': 'Makkah • Madinah',
      'makkahNights': '5 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹1,59,999',
      'savedDate': 'Saved on 10 May 2026',
      'imageAsset': 'assets/images/makka.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=600',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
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

  void _removeFromWishlist(String id) {
    setState(() {
      _wishlistItems.removeWhere((item) => (item['id'] ?? '').toString() == id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Package removed from your wishlist'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Shared Top App Bar
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
          ),

          // Body Container
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: widget.isGuest
                  ? Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Center(child: _buildGuestWishlistView(context)),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 12),

                        // Category Filter Tabs Row
                        _buildCategoryFilters(),

                        const SizedBox(height: 10),

                        // Swipeable PageView Content
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _wishlistCategories.length,
                            onPageChanged: (index) {
                              setState(() {
                                _currentCategoryIndex = index;
                              });
                              _scrollToActiveCategoryChip(index);
                            },
                            itemBuilder: (context, index) {
                              final cat = _wishlistCategories[index];
                              final key =
                                  (cat['categoryKey'] ?? 'All').toString();

                              final filtered = key == 'All'
                                  ? _wishlistItems
                                  : _wishlistItems
                                      .where((item) =>
                                          (item['category'] ?? '')
                                              .toString() ==
                                          key)
                                      .toList();

                              if (filtered.isEmpty) {
                                return _buildEmptyWishlistState(
                                    context, cat['label'].toString());
                              }

                              return ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                    16, 4, 16, 90),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, idx) {
                                  final item = filtered[idx];
                                  return _buildWishlistCard(context, item);
                                },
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

  Widget _buildGuestWishlistView(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppColors.royalGold.withValues(alpha: 0.40),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppColors.islamicMist,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_border_rounded,
              color: AppColors.primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Save Your Favorite Packages',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Log in or register your pilgrim account to bookmark Umrah packages and sync your wishlist across all devices.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 20),
          ThreeDDualColorButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const LoginScreen(),
                ),
              );
            },
            text: 'Log In to Sync Wishlist',
            icon: Icons.login_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWishlistState(BuildContext context, String categoryLabel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.favorite_outline_rounded,
              color: AppColors.textSecondary,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'No $categoryLabel Saved',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Save your favorite Umrah packages to compare prices and details anytime.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: () {
                if (widget.onExplorePackagesTap != null) {
                  widget.onExplorePackagesTap!();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: const Text('Explore Packages'),
            ),
          ],
        ),
      ),
    );
  }

  // Category Filter Tabs Row
  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 38,
      child: ListView.builder(
        controller: _categoryScrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _wishlistCategories.length,
        itemBuilder: (context, index) {
          final cat = _wishlistCategories[index];
          final isSelected = _currentCategoryIndex == index;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => _onCategoryChipTap(index),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
                      (cat['icon'] as IconData? ?? Icons.favorite_border_rounded),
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

  // Individual Wishlist Card Widget
  Widget _buildWishlistCard(BuildContext context, Map<String, dynamic> item) {
    final badgeBg = item['badgeBg'] as Color? ?? AppColors.primary;
    final itemId = (item['id'] ?? '').toString();
    final itemTitle = (item['title'] ?? '').toString();

    return AnimatedTouchCard(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => PackageDetailScreen(
              packageItem: item,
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
                  width: 110,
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
                          errorBuilder: (context, error, stackTrace) =>
                              Image.network(
                            (item['imageUrl'] ?? '').toString(),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                              color: const Color(0xFF1E293B),
                              child: const Center(
                                child: Icon(Icons.mosque,
                                    color: Colors.white38, size: 36),
                              ),
                            ),
                          ),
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
                            color: badgeBg,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              bottomRight: Radius.circular(8),
                            ),
                          ),
                          child: Text(
                            (item['badgeText'] ?? '').toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 8.5,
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
                        // Title + Active Red Heart Trash Button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                itemTitle,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            InkWell(
                              onTap: () => _removeFromWishlist(itemId),
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFEE2E2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: Color(0xFFE53935),
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 2),

                        // Location
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.primary,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              (item['location'] ?? '').toString(),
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                      text: 'Starting from ',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      children: [
                        TextSpan(
                          text: (item['price'] ?? '').toString(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // View Details Button Right
                  ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: AppColors.primary,
                          content: Text('Viewing $itemTitle'),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Row(
                      children: const [
                        Text('Details', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                        SizedBox(width: 2),
                        Icon(Icons.chevron_right_rounded, size: 14),
                      ],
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
}
