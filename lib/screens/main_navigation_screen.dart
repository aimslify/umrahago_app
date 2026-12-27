import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:hugeicons/hugeicons.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../agent/screens/agent_analytics_screen.dart';
import '../agent/screens/agent_bookings_screen.dart';
import '../agent/screens/agent_dashboard_screen.dart';
import '../agent/screens/agent_enquiries_screen.dart';
import '../agent/screens/agent_leads_screen.dart';
import '../agent/screens/agent_packages_screen.dart';
import '../agent/screens/agent_profile_screen.dart';
import '../agent/screens/agent_registration_screen.dart';
import '../agent/screens/create_package_screen.dart';
import '../models/user_role.dart';
import '../pilgrim/screens/ai_assistant_screen.dart';
import '../pilgrim/screens/bookings_screen.dart';
import '../pilgrim/screens/home_screen.dart';
import '../pilgrim/screens/profile_screen.dart';
import '../pilgrim/screens/wishlist_screen.dart';
import '../services/api_service.dart';
import '../services/location_utils.dart';
import '../theme/app_theme.dart';
import '../widgets/crescent_mosque_logo.dart';

typedef JsonMap = Map<String, dynamic>;

Future<JsonMap> _reverseGeocodeLatLng(
    double lat,
    double lng,
    ) async {
  try {
    final uri = Uri.parse(
      'https://api.bigdatacloud.net/data/reverse-geocode-client?latitude=$lat&longitude=$lng&localityLanguage=en',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 3));
    if (res.statusCode == 200) {
      final data = json.decode(res.body) as JsonMap;
      final rawCity = (data['city'] ?? data['locality'] ?? '').toString().trim();
      final rawState =
      (data['principalSubdivision'] ?? '').toString().trim();
      return <String, dynamic>{
        'city': rawCity.isNotEmpty
            ? LocationUtils.normalizeCityName(rawCity)
            : '',
        'state': rawState,
      };
    }
  } catch (_) {}
  return <String, dynamic>{'city': '', 'state': ''};
}

class MainNavigationScreen extends StatefulWidget {
  final UserRole initialRole;
  final JsonMap? userData;

  const MainNavigationScreen({
    super.key,
    this.initialRole = UserRole.pilgrimUser,
    this.userData,
  });

