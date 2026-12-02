import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/feature_card.dart';
import '../../widgets/kaaba_background_painter.dart';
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

  @override
  void initState() {
    super.initState();
    _startCarouselTimer();
    _initLoggedInUserCity();
    _loadLiveFeaturedPackages();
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
    final map = Map<String, dynamic>.from(rawItem);

    final rawPrice = map['price'];
    String formattedPrice = '₹49,999';
    if (rawPrice != null) {
      if (rawPrice is num) {
        formattedPrice =
            '₹${rawPrice.toInt().toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')}';
      } else {
        formattedPrice = rawPrice.toString().startsWith('₹')
            ? rawPrice.toString()
            : '₹${rawPrice.toString()}';
      }
    }

    final cat = (map['category'] ?? 'Standard').toString();
    Color badgeColor = AppColors.primary;
    if (cat.contains('Economy')) {
      badgeColor = AppColors.secondary;
    } else if (cat.contains('Standard')) {
      badgeColor = const Color(0xFFE86A17);
    } else if (cat.contains('Deluxe')) {
      badgeColor = const Color(0xFF581C87);
    }

    return {
      'id': map['id'] ?? map['package_id'] ?? 1,
      'title': (map['title'] ?? 'Umrah Package').toString(),
      'category': cat,
      'badgeText':
          (map['badge_text'] ?? map['badgeText'] ?? cat.toUpperCase())
              .toString(),
      'badgeBgColor': badgeColor,
      'location': 'Makkah • Madinah',
      'departureCity':
          (map['departure_city'] ?? map['departureCity'] ?? 'Mumbai')
              .toString(),
      'departureState':
          (map['departure_state'] ?? map['departureState'] ?? 'Maharashtra')
              .toString(),
      'availableSeatsCount': (map['available_seats'] ??
              map['availableSeatsCount'] ??
              '10')
          .toString(),
      'makkahNights': (map['makkah_nights'] ??
              map['makkahNights'] ??
              '4 Nights\nMakkah')
          .toString(),
      'madinahNights': (map['madinah_nights'] ??
              map['madinahNights'] ??
              '4 Nights\nMadinah')
          .toString(),
      'transport': (map['transport_type'] ??
              map['transport'] ??
              'Private\nTransport')
          .toString(),
      'meals': (map['meals_plan'] ?? map['meals'] ?? 'Meals\nIncluded')
          .toString(),
      'price': formattedPrice,
      'imageUrl': ApiService.getImageUrl(
          (map['cover_image_url'] ?? map['imageUrl'])?.toString()),
    };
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
    _bannerController.dispose();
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

          // Main Scrollable Area
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Hero Section & All-in-One Floating Search Card (Screenshot Alignment)
                  _buildScreenshotHeroSection(screenWidth),

                  const SizedBox(height: 20),

                  // Clean Quick Action Cards
                  _buildPastelQuickActionBubbles(context),

                  const SizedBox(height: 20),

                  // Popular Packages Grid & Filters
                  _buildFeaturedPackagesSection(context, screenWidth),

                  const SizedBox(height: 20),

                  // Today's Reminder / Why Choose Section
                  _buildWhyChooseSection(),

                  const SizedBox(height: 80), // Breathable bottom space
                ],
              ),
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
      height: 250,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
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
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item['title1'] != null && item['title1']!.isNotEmpty
                                ? '${item['title1']}\nBest Umrah\nPackages'
                                : 'Discover the\nBest Umrah\nPackages',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              height: 1.15,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item['subtitle'] ?? 'Travel with Trusted Agents',
                            style: const TextStyle(
                              color: AppColors.softGreen,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 18),
                          // Floating Offer Pill & Circular Golden Arrow
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 7),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF0A5)
                                      .withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color:
                                          Colors.black.withValues(alpha: 0.10),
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
                                          fontSize: 12.5,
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
          ],
        ),
      ),
    );
  }

  // HERO BANNER CAROUSEL (#064E3B)
  Widget _buildBannerCarousel(double screenWidth) {
    final double bannerHeight = (screenWidth * 0.50).clamp(190.0, 220.0);

    return SizedBox(
      height: bannerHeight,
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
              return AnimatedTouchCard(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: AppColors.primary,
                      content: Text('Selected Offer: ${item['title1']}'),
                    ),
                  );
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 1.5,
                        ),
                      ),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          // Background Image
                          Image.asset(
                            item['imageAsset']!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      AppColors.secondary,
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                ),
                                child: CustomPaint(
                                  painter: KaabaBackgroundPainter(),
                                ),
                              );
                            },
                          ),

                          // Deep Emerald Overlay (#064E3B)
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.primary.withOpacity(0.94),
                                  AppColors.secondary.withOpacity(0.75),
                                  Colors.black.withOpacity(0.35),
                                ],
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                          ),

                          // Top Left Offer Badge
                          Positioned(
                            top: 12,
                            left: 14,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.45),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.royalGold,
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.royalGold.withOpacity(0.35),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                item['badge']!,
                                style: const TextStyle(
                                  color: AppColors.royalGold,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),

                          // Left Details Text Content
                          Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(height: 18),
                                Text(
                                  item['title1']!,
                                  style: const TextStyle(
                                    color: AppColors.royalGold,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black45,
                                        offset: Offset(1, 2),
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  item['title2']!,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black45,
                                        offset: Offset(1, 2),
                                        blurRadius: 3,
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SizedBox(
                                  width: screenWidth * 0.52,
                                  child: Text(
                                    item['subtitle']!,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10.5,
                                      height: 1.3,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // CHAMPAGNE GOLD CTA BUTTON
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppColors.royalGold,
                                        AppColors.accent,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(22),
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 1.2,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.accent.withOpacity(0.40),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item['buttonText']!,
                                        style: const TextStyle(
                                          color: AppColors.primary,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.2,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        color: AppColors.primary,
                                        size: 14,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
                    color: isActive ? AppColors.royalGold : Colors.white38,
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

  // CLEAN FLAT QUICK ACTION CARDS (NO 3D BEVELS)
  Widget _buildPastelQuickActionBubbles(BuildContext context) {
    final actions = [
      {
        'title': 'Offers',
        'icon': Icons.card_giftcard_rounded,
        'bgColor': const Color(0xFFFEF3C7),     // Soft Gold Tint
        'accentColor': const Color(0xFFB45309), // Royal Amber Gold
      },
      {
        'title': 'Ziyarat Guide',
        'icon': Icons.mosque_rounded,
        'bgColor': const Color(0xFFFFF3E0),     // Soft Gold Tint
        'accentColor': const Color(0xFFD97706), // Royal Amber Gold
      },
      {
        'title': 'Family Deals',
        'icon': Icons.groups_rounded,
        'bgColor': const Color(0xFFE0F2FE),     // Soft Ice Tint
        'accentColor': const Color(0xFF0284C7), // Sky Blue
      },
      {
        'title': 'Umrah Guide',
        'icon': Icons.menu_book_rounded,
        'bgColor': const Color(0xFFF3E8FF),     // Soft Lavender Tint
        'accentColor': const Color(0xFF7C3AED), // Royal Purple
      },
    ];

    return Row(
      children: actions.map((item) {
        final bgColor = item['bgColor'] as Color;
        final accentColor = item['accentColor'] as Color;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: AnimatedTouchCard(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: AppColors.primary,
                    content: Text('Opening ${item['title']}'),
                  ),
                );
              },
              child: Container(
                height: 72, // Compact, space-efficient height
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: AppColors.borderLight,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withOpacity(0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Clean Circular Icon Sphere
                    Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item['icon'] as IconData,
                        color: accentColor,
                        size: 18,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Main Title Only (No Subtext)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        item['title'] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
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

  List<Map<String, dynamic>> _getFilteredFeaturedPackages() {
    final city = _extractedCityName.toLowerCase();

    return _liveApiPackages.where((p) {
      final categoryMatches = _selectedFeaturedCategory == 'All' ||
          (p['category'] ?? '').toString() == _selectedFeaturedCategory;
      if (!categoryMatches) return false;

      if (city.isEmpty) return true;
      final pCity = (p['departureCity'] ?? p['departure_city'] ?? '')
          .toString()
          .toLowerCase();
      return pCity.contains(city) || city.contains(pCity);
    }).toList();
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

  // FEATURED PACKAGES SECTION
  Widget _buildFeaturedPackagesSection(
      BuildContext context, double screenWidth) {
    final filtered = _getFilteredFeaturedPackages();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: const [
                Icon(
                  Icons.stars_rounded,
                  color: AppColors.royalGold,
                  size: 22,
                ),
                SizedBox(width: 6),
                Text(
                  'Featured Packages',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            InkWell(
              onTap: () {
                if (widget.onViewAllPackagesTap != null) {
                  widget.onViewAllPackagesTap!();
                }
              },
              child: Row(
                children: const [
                  Text(
                    'View All',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.secondary,
                    size: 16,
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Category Filter Chips
        SizedBox(
          height: 34,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: ['All', 'Economy', 'Standard', 'Premium', 'Deluxe']
                .map((cat) {
              final isSelected = _selectedFeaturedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedFeaturedCategory = cat;
                    });
                    _loadLiveFeaturedPackages();
                  },
                  borderRadius: BorderRadius.circular(18),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.softGreen,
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
                    child: Text(
                      cat,
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                        fontSize: 11.5,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 14),

        // Package Cards List (100% Pure Live Server API Data)
        if (_isLoadingLivePackages) ...[
          const PackageCardShimmer(),
          const PackageCardShimmer(),
          const PackageCardShimmer(),
        ] else if (filtered.isEmpty) ...[
          if (ApiService.lastError.contains('Cannot reach') ||
              ApiService.lastError.contains('HTTP'))
            _buildServerOfflineCard()
          else
            _buildNoCityPackagesEmptyState()
        ] else
          ...filtered.map((item) =>
              _buildFeaturedPackageCard(context, item, screenWidth)),
      ],
    );
  }

  // 3D FEATURED PACKAGE CARD
  Widget _buildFeaturedPackageCard(
      BuildContext context, Map<String, dynamic> item, double screenWidth) {
    final double imageWidth = (screenWidth * 0.31).clamp(100.0, 130.0);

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
          border: Border.all(
            color: Colors.white,
            width: 1.2,
          ),
          boxShadow: [
            // 3D Bottom Bevel Shadow Edge
            const BoxShadow(
              color: Color(0xFFC3E6D5),
              blurRadius: 0,
              offset: Offset(0, 3.5),
            ),
            BoxShadow(
              color: AppColors.primary.withOpacity(0.12),
              blurRadius: 14,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          children: [
            // Upper Content Split
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Image Container with Badge
                SizedBox(
                  width: imageWidth,
                  height: 118,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                        ),
                        child: Image.asset(
                          (item['imageAsset'] ?? '') as String,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Image.network(
                              (item['imageUrl'] ?? '') as String,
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
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: item['badgeBgColor'] as Color,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(18),
                              bottomRight: Radius.circular(10),
                            ),
                          ),
                          child: Text(
                            item['badgeText'] as String,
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
                        // Title + Heart Wishlist Icon
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                item['title'] as String,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: AppColors.islamicMist,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.favorite_border_rounded,
                                color: Color(0xFFE53935),
                                size: 18,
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
                              item['location'] as String,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 10),

                        // 4 Golden Cream Amenity Boxes
                        Row(
                          children: [
                            _buildGoldenAmenityBox(
                              icon: Icons.domain_rounded,
                              text: item['makkahNights'] as String,
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenAmenityBox(
                              icon: Icons.mosque_outlined,
                              text: item['madinahNights'] as String,
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenAmenityBox(
                              icon: Icons.directions_bus_outlined,
                              text: item['transport'] as String,
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenAmenityBox(
                              icon: Icons.restaurant_outlined,
                              text: item['meals'] as String,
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

            // Bottom Price & Seats Footer Bar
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
                  // Price Left Column
                  RichText(
                    text: TextSpan(
                      text: 'Starting from ',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      children: [
                        TextSpan(
                          text: item['price'] as String,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Seats & View Details Action Pill Button
                  Row(
                    children: [
                      // Green Seats Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.softGreen,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.emerald.withOpacity(0.5)),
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
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      // 3D View Details Emerald Button
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            // 3D Bevel Bottom Edge
                            const BoxShadow(
                              color: Color(0xFF032B20),
                              blurRadius: 0,
                              offset: Offset(0, 2.5),
                            ),
                            BoxShadow(
                              color: AppColors.primary.withOpacity(0.35),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: const [
                            Text(
                              'Details',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(width: 2),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.white,
                              size: 14,
                            ),
                          ],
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
