import 'dart:async';
import 'dart:convert';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exact_package_card.dart';
import '../../widgets/feature_card.dart';
import '../../widgets/kaaba_background_painter.dart';
import '../../widgets/package_ai_bot_sheet.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/umrah_app_bar.dart';
import 'package_detail_screen.dart';

typedef JsonMap = Map<String, dynamic>;

class HomeScreen extends StatefulWidget {
  final VoidCallback? onViewAllPackagesTap;
  final bool isGuest;
  final JsonMap? userData;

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
  final PageController _bannerController =
  PageController(viewportFraction: 1.0);
  int _currentBannerIndex = 0;
  Timer? _carouselTimer;

  String _selectedFeaturedCategory = 'All';
  String _currentLocation = 'Bengaluru, India';

  // Fallback local slides shown ONLY when 0 active banners exist in Super Admin
  final List<JsonMap> _fallbackBannerData = const <JsonMap>[
    {
      'is_live': false,
      'badge_text': 'Special Offer  Up to 20% OFF',
      'title': '★ SPECIAL DEALS\nBest Umrah Packages',
      'subtitle':
      'Book together and enjoy customized Umrah packages for family.',
      'imageAsset': 'assets/images/makka.jpg',
      'action_type': 'none',
      'action_target': '',
    },
    {
      'is_live': false,
      'badge_text': '🕌 HOLY MAKKAH',
      'title': 'A Journey of Faith\nBest Umrah Packages',
      'subtitle':
      'Experience sacred Umrah journeys near Al-Haram with UmrahaGo.',
      'imageAsset': 'assets/images/makka.jpg',
      'action_type': 'none',
      'action_target': '',
    },
    {
      'is_live': false,
      'badge_text': '✨ SPIRITUAL MADINAH',
      'title': 'Peace & Blessings\nMadinah Stays',
      'subtitle':
      'Comfortable stays near Masjid An-Nabawi Al-Sharif with guided Ziyarat.',
      'imageAsset': 'assets/images/madina.jpg',
      'action_type': 'none',
      'action_target': '',
    },
  ];

  List<JsonMap> _liveBanners = <JsonMap>[];

  List<JsonMap> get _activeCarouselList =>
      _liveBanners.isNotEmpty ? _liveBanners : _fallbackBannerData;

  final String _searchQuery = '';
  bool _isLoadingLivePackages = true;
  List<JsonMap> _liveApiPackages = <JsonMap>[];
  double? _userLatitude;
  double? _userLongitude;

  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  int _currentHintIndex = 0;
  Timer? _hintTimer;
  String _selectedSortOption = 'Recommended for you';

  String _filterPilgrimageType = 'Umrah';
  String? _filterDuration;
  String? _filterMakkahStay = 'Any';
  String? _filterMadinahStay = 'Any';
  RangeValues _filterPriceRange = const RangeValues(20000, 250000);
  String _filterCategory = 'All';
  String? _filterHaramDistance = 'Any';
  String _filterHaramDistanceOption = 'Any Distance';

  final List<String> _animatedSearchHints = const <String>[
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
    _loadLiveHomeBanners();
    _loadLiveFeaturedPackages();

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

  Future<void> _loadLiveHomeBanners() async {
    try {
      final rawBanners = await ApiService.fetchHomeBanners();
      if (!mounted) return;
      final List<JsonMap> parsed = <JsonMap>[];
      for (final b in rawBanners) {
        if (b is Map) {
          final map = JsonMap.from(b);
          final imgUrl = (map['full_image_url'] ??
              ApiService.getImageUrl(map['image_url']?.toString()))
              .toString();
          parsed.add(<String, dynamic>{
            ...map,
            'is_live': true,
            'full_image_url': imgUrl,
          });
        }
      }
      setState(() {
        _liveBanners = parsed;
        if (_currentBannerIndex >= _activeCarouselList.length) {
          _currentBannerIndex = 0;
        }
      });
    } catch (_) {}
  }

  Future<void> _handleBannerTap(JsonMap banner) async {
    final actionType =
    (banner['action_type'] ?? 'none').toString().trim().toLowerCase();
    final target = (banner['action_target'] ?? '').toString().trim();
    if (actionType == 'none' || target.isEmpty) return;

    if (actionType == 'category') {
      const List<String> allowedCats = <String>[
        'All',
        'Economy',
        'Premium',
        'VIP',
        'Ramzan',
      ];
      String matched = 'All';
      for (final c in allowedCats) {
        if (c.toLowerCase() == target.toLowerCase()) {
          matched = c;
          break;
        }
      }
      setState(() {
        _selectedFeaturedCategory = matched;
        _filterCategory = matched;
      });
      await _loadLiveFeaturedPackages();
      return;
    }

    if (actionType == 'package') {
      final pkgId = int.tryParse(target);
      if (pkgId != null && pkgId > 0) {
        final detail = await ApiService.fetchPackageDetail(pkgId);
        if (detail != null && mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PackageDetailScreen(
                packageItem: JsonMap.from(detail),
                isGuest: widget.isGuest,
              ),
            ),
          );
        }
      }
      return;
    }