  static Future<JsonMap?> showQuickOtpDialog(
      BuildContext context, {
        bool isAgentLogin = false,
      }) {
    return showDialog<JsonMap>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
        child: _StartupLoginModalContent(
          isAgentLogin: isAgentLogin,
          onLoginSuccess: (accountObj) {
            Navigator.of(ctx).pop(accountObj);
          },
        ),
      ),
    );
  }

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentIndex = 0;
  late UserRole _currentRole;
  JsonMap? _currentUserData;
  bool _isEditingRejectedKyc = false;
  bool _isRefreshingAgentGate = false;
  bool _isSyncingAuthEvent = false;
  final LocalAuthentication _localAuth = LocalAuthentication();

  @override
  void initState() {
    super.initState();
    _currentRole = widget.initialRole;
    _currentUserData = widget.userData;
    ApiService.authStateVersion.addListener(_handleGlobalAuthStateChanged);
    _restoreExistingSession();
  }

  @override
  void dispose() {
    ApiService.authStateVersion.removeListener(_handleGlobalAuthStateChanged);
    super.dispose();
  }

  bool get _isGuestPilgrim =>
      _currentUserData == null || _currentUserData?['is_guest'] == true;

  /// Reacts automatically whenever login or logout happens on Profile, Package Details, Wishlist, or Bookings!
  Future<void> _handleGlobalAuthStateChanged() async {
    if (!mounted || _isSyncingAuthEvent) return;
    if (_currentRole != UserRole.pilgrimUser) return;

    _isSyncingAuthEvent = true;
    try {
      final hasPilgrimJwt = await ApiService.isLoggedIn(role: 'pilgrim');
      if (!mounted) return;

      if (!hasPilgrimJwt) {
        if (!_isGuestPilgrim) {
          setState(() {
            _currentUserData = <String, dynamic>{'is_guest': true};
          });
        }
        return;
      }

      if (_isGuestPilgrim) {
        setState(() {
          _currentUserData = <String, dynamic>{
            ...?_currentUserData,
            'is_guest': false,
            'is_verified': true,
          };
        });
      }

      final freshProfile = await ApiService.fetchPilgrimProfileOnly();
      if (freshProfile != null &&
          mounted &&
          _currentRole == UserRole.pilgrimUser) {
        setState(() {
          _currentUserData = <String, dynamic>{
            ...freshProfile,
            'is_guest': false,
            'is_verified': true,
          };
        });
      }
    } finally {
      _isSyncingAuthEvent = false;
    }
  }

  void _applyPilgrimAuthFromChild(JsonMap? updatedUser) {
    if (!mounted || _currentRole != UserRole.pilgrimUser) return;
    setState(() {
      if (updatedUser == null || updatedUser['is_guest'] == true) {
        _currentUserData = <String, dynamic>{'is_guest': true};
      } else {
        _currentUserData = <String, dynamic>{
          ...updatedUser,
          'is_guest': false,
          'is_verified': true,
        };
      }
    });
  }

  Future<void> _restoreExistingSession() async {
    final targetRole =
    _currentRole == UserRole.travelAgent ? 'agent' : 'pilgrim';
    final hasTok = await ApiService.isLoggedIn(role: targetRole);
    if (!hasTok) return;

    ApiService.activeRole = targetRole;
    final profile = targetRole == 'agent'
        ? await ApiService.fetchAgentProfile()
        : await ApiService.fetchPilgrimProfileOnly();

    if (profile != null && mounted) {
      setState(() {
        _currentUserData = <String, dynamic>{
          ...profile,
          'is_guest': false,
          'is_verified': true,
        };
      });

      if (targetRole == 'pilgrim') {
        _syncLiveCoordinatesIfPermitted(profile);
      }
    }
  }

  Future<void> _refreshAgentApprovalStatus() async {
    setState(() => _isRefreshingAgentGate = true);
    ApiService.activeRole = 'agent';
    final freshAgency = await ApiService.fetchAgentProfile();
    if (!mounted) return;

    setState(() {
      _isRefreshingAgentGate = false;
      if (freshAgency != null) {
        _currentUserData = <String, dynamic>{...freshAgency, 'is_guest': false};
      }
    });

    final status =
    (freshAgency?['verification_status'] ?? 'Pending_Review').toString();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: status == 'Approved'
            ? const Color(0xFF064E3B)
            : const Color(0xFFB45309),
        content: Text(
          status == 'Approved'
              ? 'MashaAllah! Your agency is Approved. Welcome to your Partner Dashboard!'
              : 'Status: Still Under Review. Our Super Admin team will approve it shortly.',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Future<void> _logoutAgentToPilgrimMode() async {
    await ApiService.clearToken(role: 'agent');
    if (!mounted) return;
    setState(() {
      _isEditingRejectedKyc = false;
    });
    await _switchUserRole(UserRole.pilgrimUser);
  }

  Future<void> _syncLiveCoordinatesIfPermitted(JsonMap currentProfile) async {
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;

      final perm = await Geolocator.checkPermission();
      if (perm != LocationPermission.always &&
          perm != LocationPermission.whileInUse) {
        return;
      }

      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 4),
        ),
      );

      String? detectedCity;
      String? detectedState;
      final hasEmptyCity =
          (currentProfile['city'] ?? '').toString().trim().isEmpty;

      if (hasEmptyCity) {
        final geo = await _reverseGeocodeLatLng(pos.latitude, pos.longitude);
        final gCity = (geo['city'] ?? '').toString();
        final gState = (geo['state'] ?? '').toString();
        if (gCity.isNotEmpty) detectedCity = gCity;
        if (gState.isNotEmpty) detectedState = gState;
      }

      await ApiService.updateUserProfile(<String, dynamic>{
        'full_name': (currentProfile['full_name'] ?? 'Pilgrim').toString(),
        if (currentProfile['email'] != null) 'email': currentProfile['email'],
        if (hasEmptyCity && detectedCity != null && detectedCity.isNotEmpty)
          'city': detectedCity,
        if (hasEmptyCity && detectedState != null && detectedState.isNotEmpty)
          'state': detectedState,
        'latitude': pos.latitude,
        'longitude': pos.longitude,
      });

      if (mounted) {
        setState(() {
          _currentUserData = <String, dynamic>{
            ...?_currentUserData,
            'latitude': pos!.latitude,
            'longitude': pos.longitude,
            if (hasEmptyCity && detectedCity != null && detectedCity.isNotEmpty)
              'city': detectedCity,
            if (hasEmptyCity &&
                detectedState != null &&
                detectedState.isNotEmpty)
              'state': detectedState,
          };
        });
      }
    } catch (_) {}
  }

  Future<void> _handleTabTap(int targetIndex, bool isAgent) async {
    if (isAgent) {
      setState(() => _currentIndex = targetIndex);
      return;
    }

    if (targetIndex == 1) {
      final hasSavedPilgrimToken =
      await ApiService.isLoggedIn(role: 'pilgrim');
      if (!mounted) return;

      if (_isGuestPilgrim && !hasSavedPilgrimToken) {
        await _showStartupLoginModal(onSuccessTab: 1);
        return;
      }

      if (_isGuestPilgrim && hasSavedPilgrimToken) {
        setState(() {
          _currentUserData = <String, dynamic>{
            ...?_currentUserData,
            'is_guest': false,
            'is_verified': true,
          };
          _currentIndex = 1;
        });
        _handleGlobalAuthStateChanged();
        return;
      }
    }

    setState(() => _currentIndex = targetIndex);
  }

  Future<void> _switchUserRole(UserRole newRole) async {
    if (newRole == UserRole.travelAgent) {
      final hasAgentSession = await ApiService.isLoggedIn(role: 'agent');
      if (hasAgentSession) {
        final unlocked = await _verifyAgentBiometrics();
        if (!unlocked) return;

        ApiService.activeRole = 'agent';
        final agencyProfile = await ApiService.fetchAgentProfile();
        if (!mounted) return;

        if (agencyProfile == null) {
          await ApiService.clearToken(role: 'agent');
          if (!mounted) return;
          final freshObj = await MainNavigationScreen.showQuickOtpDialog(
            context,
            isAgentLogin: true,
          );
          if (freshObj == null || !mounted) return;
          setState(() {
            _currentRole = UserRole.travelAgent;
            _currentIndex = 0;
            _isEditingRejectedKyc = false;
            _currentUserData = <String, dynamic>{
              ...freshObj,
              'is_guest': false,
            };
          });
        } else {
          setState(() {
            _currentRole = UserRole.travelAgent;
            _currentIndex = 0;
            _isEditingRejectedKyc = false;
            _currentUserData = <String, dynamic>{
              ...agencyProfile,
              'is_guest': false,
            };
          });
        }
      } else {
        final agencyObj = await MainNavigationScreen.showQuickOtpDialog(
          context,
          isAgentLogin: true,
        );
        if (agencyObj == null || !mounted) return;

        ApiService.activeRole = 'agent';
        final fullAgency = await ApiService.fetchAgentProfile();
        if (!mounted) return;

        setState(() {
          _currentRole = UserRole.travelAgent;
          _currentIndex = 0;
          _isEditingRejectedKyc = false;
          _currentUserData = <String, dynamic>{
            ...agencyObj,
            ...?fullAgency,
            'is_guest': false,
          };
        });
      }
    } else {
      ApiService.activeRole = 'pilgrim';
      final pilgrimProfile = await ApiService.isLoggedIn(role: 'pilgrim')
          ? await ApiService.fetchPilgrimProfileOnly()
          : null;
      if (!mounted) return;
      setState(() {
        _currentRole = UserRole.pilgrimUser;
        _currentIndex = 0;
        _isEditingRejectedKyc = false;
        _currentUserData = pilgrimProfile != null
            ? <String, dynamic>{...pilgrimProfile, 'is_guest': false}
            : null;
      });
    }
  }

  Future<bool> _verifyAgentBiometrics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bioPrefEnabled =
          prefs.getBool('agent_biometric_lock_enabled') ?? true;
      if (!bioPrefEnabled) return true;

      final canCheck = await _localAuth.canCheckBiometrics ||
          await _localAuth.isDeviceSupported();
      if (!canCheck) return true;
      return await _localAuth.authenticate(
        localizedReason: 'Unlock your UmrahaGo Partner Agency Portal',
      );
    } catch (_) {
      return true;
    }
  }

  List<Widget> _getPilgrimPages() {
    return <Widget>[
      HomeScreen(
        userData: _currentUserData,
        isGuest: _isGuestPilgrim,
      ),
      BookingsScreen(
        isGuest: _isGuestPilgrim,
      ),
      WishlistScreen(
        onExplorePackagesTap: () => setState(() => _currentIndex = 0),
        isGuest: _isGuestPilgrim,
      ),
      ProfileScreen(
        userData: _currentUserData,
        onViewAllBookingsTap: () => _handleTabTap(1, false),
        currentRole: _currentRole,
        onSwitchRole: _switchUserRole,
        onAuthChanged: _applyPilgrimAuthFromChild,
      ),
    ];
  }

  List<Widget> _getAgentPages() {
    return <Widget>[
      AgentDashboardScreen(
        userData: _currentUserData,
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
        onNotificationTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgentEnquiriesScreen(userData: _currentUserData),
            ),
          );
        },
        onOpenPackages: () => setState(() => _currentIndex = 1),
        onOpenEnquiries: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgentEnquiriesScreen(userData: _currentUserData),
            ),
          );
        },
        onOpenLeads: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgentLeadsScreen(userData: _currentUserData),
            ),
          );
        },
        onOpenBookings: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AgentBookingsScreen(userData: _currentUserData),
            ),
          );
        },
        onOpenCreatePackage: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CreatePackageScreen(userData: _currentUserData),
            ),
          );
        },
      ),
      AgentPackagesScreen(
        userData: _currentUserData,
      ),
      const AgentAnalyticsScreen(),
      AgentProfileScreen(
        userData: _currentUserData,
        onSwitchToPilgrimMode: () => _switchUserRole(UserRole.pilgrimUser),
        onLogoutAgent: _logoutAgentToPilgrimMode,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isAgent = _currentRole == UserRole.travelAgent;

    if (isAgent) {
      final verificationStatus =
      (_currentUserData?['verification_status'] ?? 'Draft').toString();

      if (verificationStatus == 'Draft' || _isEditingRejectedKyc) {
        return AgentRegistrationScreen(
          initialAgencyData: _currentUserData,
          onSwitchToPilgrim: () => _switchUserRole(UserRole.pilgrimUser),
          onLogoutAgent: _logoutAgentToPilgrimMode,
          onKycSubmitted: (submittedAgency) {
            setState(() {
              _isEditingRejectedKyc = false;
              _currentUserData = <String, dynamic>{
                ...?_currentUserData,
                ...submittedAgency,
                'verification_status':
                submittedAgency['verification_status'] ?? 'Pending_Review',
              };
            });
          },
        );
      }

      if (verificationStatus != 'Approved') {
        return AgentKycReviewGateScreen(
          agencyData: _currentUserData ?? const <String, dynamic>{},
          isRefreshing: _isRefreshingAgentGate,
          onRefreshStatus: _refreshAgentApprovalStatus,
          onEditResubmitKyc: () {
            setState(() => _isEditingRejectedKyc = true);
          },
          onSwitchToPilgrim: () => _switchUserRole(UserRole.pilgrimUser),
          onLogoutAgent: _logoutAgentToPilgrimMode,
        );
      }
    }

    final pages = isAgent ? _getAgentPages() : _getPilgrimPages();

    if (_currentIndex >= pages.length) {
      _currentIndex = 0;
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      extendBody: true,
      drawer: _buildAppDrawer(),
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: _buildRoundedSquareBottomNavBar(isAgent),
    );
  }

  Widget _buildRoundedSquareBottomNavBar(bool isAgent) {
    final items = isAgent ? _getAgentNavItems() : _getPilgrimNavItems();
    final itemCount = items.length;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.78),
            border: Border(
              top: BorderSide(
                color: Colors.white.withValues(alpha: 0.95),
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
                                    color: AppColors.primary
                                        .withValues(alpha: 0.30),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(itemCount, (index) {
                          final item = items[index];
                          final isSelected = _currentIndex == index;

                          return Expanded(
                            child: InkWell(
                              onTap: () => _handleTabTap(index, isAgent),
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                mainAxisSize: MainAxisSize.min,
                                children: [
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
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: AnimatedDefaultTextStyle(
                                      duration:
                                      const Duration(milliseconds: 200),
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
                                      child: Text(
                                        (item['label'] ?? '').toString(),
                                      ),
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

  List<JsonMap> _getPilgrimNavItems() {
    return const <JsonMap>[
      {'label': 'Home', 'icon': HugeIcons.strokeRoundedHome01},
      {'label': 'Bookings', 'icon': HugeIcons.strokeRoundedTicket01},
      {'label': 'Wishlist', 'icon': HugeIcons.strokeRoundedFavourite},
      {'label': 'Profile', 'icon': HugeIcons.strokeRoundedUserCircle},
    ];
  }

  List<JsonMap> _getAgentNavItems() {
    return const <JsonMap>[
      {'label': 'Dashboard', 'icon': HugeIcons.strokeRoundedHome01},
      {'label': 'Packages', 'icon': HugeIcons.strokeRoundedLuggage01},
      {'label': 'Analytics', 'icon': HugeIcons.strokeRoundedAnalyticsUp},
      {'label': 'Profile', 'icon': HugeIcons.strokeRoundedUserCircle},
    ];
  }

  Widget _buildAppDrawer() {
    final isAgent = _currentRole == UserRole.travelAgent;

    return Drawer(
      backgroundColor: AppColors.surface,
      child: Column(
        children: [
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
                colors: <Color>[AppColors.primary, AppColors.secondary],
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
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.royalGold.withValues(alpha: 0.5),
                    ),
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
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.swap_horiz_rounded,
                    color: AppColors.primary,
                  ),
                  title: Text(
                    isAgent
                        ? 'Switch to Pilgrim Mode'
                        : 'Partner With Us / Agent Login',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    isAgent
                        ? 'Browse packages as Pilgrim'
                        : 'Manage agency packages & CRM leads',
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
                  leading: const Icon(
                    Icons.home_outlined,
                    color: AppColors.primary,
                  ),
                  title: const Text('Home'),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() => _currentIndex = 0);
                  },
                ),
                if (isAgent)
                  ListTile(
                    leading: const Icon(
                      Icons.work_outline,
                      color: AppColors.primary,
                    ),
                    title: const Text('My Packages'),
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
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text('Umrah AI Assistant'),
                  subtitle: const Text(
                    'Ask bot & compare packages',
                    style: TextStyle(fontSize: 10.5),
                  ),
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
                    leading: const Icon(
                      Icons.confirmation_number_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('Bookings'),
                    onTap: () {
                      Navigator.pop(context);
                      _handleTabTap(1, isAgent);
                    },
                  ),
                if (isAgent)
                  ListTile(
                    leading: const Icon(
                      Icons.analytics_outlined,
                      color: AppColors.primary,
                    ),
                    title: const Text('Analytics & Funnel'),
                    onTap: () {
                      Navigator.pop(context);
                      _handleTabTap(2, isAgent);
                    },
                  ),
                if (!isAgent)
                  ListTile(
                    leading: const Icon(
                      Icons.favorite_outline,
                      color: AppColors.primary,
                    ),
                    title: const Text('Wishlist'),
                    onTap: () {
                      Navigator.pop(context);
                      _handleTabTap(2, isAgent);
                    },
                  ),
                ListTile(
                  leading: const Icon(
                    Icons.person_outline,
                    color: AppColors.primary,
                  ),
                  title: const Text('Profile'),
                  onTap: () {
                    Navigator.pop(context);
                    _handleTabTap(3, isAgent);
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.headset_mic_outlined,
                    color: AppColors.secondary,
                  ),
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

  Future<void> _showStartupLoginModal({int? onSuccessTab}) async {
    final userObj = await MainNavigationScreen.showQuickOtpDialog(
      context,
      isAgentLogin: false,
    );
    if (userObj != null && mounted) {
      setState(() {
        _currentUserData = <String, dynamic>{...userObj, 'is_guest': false};
        if (onSuccessTab != null) {
          _currentIndex = onSuccessTab;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          content: Text(
            'Welcome, ${userObj['full_name'] ?? 'Pilgrim'}! Wishlist & journeys synced.',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
  }
}

class _StartupLoginModalContent extends StatefulWidget {
  final bool isAgentLogin;
  final ValueChanged<JsonMap> onLoginSuccess;

  const _StartupLoginModalContent({
    required this.onLoginSuccess,
    this.isAgentLogin = false,
  });

  @override
  State<_StartupLoginModalContent> createState() =>
      __StartupLoginModalContentState();
}

class __StartupLoginModalContentState extends State<_StartupLoginModalContent> {
  static const int _otpLength = 6;
  static final Map<String, DateTime> _cooldownExpiryByMobile =
  <String, DateTime>{};

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _nameFocusNode = FocusNode();

  bool _needsFullName = false;
  bool _isOtpStep = false;
  bool _isLoading = false;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  double? _detectedLat;
  double? _detectedLng;
  String? _detectedCity;
  String? _detectedState;

  late final List<TextEditingController> _otpControllers =
  List.generate(_otpLength, (_) => TextEditingController());
  late final List<FocusNode> _otpFocusNodes =
  List.generate(_otpLength, (_) => FocusNode());
  late final List<FocusNode> _otpKeyListenerNodes =
  List.generate(_otpLength, (_) => FocusNode());

  String get _prefsMobileKey =>
      widget.isAgentLogin ? 'last_agent_mobile' : 'last_pilgrim_mobile';

  String _cooldownKeyFor(String rawMobile) {
    final rolePrefix = widget.isAgentLogin ? 'agent' : 'pilgrim';
    final clean = rawMobile.replaceAll(RegExp(r'\D'), '');
    return '$rolePrefix:$clean';
  }

  int _remainingSecondsForMobile(String rawMobile) {
    final clean = rawMobile.replaceAll(RegExp(r'\D'), '');
    if (clean.length != 10) return 0;

    final expiry = _cooldownExpiryByMobile[_cooldownKeyFor(clean)];
    if (expiry == null) return 0;

    final diff = expiry.difference(DateTime.now()).inSeconds;
    if (diff <= 0) {
      _cooldownExpiryByMobile.remove(_cooldownKeyFor(clean));
      return 0;
    }
    return diff;
  }

  void _syncTimerToCurrentMobile() {
    _cooldownTimer?.cancel();
    final remaining = _remainingSecondsForMobile(_mobileController.text);
    if (mounted) {
      setState(() => _cooldownSeconds = remaining);
    }
    if (remaining > 0) {
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        final rem = _remainingSecondsForMobile(_mobileController.text);
        setState(() => _cooldownSeconds = rem);
        if (rem <= 0) {
          timer.cancel();
        }
      });
    }
  }

  void _registerCooldownForMobile(String forMobile, int seconds) {
    if (seconds <= 0) {
      _cooldownExpiryByMobile.remove(_cooldownKeyFor(forMobile));
    } else {
      _cooldownExpiryByMobile[_cooldownKeyFor(forMobile)] =
          DateTime.now().add(Duration(seconds: seconds));
    }
    _syncTimerToCurrentMobile();
  }

  @override
  void initState() {
    super.initState();
    _prefillRememberedMobile();
    _detectSilentGpsLocation();
  }

  Future<void> _prefillRememberedMobile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedMobile = prefs.getString(_prefsMobileKey) ?? '';
      if (savedMobile.length == 10 && mounted) {
        setState(() {
          _mobileController.text = savedMobile;
        });
        _syncTimerToCurrentMobile();
      }
    } catch (_) {}
  }

  Future<void> _rememberVerifiedMobile(String mobile) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsMobileKey, mobile);
    } catch (_) {}
  }

  Future<void> _detectSilentGpsLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(milliseconds: 3500),
        ),
      );

      if (mounted) {
        setState(() {
          _detectedLat = pos!.latitude;
          _detectedLng = pos.longitude;
        });
      }

      final geo = await _reverseGeocodeLatLng(pos.latitude, pos.longitude);
      if (mounted) {
        final gCity = (geo['city'] ?? '').toString();
        final gState = (geo['state'] ?? '').toString();
        setState(() {
          if (gCity.isNotEmpty) {
            _detectedCity = gCity;
          }
          if (gState.isNotEmpty) {
            _detectedState = gState;
          }
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _fullNameController.dispose();
    _mobileController.dispose();
    _nameFocusNode.dispose();
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    for (final k in _otpKeyListenerNodes) {
      k.dispose();
    }
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_isOtpStep && !_formKey.currentState!.validate()) return;
    final mobile = _mobileController.text.trim();

    final waitForThisNumber = _remainingSecondsForMobile(mobile);
    if (waitForThisNumber > 0) {
      _syncTimerToCurrentMobile();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFB45309),
          content: Text(
            'Please wait ${waitForThisNumber}s before resending OTP to +91$mobile.',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final res = widget.isAgentLogin
        ? await ApiService.sendAgentOtp(
      mobile: mobile,
      city: _detectedCity,
      state: _detectedState,
      latitude: _detectedLat,
      longitude: _detectedLng,
    )
        : await ApiService.sendPilgrimOtp(
      mobile: mobile,
      fullName: _needsFullName ? _fullNameController.text.trim() : null,
      city: _detectedCity,
      state: _detectedState,
      latitude: _detectedLat,
      longitude: _detectedLng,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res != null &&
        res['success'] != true &&
        res['is_new_user'] == true &&
        !widget.isAgentLogin) {
      setState(() => _needsFullName = true);
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) FocusScope.of(context).requestFocus(_nameFocusNode);
      });
      return;
    }

    if (res != null && res['success'] == true) {
      final serverCooldown =
          int.tryParse('${res['cooldown_seconds'] ?? 60}') ?? 60;
      _registerCooldownForMobile(mobile, serverCooldown);

      setState(() {
        _isOtpStep = true;
        for (final c in _otpControllers) {
          c.clear();
        }
      });
      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) FocusScope.of(context).requestFocus(_otpFocusNodes[0]);
      });

      String snackMessage = (res['message'] ?? '').toString();
      if (snackMessage.contains('4-digit')) {
        snackMessage = snackMessage.replaceAll('4-digit', '6-digit');
      } else if (snackMessage.contains('4 digit')) {
        snackMessage = snackMessage.replaceAll('4 digit', '6 digit');
      }
      if (snackMessage.isEmpty) {
        snackMessage = '6-digit OTP sent via SMS to +91$mobile';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          duration: const Duration(seconds: 3),
          content: Text(
            snackMessage,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
    } else {
      final waitSec = int.tryParse('${res?['cooldown_seconds'] ?? 0}') ?? 0;
      if (waitSec > 0) {
        _registerCooldownForMobile(mobile, waitSec);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Could not send OTP. Please check your connection and try again.',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
    }
  }

  Future<void> _verifyAndFinish() async {
    final enteredOtp = _otpControllers.map((c) => c.text.trim()).join();
    if (enteredOtp.length < _otpLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFDC2626),
          content: Text(
            'Please enter the complete 6-digit SMS OTP',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final mobile = _mobileController.text.trim();

    final res = widget.isAgentLogin
        ? await ApiService.verifyAgentOtp(mobile: mobile, otp: enteredOtp)
        : await ApiService.verifyPilgrimOtp(
      mobile: mobile,
      otp: enteredOtp,
      city: _detectedCity,
      state: _detectedState,
      latitude: _detectedLat,
      longitude: _detectedLng,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res != null && res['success'] == true) {
      _cooldownExpiryByMobile.remove(_cooldownKeyFor(mobile));
      await _rememberVerifiedMobile(mobile);
      final payload = widget.isAgentLogin
          ? JsonMap.from((res['agency'] as Map?) ?? const <String, dynamic>{})
          : JsonMap.from((res['user'] as Map?) ?? const <String, dynamic>{});
      payload['is_verified'] = true;
      payload['is_guest'] = false;
      widget.onLoginSuccess(payload);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFDC2626),
          content: Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Incorrect or expired OTP.',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
    }
  }

  void _handleOtpChanged(int index, String rawVal) {
    final digits = rawVal.replaceAll(RegExp(r'\D'), '');

    if (digits.length > 1) {
      for (int i = 0; i < _otpLength; i++) {
        _otpControllers[i].text = i < digits.length ? digits[i] : '';
      }
      if (digits.length >= _otpLength) {
        FocusScope.of(context).unfocus();
      } else {
        FocusScope.of(context).requestFocus(_otpFocusNodes[digits.length]);
      }
      setState(() {});
      return;
    }

    if (digits.length == 1) {
      if (_otpControllers[index].text != digits) {
        _otpControllers[index].value = TextEditingValue(
          text: digits,
          selection: const TextSelection.collapsed(offset: 1),
        );
      }
      if (index < _otpLength - 1) {
        FocusScope.of(context).requestFocus(_otpFocusNodes[index + 1]);
      } else {
        FocusScope.of(context).unfocus();
      }
    } else if (digits.isEmpty && index > 0) {
      FocusScope.of(context).requestFocus(_otpFocusNodes[index - 1]);
    }
  }

  Widget _buildOtpDigitBox(int index) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: SizedBox(
          height: 48,
          child: KeyboardListener(
            focusNode: _otpKeyListenerNodes[index],
            onKeyEvent: (event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace &&
                  _otpControllers[index].text.isEmpty &&
                  index > 0) {
                _otpControllers[index - 1].clear();
                FocusScope.of(context).requestFocus(_otpFocusNodes[index - 1]);
              }
            },
            child: TextFormField(
              controller: _otpControllers[index],
              focusNode: _otpFocusNodes[index],
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              autofillHints:
              index == 0 ? const <String>[AutofillHints.oneTimeCode] : null,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(index == 0 ? _otpLength : 1),
              ],
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF064E3B),
              ),
              decoration: InputDecoration(
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF064E3B),
                    width: 2.0,
                  ),
                ),
              ),
              onChanged: (val) => _handleOtpChanged(index, val),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titleLabel = widget.isAgentLogin
        ? (_isOtpStep ? 'Verify Partner OTP' : 'Travel Partner Portal')
        : (_isOtpStep
        ? 'Verify Mobile OTP'
        : (_needsFullName
        ? 'Complete Quick Sign Up'
        : 'Quick Mobile Sign In'));

    final subtitleLabel = _isOtpStep
        ? 'Enter the 6-digit OTP sent via SMS to +91${_mobileController.text}'
        : (_needsFullName
        ? 'New number detected! Enter your name to receive SMS OTP'
        : (widget.isAgentLogin
        ? 'Enter your registered 10-digit mobile number to continue'
        : 'Enter your 10-digit mobile number to receive an SMS OTP'));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.50),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.20),
            blurRadius: 28,
            spreadRadius: 2,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const CrescentMosqueLogo(size: 36),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.isAgentLogin ? 'UmrahaGo Partner' : 'UmrahaGo',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF064E3B),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF64756A),
                      size: 22,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                titleLabel,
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
                      subtitleLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64756A),
                      ),
                    ),
                  ),
                  if (_isOtpStep)
                    IconButton(
                      icon: const Icon(
                        Icons.edit_rounded,
                        color: Color(0xFF064E3B),
                        size: 18,
                      ),
                      onPressed: () {
                        setState(() => _isOtpStep = false);
                        _syncTimerToCurrentMobile();
                      },
                    ),
                ],
              ),
              if (_detectedLat != null && _detectedLng != null) ...[
                const SizedBox(height: 10),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F5EC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF86EFAC)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.my_location_rounded,
                        size: 13,
                        color: Color(0xFF064E3B),
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          _detectedCity != null && _detectedCity!.isNotEmpty
                              ? 'GPS Active: $_detectedCity${_detectedState != null && _detectedState!.isNotEmpty ? ", $_detectedState" : ""}'
                              : 'GPS Coordinates Detected',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF064E3B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (!_isOtpStep) ...[
                TextFormField(
                  controller: _mobileController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  onChanged: (_) {
                    if (_needsFullName) {
                      setState(() => _needsFullName = false);
                    }
                    _syncTimerToCurrentMobile();
                  },
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B2B),
                  ),
                  decoration: InputDecoration(
                    counterText: '',
                    labelText: 'Mobile Number *',
                    prefixText: '+91 ',
                    prefixIcon: const Icon(
                      Icons.sms_outlined,
                      color: Color(0xFF064E3B),
                      size: 20,
                    ),
                    suffixIcon: _mobileController.text.isNotEmpty
                        ? IconButton(
                      icon: const Icon(
                        Icons.clear_rounded,
                        size: 18,
                        color: Color(0xFF94A3B8),
                      ),
                      onPressed: () {
                        setState(() {
                          _mobileController.clear();
                          _needsFullName = false;
                        });
                        _syncTimerToCurrentMobile();
                      },
                    )
                        : null,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                  ),
                  validator: (val) {
                    final digits = (val ?? '').replaceAll(RegExp(r'\D'), '');
                    if (digits.length != 10) {
                      return 'Enter a valid 10-digit mobile number';
                    }
                    return null;
                  },
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  child: (_needsFullName && !widget.isAgentLogin)
                      ? Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: TextFormField(
                      controller: _fullNameController,
                      focusNode: _nameFocusNode,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF173B2B),
                      ),
                      decoration: InputDecoration(
                        labelText: 'Your Full Name *',
                        hintText: 'e.g. Mohammed Farooq',
                        prefixIcon: const Icon(
                          Icons.person_rounded,
                          color: Color(0xFF064E3B),
                          size: 20,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF0FDF4),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide:
                          const BorderSide(color: Color(0xFF86EFAC)),
                        ),
                      ),
                      validator: (val) {
                        if (_needsFullName &&
                            (val == null || val.trim().isEmpty)) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),
                  )
                      : const SizedBox.shrink(),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed:
                    (_isLoading || _cooldownSeconds > 0) ? null : _sendOtp,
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
                        : Text(
                      _cooldownSeconds > 0
                          ? 'Resend to this number in ${_cooldownSeconds}s'
                          : (_needsFullName ? 'Send SMS OTP' : 'Get OTP'),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ] else ...[
                AutofillGroup(
                  child: Row(
                    children: List.generate(
                        _otpLength, (idx) => _buildOtpDigitBox(idx)),
                  ),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed:
                    (_isLoading || _cooldownSeconds > 0) ? null : _sendOtp,
                    child: Text(
                      _cooldownSeconds > 0
                          ? 'Resend OTP in ${_cooldownSeconds}s'
                          : "Didn't receive OTP? Resend",
                      style: TextStyle(
                        color: _cooldownSeconds > 0
                            ? const Color(0xFF94A3B8)
                            : const Color(0xFF064E3B),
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
                      'Verify & Continue',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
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