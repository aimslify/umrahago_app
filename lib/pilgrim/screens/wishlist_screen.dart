import 'package:flutter/material.dart';
import '../../screens/main_navigation_screen.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exact_package_card.dart';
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

  List<Map<String, dynamic>> _wishlistItems = [];
  bool _isLoading = true;
  bool _signedInLocally = false;

  static const List<Map<String, dynamic>> _baseCategories = [
    {'label': 'All', 'categoryKey': 'All', 'icon': Icons.favorite_border_rounded},
    {'label': 'Economy', 'categoryKey': 'Economy', 'icon': Icons.account_balance_wallet_outlined},
    {'label': 'Budget', 'categoryKey': 'Budget', 'icon': Icons.savings_outlined},
    {'label': 'Comfort', 'categoryKey': 'Comfort', 'icon': Icons.star_outline_rounded},
    {'label': 'Deluxe', 'categoryKey': 'Deluxe', 'icon': Icons.diamond_outlined},
    {'label': 'Premium', 'categoryKey': 'Premium', 'icon': Icons.workspace_premium_outlined},
    {'label': 'VIP', 'categoryKey': 'VIP', 'icon': Icons.auto_awesome_outlined},
  ];

  @override
  void initState() {
    super.initState();
    _loadWishlist();
    ApiService.wishlistVersion.addListener(_loadWishlist);
  }

  @override
  void didUpdateWidget(covariant WishlistScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isGuest != widget.isGuest) {
      _loadWishlist();
    }
  }

  @override
  void dispose() {
    ApiService.wishlistVersion.removeListener(_loadWishlist);
    _pageController.dispose();
    _categoryScrollController.dispose();
    super.dispose();
  }

  bool get _effectiveIsGuest => widget.isGuest && !_signedInLocally;

  Future<void> _loadWishlist() async {
    setState(() => _isLoading = true);
    final items = await ApiService.fetchWishlistPackages();
    if (!mounted) return;
    setState(() {
      _wishlistItems = items;
      _isLoading = false;
    });
  }

  List<Map<String, dynamic>> get _dynamicCategories {
return _baseCategories.map((cat) {
final key = cat['categoryKey'].toString();
final count = key == 'All'
? _wishlistItems.length
: _wishlistItems
.where((i) =>
(i['pkg_cat'] ?? i['category'] ?? '').toString().toLowerCase() ==
key.toLowerCase())
.length;
return {
...cat,
'displayLabel': key == 'All' ? 'All Wishlist ($count)' : '$key ($count)',
};
}).toList();
}

void _scrollToActiveCategoryChip(int index) {
if (!_categoryScrollController.hasClients) return;
const double itemExtent = 115.0;
final double targetOffset = (index * itemExtent) - 90.0;
final double maxScroll = _categoryScrollController.position.maxScrollExtent;
final double minScroll = _categoryScrollController.position.minScrollExtent;

_categoryScrollController.animateTo(
targetOffset.clamp(minScroll, maxScroll),
duration: const Duration(milliseconds: 250),
curve: Curves.easeInOut,
);
}

void _onCategoryChipTap(int index) {
setState(() => _currentCategoryIndex = index);
_scrollToActiveCategoryChip(index);
if (_pageController.hasClients) {
_pageController.animateToPage(
index,
duration: const Duration(milliseconds: 300),
curve: Curves.easeInOut,
);
}
}

  Future<void> _promptGuestCloudSync() async {
    final userObj = await MainNavigationScreen.showQuickOtpDialog(
      context,
      isAgentLogin: false,
    );
    if (userObj != null && mounted) {
      setState(() => _signedInLocally = true);
      await _loadWishlist();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF064E3B),
          content: Text('Wishlist synced to your Pilgrim account!'),
        ),
      );
    }
  }

