import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exact_package_card.dart';
import '../../widgets/feature_card.dart';
import '../../widgets/kaaba_background_painter.dart';
import '../../widgets/package_ai_bot_sheet.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/umrah_app_bar.dart';
import 'package_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback? onViewAllPackagesTap;
  final bool isGuest;
  final Map<String, dynamic>? userData;

  const HomeScreen({
    super.key,
    this.onViewAllPackagesTap,
    this.isGuest = false,
    this.userData,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Full-width banner controller for clean, edge-to-edge carousel
  final PageController _bannerController =
      PageController(viewportFraction: 1.0);
  int _currentBannerIndex = 0;
  Timer? _carouselTimer;

  String _selectedFeaturedCategory = 'All';
  String _currentLocation = 'Bengaluru, India';

  final List<Map<String, String>> _bannerData = [
    {
      'badge': '★ EXCLUSIVE OFFER',
      'title1': '★ SPECIAL DEALS',
      'title2': 'For Family Groups',
      'subtitle':
          'Book together and enjoy customized Umrah packages for family.',
      'buttonText': 'Explore Now',
      'imageAsset': 'assets/images/makka.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=1000',
    },
    {
      'badge': '🕌 HOLY MAKKAH',
      'title1': 'A Journey of Faith',
      'title2': 'Makkah Packages',
      'subtitle':
          'Experience sacred Umrah journeys near Al-Haram with UmrahaGo.',
      'buttonText': 'Explore Packages',
      'imageAsset': 'assets/images/makka.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=1000',
    },
    {
      'badge': '✨ SPIRITUAL MADINAH',
      'title1': 'Peace & Blessings',
      'title2': 'Madinah Stays',
      'subtitle':
          'Comfortable stays near Masjid An-Nabawi Al-Sharif with guided Ziyarat.',
      'buttonText': 'View Hotels',
      'imageAsset': 'assets/images/madina.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1564769625905-50e93615e769?q=80&w=1000',
    },
  ];

  String _searchQuery = '';
  bool _isLoadingLivePackages = true;
  List<Map<String, dynamic>> _liveApiPackages = [];

  // Animated Search Bar Hint Text, Filter & Sort State
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  int _currentHintIndex = 0;
  Timer? _hintTimer;
  String _selectedSortOption = 'Recommended for you';

  // Filter Modal State Variables
  String _filterPilgrimageType = 'Umrah';
  String? _filterDuration = '12D';
  String? _filterMakkahStay = '6 Nights';
  String? _filterMadinahStay = '6 Nights';
  RangeValues _filterPriceRange = const RangeValues(50000, 200000);
  String _filterCategory = 'Premium';
  final Set<int> _filterMakkahRatings = {};
  final Set<int> _filterMadinahRatings = {};
  String? _filterHaramDistance = 'Up to 100 m';
  String _filterHaramDistanceOption = 'Nearest (< 200m)';

  final List<String> _animatedSearchHints = [
    '✨ Search with AI...',
    '🕌 Find best packages...',
    '🏷️ Super saver packages...',
    '🕋 Nearest to Haram...',
    '⭐ Explore VIP & Ramzan deals...',
  ];

  @override
  void initState() {
    super.initState();
    _startCarouselTimer();
    _initLoggedInUserCity();
    _loadLiveFeaturedPackages();

    // Timer for Cycling Animated Search Hints every 1 second
    _hintTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted && _searchController.text.isEmpty) {
        setState(() {
          _currentHintIndex =
              (_currentHintIndex + 1) % _animatedSearchHints.length;
        });
      }
    });

    _searchFocusNode.addListener(() {
      if (mounted) setState(() {});
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.userData == null || widget.userData?['is_guest'] == true) {
        _checkAndPromptThreeOptionPermission();
      }
    });
  }

  Future<void> _loadLiveFeaturedPackages() async {
    if (!mounted) return;
    setState(() => _isLoadingLivePackages = true);

    final String? cityFilter =
        _extractedCityName.isNotEmpty ? _extractedCityName : null;

    final rawList = await ApiService.fetchPackages(
      departureCity: cityFilter,
      category: _selectedFeaturedCategory == 'All'
          ? null
          : _selectedFeaturedCategory,
    );

    if (mounted) {
      setState(() {
        if (rawList.isNotEmpty) {
          _liveApiPackages =
              rawList.map((item) => _normalizeBackendPackage(item)).toList();
        } else {
          _liveApiPackages = [];
        }
        _isLoadingLivePackages = false;
      });
    }
  }

  Map<String, dynamic> _normalizeBackendPackage(dynamic rawItem) {
    if (rawItem is! Map) return {};
    return Map<String, dynamic>.from(rawItem);
  }

  void _initLoggedInUserCity() {
    if (widget.userData != null && widget.userData?['is_guest'] != true) {
      final cityVal = (widget.userData?['city'] ??
              widget.userData?['departure_city'] ??
              widget.userData?['cityVal'] ??
              '')
          .toString()
          .trim();
      final stateVal = (widget.userData?['state'] ?? '').toString().trim();

      if (cityVal.isNotEmpty && stateVal.isNotEmpty) {
        _currentLocation = '$cityVal, $stateVal';
      } else if (cityVal.isNotEmpty) {
        _currentLocation = cityVal;
      }
    }
  }

  // Check Permission State on App Startup
  Future<void> _checkAndPromptThreeOptionPermission() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        _showFindCityDealsIntroModal();
      } else if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        await _requestAndFetchNativeLocation();
      }
    } catch (_) {
      _showFindCityDealsIntroModal();
    }
  }

  // Step 1: "Find City Departure Deals" Introductory Modal
  void _showFindCityDealsIntroModal() {
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon Badge
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.islamicMist,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.flight_takeoff_rounded,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              const Text(
                'Find City Departure Deals',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              // Description
              const Text(
                'UmrahaGo detects Umrah group flight departures and localized package deals available near your city.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),

              // Primary Action: Continue to Location Consent
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _showStreamlinedLocationConsentDialog();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    'Set Location Preferences',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showManualCitySelectionModal();
                    },
                    icon: const Icon(Icons.location_city_rounded,
                        size: 16, color: AppColors.primary),
                    label: const Text(
                      'Select City Manually',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() => _currentLocation = 'All India Deals');
                    },
                    child: const Text(
                      'Skip for Now',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  // Step 2: Streamlined 3-Button Permission Dialog (Allow Now, Allow Always, Never)
  void _showStreamlinedLocationConsentDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          elevation: 8,
          backgroundColor: AppColors.surface,
          child: Padding(
            padding: const EdgeInsets.all(22.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: const BoxDecoration(
                    color: AppColors.islamicMist,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),

                const Text(
                  'Location Consent',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),

                const Text(
                  'Choose permission duration to find flight deals near your city.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 18),

                // Button 1: Allow Now
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _requestAndFetchNativeLocation();
                    },
                    icon: const Icon(Icons.timer_outlined, size: 18),
                    label: const Text(
                      'Allow Now',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Button 2: Allow Always
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      Navigator.pop(context);
                      await _requestAndFetchNativeLocation();
                    },
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text(
                      'Allow Always',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(
                          color: AppColors.primary, width: 1.2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 6),

                // Button 3: Never
                SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() => _currentLocation = 'All India Deals');
                    },
                    icon: const Icon(Icons.close_rounded,
                        size: 16, color: AppColors.textSecondary),
                    label: const Text(
                      'Never',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showManualCitySelectionModal() {
    final cities = [
      'Mumbai, Maharashtra',
      'New Delhi, Delhi',
      'Hyderabad, Telangana',
      'Bengaluru, Karnataka',
      'Chennai, Tamil Nadu',
      'Kolkata, West Bengal',
      'Lucknow, Uttar Pradesh',
      'Ahmedabad, Gujarat',
      'Srinagar, Jammu & Kashmir',
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Select Departure City',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: cities.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final city = cities[index];
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.flight_takeoff_rounded,
                          color: AppColors.primary, size: 20),
                      title: Text(
                        city,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      onTap: () {
                        setState(() => _currentLocation = city);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // Fetch Position & Format City, Country
  Future<void> _requestAndFetchNativeLocation() async {
    if (!mounted) return;

    try {
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        if (mounted) {
          setState(() {
            _currentLocation = 'Locating...';
          });
        }

        // Fetch GPS Position
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        );

        // Reverse Geocode Coordinates to City and Country
        final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}',
        );
        final response = await http.get(
          url,
          headers: {'User-Agent': 'UmrahaGoApp/1.0'},
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final address = data['address'] as Map<String, dynamic>?;
          if (address != null) {
            final city = address['city'] ??
                address['town'] ??
                address['village'] ??
                address['suburb'] ??
                address['city_district'] ??
                address['county'] ??
                address['state_district'] ??
                address['state'] ??
                'Bengaluru';
            final country = address['country'] ?? 'India';

            if (mounted) {
              setState(() {
                _currentLocation = '$city, $country';
              });
            }
            return;
          }
        }
      }

      if (mounted) {
        setState(() => _currentLocation = 'Bengaluru, India');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _currentLocation = 'Bengaluru, India';
        });
      }
    }
  }

  void _startCarouselTimer() {
    _carouselTimer =
        Timer.periodic(const Duration(milliseconds: 3500), (timer) {
      if (_bannerController.hasClients) {
        int nextIndex = (_currentBannerIndex + 1) % _bannerData.length;
        _bannerController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _hintTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      color: AppColors.background, // Light Green (#EBF4EE)
      child: Column(
        children: [
          // 1. Shared Modern Top App Bar (Shows City & Country under logo)
          UmrahAppBar(
            currentLocation: _currentLocation,
            onLocationTap: () {
              _requestAndFetchNativeLocation();
            },
            onNotificationTap: () => _showNotificationSheet(context),
            notificationCount: 3,
          ),

          // Main Intelligent Collapsing Scrollable Area with Floating Filter/Sort Pill Bar
          Expanded(
            child: Stack(
              children: [
                CustomScrollView(
                  physics: const BouncingScrollPhysics(),
                  slivers: [
                    // Full Width Edge-to-Edge Collapsing Hero Carousel Header
                    SliverAppBar(
                      expandedHeight: 180.0,
                      collapsedHeight: 0.0,
                      toolbarHeight: 0.0,
                      pinned: false,
                      floating: false,
                      automaticallyImplyLeading: false,
                      backgroundColor: Colors.transparent,
                      elevation: 0,
                      flexibleSpace: FlexibleSpaceBar(
                        collapseMode: CollapseMode.parallax,
                        background: _buildScreenshotHeroSection(screenWidth),
                      ),
                    ),

                    // Main Body Content
                    SliverList(
                      delegate: SliverChildListDelegate([
                        const SizedBox(height: 12),

                        // Explore Packages Grid & Filters
                        _buildFeaturedPackagesSection(context, screenWidth),

                        const SizedBox(height: 20),

                        // Today's Reminder / Why Choose Section
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _buildWhyChooseSection(),
                        ),

                        const SizedBox(height: 100), // Extra bottom space for floating pill
                      ]),
                    ),
                  ],
                ),

                // Floating Hovering Emerald Filter & Sort Pill Bar (Floating above bottom nav bar)
                Positioned(
                  bottom: 90,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: _buildFloatingFilterSortPill(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SCREENSHOT ALIGNED HERO SECTION (HERO CAROUSEL CARD)
  Widget _buildScreenshotHeroSection(double screenWidth) {
    return Container(
      width: double.infinity,
      height: 180,
      color: AppColors.primary,
      child: Stack(
        children: [
          PageView.builder(
            controller: _bannerController,
            itemCount: _bannerData.length,
            onPageChanged: (index) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final item = _bannerData[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    item['imageAsset']!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.primary,
                      child: CustomPaint(painter: KaabaBackgroundPainter()),
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.94),
                          AppColors.primary.withValues(alpha: 0.60),
                          Colors.black.withValues(alpha: 0.25),
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item['title1'] != null && item['title1']!.isNotEmpty
                              ? '${item['title1']}\nBest Umrah Packages'
                              : 'Discover Best\nUmrah Packages',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            height: 1.15,
                            letterSpacing: 0.2,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item['subtitle'] ?? 'Travel with Trusted Agents',
                          style: const TextStyle(
                            color: AppColors.softGreen,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 12),
                        // Floating Offer Pill & Circular Golden Arrow
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF0A5)
                                    .withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.10),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Text(
                                    'Special Offer  ',
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.textSecondary,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    'Up to 20% OFF',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textPrimary,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            // Golden Circular Arrow Button
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: AppColors.royalGold,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                color: Color(0xFF041A13),
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),

          // Bottom Indicator Dots
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_bannerData.length, (index) {
                final isActive = _currentBannerIndex == index;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 7,
                  width: isActive ? 18 : 7,
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.royalGold
                        : Colors.white.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  String get _extractedCityName {
    if (_currentLocation == 'All India Deals' ||
        _currentLocation == 'Locating...' ||
        _currentLocation.trim().isEmpty) {
      return '';
    }
    return _currentLocation.split(',').first.trim();
  }

  int _getUniqueAgenciesCount(List<Map<String, dynamic>> packages) {
    final set = <String>{};
    for (var p in packages) {
      final name = (p['agency_name'] ?? p['agencyName'] ?? p['agency'] ?? '')
          .toString()
          .trim();
      if (name.isNotEmpty) set.add(name);
    }
    return set.isEmpty ? 18 : set.length;
  }

  List<Map<String, dynamic>> _getFilteredFeaturedPackages() {
    final city = _extractedCityName.toLowerCase();
    final search = _searchQuery.trim().toLowerCase();

    final list = _liveApiPackages.where((p) {
      // 1. Category Filter (From Chips or Modal Filter)
      final pCat = (p['category'] ?? p['badge_text'] ?? '').toString().toLowerCase();
      final targetCat = _selectedFeaturedCategory.toLowerCase();
      if (targetCat != 'all' && pCat != targetCat) {
        return false;
      }

      // 2. Search Query Filter
      if (search.isNotEmpty) {
        final title =
            (p['title'] ?? p['package_name'] ?? '').toString().toLowerCase();
        final agency = (p['agency_name'] ?? p['agencyName'] ?? p['agency'] ?? '')
            .toString()
            .toLowerCase();
        final pCity = (p['departureCity'] ?? p['departure_city'] ?? '')
            .toString()
            .toLowerCase();
        final matchesSearch = title.contains(search) ||
            agency.contains(search) ||
            pCity.contains(search);
        if (!matchesSearch) return false;
      }

      // 3. Departure City Filter
      if (city.isNotEmpty) {
        final pCity = (p['departureCity'] ?? p['departure_city'] ?? '')
            .toString()
            .toLowerCase();
        if (!pCity.contains(city) && !city.contains(pCity)) return false;
      }

      // 4. Price Range Filter
      final double price = double.tryParse((p['price'] ?? '128000')
              .toString()
              .replaceAll(RegExp(r'[^0-9.]'), '')) ??
          128000.0;
      if (price < _filterPriceRange.start || price > _filterPriceRange.end) {
        return false;
      }

      return true;
    }).toList();

    // SORTING LOGIC MATCHING SCREENSHOT OPTIONS
    if (_selectedSortOption == 'Price: Low to High') {
      list.sort((a, b) {
        final double pa = double.tryParse((a['price'] ?? 0).toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        final double pb = double.tryParse((b['price'] ?? 0).toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        return pa.compareTo(pb);
      });
    } else if (_selectedSortOption == 'Price: High to Low') {
      list.sort((a, b) {
        final double pa = double.tryParse((a['price'] ?? 0).toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        final double pb = double.tryParse((b['price'] ?? 0).toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
        return pb.compareTo(pa);
      });
    } else if (_selectedSortOption == 'Nearest Hotel to Haram') {
      list.sort((a, b) {
        final int da = int.tryParse((a['makkah_distance'] ?? a['makkahDistance'] ?? '550').toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 550;
        final int db = int.tryParse((b['makkah_distance'] ?? b['makkahDistance'] ?? '550').toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 550;
        return da.compareTo(db);
      });
    } else if (_selectedSortOption == 'Shortest Duration') {
      list.sort((a, b) {
        final int da = int.tryParse((a['duration_days'] ?? a['durationDays'] ?? '14').toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 14;
        final int db = int.tryParse((b['duration_days'] ?? b['durationDays'] ?? '14').toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 14;
        return da.compareTo(db);
      });
    } else if (_selectedSortOption == 'Nearest Departure Date') {
      list.sort((a, b) {
        final String da = (a['departure_date'] ?? a['departureDate'] ?? '2025-12-31').toString();
        final String db = (b['departure_date'] ?? b['departureDate'] ?? '2025-12-31').toString();
        return da.compareTo(db);
      });
    }

    return list;
  }

  Widget _buildServerOfflineCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFFCA5A5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: Color(0xFFFEF2F2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: Color(0xFFDC2626),
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Connecting to UmrahaGo Server',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            ApiService.lastError.isNotEmpty
                ? ApiService.lastError
                : 'Ensure Python Flask API (port 5000) & MySQL database are running.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadLiveFeaturedPackages,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Retry Server Connection'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoCityPackagesEmptyState() {
    final cityLabel =
        _extractedCityName.isNotEmpty ? _extractedCityName : 'Your City';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.softGreen, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: const BoxDecoration(
              color: AppColors.islamicMist,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.flight_takeoff_rounded,
              color: AppColors.primary,
              size: 28,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No Packages Found for $cityLabel',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'We currently don\'t have direct Umrah packages departing from $cityLabel. You can select a nearby airport or view All India packages.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: OutlinedButton.icon(
                    onPressed: _showManualCitySelectionModal,
                    icon: const Icon(Icons.location_city_rounded, size: 16),
                    label: const Text('Change City'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      setState(() => _currentLocation = 'All India Deals');
                      _loadLiveFeaturedPackages();
                    },
                    icon: const Icon(Icons.public_rounded, size: 16),
                    label: const Text('View All Deals'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // FEATURED PACKAGES SECTION (COMPLETE PACKAGES SHOWCASE)
  Widget _buildFeaturedPackagesSection(
      BuildContext context, double screenWidth) {
    final filtered = _getFilteredFeaturedPackages();

    final categories = [
      {
        'label': 'All',
        'sublabel': 'Packages',
        'icon': Icons.grid_view_rounded,
        'iconColor': Colors.white,
      },
      {
        'label': 'Economy',
        'sublabel': null,
        'icon': Icons.monetization_on_rounded, // Gold Stacked Coins
        'iconColor': const Color(0xFFF59E0B),
      },
      {
        'label': 'Premium',
        'sublabel': null,
        'icon': Icons.workspace_premium_rounded, // Gold Crown
        'iconColor': const Color(0xFFF59E0B),
      },
      {
        'label': 'VIP',
        'sublabel': null,
        'icon': Icons.diamond_rounded, // Purple Diamond
        'iconColor': const Color(0xFF7C3AED),
      },
      {
        'label': 'Ramzan',
        'sublabel': null,
        'icon': Icons.nightlight_round, // Gold Crescent Moon
        'iconColor': const Color(0xFFF59E0B),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Padded Top Header Controls (Search Bar, Title, Category Filters)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // "Chat with AI" Button with Bot Icon (Replacing Search Bar)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                child: InkWell(
                  onTap: () {
                    PackageAiBotSheet.show(context,
                        packagesList: _allMasterPackages);
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFE6F4EA), // Light Mint Green
                          Color(0xFFF1F8F5), // Soft Emerald White
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFF045435).withValues(alpha: 0.3),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF045435).withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: const Color(0xFF045435),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF045435)
                                    .withValues(alpha: 0.3),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.smart_toy_rounded, // Bot Icon
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Chat with AI',
                                style: TextStyle(
                                  color: Color(0xFF045435),
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.2,
                                ),
                              ),
                              SizedBox(height: 1),
                              Text(
                                'Ask AI to find packages, compare & clarify doubt...',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Color(0xFF475569),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF045435),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Ask AI',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(width: 3),
                              Icon(
                                Icons.auto_awesome_rounded,
                                color: Color(0xFFFFD700), // Gold sparkle
                                size: 13,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Compact Category Filter Cards Row (Fits cleanly in one row)
              SizedBox(
                height: 58,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final cat = categories[index];
                    final String label = cat['label'] as String;
                    final String? sublabel = cat['sublabel'] as String?;
                    final IconData icon = cat['icon'] as IconData;
                    final Color iconColor = cat['iconColor'] as Color;
                    final isSelected = _selectedFeaturedCategory == label;

                    return Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedFeaturedCategory = label;
                          });
                          _loadLiveFeaturedPackages();
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF8B5CF6), // Bright Royal Purple
                                      Color(0xFF6D28D9), // Deep Royal Purple
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : const Color(0xFFE2E8F0),
                              width: 1.1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: isSelected
                                    ? const Color(0xFF7C3AED)
                                        .withValues(alpha: 0.28)
                                    : Colors.black.withValues(alpha: 0.03),
                                blurRadius: isSelected ? 6 : 3,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (sublabel != null) ...[
                                // Top Main Label ("All")
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF0F172A),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w900,
                                    height: 1.1,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                // Bottom Subtext ("Packages")
                                Text(
                                  sublabel,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white.withValues(alpha: 0.95)
                                        : const Color(0xFF64748B),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    height: 1.1,
                                  ),
                                ),
                              ] else ...[
                                // Top Icon for Category (Coins, Crown, Diamond, Crescent)
                                Icon(
                                  icon,
                                  size: 21,
                                  color: isSelected ? Colors.white : iconColor,
                                ),
                                const SizedBox(height: 2),
                                // Bottom Category Label
                                Text(
                                  label,
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.white
                                        : const Color(0xFF0F172A),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // Subheader text centered on screen: "126 Packages from 18 Agencies in Bangalore"
              Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: const TextStyle(
                        color: Color(0xFF1E293B),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                      children: [
                        TextSpan(
                          text: '${filtered.length}',
                          style: const TextStyle(
                            color: Color(0xFF6D28D9), // Bold Purple
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const TextSpan(text: ' Packages from '),
                        TextSpan(
                          text: '${_getUniqueAgenciesCount(filtered)}',
                          style: const TextStyle(
                            color: Color(0xFF6D28D9), // Bold Purple
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        TextSpan(
                          text:
                              ' Agencies in ${_extractedCityName.isNotEmpty ? _extractedCityName : "Bangalore"}',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Edge-to-Edge Package Cards List (0 Side Space)
        if (_isLoadingLivePackages) ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                PackageCardShimmer(),
                PackageCardShimmer(),
                PackageCardShimmer(),
              ],
            ),
          ),
        ] else if (filtered.isEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ApiService.lastError.contains('Cannot reach') ||
                    ApiService.lastError.contains('HTTP')
                ? _buildServerOfflineCard()
                : _buildNoCityPackagesEmptyState(),
          ),
        ] else
          ...filtered.map((item) =>
              _buildFeaturedPackageCard(context, item, screenWidth)),
      ],
    );
  }

  // 3D FEATURED PACKAGE CARD
  Widget _buildFeaturedPackageCard(
      BuildContext context, Map<String, dynamic> item, double screenWidth) {
    return ExactPackageCard(
      item: item,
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
    );
  }

  // TODAY'S REMINDER / WHY CHOOSE SECTION
  Widget _buildWhyChooseSection() {
    return Column(
      children: [
        // Today's Reminder Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.softGreen, // Soft Mint Green (#D1E7D5)
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderLight, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.light_mode_outlined,
                  color: AppColors.royalGold,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      "Today's Reminder",
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Let your heart find peace through remembrance and faith.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 10.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, AppColors.royalGold],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.square_rounded,
              size: 6,
              color: AppColors.royalGold,
            ),
            const SizedBox(width: 8),
            const Text(
              'Why Choose UmrahaGo?',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(
              Icons.square_rounded,
              size: 6,
              color: AppColors.royalGold,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.royalGold, Colors.transparent],
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Expanded(
              child: FeatureCard(
                icon: Icons.verified_outlined,
                title: 'Best Price\nGuarantee',
                subtitle: 'We offer best\nprices for you',
              ),
            ),
            Expanded(
              child: FeatureCard(
                icon: Icons.domain_rounded,
                title: 'Handpicked\nHotels',
                subtitle: 'Comfortable stays\nnear holy places',
              ),
            ),
            Expanded(
              child: FeatureCard(
                icon: Icons.headset_mic_outlined,
                isSupportIcon: true,
                title: '24/7\nSupport',
                subtitle: 'We are here\nnear holy places',
              ),
            ),
            Expanded(
              child: FeatureCard(
                icon: Icons.verified_user_outlined,
                title: 'Secure\nBooking',
                subtitle: '100% safe and\nsecure booking',
              ),
            ),
          ],
        ),
      ],
    );
  }

  // FLOATING HOVERING FILTER & SORT PILL BAR (MATCHING SCREENSHOT)
  Widget _buildFloatingFilterSortPill(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF045435), // Rich Emerald Forest Green
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF045435).withValues(alpha: 0.38),
            blurRadius: 16,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Filter Button
          InkWell(
            onTap: () => _showFilterBottomSheet(context),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.filter_alt_outlined,
                    color: Colors.white,
                    size: 19,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Filter',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Vertical Divider
          Container(
            height: 20,
            width: 1.2,
            margin: const EdgeInsets.symmetric(horizontal: 12),
            color: Colors.white.withValues(alpha: 0.35),
          ),

          // Sort Button
          InkWell(
            onTap: () => _showSortBottomSheet(context),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(
                    Icons.swap_vert_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Sort',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.2,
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

  // FILTER PACKAGES MODAL (MATCHING SCREENSHOT 1)
  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            int activeFiltersCount = 0;
            if (_filterPilgrimageType != 'Umrah') activeFiltersCount++;
            if (_filterDuration != null) activeFiltersCount++;
            if (_filterCategory != 'All') activeFiltersCount++;
            if (_filterHaramDistance != null && _filterHaramDistance != 'Any') activeFiltersCount++;

            return Container(
              height: MediaQuery.of(context).size.height * 0.82,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                children: [
                  // Title Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.tune_rounded, color: Color(0xFF045435), size: 22),
                          SizedBox(width: 8),
                          Text(
                            'Filter Packages',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Scrollable Filter Sections
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        // Section 1: Pilgrimage / Package Type
                        _buildFilterSectionHeader(
                          icon: Icons.mosque_outlined,
                          title: 'Pilgrimage Type',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            // Umrah Pill
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    _filterPilgrimageType = 'Umrah';
                                  });
                                },
                                borderRadius: BorderRadius.circular(30),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: _filterPilgrimageType == 'Umrah'
                                        ? const Color(0xFF045435)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: _filterPilgrimageType == 'Umrah'
                                          ? const Color(0xFF045435)
                                          : const Color(0xFFE2E8F0),
                                      width: 1.2,
                                    ),
                                    boxShadow: _filterPilgrimageType == 'Umrah'
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFF045435).withValues(alpha: 0.22),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text('🕋', style: TextStyle(fontSize: 17)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Umrah',
                                          style: TextStyle(
                                            color: _filterPilgrimageType == 'Umrah'
                                                ? Colors.white
                                                : const Color(0xFF0F172A),
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (_filterPilgrimageType == 'Umrah') ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.check,
                                              size: 11,
                                              color: Color(0xFF045435),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Baghdad Ziyarat Pill
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    _filterPilgrimageType = 'Baghdad Ziyarat';
                                  });
                                },
                                borderRadius: BorderRadius.circular(30),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: _filterPilgrimageType == 'Baghdad Ziyarat'
                                        ? const Color(0xFF045435)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: _filterPilgrimageType == 'Baghdad Ziyarat'
                                          ? const Color(0xFF045435)
                                          : const Color(0xFFE2E8F0),
                                      width: 1.2,
                                    ),
                                    boxShadow: _filterPilgrimageType == 'Baghdad Ziyarat'
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFF045435).withValues(alpha: 0.22),
                                              blurRadius: 6,
                                              offset: const Offset(0, 3),
                                            ),
                                          ]
                                        : null,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Text('🕌', style: TextStyle(fontSize: 17)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Baghdad Ziyarat',
                                          style: TextStyle(
                                            color: _filterPilgrimageType == 'Baghdad Ziyarat'
                                                ? Colors.white
                                                : const Color(0xFF0F172A),
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        if (_filterPilgrimageType == 'Baghdad Ziyarat') ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: const BoxDecoration(
                                              color: Colors.white,
                                              shape: BoxShape.circle,
                                            ),
                                            child: const Icon(
                                              Icons.check,
                                              size: 11,
                                              color: Color(0xFF045435),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Section 2: Destination & Duration
                        _buildFilterSectionHeader(
                          icon: Icons.calendar_month_outlined,
                          title: 'Destination & Duration',
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Total Umrah Days',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 8),
                        // Days Chips: 7D, 10D, 12D, 14D, 21D, 30D
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: ['7D', '10D', '12D', '14D', '21D', '30D'].map((day) {
                              final isSel = _filterDuration == day;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      _filterDuration = isSel ? null : day;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                    decoration: BoxDecoration(
                                      color: isSel ? const Color(0xFF045435) : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSel ? const Color(0xFF045435) : const Color(0xFFCBD5E1),
                                      ),
                                    ),
                                    child: Text(
                                      day,
                                      style: TextStyle(
                                        color: isSel ? Colors.white : const Color(0xFF334155),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Dropdowns Row: Makkah Stay & Madinah Stay
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Makkah Stay', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFCBD5E1)),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _filterMakkahStay ?? '6 Nights',
                                        isExpanded: true,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                                        items: ['Any', '3 Nights', '5 Nights', '6 Nights', '7 Nights', '10 Nights']
                                            .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                                            .toList(),
                                        onChanged: (val) {
                                          setModalState(() {
                                            _filterMakkahStay = val;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Madinah Stay', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B))),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFCBD5E1)),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _filterMadinahStay ?? '6 Nights',
                                        isExpanded: true,
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF0F172A)),
                                        items: ['Any', '3 Nights', '5 Nights', '6 Nights', '7 Nights', '10 Nights']
                                            .map((v) => DropdownMenuItem(value: v, child: Text(v)))
                                            .toList(),
                                        onChanged: (val) {
                                          setModalState(() {
                                            _filterMadinahStay = val;
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        // Section 2: Package Budget
                        _buildFilterSectionHeader(
                          icon: Icons.local_offer_outlined,
                          title: 'Package Budget',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: const [
                            Text('Price Range (Per Person)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                          ],
                        ),
                        RangeSlider(
                          values: _filterPriceRange,
                          min: 20000,
                          max: 250000,
                          divisions: 23,
                          activeColor: const Color(0xFF045435),
                          inactiveColor: const Color(0xFFE2E8F0),
                          labels: RangeLabels(
                            '₹ ${_filterPriceRange.start.round()}',
                            '₹ ${_filterPriceRange.end.round()}',
                          ),
                          onChanged: (val) {
                            setModalState(() {
                              _filterPriceRange = val;
                            });
                          },
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('₹ ${_filterPriceRange.start.round()}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                            Text('₹ ${_filterPriceRange.end.round()}+', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Category Pills: Economy, Standard, Premium, VIP
                        Row(
                          children: ['Economy', 'Standard', 'Premium', 'VIP'].map((cat) {
                            final isSel = _filterCategory == cat || _selectedFeaturedCategory == cat;
                            return Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 3),
                                child: InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      _filterCategory = cat;
                                      _selectedFeaturedCategory = cat;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isSel ? const Color(0xFF045435) : Colors.white,
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: isSel ? const Color(0xFF045435) : const Color(0xFFCBD5E1),
                                      ),
                                    ),
                                    child: Text(
                                      cat,
                                      style: TextStyle(
                                        color: isSel ? Colors.white : const Color(0xFF334155),
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 20),

                        // Section 3: Distance from Haram
                        _buildFilterSectionHeader(
                          icon: Icons.location_on_outlined,
                          title: 'Distance from Haram',
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Makkah & Madinah Distance',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Quick Select Distance Buttons
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            'Nearest (< 200m)',
                            'Walking (< 500m)',
                            'Shuttle Service',
                            'Any Distance',
                          ].map((opt) {
                            final isSel = (_filterHaramDistanceOption == opt) ||
                                (opt == 'Nearest (< 200m)' && _filterHaramDistance == 'Up to 100 m') ||
                                (opt == 'Walking (< 500m)' && _filterHaramDistance == 'Up to 500 m') ||
                                (opt == 'Any Distance' && _filterHaramDistance == 'Any');

                            return InkWell(
                              onTap: () {
                                setModalState(() {
                                  _filterHaramDistanceOption = opt;
                                  if (opt == 'Nearest (< 200m)') {
                                    _filterHaramDistance = 'Up to 100 m';
                                  } else if (opt == 'Walking (< 500m)') {
                                    _filterHaramDistance = 'Up to 500 m';
                                  } else if (opt == 'Any Distance') {
                                    _filterHaramDistance = 'Any';
                                  } else {
                                    _filterHaramDistance = 'Up to 1000 m';
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 7),
                                decoration: BoxDecoration(
                                  color: isSel
                                      ? const Color(0xFF045435)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isSel
                                        ? const Color(0xFF045435)
                                        : const Color(0xFFCBD5E1),
                                  ),
                                ),
                                child: Text(
                                  opt,
                                  style: TextStyle(
                                    color: isSel
                                        ? Colors.white
                                        : const Color(0xFF334155),
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),

                        const SizedBox(height: 12),

                        // Distance Selection Dropdown (Overflow Protected)
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Select Maximum Distance',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF334155),
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: const Color(0xFFCBD5E1)),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _filterHaramDistance ?? 'Up to 100 m',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A)),
                                  items: [
                                    'Any',
                                    'Up to 100 m',
                                    'Up to 300 m',
                                    'Up to 500 m',
                                    'Up to 1000 m'
                                  ]
                                      .map((v) => DropdownMenuItem(
                                          value: v, child: Text(v)))
                                      .toList(),
                                  onChanged: (val) {
                                    setModalState(() {
                                      _filterHaramDistance = val;
                                      if (val == 'Up to 100 m') {
                                        _filterHaramDistanceOption = 'Nearest (< 200m)';
                                      } else if (val == 'Up to 500 m') {
                                        _filterHaramDistanceOption = 'Walking (< 500m)';
                                      } else if (val == 'Any') {
                                        _filterHaramDistanceOption = 'Any Distance';
                                      }
                                    });
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // Bottom Action Bar: Apply Filters (X) & Clear All (Overflow Protected)
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF045435),
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              setState(() {});
                              Navigator.pop(context);
                            },
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                'Apply Filters ($activeFiltersCount)',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 1,
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              side: const BorderSide(color: Color(0xFF045435), width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              setModalState(() {
                                _filterPilgrimageType = 'Umrah';
                                _filterDuration = null;
                                _filterMakkahStay = '6 Nights';
                                _filterMadinahStay = '6 Nights';
                                _filterPriceRange = const RangeValues(20000, 250000);
                                _filterCategory = 'All';
                                _selectedFeaturedCategory = 'All';
                                _filterHaramDistance = 'Any';
                                _filterHaramDistanceOption = 'Any Distance';
                              });
                              setState(() {});
                            },
                            child: const Text(
                              'Clear All',
                              style: TextStyle(
                                color: Color(0xFF045435),
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // SORT PACKAGES MODAL (MATCHING SCREENSHOT 2)
  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final sortOptions = [
          {
            'label': 'Recommended for you',
            'icon': Icons.verified_outlined,
          },
          {
            'label': 'Price: Low to High',
            'icon': Icons.monetization_on_outlined,
          },
          {
            'label': 'Price: High to Low',
            'icon': Icons.monetization_on_outlined,
          },
          {
            'label': 'Nearest Departure Date',
            'icon': Icons.calendar_today_outlined,
          },
          {
            'label': 'Shortest Duration',
            'icon': Icons.schedule_outlined,
          },
          {
            'label': 'Nearest Hotel to Haram',
            'icon': Icons.location_on_outlined,
          },
          {
            'label': 'Most Popular',
            'icon': Icons.local_fire_department_outlined,
          },
        ];

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.65,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.swap_vert_rounded, color: Color(0xFF045435), size: 24),
                          SizedBox(width: 8),
                          Text(
                            'Sort Packages',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // Options List (Scrollable & Overflow Protected)
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: sortOptions.map((opt) {
                        final String label = opt['label'] as String;
                        final IconData icon = opt['icon'] as IconData;
                        final isSelected = _selectedSortOption == label;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: InkWell(
                            onTap: () {
                              setModalState(() {
                                _selectedSortOption = label;
                              });
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFE6F4EA) : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 21,
                                    color: isSelected ? const Color(0xFF045435) : const Color(0xFF475569),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected ? FontWeight.w900 : FontWeight.w600,
                                        color: isSelected ? const Color(0xFF045435) : const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 20,
                                      color: Color(0xFF045435),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Apply Sort Button
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF045435),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        setState(() {});
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Apply Sort',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterSectionHeader({required IconData icon, required String title}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F4EA),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF045435), size: 18),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF045435),
            ),
          ),
        ],
      ),
    );
  }

  void _showNotificationSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notifications (3)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.local_offer, color: AppColors.royalGold),
                title: const Text('15% Off Ramadan Early Packages!'),
                subtitle: const Text('2 hours ago'),
              ),
              ListTile(
                leading: const Icon(Icons.flight_takeoff, color: AppColors.primary),
                title: const Text('Flight departure time update available'),
                subtitle: const Text('1 day ago'),
              ),
              ListTile(
                leading: const Icon(Icons.card_giftcard, color: AppColors.royalGold),
                title: const Text('Complimentary Ziyarat added to your list'),
                subtitle: const Text('2 days ago'),
              ),
            ],
          ),
        );
      },
    );
  }
}
