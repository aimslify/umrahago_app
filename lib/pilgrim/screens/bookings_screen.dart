import 'package:flutter/material.dart';
import '../../screens/login_screen.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/three_d_dual_color_button.dart';
import '../../widgets/umrah_app_bar.dart';

class BookingsScreen extends StatefulWidget {
  final bool isGuest;

  const BookingsScreen({
    super.key,
    this.isGuest = false,
  });

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  int _currentCategoryIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);
  final ScrollController _categoryScrollController = ScrollController();

  final List<Map<String, dynamic>> _bookingCategories = [
    {'label': 'All Bookings', 'icon': Icons.confirmation_number_outlined},
    {'label': 'Upcoming', 'icon': Icons.calendar_month_outlined},
    {'label': 'Completed', 'icon': Icons.check_circle_outline_rounded},
    {'label': 'Cancelled', 'icon': Icons.cancel_outlined},
  ];

  final List<Map<String, dynamic>> _bookingsList = [
    {
      'id': 'UGO78321',
      'title': 'Standard Umrah Package',
      'category': 'Upcoming',
      'statusText': 'Confirmed',
      'statusBg': const Color(0xFFFEF3C7),
      'statusTextColor': const Color(0xFFD97706),
      'badgeText': 'Upcoming',
      'badgeBg': const Color(0xFF16A34A),
      'location': 'Makkah • Madinah',
      'dates': '20 Aug – 28 Aug 2026\n(9 Days)',
      'travellers': '2 Travellers',
      'hotel': '4★ Hotel',
      'transport': 'Private\nTransport',
      'amount': '₹54,500',
      'paymentStatus': 'Paid',
      'isCancelledText': false,
      'hasManageBtn': true,
      'imageAsset': 'assets/images/makka.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
    {
      'id': 'UGO68214',
      'title': 'Economy Umrah Package',
      'category': 'Upcoming',
      'statusText': 'Confirmed',
      'statusBg': const Color(0xFFFEF3C7),
      'statusTextColor': const Color(0xFFD97706),
      'badgeText': 'Upcoming',
      'badgeBg': const Color(0xFF16A34A),
      'location': 'Makkah • Madinah',
      'dates': '10 Sep – 17 Sep 2026\n(8 Days)',
      'travellers': '3 Travellers',
      'hotel': '3★ Hotel',
      'transport': 'Shared\nTransport',
      'amount': '₹48,997',
      'paymentStatus': 'Paid',
      'isCancelledText': false,
      'hasManageBtn': true,
      'imageAsset': 'assets/images/madina.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1564769625905-50e93615e769?q=80&w=600',
    },
    {
      'id': 'UGO56123',
      'title': 'Premium Umrah Package',
      'category': 'Completed',
      'statusText': 'Completed',
      'statusBg': const Color(0xFFDCFCE7),
      'statusTextColor': const Color(0xFF166534),
      'badgeText': 'Completed',
      'badgeBg': const Color(0xFF059669),
      'location': 'Makkah • Madinah',
      'dates': '05 Jun – 15 Jun 2026\n(11 Days)',
      'travellers': '2 Travellers',
      'hotel': '5★ Hotel',
      'transport': 'Private\nTransport',
      'amount': '₹1,19,998',
      'paymentStatus': 'Paid on 01 Jun 2026',
      'isCancelledText': false,
      'hasManageBtn': false,
      'imageAsset': 'assets/images/ghouse.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600',
    },
    {
      'id': 'UGO43110',
      'title': 'Deluxe Umrah Package',
      'category': 'Cancelled',
      'statusText': 'Cancelled',
      'statusBg': const Color(0xFFFEE2E2),
      'statusTextColor': const Color(0xFFDC2626),
      'badgeText': 'Cancelled',
      'badgeBg': const Color(0xFFEF4444),
      'location': 'Makkah • Madinah',
      'dates': '12 May – 22 May 2026\n(11 Days)',
      'travellers': '2 Travellers',
      'hotel': '5★ Hotel',
      'transport': 'Private\nTransport',
      'amount': '₹1,59,999',
      'paymentStatus': 'Cancelled on 25 Apr 2026',
      'isCancelledText': true,
      'hasManageBtn': false,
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
                      child: Center(child: _buildGuestBookingsView(context)),
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 12),

                        // Acoustic Light Green Booking Stats Header
                        _buildElegantBookingStatsCard(),

                        const SizedBox(height: 12),

                        // Category Filter Tabs Row
                        _buildCategoryFilters(),

                        const SizedBox(height: 10),

                        // Swipeable PageView Content
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: _bookingCategories.length,
                            onPageChanged: (index) {
                              setState(() {
                                _currentCategoryIndex = index;
                              });
                              _scrollToActiveCategoryChip(index);
                            },
                            itemBuilder: (context, index) {
                              final cat = _bookingCategories[index];
                              final label = (cat['label'] ?? 'All').toString();

                              final filtered = label.contains('Upcoming')
                                  ? _bookingsList
                                      .where((b) =>
                                          (b['category'] ?? '')
                                              .toString() ==
                                          'Upcoming')
                                      .toList()
                                  : label.contains('Completed')
                                      ? _bookingsList
                                          .where((b) =>
                                              (b['category'] ?? '')
                                                  .toString() ==
                                              'Completed')
                                          .toList()
                                      : label.contains('Cancelled')
                                          ? _bookingsList
                                              .where((b) =>
                                                  (b['category'] ?? '')
                                                      .toString() ==
                                                  'Cancelled')
                                              .toList()
                                          : _bookingsList;

                              if (filtered.isEmpty) {
                                return _buildEmptyBookingsState(context, label);
                              }

                              return ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                    16, 4, 16, 90),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 14),
                                itemBuilder: (context, idx) {
                                  final item = filtered[idx];
                                  return _buildBookingCard(item);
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

  Widget _buildGuestBookingsView(BuildContext context) {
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
              Icons.confirmation_number_outlined,
              color: AppColors.primary,
              size: 38,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'No Active Bookings Found',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Log in or register your account to view your confirmed Umrah package bookings, download e-tickets, and track Saudi visa status.',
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
            text: 'Log In to View Bookings',
            icon: Icons.login_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBookingsState(BuildContext context, String categoryLabel) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.receipt_long_outlined,
              color: AppColors.textSecondary,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'No $categoryLabel Bookings',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'You have no $categoryLabel bookings. Discover packages on the home screen.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ACOUSTIC LIGHT EYE-APPEALING BOOKING COUNT OVERVIEW CARD (PLACED ABOVE TABS)
  Widget _buildElegantBookingStatsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F5EC), // Acoustic Light Eye-Appealing Soft Mint
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 3,
            offset: const Offset(-1, -1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(
                    Icons.auto_graph_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'My Bookings Overview',
                    style: TextStyle(
                      color: AppColors.textPrimary, // Dark Emerald (#173B2B)
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.softGreen),
                ),
                child: const Text(
                  '2026 Season',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 4 Acoustic Metric Items Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Total', '4', Icons.confirmation_number_outlined, const Color(0xFFD97706)),
              _buildStatDivider(),
              _buildStatItem('Upcoming', '2', Icons.calendar_month_outlined, const Color(0xFF10B981)),
              _buildStatDivider(),
              _buildStatItem('Completed', '1', Icons.check_circle_outline_rounded, const Color(0xFF0D9488)),
              _buildStatDivider(),
              _buildStatItem('Cancelled', '1', Icons.cancel_outlined, const Color(0xFFEF4444)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.textPrimary, // Dark Emerald (#173B2B)
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 1),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.textSecondary, // Muted Slate (#64756A)
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      height: 30,
      width: 1,
      color: AppColors.borderLight,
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
        itemCount: _bookingCategories.length,
        itemBuilder: (context, index) {
          final cat = _bookingCategories[index];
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
                      (cat['icon'] as IconData? ?? Icons.receipt_long_outlined),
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

  // Individual Booking Card Widget (Overflow-Proof & Null-Safe)
  Widget _buildBookingCard(Map<String, dynamic> item) {
    final statusBg = item['statusBg'] as Color? ?? const Color(0xFFFEF3C7);
    final statusTextColor = item['statusTextColor'] as Color? ?? const Color(0xFFD97706);

    return AnimatedTouchCard(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('Viewing Booking Details #${item['id'] ?? ''}'),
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
            // Header Row: Booking ID + Title + Status Badge Right
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.islamicMist,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.softGreen),
                    ),
                    child: Text(
                      'ID: ${item['id'] ?? ''}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      (item['title'] ?? '').toString(),
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      (item['statusText'] ?? '').toString(),
                      style: TextStyle(
                        color: statusTextColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1, color: AppColors.borderLight),

            // Middle Content Split
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Image Left
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 90,
                      height: 80,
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
                                  color: Colors.white38, size: 28),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Details Right
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              color: AppColors.primary,
                              size: 13,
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
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.calendar_today_outlined,
                              color: AppColors.primary,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                (item['dates'] ?? '').toString().replaceAll('\n', ' '),
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.people_outline_rounded,
                              color: AppColors.primary,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item['travellers'] ?? ''} • ${item['hotel'] ?? ''}',
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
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

            const Divider(height: 1, color: AppColors.borderLight),

            // Footer Price & Actions Row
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
                      text: 'Total: ',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      children: [
                        TextSpan(
                          text: (item['amount'] ?? '').toString(),
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (item['hasManageBtn'] == true)
                    Row(
                      children: [
                        OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.primary,
                                content: Text(
                                    'Downloading Voucher #${item['id'] ?? ''}'),
                              ),
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(color: AppColors.primary),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Voucher',
                              style: TextStyle(fontSize: 10.5)),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: AppColors.primary,
                                content:
                                    Text('Managing Booking #${item['id'] ?? ''}'),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Manage',
                              style: TextStyle(
                                  fontSize: 10.5, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    )
                  else
                    Flexible(
                      child: Text(
                        (item['paymentStatus'] ?? '').toString(),
                        style: TextStyle(
                          color: item['isCancelledText'] == true
                              ? const Color(0xFFDC2626)
                              : AppColors.textSecondary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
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

  // Need Help Support Footer Box
  Widget _buildNeedHelpCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: AppColors.islamicMist,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.headset_mic_outlined,
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Need Help With Your Booking?',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Our 24/7 pilgrim support team is ready to assist.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text(
              'Support',
              style: TextStyle(
                color: AppColors.secondary,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
