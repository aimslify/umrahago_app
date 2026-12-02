import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../agent/screens/agent_analytics_screen.dart';
import '../agent/screens/agent_dashboard_screen.dart';
import '../agent/screens/agent_packages_screen.dart';
import '../agent/screens/agent_profile_screen.dart';
import '../agent/screens/agent_bookings_screen.dart';
import '../models/user_role.dart';
import '../pilgrim/screens/ai_assistant_screen.dart';
import '../pilgrim/screens/bookings_screen.dart';
import '../pilgrim/screens/home_screen.dart';
import '../pilgrim/screens/packages_screen.dart';
import '../pilgrim/screens/profile_screen.dart';
import '../pilgrim/screens/wishlist_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/crescent_mosque_logo.dart';
import '../widgets/package_ai_bot_sheet.dart';

class MainNavigationScreen extends StatefulWidget {
  final UserRole initialRole;
  final Map<String, dynamic>? userData;

  const MainNavigationScreen({
    super.key,
    this.initialRole = UserRole.pilgrimUser,
    this.userData,
  });

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  late UserRole _currentRole;

  final List<Map<String, dynamic>> _masterCatalogPackages = const [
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
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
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
      'imageUrl':
          'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?q=80&w=600',
    },
    {
      'title': 'Standard Umrah Package',
      'category': 'Standard',
      'badgeText': 'STANDARD',
      'badgeBgColor': Color(0xFFE86A17),
      'location': 'Makkah • Madinah',
      'departureCity': 'Hyderabad',
      'departureState': 'Telangana',
      'availableSeatsCount': '15',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '4 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹54,500',
      'imageUrl':
          'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=600',
    },
    {
      'title': 'Chennai Special Umrah Package',
      'category': 'Standard',
      'badgeText': 'STANDARD',
      'badgeBgColor': Color(0xFFE86A17),
      'location': 'Makkah • Madinah',
      'departureCity': 'Chennai',
      'departureState': 'Tamil Nadu',
      'availableSeatsCount': '14',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '4 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹56,999',
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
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
      'imageUrl':
          'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600',
    },
    {
      'title': 'Deluxe Umrah Package',
      'category': 'Deluxe',
      'badgeText': 'DELUXE',
      'badgeBgColor': Color(0xFF581C87),
      'location': 'Makkah • Madinah',
      'departureCity': 'New Delhi',
      'departureState': 'Delhi',
      'availableSeatsCount': '8',
      'makkahNights': '5 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹1,59,999',
      'imageUrl':
          'https://images.unsplash.com/photo-1618773928121-c32242e63f39?q=80&w=600',
    },
  ];

  @override
  void initState() {
    super.initState();
    _currentRole = widget.initialRole;
  }

  void _switchUserRole(UserRole newRole) {
    setState(() {
      _currentRole = newRole;
      _currentIndex = 0; // Reset to first tab of new role
    });

    final roleName =
        newRole == UserRole.travelAgent ? 'Travel Partner' : 'Pilgrim User';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        content: Text('Switched to $roleName Portal'),
      ),
    );
  }

  List<Widget> _getPilgrimPages() {
    final isGuest =
        widget.userData?['is_guest'] == true || widget.userData == null;

    return [
      HomeScreen(
        userData: widget.userData,
        onViewAllPackagesTap: () => setState(() => _currentIndex = 1),
      ),
      PackagesScreen(
        userData: widget.userData,
        onBackTap: () => setState(() => _currentIndex = 0),
      ),
      BookingsScreen(
        isGuest: isGuest,
      ),
      WishlistScreen(
        onExplorePackagesTap: () => setState(() => _currentIndex = 1),
        isGuest: isGuest,
      ),
      ProfileScreen(
        userData: widget.userData,
        onViewAllBookingsTap: () => setState(() => _currentIndex = 2),
        currentRole: _currentRole,
        onSwitchRole: _switchUserRole,
      ),
    ];
  }

  List<Widget> _getAgentPages() {
    return [
      AgentDashboardScreen(
        userData: widget.userData,
        onSwitchToPilgrimMode: () => _switchUserRole(UserRole.pilgrimUser),
      ),
      AgentPackagesScreen(
        userData: widget.userData,
      ),
      const AgentAnalyticsScreen(),
      AgentProfileScreen(
        userData: widget.userData,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isAgent = _currentRole == UserRole.travelAgent;
    final pages = isAgent ? _getAgentPages() : _getPilgrimPages();

    // Ensure _currentIndex is within bounds when switching roles
    if (_currentIndex >= pages.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      extendBody: true, // Content extends behind navigation bar
      drawer: _buildAppDrawer(),
      body: Stack(
        children: [
          // Active Screen Tab Content
          IndexedStack(
            index: _currentIndex,
            children: pages,
          ),

          // Hovering Floating AI Bot Capsule Button across ALL screens!
          _buildHoveringAiButton(),
        ],
      ),
      bottomNavigationBar: _buildRoundedSquareBottomNavBar(isAgent),
    );
  }

  // Pure Floating Bot Icon (No background circular shape, transparent container)
  Widget _buildHoveringAiButton() {
    return Positioned(
      bottom: 84, // Anchored nicely above floating bottom nav bar
      right: 16,
      child: GestureDetector(
        onTap: () {
          PackageAiBotSheet.show(
            context,
            packagesList: _masterCatalogPackages,
          );
        },
        child: Image.asset(
          'assets/images/bot.png',
          width: 56,
          height: 56,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.royalGold,
              size: 28,
            ),
          ),
        ),
      ),
    );
  }

  // Floating Bottom Navigation Bar (5 Items for Pilgrim, 4 Items for Agent)
  Widget _buildRoundedSquareBottomNavBar(bool isAgent) {
    final items = isAgent ? _getAgentNavItems() : _getPilgrimNavItems();
    final itemCount = items.length;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12, top: 4),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              height: 66,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.88),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withOpacity(0.9),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final totalWidth = constraints.maxWidth;
                  final itemWidth = totalWidth / itemCount;

                  final double alignX = itemCount > 1
                      ? -1.0 + (_currentIndex * 2.0 / (itemCount - 1))
                      : 0.0;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Sliding ROUNDED SQUARE Green Box
                      AnimatedAlign(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment(alignX, 0.0),
                        child: SizedBox(
                          width: itemWidth,
                          child: Center(
                            child: Container(
                              width: (itemWidth * 0.88).clamp(52.0, 78.0),
                              height: 52,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withOpacity(0.30),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Foreground Nav Bar Items Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(itemCount, (index) {
                          final item = items[index];
                          final isSelected = _currentIndex == index;

                          return Expanded(
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _currentIndex = index;
                                });
                              },
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  // Icon Center Box
                                  SizedBox(
                                    height: 26,
                                    child: Center(
                                      child: HugeIcon(
                                        icon: item['icon'] as dynamic,
                                        color: isSelected
                                            ? AppColors.royalGold
                                            : AppColors.textSecondary,
                                        size: 22.0,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  // Typography Label Below Icon
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: AnimatedDefaultTextStyle(
                                      duration: const Duration(milliseconds: 200),
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                        fontSize: 10,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w500,
                                        letterSpacing: 0.1,
                                      ),
                                      child: Text((item['label'] ?? '').toString()),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getPilgrimNavItems() {
    return const [
      {
        'label': 'Home',
        'icon': HugeIcons.strokeRoundedHome01,
      },
      {
        'label': 'Packages',
        'icon': HugeIcons.strokeRoundedLuggage01,
      },
      {
        'label': 'Bookings',
        'icon': HugeIcons.strokeRoundedTicket01,
      },
      {
        'label': 'Wishlist',
        'icon': HugeIcons.strokeRoundedFavourite,
      },
      {
        'label': 'Profile',
        'icon': HugeIcons.strokeRoundedUserCircle,
      },
    ];
  }

  List<Map<String, dynamic>> _getAgentNavItems() {
    return const [
      {
        'label': 'Dashboard',
        'icon': HugeIcons.strokeRoundedHome01,
      },
      {
        'label': 'Packages',
        'icon': HugeIcons.strokeRoundedLuggage01,
      },
      {
        'label': 'Analytics',
        'icon': HugeIcons.strokeRoundedAnalyticsUp,
      },
      {
        'label': 'Profile',
        'icon': HugeIcons.strokeRoundedUserCircle,
      },
    ];
  }

  // App Drawer Component
  Widget _buildAppDrawer() {
    final isAgent = _currentRole == UserRole.travelAgent;

    return Drawer(
      backgroundColor: AppColors.surface,
      child: Column(
        children: [
          // Drawer Header
          Container(
            width: double.infinity,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              bottom: 20,
              left: 20,
              right: 20,
            ),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CrescentMosqueLogo(size: 38),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isAgent ? 'UmrahaGo Agent' : 'UmrahaGo',
                          style: const TextStyle(
                            color: AppColors.royalGold,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'Pilgrim & Partner Portal',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 10.5,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.royalGold.withOpacity(0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isAgent ? Icons.business_center : Icons.person_rounded,
                        color: AppColors.royalGold,
                        size: 13,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isAgent ? 'Travel Agent Portal' : 'Pilgrim Mode Active',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Drawer List Options
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ListTile(
                  leading: const Icon(Icons.swap_horiz_rounded,
                      color: AppColors.primary),
                  title: Text(
                    isAgent
                        ? 'Switch to Pilgrim Mode'
                        : 'Switch to Partner Portal',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    isAgent
                        ? 'Browse as Pilgrim'
                        : 'Manage agency packages & sales',
                    style: const TextStyle(fontSize: 11),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _switchUserRole(
                      isAgent ? UserRole.pilgrimUser : UserRole.travelAgent,
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.home_outlined,
                      color: AppColors.primary),
                  title: const Text('Home'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentIndex = 0);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.work_outline,
                      color: AppColors.primary),
                  title: const Text('Packages'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentIndex = 1);
                  },
                ),
                ListTile(
                  leading: Image.asset(
                    'assets/images/bot.png',
                    width: 22,
                    height: 22,
                    errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.primary),
                  ),
                  title: const Text('Umrah AI Assistant'),
                  subtitle: const Text('Ask bot & compare packages',
                      style: TextStyle(fontSize: 10.5)),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const AiAssistantScreen(),
                      ),
                    );
                  },
                ),
                if (!isAgent)
                  ListTile(
                    leading: const Icon(Icons.confirmation_number_outlined,
                        color: AppColors.primary),
                    title: const Text('Bookings'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 2);
                    },
                  ),
                if (isAgent)
                  ListTile(
                    leading: const Icon(Icons.analytics_outlined,
                        color: AppColors.primary),
                    title: const Text('Analytics'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 2);
                    },
                  ),
                if (!isAgent)
                  ListTile(
                    leading: const Icon(Icons.favorite_outline,
                        color: AppColors.primary),
                    title: const Text('Wishlist'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() => _currentIndex = 3);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.person_outline,
                      color: AppColors.primary),
                  title: const Text('Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentIndex = isAgent ? 3 : 4);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.headset_mic_outlined,
                      color: AppColors.secondary),
                  title: const Text('24/7 Pilgrim Support'),
                  onTap: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppColors.primary,
                        content: Text('Connecting to 24/7 Pilgrim Support...'),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
