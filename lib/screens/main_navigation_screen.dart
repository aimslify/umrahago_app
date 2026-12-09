import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../agent/screens/agent_analytics_screen.dart';
import '../agent/screens/agent_dashboard_screen.dart';
import '../agent/screens/agent_packages_screen.dart';
import '../agent/screens/agent_profile_screen.dart';
import '../models/user_role.dart';
import '../pilgrim/screens/ai_assistant_screen.dart';
import '../pilgrim/screens/bookings_screen.dart';
import '../pilgrim/screens/home_screen.dart';
import '../pilgrim/screens/profile_screen.dart';
import '../pilgrim/screens/wishlist_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/crescent_mosque_logo.dart';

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
  Map<String, dynamic>? _currentUserData;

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
    _currentUserData = widget.userData;

    if (_currentUserData == null || _currentUserData?['full_name'] == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showStartupLoginModal();
      });
    }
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
        _currentUserData?['is_guest'] == true || _currentUserData == null;

    return [
      HomeScreen(
        userData: _currentUserData,
      ),
      BookingsScreen(
        isGuest: isGuest,
      ),
      WishlistScreen(
        onExplorePackagesTap: () => setState(() => _currentIndex = 0),
        isGuest: isGuest,
      ),
      ProfileScreen(
        userData: _currentUserData,
        onViewAllBookingsTap: () => setState(() => _currentIndex = 1),
        currentRole: _currentRole,
        onSwitchRole: _switchUserRole,
      ),
    ];
  }

  List<Widget> _getAgentPages() {
    return [
      AgentDashboardScreen(
        userData: _currentUserData,
        onSwitchToPilgrimMode: () => _switchUserRole(UserRole.pilgrimUser),
      ),
      AgentPackagesScreen(
        userData: _currentUserData,
      ),
      const AgentAnalyticsScreen(),
      AgentProfileScreen(
        userData: _currentUserData,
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
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: _buildRoundedSquareBottomNavBar(isAgent),
    );
  }

  // Full-Width Edge-To-Edge Glassy Bottom Navigation Bar (Frosted Translucent Glass)
  Widget _buildRoundedSquareBottomNavBar(bool isAgent) {
    final items = isAgent ? _getAgentNavItems() : _getPilgrimNavItems();
    final itemCount = items.length;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78), // Ultra Translucent Frosted Glass
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.95), // Glassy top rim highlight
                width: 1.2,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.08),
                blurRadius: 18,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: SafeArea(
            top: false,
            child: Container(
              height: 62,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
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

  void _showStartupLoginModal() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _StartupLoginModalContent(
        onLoginSuccess: (userObj) {
          Navigator.of(context).pop();
          setState(() {
            _currentUserData = userObj;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF064E3B),
              content: Text(
                '🎉 Welcome, ${userObj['full_name']}! All screens are unlocked.',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StartupLoginModalContent extends StatefulWidget {
  final Function(Map<String, dynamic> userData) onLoginSuccess;

  const _StartupLoginModalContent({required this.onLoginSuccess});

  @override
  State<_StartupLoginModalContent> createState() =>
      __StartupLoginModalContentState();
}

class __StartupLoginModalContentState
    extends State<_StartupLoginModalContent> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();

  bool _isOtpStep = false;
  bool _isLoading = false;

  final _otp1Controller = TextEditingController(text: '1');
  final _otp2Controller = TextEditingController(text: '2');
  final _otp3Controller = TextEditingController(text: '3');
  final _otp4Controller = TextEditingController(text: '4');

  final _otp1FocusNode = FocusNode();
  final _otp2FocusNode = FocusNode();
  final _otp3FocusNode = FocusNode();
  final _otp4FocusNode = FocusNode();

  @override
  void dispose() {
    _fullNameController.dispose();
    _mobileController.dispose();
    _otp1Controller.dispose();
    _otp2Controller.dispose();
    _otp3Controller.dispose();
    _otp4Controller.dispose();
    _otp1FocusNode.dispose();
    _otp2FocusNode.dispose();
    _otp3FocusNode.dispose();
    _otp4FocusNode.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isOtpStep = true;
        _otp1Controller.text = '1';
        _otp2Controller.text = '2';
        _otp3Controller.text = '3';
        _otp4Controller.text = '4';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          duration: const Duration(seconds: 4),
          content: Text(
            '📲 OTP sent to +91 ${_mobileController.text}! Default OTP is 1234',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
    }
  }

  void _verifyAndFinish() {
    final enteredOtp =
        '${_otp1Controller.text}${_otp2Controller.text}${_otp3Controller.text}${_otp4Controller.text}';
    if (enteredOtp.length < 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFDC2626),
          content: Text('Please enter 4-digit OTP',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final userObj = <String, dynamic>{
      'full_name': _fullNameController.text.trim(),
      'mobile': _mobileController.text.trim(),
      'is_verified': true,
      'is_guest': false,
    };

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        widget.onLoginSuccess(userObj);
      }
    });
  }

  Widget _buildOtpDigitBox({
    required TextEditingController controller,
    required FocusNode focusNode,
    required FocusNode? nextFocusNode,
    required FocusNode? prevFocusNode,
  }) {
    return SizedBox(
      width: 50,
      height: 50,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF064E3B),
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF064E3B), width: 2.0),
          ),
        ),
        onChanged: (val) {
          if (val.isNotEmpty && nextFocusNode != null) {
            FocusScope.of(context).requestFocus(nextFocusNode);
          } else if (val.isEmpty && prevFocusNode != null) {
            FocusScope.of(context).requestFocus(prevFocusNode);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo & Title
              Row(
                children: const [
                  CrescentMosqueLogo(size: 36),
                  SizedBox(width: 10),
                  Text(
                    'UmrahaGo',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              Text(
                _isOtpStep ? 'Verify 4-Digit OTP' : 'Quick Sign In',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _isOtpStep
                          ? 'Code sent to +91 ${_mobileController.text}'
                          : 'Enter your name and mobile number to receive OTP',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF64756A)),
                    ),
                  ),
                  if (_isOtpStep)
                    IconButton(
                      icon: const Icon(Icons.edit_rounded,
                          color: Color(0xFF064E3B), size: 18),
                      onPressed: () => setState(() => _isOtpStep = false),
                    ),
                ],
              ),

              const SizedBox(height: 18),

              if (!_isOtpStep) ...[
                // Full Name Input
                TextFormField(
                  controller: _fullNameController,
                  textCapitalization: TextCapitalization.words,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                  decoration: InputDecoration(
                    labelText: 'Full Name *',
                    prefixIcon: const Icon(Icons.person_rounded,
                        color: Color(0xFF064E3B), size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  validator: (val) => val == null || val.trim().isEmpty
                      ? 'Please enter your full name'
                      : null,
                ),
                const SizedBox(height: 14),

                // Mobile Number Input
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B2B)),
                  decoration: InputDecoration(
                    labelText: 'Mobile Number *',
                    prefixIcon: const Icon(Icons.phone_android_rounded,
                        color: Color(0xFF064E3B), size: 20),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Please enter mobile number';
                    }
                    if (val.trim().length < 10) {
                      return 'Enter valid 10-digit mobile';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _sendOtp,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Get OTP',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ] else ...[
                // Default OTP Tag Badge
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.key_rounded,
                          size: 16, color: Color(0xFFB45309)),
                      SizedBox(width: 6),
                      Text(
                        'Default Test OTP: 1234',
                        style: TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildOtpDigitBox(
                      controller: _otp1Controller,
                      focusNode: _otp1FocusNode,
                      nextFocusNode: _otp2FocusNode,
                      prevFocusNode: null,
                    ),
                    _buildOtpDigitBox(
                      controller: _otp2Controller,
                      focusNode: _otp2FocusNode,
                      nextFocusNode: _otp3FocusNode,
                      prevFocusNode: _otp1FocusNode,
                    ),
                    _buildOtpDigitBox(
                      controller: _otp3Controller,
                      focusNode: _otp3FocusNode,
                      nextFocusNode: _otp4FocusNode,
                      prevFocusNode: _otp2FocusNode,
                    ),
                    _buildOtpDigitBox(
                      controller: _otp4Controller,
                      focusNode: _otp4FocusNode,
                      nextFocusNode: null,
                      prevFocusNode: _otp3FocusNode,
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _sendOtp,
                    child: const Text(
                      "Didn't receive OTP? Resend",
                      style: TextStyle(
                        color: Color(0xFF064E3B),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _verifyAndFinish,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF064E3B),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Verify OTP & Open App',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