@override
Widget build(BuildContext context) {
final categories = _dynamicCategories;

return Container(
color: AppColors.background,
child: Column(
children: [
UmrahAppBar(
currentLocation: 'Bengaluru, India',
onLocationTap: () {},
onNotificationTap: _loadWishlist,
notificationCount: _effectiveIsGuest ? 0 : 2,
),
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

if (_effectiveIsGuest) _buildGuestSyncBanner(),

_buildCategoryFilters(categories),

const SizedBox(height: 10),

Expanded(
child: _isLoading
? const Center(
child: CircularProgressIndicator(
color: AppColors.primary,
),
)
: PageView.builder(
controller: _pageController,
itemCount: categories.length,
onPageChanged: (index) {
setState(() => _currentCategoryIndex = index);
_scrollToActiveCategoryChip(index);
},
itemBuilder: (context, index) {
final cat = categories[index];
final key = (cat['categoryKey'] ?? 'All').toString();

final filtered = key == 'All'
? _wishlistItems
: _wishlistItems
.where((item) =>
(item['pkg_cat'] ??
item['category'] ??
'')
.toString()
.toLowerCase() ==
key.toLowerCase())
.toList();

if (filtered.isEmpty) {
return RefreshIndicator(
color: AppColors.primary,
onRefresh: _loadWishlist,
child: ListView(
physics:
const AlwaysScrollableScrollPhysics(),
children: [
SizedBox(
height:
MediaQuery.of(context).size.height *
0.52,
child: _buildEmptyWishlistState(
context,
key == 'All' ? 'Packages' : key,
),
),
],
),
);
}

return RefreshIndicator(
color: AppColors.primary,
onRefresh: _loadWishlist,
child: ListView.separated(
physics: const AlwaysScrollableScrollPhysics(
parent: BouncingScrollPhysics(),
),
padding:
const EdgeInsets.fromLTRB(16, 4, 16, 90),
itemCount: filtered.length,
separatorBuilder: (_, __) =>
const SizedBox(height: 12),
itemBuilder: (context, idx) {
return _buildWishlistCard(
context,
filtered[idx],
);
},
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

Widget _buildGuestSyncBanner() {
return Container(
margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
decoration: BoxDecoration(
color: const Color(0xFFE3F5EC),
borderRadius: BorderRadius.circular(14),
border: Border.all(color: AppColors.softGreen),
),
child: Row(
children: [
const Icon(
Icons.cloud_sync_outlined,
color: AppColors.primary,
size: 20,
),
const SizedBox(width: 10),
const Expanded(
child: Text(
'Saved locally on this phone. Sign in via OTP to back up across devices.',
style: TextStyle(
color: AppColors.textPrimary,
fontSize: 11,
fontWeight: FontWeight.w600,
),
),
),
const SizedBox(width: 8),
InkWell(
onTap: _promptGuestCloudSync,
borderRadius: BorderRadius.circular(10),
child: Container(
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
decoration: BoxDecoration(
color: AppColors.primary,
borderRadius: BorderRadius.circular(10),
),
child: const Text(
'Sync',
style: TextStyle(
color: Colors.white,
fontSize: 11,
fontWeight: FontWeight.bold,
),
),
),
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
'No $categoryLabel Saved Yet',
style: const TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
color: AppColors.textPrimary,
),
),
const SizedBox(height: 4),
const Text(
'Tap the heart icon on any Umrah or Ziyarat package to compare prices and hotels here.',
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

  Widget _buildCategoryFilters(List<Map<String, dynamic>> categories) {
return SizedBox(
height: 38,
child: ListView.builder(
controller: _categoryScrollController,
scrollDirection: Axis.horizontal,
padding: const EdgeInsets.symmetric(horizontal: 16),
itemCount: categories.length,
itemBuilder: (context, index) {
final cat = categories[index];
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
color:
isSelected ? AppColors.primary : AppColors.softGreen,
width: 1,
),
boxShadow: isSelected
? [
BoxShadow(
color: AppColors.primary.withValues(alpha: 0.30),
blurRadius: 6,
offset: const Offset(0, 3),
),
]
: [],
),
child: Row(
children: [
Icon(
(cat['icon'] as IconData? ??
Icons.favorite_border_rounded),
size: 16,
color:
isSelected ? Colors.white : AppColors.textSecondary,
),
const SizedBox(width: 6),
Text(
(cat['displayLabel'] ?? '').toString(),
style: TextStyle(
color:
isSelected ? Colors.white : AppColors.textPrimary,
fontSize: 12,
fontWeight:
isSelected ? FontWeight.bold : FontWeight.w500,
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

  Widget _buildWishlistCard(BuildContext context, Map<String, dynamic> item) {
    return ExactPackageCard(
      item: item,
      isFavorite: true,
      onTap: () {
        Navigator.of(context)
            .push(
          MaterialPageRoute(
            builder: (context) => PackageDetailScreen(
              packageItem: item,
              isGuest: _effectiveIsGuest,
            ),
          ),
        )
            .then((_) => _loadWishlist());
      },
      onFavoriteTap: () {
        _loadWishlist();
      },
    );
  }
}
