import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/umrah_app_bar.dart';
import 'create_package_screen.dart';

class AgentPackagesScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentPackagesScreen({super.key, this.userData});

  @override
  State<AgentPackagesScreen> createState() => _AgentPackagesScreenState();
}

class _AgentPackagesScreenState extends State<AgentPackagesScreen> {
  String _selectedFilter = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = true;
  List<dynamic> _agentDbPackages = [];

  @override
  void initState() {
    super.initState();
    _loadAgentPackages();
  }

  Future<void> _loadAgentPackages() async {
    setState(() => _isLoading = true);
    final agencyId =
        int.tryParse(widget.userData?['agency_id']?.toString() ?? '1') ?? 1;
    final livePkgs = await ApiService.fetchPackages(agencyId: agencyId);
    if (mounted) {
      setState(() {
        _agentDbPackages = livePkgs;
        _isLoading = false;
      });
    }
  }

  final List<Map<String, dynamic>> _agentPackagesList = [
    {
      'title': 'Economy Umrah Package',
      'status': 'Active',
      'duration': '15 Days',
      'departureCity': 'Mumbai',
      'departureState': 'Maharashtra',
      'price': '₹84,999',
      'makkahNights': '7 Nights',
      'madinahNights': '8 Nights',
      'transport': 'Shared Bus',
      'meals': 'Included',
      'availableSeats': '18 Seats Left',
      'imageAsset': 'assets/images/makka.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
    {
      'title': 'Standard Umrah Package',
      'status': 'Active',
      'duration': '12 Days',
      'departureCity': 'Bengaluru',
      'departureState': 'Karnataka',
      'price': '₹1,09,999',
      'makkahNights': '6 Nights',
      'madinahNights': '6 Nights',
      'transport': 'Private Luxury',
      'meals': 'Included',
      'availableSeats': '12 Seats Left',
      'imageAsset': 'assets/images/madina.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1565552645632-d725f8bfc19a?q=80&w=600',
    },
    {
      'title': 'Deluxe Ramadan Group Package',
      'status': 'Draft',
      'duration': '20 Days',
      'departureCity': 'New Delhi',
      'departureState': 'Delhi',
      'price': '₹1,45,000',
      'makkahNights': '10 Nights',
      'madinahNights': '10 Nights',
      'transport': 'Private SUV',
      'meals': 'Full Board',
      'availableSeats': '25 Seats Left',
      'imageAsset': 'assets/images/ghouse.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1542816417-0983cbe33553?q=80&w=600',
    },
    {
      'title': 'Premium VIP Umrah Suite',
      'status': 'Active',
      'duration': '10 Days',
      'departureCity': 'Hyderabad',
      'departureState': 'Telangana',
      'price': '₹1,85,000',
      'makkahNights': '5 Nights',
      'madinahNights': '5 Nights',
      'transport': 'VIP GMC Bus',
      'meals': 'Buffet',
      'availableSeats': '6 Seats Left',
      'imageAsset': 'assets/images/makka.jpg',
      'imageUrl':
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showCreatePackageModal(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreatePackageScreen(userData: widget.userData),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    final activeList =
        _agentDbPackages.isNotEmpty ? _agentDbPackages : _agentPackagesList;

    final filteredPackages = activeList.where((p) {
      final status = (p['status'] ?? 'Active').toString();
      final matchesFilter = _selectedFilter == 'All' ||
          _selectedFilter == 'All (12)' ||
          (_selectedFilter.startsWith('Active') && status == 'Active') ||
          (_selectedFilter.startsWith('Draft') && status == 'Draft') ||
          (_selectedFilter.startsWith('Expired') && status == 'Expired');

      final title = (p['title'] ?? '').toString().toLowerCase();
      final city =
          (p['departure_city'] ?? p['departureCity'] ?? '').toString().toLowerCase();
      final state =
          (p['departure_state'] ?? p['departureState'] ?? '').toString().toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          title.contains(_searchQuery) ||
          city.contains(_searchQuery) ||
          state.contains(_searchQuery);

      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,

      // Floating Hovering + Create Package Capsule Button
      floatingActionButton: AnimatedTouchCard(
        onTap: () {
          _showCreatePackageModal(context);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              HugeIcon(
                icon: HugeIcons.strokeRoundedAddCircle,
                color: AppColors.royalGold,
                size: 22.0,
              ),
              SizedBox(width: 8),
              Text(
                'Create Package',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          // Same Standard Top App Bar as all screens
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
            isAgentMode: true,
          ),

          // Main Scrollable Body Content
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // City & Title Search Bar
                    _buildAgencySearchBar(),

                    const SizedBox(height: 12),

                    // Filter Pills Horizontal Row
                    _buildFilterPillsRow(),

                    const SizedBox(height: 16),

                    // Package Cards List
                    if (_isLoading) ...[
                      const PackageCardShimmer(),
                      const PackageCardShimmer(),
                    ] else if (filteredPackages.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.symmetric(vertical: 20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedSearch01,
                              color: AppColors.textSecondary,
                              size: 40.0,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No Agency Packages Found',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'No packages match "$_searchQuery" for $_selectedFilter.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                  _selectedFilter = 'All';
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Reset Search'),
                            ),
                          ],
                        ),
                      )
                    else
                      ...filteredPackages.map((item) =>
                          _buildEnhancedAgentPackageCard(context, item, screenWidth)),

                    const SizedBox(height: 80), // Space for floating nav bar
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Modern City & Title Search Bar Widget
  Widget _buildAgencySearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderLight,
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) {
          setState(() {
            _searchQuery = val.trim().toLowerCase();
          });
        },
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 13.5,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText: 'Search packages by title or city (e.g. Mumbai, Delhi)...',
          hintStyle: const TextStyle(
            color: AppColors.textSecondary,
            fontSize: 12.5,
          ),
          prefixIcon: const Padding(
            padding: EdgeInsets.all(12.0),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              color: AppColors.primary,
              size: 20.0,
            ),
          ),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded,
                      color: AppColors.textSecondary, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // Filter Pills Horizontal Row
  Widget _buildFilterPillsRow() {
    final filters = ['All (12)', 'Active (8)', 'Draft (2)', 'Expired (2)'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: filters.map((f) {
          final isSelected = _selectedFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedFilter = f;
                });
              },
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.softGreen,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.25),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // Enhanced Agent Package Card with HugeIcons
  Widget _buildEnhancedAgentPackageCard(
      BuildContext context, Map<String, dynamic> item, double screenWidth) {
    final title = (item['title'] ?? 'Umrah Package').toString();
    final status = (item['status'] ?? 'Active').toString();
    final isDraft = status == 'Draft';
    final isExpired = status == 'Expired';

    final priceRaw = item['price']?.toString() ?? '49999';
    final priceDisplay =
        priceRaw.startsWith('₹') ? priceRaw : '₹$priceRaw';

    final cityDisplay = (item['departure_city'] ?? item['departureCity'] ?? 'Mumbai').toString();
    final durationDisplay = item['duration_days'] != null
        ? '${item['duration_days']} Days'
        : (item['duration'] ?? '8 Days').toString();

    final makkahNights = (item['makkah_nights'] ?? item['makkahNights'] ?? '4 Nights').toString();
    final madinahNights = (item['madinah_nights'] ?? item['madinahNights'] ?? '4 Nights').toString();
    final rawImageUrl = (item['cover_image_url'] ?? item['imageUrl'] ?? '').toString();
    final imageUrl = ApiService.getImageUrl(rawImageUrl);

    Color badgeBg = const Color(0xFF16A34A);
    Color badgeText = Colors.white;
    if (isDraft) {
      badgeBg = const Color(0xFFFEF3C7);
      badgeText = const Color(0xFFD97706);
    } else if (isExpired) {
      badgeBg = const Color(0xFFFEE2E2);
      badgeText = const Color(0xFFDC2626);
    }

    final double imageWidth = (screenWidth * 0.31).clamp(100.0, 130.0);

    return AnimatedTouchCard(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('Package Selected: $title'),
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
                // Left Image Container with Status Badge
                SizedBox(
                  width: imageWidth,
                  height: 110,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(18),
                        ),
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: AppColors.primary),
                        ),
                      ),

                      // Top Left Status Badge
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
                            status,
                            style: TextStyle(
                              color: badgeText,
                              fontSize: 9,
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
                        // Title
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        const SizedBox(height: 3),

                        // Departure & Duration Row with HugeIcons
                        Row(
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedClock01,
                              color: AppColors.primary,
                              size: 13.0,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              durationDisplay,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedLocation01,
                              color: AppColors.primary,
                              size: 13.0,
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                cityDisplay,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // 4 Golden Amenity Boxes with HugeIcons
                        Row(
                          children: [
                            _buildGoldenHugeAmenityBox(
                              icon: HugeIcons.strokeRoundedHotel01,
                              text: makkahNights,
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenHugeAmenityBox(
                              icon: HugeIcons.strokeRoundedMosque01,
                              text: madinahNights,
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenHugeAmenityBox(
                              icon: HugeIcons.strokeRoundedBus01,
                              text: (item['transport'] ?? 'Bus').toString(),
                            ),
                            const SizedBox(width: 4),
                            _buildGoldenHugeAmenityBox(
                              icon: HugeIcons.strokeRoundedRestaurant,
                              text: (item['meals'] ?? 'Meals').toString(),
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

            // Bottom Footer: Price + Available Seats + HugeIcons Action Toolbar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                  // Price Left
                  RichText(
                    text: TextSpan(
                      text: 'Price: ',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 11,
                      ),
                      children: [
                        TextSpan(
                          text: priceDisplay,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // HugeIcons Action Buttons (Edit, Duplicate, Share)
                  Row(
                    children: [
                      _buildHugeActionButton(
                        icon: HugeIcons.strokeRoundedEdit02,
                        label: 'Edit',
                        color: AppColors.primary,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                backgroundColor: AppColors.primary,
                                content: Text('Editing ${item['title']}')),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      _buildHugeActionButton(
                        icon: HugeIcons.strokeRoundedCopy01,
                        label: 'Copy',
                        color: AppColors.secondary,
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                backgroundColor: AppColors.primary,
                                content: Text('Copied ${item['title']}')),
                          );
                        },
                      ),
                      const SizedBox(width: 4),
                      _buildHugeActionButton(
                        icon: HugeIcons.strokeRoundedShare01,
                        label: 'Share',
                        color: const Color(0xFF0284C7),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                backgroundColor: AppColors.primary,
                                content: Text('Sharing ${item['title']}')),
                          );
                        },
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

  Widget _buildGoldenHugeAmenityBox({required dynamic icon, required String text}) {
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
            HugeIcon(icon: icon, color: AppColors.primary, size: 14.0),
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

  Widget _buildHugeActionButton({
    required dynamic icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            HugeIcon(icon: icon, color: color, size: 12.0),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