    if (actionType == 'url') {
      final uri = Uri.tryParse(target);
      if (uri != null) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    }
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
      lat: _userLatitude,
      lng: _userLongitude,
    );

    if (mounted) {
      setState(() {
        if (rawList.isNotEmpty) {
          _liveApiPackages =
              rawList.map((item) => _normalizeBackendPackage(item)).toList();
        } else {
          _liveApiPackages = <JsonMap>[];
        }
        _isLoadingLivePackages = false;
      });
    }
  }

  JsonMap _normalizeBackendPackage(dynamic rawItem) {
    if (rawItem is! Map) return <String, dynamic>{};
    return JsonMap.from(rawItem);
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

  Future<void> _checkAndPromptThreeOptionPermission() async {
    try {
      final LocationPermission permission = await Geolocator.checkPermission();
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
              const Text(
                'Find City Departure Deals',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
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
                      _loadLiveFeaturedPackages();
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
                SizedBox(
                  width: double.infinity,
                  height: 38,
                  child: TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      setState(() => _currentLocation = 'All India Deals');
                      _loadLiveFeaturedPackages();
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
    const List<String> cities = <String>[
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
                        _loadLiveFeaturedPackages();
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

        final Position position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.medium,
            timeLimit: Duration(seconds: 8),
          ),
        );

        _userLatitude = position.latitude;
        _userLongitude = position.longitude;

        final url = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?format=json&lat=${position.latitude}&lon=${position.longitude}',
        );
        final response = await http.get(
          url,
          headers: <String, String>{'User-Agent': 'UmrahaGoApp/1.0'},
        ).timeout(const Duration(seconds: 5));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          final address = data['address'] as JsonMap?;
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
              await _loadLiveFeaturedPackages();
            }
            return;
          }
        }
      }

      if (mounted) {
        setState(() => _currentLocation = 'Bengaluru, India');
      }
    } catch (_) {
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
          final slides = _activeCarouselList;
          if (_bannerController.hasClients && slides.length > 1) {
            final int nextIndex = (_currentBannerIndex + 1) % slides.length;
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
    final double bannerHeight = (screenWidth * 0.36).clamp(130.0, 150.0);

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          UmrahAppBar(
            currentLocation: _currentLocation,
            onLocationTap: () {
              _requestAndFetchNativeLocation();
            },
            onNotificationTap: () => _showNotificationSheet(context),
            notificationCount: 3,
          ),
          Expanded(
            child: Stack(
              children: [
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    await Future.wait(<Future<void>>[
                      _loadLiveHomeBanners(),
                      _loadLiveFeaturedPackages(),
                    ]);
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(
                      parent: BouncingScrollPhysics(),
                    ),
                    slivers: [
                      SliverAppBar(
                        expandedHeight: bannerHeight,
                        collapsedHeight: 0.0,
                        toolbarHeight: 0.0,
                        pinned: false,
                        floating: false,
                        automaticallyImplyLeading: false,
                        backgroundColor: Colors.transparent,
                        elevation: 0,
                        flexibleSpace: FlexibleSpaceBar(
                          collapseMode: CollapseMode.parallax,
                          background: _buildScreenshotHeroSection(screenWidth, bannerHeight),
                        ),
                      ),
                      SliverList(
                        delegate: SliverChildListDelegate([
                          const SizedBox(height: 12),
                          _buildFeaturedPackagesSection(context, screenWidth),
                          const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: _buildWhyChooseSection(),
                          ),
                          const SizedBox(height: 100),
                        ]),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  bottom: 78,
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

  // ===========================================================================
  // LIVE SUPER-ADMIN DRIVEN HERO CAROUSEL (WITH FALLBACK TO LOCAL ASSETS)
  // ===========================================================================
  Widget _buildScreenshotHeroSection(double screenWidth, double bannerHeight) {
    final slides = _activeCarouselList;

    return Container(
      width: double.infinity,
      height: bannerHeight,
      color: AppColors.primary,
      child: Stack(
        children: [
          PageView.builder(
            controller: _bannerController,
            itemCount: slides.length,
            onPageChanged: (index) {
              setState(() {
                _currentBannerIndex = index;
              });
            },
            itemBuilder: (context, index) {
              final item = slides[index];
              final bool isLive = item['is_live'] == true;
              final String titleText = (item['title'] ?? '').toString().trim();
              final String subtitleText =
              (item['subtitle'] ?? '').toString().trim();
              final String badgeText =
              (item['badge_text'] ?? '').toString().trim();
              final String actionType =
              (item['action_type'] ?? 'none').toString().trim();
              final bool hasTextOverlay = titleText.isNotEmpty ||
                  subtitleText.isNotEmpty ||
                  badgeText.isNotEmpty;

              return GestureDetector(
                onTap: () => _handleBannerTap(item),
                child: Container(
                  color: AppColors.primary,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // 1. Background Image: Fitted image without stretching
                      if (isLive)
                        CachedNetworkImage(
                          imageUrl: (item['full_image_url'] ?? '').toString(),
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          placeholder: (context, url) => Container(
                            color: AppColors.primary,
                            child: CustomPaint(painter: KaabaBackgroundPainter()),
                          ),
                          errorWidget: (context, url, error) => Image.asset(
                            'assets/images/makka.jpg',
                            fit: BoxFit.contain,
                            alignment: Alignment.center,
                            errorBuilder: (_, __, ___) => Container(
                              color: AppColors.primary,
                              child:
                              CustomPaint(painter: KaabaBackgroundPainter()),
                            ),
                          ),
                        )
                      else
                        Image.asset(
                          (item['imageAsset'] ?? 'assets/images/makka.jpg')
                              .toString(),
                          fit: BoxFit.contain,
                          alignment: Alignment.center,
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.primary,
                            child: CustomPaint(painter: KaabaBackgroundPainter()),
                          ),
                        ),

                      // 2. Gradient Scrim (Only applied if banner has overlay text)
                      if (hasTextOverlay)
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: <Color>[
                                AppColors.primary.withValues(alpha: 0.92),
                                AppColors.primary.withValues(alpha: 0.58),
                                Colors.black.withValues(alpha: 0.22),
                              ],
                              begin: Alignment.centerLeft,
                              end: Alignment.centerRight,
                            ),
                          ),
                        ),

                      // 3. Optional Text & Offer Pill Overlay
                      if (hasTextOverlay)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (titleText.isNotEmpty)
                                Text(
                                  titleText,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    height: 1.15,
                                    letterSpacing: 0.2,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              if (subtitleText.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  subtitleText,
                                  style: const TextStyle(
                                    color: AppColors.softGreen,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                              if (badgeText.isNotEmpty ||
                                  actionType != 'none') ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    if (badgeText.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFFF0A5)
                                              .withValues(alpha: 0.92),
                                          borderRadius: BorderRadius.circular(20),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black
                                                  .withValues(alpha: 0.10),
                                              blurRadius: 4,
                                              offset: const Offset(0, 2),
                                            ),
                                          ],
                                        ),
                                        child: Text(
                                          badgeText,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            color: AppColors.textPrimary,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    if (actionType != 'none' || !isLive)
                                      Container(
                                        width: 32,
                                        height: 32,
                                        decoration: const BoxDecoration(
                                          color: AppColors.royalGold,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.arrow_forward_rounded,
                                          color: Color(0xFF041A13),
                                          size: 17,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Bottom Indicator Dots
          if (slides.length > 1)
            Positioned(
              bottom: 6,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(slides.length, (index) {
                  final isActive = _currentBannerIndex == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    height: 5,
                    width: isActive ? 16 : 5,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.royalGold
                          : Colors.white.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(3),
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

  int _getUniqueAgenciesCount(List<JsonMap> packages) {
    final Set<String> set = <String>{};
    for (final p in packages) {
      final name = (p['agency_name'] ?? p['agencyName'] ?? p['agency'] ?? '')
          .toString()
          .trim();
      if (name.isNotEmpty) set.add(name);
    }
    return set.isEmpty ? 1 : set.length;
  }

  List<JsonMap> _getFilteredFeaturedPackages() {
    final city = _extractedCityName.toLowerCase();
    final search = _searchQuery.trim().toLowerCase();
    final targetType = _filterPilgrimageType.toLowerCase();

    final list = _liveApiPackages.where((p) {
      // 1. Category Filter
      final pCat =
      (p['category'] ?? p['pkg_cat'] ?? p['badge_text'] ?? '')
          .toString()
          .toLowerCase();
      final targetCat = _selectedFeaturedCategory.toLowerCase();
      if (targetCat != 'all' && pCat != targetCat) {
        return false;
      }

      // 2. Pilgrimage Type Filter (Umrah vs Baghdad)
      final pType =
      (p['destination_type'] ?? p['pilgrimage_type'] ?? 'umrah')
          .toString()
          .toLowerCase();
      if (targetType.contains('baghdad') && !pType.contains('baghdad')) {
        return false;
      }
      if (targetType == 'umrah' &&
          pType.isNotEmpty &&
          !pType.contains('umrah')) {
        return false;
      }

      // 3. Search Query Filter
      if (search.isNotEmpty) {
        final title = (p['title'] ?? p['pkg_name'] ?? p['package_name'] ?? '')
            .toString()
            .toLowerCase();
        final agency =
        (p['agency_name'] ?? p['agencyName'] ?? '').toString().toLowerCase();
        final pCity =
        (p['departureCity'] ?? p['departure_city'] ?? p['dept_city'] ?? '')
            .toString()
            .toLowerCase();
        final matchesSearch = title.contains(search) ||
            agency.contains(search) ||
            pCity.contains(search);
        if (!matchesSearch) return false;
      }

      // 4. Departure City Filter
      if (city.isNotEmpty) {
        final pCity =
        (p['departureCity'] ?? p['departure_city'] ?? p['dept_city'] ?? '')
            .toString()
            .toLowerCase();
        if (pCity.isNotEmpty &&
            !pCity.contains(city) &&
            !city.contains(pCity)) {
          return false;
        }
      }

      // 5. Price Range Filter
      final double price = double.tryParse(
          (p['price'] ?? p['package_price'] ?? '128000')
              .toString()
              .replaceAll(RegExp(r'[^0-9.]'), '')) ??
          128000.0;
      if (price < _filterPriceRange.start || price > _filterPriceRange.end) {
        return false;
      }

      return true;
    }).toList();

    if (_selectedSortOption == 'Price: Low to High') {
      list.sort((a, b) {
        final double pa = double.tryParse((a['price'] ?? 0)
            .toString()
            .replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0;
        final double pb = double.tryParse((b['price'] ?? 0)
            .toString()
            .replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0;
        return pa.compareTo(pb);
      });
    } else if (_selectedSortOption == 'Price: High to Low') {
      list.sort((a, b) {
        final double pa = double.tryParse((a['price'] ?? 0)
            .toString()
            .replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0;
        final double pb = double.tryParse((b['price'] ?? 0)
            .toString()
            .replaceAll(RegExp(r'[^0-9.]'), '')) ??
            0;
        return pb.compareTo(pa);
      });
    } else if (_selectedSortOption == 'Nearest Hotel to Haram') {
      list.sort((a, b) {
        final int da = int.tryParse(
            (a['makkah_distance'] ?? a['makkahDistance'] ?? '550')
                .toString()
                .replaceAll(RegExp(r'[^0-9]'), '')) ??
            550;
        final int db = int.tryParse(
            (b['makkah_distance'] ?? b['makkahDistance'] ?? '550')
                .toString()
                .replaceAll(RegExp(r'[^0-9]'), '')) ??
            550;
        return da.compareTo(db);
      });
    } else if (_selectedSortOption == 'Shortest Duration') {
      list.sort((a, b) {
        final int da = int.tryParse(
            (a['duration_days'] ?? a['durationDays'] ?? '14')
                .toString()
                .replaceAll(RegExp(r'[^0-9]'), '')) ??
            14;
        final int db = int.tryParse(
            (b['duration_days'] ?? b['durationDays'] ?? '14')
                .toString()
                .replaceAll(RegExp(r'[^0-9]'), '')) ??
            14;
        return da.compareTo(db);
      });
    } else if (_selectedSortOption == 'Nearest Departure Date') {
      list.sort((a, b) {
        final String da =
        (a['dept_date'] ?? a['departure_date'] ?? '2027-12-31').toString();
        final String db =
        (b['dept_date'] ?? b['departure_date'] ?? '2027-12-31').toString();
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
            onPressed: () {
              _loadLiveHomeBanners();
              _loadLiveFeaturedPackages();
            },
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

  Widget _buildFeaturedPackagesSection(
      BuildContext context, double screenWidth) {
    final filtered = _getFilteredFeaturedPackages();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildEyeCatchingDropdownsRow(),
              if (filtered.isNotEmpty) ...[
                const SizedBox(height: 12),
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
                              color: Color(0xFF6D28D9),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const TextSpan(text: ' Packages from '),
                          TextSpan(
                            text: '${_getUniqueAgenciesCount(filtered)}',
                            style: const TextStyle(
                              color: Color(0xFF6D28D9),
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text:
                            ' Agencies in ${_extractedCityName.isNotEmpty ? _extractedCityName : "All India"}',
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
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

  Widget _buildFeaturedPackageCard(
      BuildContext context, JsonMap item, double screenWidth) {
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

  Widget _buildWhyChooseSection() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Container(
                height: 1,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[Colors.transparent, AppColors.royalGold],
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
                    colors: <Color>[AppColors.royalGold, Colors.transparent],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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

  Widget _buildEyeCatchingDropdownsRow() {
    const List<String> categories = <String>[
      'All',
      'Economy',
      'Premium',
      'VIP',
      'Ramzan',
    ];
    const List<String> pilgrimTypes = <String>['Umrah', 'Baghdad'];

    IconData getCategoryIcon(String cat) {
      switch (cat) {
        case 'Economy':
          return Icons.monetization_on_rounded;
        case 'Premium':
          return Icons.workspace_premium_rounded;
        case 'VIP':
          return Icons.diamond_rounded;
        case 'Ramzan':
          return Icons.nightlight_round;
        default:
          return Icons.grid_view_rounded;
      }
    }

    Color getCategoryColor(String cat) {
      switch (cat) {
        case 'VIP':
          return const Color(0xFF7C3AED);
        case 'Economy':
        case 'Premium':
        case 'Ramzan':
          return const Color(0xFFD97706);
        default:
          return const Color(0xFF6D28D9);
      }
    }

    final currentTypeVal =
    _filterPilgrimageType.startsWith('Baghdad') ? 'Baghdad' : 'Umrah';

    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFC084FC).withValues(alpha: 0.6),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'CATEGORY',
                  style: TextStyle(
                    color: Color(0xFF6B21A8),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: categories.contains(_selectedFeaturedCategory)
                        ? _selectedFeaturedCategory
                        : 'All',
                    isExpanded: true,
                    isDense: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF6D28D9), size: 20),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    items: categories.map((cat) {
                      final icon = getCategoryIcon(cat);
                      final iconColor = getCategoryColor(cat);
                      return DropdownMenuItem<String>(
                        value: cat,
                        child: Row(
                          children: [
                            Icon(icon, size: 16, color: iconColor),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                cat == 'All' ? 'All Packages' : cat,
                                style: const TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedFeaturedCategory = val;
                          _filterCategory = val;
                        });
                        _loadLiveFeaturedPackages();
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF34D399).withValues(alpha: 0.6),
                width: 1.3,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF059669).withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'PILGRIM TYPE',
                  style: TextStyle(
                    color: Color(0xFF047857),
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: currentTypeVal,
                    isExpanded: true,
                    isDense: true,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF047857), size: 20),
                    dropdownColor: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    items: pilgrimTypes.map((type) {
                      final String iconText = type == 'Umrah' ? '🕋' : '🕌';
                      return DropdownMenuItem<String>(
                        value: type,
                        child: Row(
                          children: [
                            Text(iconText,
                                style: const TextStyle(fontSize: 14)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                type,
                                style: const TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _filterPilgrimageType = val;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFloatingFilterSortPill(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFDF5).withValues(alpha: 0.82),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
              width: 1.3,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF045435).withValues(alpha: 0.15),
                blurRadius: 20,
                spreadRadius: 1,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              InkWell(
                onTap: () => _showFilterBottomSheet(context),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.filter_alt_outlined,
                        color: Color(0xFF045435),
                        size: 19,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Filter',
                        style: TextStyle(
                          color: Color(0xFF045435),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 20,
                width: 1.2,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: const Color(0xFF045435).withValues(alpha: 0.22),
              ),
              InkWell(
                onTap: () => _showSortBottomSheet(context),
                borderRadius: BorderRadius.circular(20),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.swap_vert_rounded,
                        color: Color(0xFF045435),
                        size: 21,
                      ),
                      SizedBox(width: 6),
                      Text(
                        'Sort',
                        style: TextStyle(
                          color: Color(0xFF045435),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                height: 20,
                width: 1.2,
                margin: const EdgeInsets.symmetric(horizontal: 10),
                color: const Color(0xFF045435).withValues(alpha: 0.22),
              ),
              InkWell(
                onTap: () {
                  PackageAiBotSheet.show(context,
                      packagesList: _getFilteredFeaturedPackages());
                },
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/bot.png',
                        width: 22,
                        height: 22,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.smart_toy_rounded,
                          color: Color(0xFF045435),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'AI Chat',
                        style: TextStyle(
                          color: Color(0xFF045435),
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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
            if (_filterHaramDistance != null && _filterHaramDistance != 'Any') {
              activeFiltersCount++;
            }

            return Container(
              height: MediaQuery.of(context).size.height * 0.82,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.tune_rounded,
                              color: Color(0xFF045435), size: 22),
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
                        icon: const Icon(Icons.close_rounded,
                            color: Color(0xFF64748B)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildFilterSectionHeader(
                          icon: Icons.mosque_outlined,
                          title: 'Pilgrimage Type',
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    _filterPilgrimageType = 'Umrah';
                                  });
                                },
                                borderRadius: BorderRadius.circular(30),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 9),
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
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        const Text('🕋',
                                            style: TextStyle(fontSize: 17)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Umrah',
                                          style: TextStyle(
                                            color:
                                            _filterPilgrimageType == 'Umrah'
                                                ? Colors.white
                                                : const Color(0xFF0F172A),
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setModalState(() {
                                    _filterPilgrimageType = 'Baghdad Ziyarat';
                                  });
                                },
                                borderRadius: BorderRadius.circular(30),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 9),
                                  decoration: BoxDecoration(
                                    color: _filterPilgrimageType ==
                                        'Baghdad Ziyarat'
                                        ? const Color(0xFF045435)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(
                                      color: _filterPilgrimageType ==
                                          'Baghdad Ziyarat'
                                          ? const Color(0xFF045435)
                                          : const Color(0xFFE2E8F0),
                                      width: 1.2,
                                    ),
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Row(
                                      mainAxisAlignment:
                                      MainAxisAlignment.center,
                                      children: [
                                        const Text('🕌',
                                            style: TextStyle(fontSize: 17)),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Baghdad Ziyarat',
                                          style: TextStyle(
                                            color: _filterPilgrimageType ==
                                                'Baghdad Ziyarat'
                                                ? Colors.white
                                                : const Color(0xFF0F172A),
                                            fontSize: 13,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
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
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: const <String>[
                              '7D',
                              '10D',
                              '12D',
                              '14D',
                              '21D',
                              '30D',
                            ].map((day) {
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
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 7),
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
                                      day,
                                      style: TextStyle(
                                        color: isSel
                                            ? Colors.white
                                            : const Color(0xFF334155),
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
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Makkah Stay',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF64748B))),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: const Color(0xFFCBD5E1)),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _filterMakkahStay ?? 'Any',
                                        isExpanded: true,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF0F172A)),
                                        items: const <String>[
                                          'Any',
                                          '3 Nights',
                                          '5 Nights',
                                          '6 Nights',
                                          '7 Nights',
                                          '10 Nights',
                                        ]
                                            .map((v) => DropdownMenuItem<String>(
                                            value: v, child: Text(v)))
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
                                  const Text('Madinah Stay',
                                      style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF64748B))),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: const Color(0xFFCBD5E1)),
                                    ),
                                    child: DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _filterMadinahStay ?? 'Any',
                                        isExpanded: true,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF0F172A)),
                                        items: const <String>[
                                          'Any',
                                          '3 Nights',
                                          '5 Nights',
                                          '6 Nights',
                                          '7 Nights',
                                          '10 Nights',
                                        ]
                                            .map((v) => DropdownMenuItem<String>(
                                            value: v, child: Text(v)))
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
                        _buildFilterSectionHeader(
                          icon: Icons.local_offer_outlined,
                          title: 'Package Budget',
                        ),
                        const SizedBox(height: 12),
                        const Text('Price Range (Per Person)',
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF334155))),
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
                            Text('₹ ${_filterPriceRange.start.round()}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A))),
                            Text('₹ ${_filterPriceRange.end.round()}+',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0F172A))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: const <String>[
                            'Economy',
                            'Standard',
                            'Premium',
                            'VIP',
                          ].map((cat) {
                            final isSel = _filterCategory == cat ||
                                _selectedFeaturedCategory == cat;
                            return Expanded(
                              child: Padding(
                                padding:
                                const EdgeInsets.symmetric(horizontal: 3),
                                child: InkWell(
                                  onTap: () {
                                    setModalState(() {
                                      _filterCategory = cat;
                                      _selectedFeaturedCategory = cat;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding:
                                    const EdgeInsets.symmetric(vertical: 8),
                                    alignment: Alignment.center,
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
                                      cat,
                                      style: TextStyle(
                                        color: isSel
                                            ? Colors.white
                                            : const Color(0xFF334155),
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
                        _buildFilterSectionHeader(
                          icon: Icons.location_on_outlined,
                          title: 'Distance from Haram',
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: const <String>[
                            'Nearest (< 200m)',
                            'Walking (< 500m)',
                            'Shuttle Service',
                            'Any Distance',
                          ].map((opt) {
                            final isSel = (_filterHaramDistanceOption == opt) ||
                                (opt == 'Nearest (< 200m)' &&
                                    _filterHaramDistance == 'Up to 100 m') ||
                                (opt == 'Walking (< 500m)' &&
                                    _filterHaramDistance == 'Up to 500 m') ||
                                (opt == 'Any Distance' &&
                                    _filterHaramDistance == 'Any');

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
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF045435),
                              padding:
                              const EdgeInsets.symmetric(horizontal: 8),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              setState(() {});
                              Navigator.pop(context);
                              _loadLiveFeaturedPackages();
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
                              padding:
                              const EdgeInsets.symmetric(horizontal: 8),
                              side: const BorderSide(
                                  color: Color(0xFF045435), width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            onPressed: () {
                              setModalState(() {
                                _filterPilgrimageType = 'Umrah';
                                _filterDuration = null;
                                _filterMakkahStay = 'Any';
                                _filterMadinahStay = 'Any';
                                _filterPriceRange =
                                const RangeValues(20000, 250000);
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

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        final List<JsonMap> sortOptions = const <JsonMap>[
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
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.swap_vert_rounded,
                              color: Color(0xFF045435), size: 24),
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
                        icon: const Icon(Icons.close_rounded,
                            color: Color(0xFF64748B)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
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
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFFE6F4EA)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    icon,
                                    size: 21,
                                    color: isSelected
                                        ? const Color(0xFF045435)
                                        : const Color(0xFF475569),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: isSelected
                                            ? FontWeight.w900
                                            : FontWeight.w600,
                                        color: isSelected
                                            ? const Color(0xFF045435)
                                            : const Color(0xFF1E293B),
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

  Widget _buildFilterSectionHeader(
      {required IconData icon, required String title}) {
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
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications (3)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 12),
              ListTile(
                leading: Icon(Icons.local_offer, color: AppColors.royalGold),
                title: Text('15% Off Ramadan Early Packages!'),
                subtitle: Text('2 hours ago'),
              ),
              ListTile(
                leading: Icon(Icons.flight_takeoff, color: AppColors.primary),
                title: Text('Flight departure time update available'),
                subtitle: Text('1 day ago'),
              ),
              ListTile(
                leading: Icon(Icons.card_giftcard, color: AppColors.royalGold),
                title: Text('Complimentary Ziyarat added to your list'),
                subtitle: Text('2 days ago'),
              ),
            ],
          ),
        );
      },
    );
  }
}