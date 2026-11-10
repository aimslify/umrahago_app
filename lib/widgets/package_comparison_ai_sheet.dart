import 'package:flutter/material.dart';
import '../pilgrim/screens/package_detail_screen.dart';
import '../theme/app_theme.dart';

class PackageComparisonAiSheet extends StatefulWidget {
  final List<Map<String, dynamic>> packagesList;
  final List<Map<String, dynamic>> initialSelectedPackages;
  final String categoryFilterName;

  const PackageComparisonAiSheet({
    super.key,
    this.packagesList = const [],
    this.initialSelectedPackages = const [],
    this.categoryFilterName = 'Standard',
  });

  static void show(
    BuildContext context, {
    required List<Map<String, dynamic>> packagesList,
    List<Map<String, dynamic>>? initialSelectedPackages,
  }) {
    final selectedPkg = (initialSelectedPackages != null &&
            initialSelectedPackages.isNotEmpty)
        ? initialSelectedPackages.first
        : (packagesList.isNotEmpty ? packagesList.first : <String, dynamic>{});

    showForCategory(
      context,
      selectedPackage: selectedPkg,
      allPackages: packagesList,
    );
  }

  static void showForCategory(
    BuildContext context, {
    required Map<String, dynamic> selectedPackage,
    required List<Map<String, dynamic>> allPackages,
  }) {
    final category = (selectedPackage['category'] ?? 'Standard').toString();
    final city =
        (selectedPackage['departureCity'] ?? '').toString().toLowerCase();

    // 1. Try to find another package in the SAME category AND SAME departure city
    final sameCityAndCategoryPackages = allPackages.where((p) {
      final cat = (p['category'] ?? '').toString();
      final pCity = (p['departureCity'] ?? '').toString().toLowerCase();
      final title = (p['title'] ?? '').toString();
      return cat.toLowerCase() == category.toLowerCase() &&
          pCity == city &&
          title != selectedPackage['title'];
    }).toList();

    List<Map<String, dynamic>> comparisonPair = [selectedPackage];

    if (sameCityAndCategoryPackages.isNotEmpty) {
      comparisonPair.add(sameCityAndCategoryPackages.first);
    } else {
      // 2. Fallback: find any package in the same category
      final sameCategoryPackages = allPackages.where((p) {
        final cat = (p['category'] ?? '').toString();
        final title = (p['title'] ?? '').toString();
        return cat.toLowerCase() == category.toLowerCase() &&
            title != selectedPackage['title'];
      }).toList();

      if (sameCategoryPackages.isNotEmpty) {
        comparisonPair.add(sameCategoryPackages.first);
      } else {
        // 3. Ultimate fallback: pick any other package in list
        final other = allPackages.firstWhere(
          (p) => (p['title'] ?? '').toString() != selectedPackage['title'],
          orElse: () => selectedPackage,
        );
        if (other['title'] != selectedPackage['title']) {
          comparisonPair.add(other);
        }
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PackageComparisonAiSheet(
        packagesList: allPackages,
        initialSelectedPackages: comparisonPair,
        categoryFilterName: category,
      ),
    );
  }

  @override
  State<PackageComparisonAiSheet> createState() =>
      _PackageComparisonAiSheetState();
}

class _PackageComparisonAiSheetState
    extends State<PackageComparisonAiSheet> {
  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.88;
    final pkgs = widget.initialSelectedPackages.isNotEmpty
        ? widget.initialSelectedPackages
        : (widget.packagesList.isNotEmpty
            ? widget.packagesList.take(2).toList()
            : <Map<String, dynamic>>[]);

    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Header Bar
          _buildHeader(context),

          const Divider(height: 1, color: AppColors.borderLight),

          // Direct 2-Package Matrix Content (AI Suggestion section & TabBar removed as requested)
          Expanded(
            child: _buildEnhancedMatrixTab(pkgs),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final city = widget.initialSelectedPackages.isNotEmpty
        ? (widget.initialSelectedPackages.first['departureCity'] ?? 'Mumbai')
        : 'Mumbai';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/bot.png',
              width: 24,
              height: 24,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.royalGold,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Text(
                      'AI 2-Package Comparison',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.royalGold,
                      size: 15,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  'Comparing 2 Similar ${widget.categoryFilterName} Packages from $city',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            icon: const Icon(Icons.close_rounded,
                color: AppColors.textSecondary, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  // Enhanced 2-Package Matrix with Side-by-Side Cards
  Widget _buildEnhancedMatrixTab(List<Map<String, dynamic>> pkgs) {
    if (pkgs.isEmpty) {
      return const Center(child: Text('No packages selected for comparison.'));
    }

    final p1 = pkgs[0];
    final p2 = pkgs.length > 1 ? pkgs[1] : pkgs[0];

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Enhanced Package Header Cards
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Package 1 Card (Your Selected Choice)
              Expanded(
                child: _buildPackageHeaderCard(
                  pkg: p1,
                  badgeLabel: '📍 YOUR SELECTION',
                  badgeBg: AppColors.primary,
                  badgeText: AppColors.royalGold,
                  borderColor: AppColors.primary,
                ),
              ),

              const SizedBox(width: 8),

              // Package 2 Card (AI Similar Match)
              Expanded(
                child: _buildPackageHeaderCard(
                  pkg: p2,
                  badgeLabel: '✨ AI SIMILAR MATCH',
                  badgeBg: AppColors.royalGold,
                  badgeText: AppColors.primary,
                  borderColor: AppColors.royalGold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          // Feature Comparison Matrix Cards
          _buildMatrixCardRow(
            icon: Icons.payments_rounded,
            label: 'Package Price',
            v1: (p1['price'] ?? '').toString(),
            v2: (p2['price'] ?? '').toString(),
          ),
          _buildMatrixCardRow(
            icon: Icons.location_city_rounded,
            label: 'Departure City',
            v1: (p1['departureCity'] ?? 'Mumbai').toString(),
            v2: (p2['departureCity'] ?? 'Mumbai').toString(),
          ),
          _buildMatrixCardRow(
            icon: Icons.domain_rounded,
            label: 'Makkah Accommodation Stay',
            v1: (p1['makkahNights'] ?? '').toString().replaceAll('\n', ' '),
            v2: (p2['makkahNights'] ?? '').toString().replaceAll('\n', ' '),
          ),
          _buildMatrixCardRow(
            icon: Icons.mosque_outlined,
            label: 'Madinah Accommodation Stay',
            v1: (p1['madinahNights'] ?? '').toString().replaceAll('\n', ' '),
            v2: (p2['madinahNights'] ?? '').toString().replaceAll('\n', ' '),
          ),
          _buildMatrixCardRow(
            icon: Icons.directions_bus_rounded,
            label: 'Transport Facilities',
            v1: (p1['transport'] ?? '').toString().replaceAll('\n', ' '),
            v2: (p2['transport'] ?? '').toString().replaceAll('\n', ' '),
          ),
          _buildMatrixCardRow(
            icon: Icons.restaurant_rounded,
            label: 'Meals & Catering',
            v1: (p1['meals'] ?? 'Included').toString().replaceAll('\n', ' '),
            v2: (p2['meals'] ?? 'Included').toString().replaceAll('\n', ' '),
          ),
          _buildMatrixCardRow(
            icon: Icons.event_seat_rounded,
            label: 'Available Seats Left',
            v1: '${p1['availableSeatsCount'] ?? '10'} Seats',
            v2: '${p2['availableSeatsCount'] ?? '12'} Seats',
          ),
          _buildMatrixCardRow(
            icon: Icons.stars_rounded,
            label: 'Guided Taif Excursion',
            v1: 'Free Included',
            v2: 'Free Included',
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildPackageHeaderCard({
    required Map<String, dynamic> pkg,
    required String badgeLabel,
    required Color badgeBg,
    required Color badgeText,
    required Color borderColor,
  }) {
    final priceText = (pkg['price'] == null ||
            pkg['price'].toString().toLowerCase() == 'standard')
        ? '₹44,999'
        : pkg['price'].toString();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor.withOpacity(0.6), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: borderColor.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image Header
          SizedBox(
            height: 80,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  child: Image.asset(
                    (pkg['imageAsset'] ?? '').toString(),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.network(
                      (pkg['imageUrl'] ?? '').toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: AppColors.primary,
                        child: const Center(
                          child: Icon(Icons.mosque,
                              color: Colors.white38, size: 28),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 6,
                  left: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      badgeLabel,
                      style: TextStyle(
                        color: badgeText,
                        fontSize: 8.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Full Title Wrapping - No Cutoff!
                Text(
                  (pkg['title'] ?? '').toString(),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                    height: 1.25,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.visible,
                ),
                const SizedBox(height: 4),

                // Green Price Text Below
                Text(
                  priceText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary, // Green color price
                  ),
                ),
                const SizedBox(height: 2),

                Text(
                  '📍 ${pkg['departureCity'] ?? 'Mumbai'}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 10),

                // View Details Button Below with Space
                SizedBox(
                  width: double.infinity,
                  height: 30,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close bottom sheet
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => PackageDetailScreen(
                            packageItem: pkg,
                            allPackagesList: widget.packagesList,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: badgeBg == AppColors.royalGold
                          ? AppColors.royalGold
                          : AppColors.primary,
                      foregroundColor: badgeBg == AppColors.royalGold
                          ? AppColors.primary
                          : Colors.white,
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Text(
                          'View Details',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 12,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatrixCardRow({
    required IconData icon,
    required String label,
    required String v1,
    required String v2,
  }) {
    final priceV1 = v1 == 'standard' ? '₹44,999' : v1;
    final priceV2 = v2 == 'standard' ? '₹44,999' : v2;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Centered Feature Header
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 14),
              const SizedBox(width: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.islamicMist,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFD1E7D5)),
                  ),
                  child: Text(
                    priceV1,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary, // Green color text
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Text(
                    priceV2,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary, // Green color text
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
}
