import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../screens/main_navigation_screen.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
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

Future<void> _removeFromWishlist(int packageId) async {
setState(() {
_wishlistItems.removeWhere(
(item) => (item['package_id'] ?? item['id']) == packageId,
);
});
await ApiService.toggleWishlist(packageId);
if (!mounted) return;
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
backgroundColor: AppColors.primary,
duration: Duration(seconds: 2),
content: Text('Package removed from your wishlist'),
),
);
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

Color _badgeColorForCategory(String cat) {
switch (cat.toLowerCase()) {
case 'economy':
return const Color(0xFF16A34A);
case 'budget':
return const Color(0xFF0D9488);
case 'comfort':
case 'standard':
return const Color(0xFFE86A17);
case 'deluxe':
return const Color(0xFF581C87);
case 'premium':
case 'vip':
return const Color(0xFFD97706);
default:
return AppColors.primary;
}
}

String _formatInr(dynamic rawPrice) {
if (rawPrice == null) return '₹0';
final str = rawPrice.toString();
if (str.contains('₹')) return str;
final numVal = double.tryParse(str) ?? 0;
final intVal = numVal.round().toString();
if (intVal.length <= 3) return '₹$intVal';
final last3 = intVal.substring(intVal.length - 3);
final rest = intVal.substring(0, intVal.length - 3);
final formattedRest = rest.replaceAllMapped(
RegExp(r'(\d)(?=(\d{2})+$)'),
(m) => '${m[1]},',
);
return '₹$formattedRest,$last3';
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
final pkgId = int.tryParse('${item['package_id'] ?? item['id'] ?? 0}') ?? 0;
final category = (item['pkg_cat'] ?? item['category'] ?? 'Economy').toString();
final badgeBg = _badgeColorForCategory(category);
final itemTitle = (item['pkg_name'] ?? item['title'] ?? 'Umrah Package').toString();
final deptCity = (item['dept_city'] ?? item['departure_city'] ?? 'India').toString();
final agencyName = (item['agency_name'] ?? 'Verified Partner').toString();
final duration = int.tryParse('${item['trip_duration'] ?? item['duration_days'] ?? 15}') ?? 15;
final makkahNights = (item['makkah_nights'] ?? '').toString();
final madinahNights = (item['madinah_nights'] ?? '').toString();
final bannerUrl = ApiService.getImageUrl(
(item['banner_image_url'] ?? item['cover_image_url'] ?? '').toString(),
);

void openDetails() {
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
}

return AnimatedTouchCard(
onTap: openDetails,
child: Container(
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
width: 110,
height: 112,
child: Stack(
fit: StackFit.expand,
children: [
ClipRRect(
borderRadius: const BorderRadius.only(
topLeft: Radius.circular(18),
),
child: CachedNetworkImage(
imageUrl: bannerUrl,
fit: BoxFit.cover,
placeholder: (context, url) => Container(
color: AppColors.islamicMist,
child: const Center(
child: Icon(
Icons.mosque_outlined,
color: AppColors.primary,
),
),
),
errorWidget: (context, url, error) => Container(
color: const Color(0xFF1E293B),
child: const Center(
child: Icon(
Icons.mosque,
color: Colors.white38,
size: 34,
),
),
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
category.toUpperCase(),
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
Expanded(
child: Padding(
padding: const EdgeInsets.all(10),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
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
onTap: () => _removeFromWishlist(pkgId),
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
Row(
children: [
const Icon(
Icons.flight_takeoff_rounded,
color: AppColors.primary,
size: 12,
),
const SizedBox(width: 4),
Expanded(
child: Text(
'From $deptCity • $agencyName',
maxLines: 1,
overflow: TextOverflow.ellipsis,
style: const TextStyle(
color: AppColors.textSecondary,
fontSize: 11,
fontWeight: FontWeight.w500,
),
),
),
],
),
const SizedBox(height: 8),
Row(
children: [
_buildGoldenAmenityBox(
icon: Icons.domain_rounded,
text: makkahNights.isNotEmpty
? '$makkahNights N\nMakkah' : '${(duration / 2).ceil()} N\nMakkah',
),
const SizedBox(width: 4),
_buildGoldenAmenityBox(
icon: Icons.mosque_outlined,
text: madinahNights.isNotEmpty
? '$madinahNights N\nMadinah' : '${(duration / 2).floor()} N\nMadinah',
),
const SizedBox(width: 4),
_buildGoldenAmenityBox(
icon: Icons.calendar_today_outlined,
text: '$duration Days\nTrip',
),
const SizedBox(width: 4),
_buildGoldenAmenityBox(
icon: Icons.event_seat_outlined,
text:
'${item['available_seats'] ?? 10} Seats\nLeft',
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
text: _formatInr(
item['package_price'] ?? item['price'],
),
style: const TextStyle(
color: AppColors.primary,
fontSize: 17,
fontWeight: FontWeight.bold,
),
),
],
),
),
                ElevatedButton(
                  onPressed: openDetails,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                  ),
                  child: const Text(
                    'View Details',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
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

  Widget _buildGoldenAmenityBox({
    required IconData icon,
    required String text,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: AppColors.primary.withValues(alpha: 0.15),
            width: 0.8,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 14, color: AppColors.primary),
            const SizedBox(height: 2),
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
                height: 1.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
