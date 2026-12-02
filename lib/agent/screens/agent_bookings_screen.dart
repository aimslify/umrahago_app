import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';

class AgentBookingsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentBookingsScreen({
    super.key,
    this.userData,
  });

  @override
  State<AgentBookingsScreen> createState() => _AgentBookingsScreenState();
}

class _AgentBookingsScreenState extends State<AgentBookingsScreen> {
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _activePackages = [];
  String _selectedPackageTitle = 'All Packages';

  List<Map<String, dynamic>> _allBookings = [];

  @override
  void initState() {
    super.initState();
    _loadDataFromDb();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDataFromDb() async {
    setState(() => _isLoading = true);
    final agencyId =
        int.tryParse(widget.userData?['agency_id']?.toString() ?? '1') ?? 1;

    try {
      // 1. Fetch Active Packages for Agency
      final pkgs = await ApiService.fetchPackages(agencyId: agencyId);
      final activePkgs = pkgs
          .where((p) => p is Map<String, dynamic>)
          .cast<Map<String, dynamic>>()
          .toList();

      // 2. Fetch Bookings for Agency
      final rawBookings = await ApiService.fetchBookings(agencyId: agencyId);
      final bookingsList = rawBookings
          .where((b) => b is Map<String, dynamic>)
          .cast<Map<String, dynamic>>()
          .toList();

      final list = bookingsList.isNotEmpty
          ? bookingsList
          : [
              {
                'id': 1,
                'booking_code': 'UGB-1001',
                'pilgrim_name': 'Ahsan Ali',
                'mobile': '+91 98765 43210',
                'package_title': 'Economy – 12 Days',
                'departure_city': 'Mumbai',
                'departure_date': '29 Nov 2026',
                'booking_status': 'Confirmed',
              },
              {
                'id': 2,
                'booking_code': 'UGB-1002',
                'pilgrim_name': 'Suhail Farooq',
                'mobile': '+91 91234 56789',
                'package_title': 'Standard – 15 Days',
                'departure_city': 'Bengaluru',
                'departure_date': '28 Nov 2026',
                'booking_status': 'Confirmed',
              },
              {
                'id': 3,
                'booking_code': 'UGB-1003',
                'pilgrim_name': 'Mohammed Rizwan',
                'mobile': '+91 99887 76655',
                'package_title': 'Economy – 10 Days',
                'departure_city': 'Hyderabad',
                'departure_date': '05 Dec 2026',
                'booking_status': 'Confirmed',
              },
            ];

      setState(() {
        _activePackages = activePkgs;
        _allBookings = list;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredBookings {
    var list = _allBookings;

    if (_selectedPackageTitle != 'All Packages') {
      list = list.where((b) {
        final pkgTitle = (b['package_title'] ?? '').toString();
        return pkgTitle.contains(_selectedPackageTitle) ||
            _selectedPackageTitle.contains(pkgTitle);
      }).toList();
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((b) {
        final name = (b['pilgrim_name'] ?? '').toString().toLowerCase();
        final code = (b['booking_code'] ?? '').toString().toLowerCase();
        final phone = (b['mobile'] ?? '').toString().toLowerCase();
        final city = (b['departure_city'] ?? '').toString().toLowerCase();
        return name.contains(query) ||
            code.contains(query) ||
            phone.contains(query) ||
            city.contains(query);
      }).toList();
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2), // Warm Creamy Ivory
      body: SafeArea(
        child: Column(
          children: [
            // Top Header: Back Arrow, Bookings (count), Notification Bell
            _buildTopHeader(),

            // Main Body Content
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.primary),
                    )
                  : SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. Package Filter & Search Row
                          _buildFilterAndSearchRow(),

                          const SizedBox(height: 16),

                          // 2. Bookings Cards List
                          if (_filteredBookings.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Column(
                                children: [
                                  Icon(Icons.folder_off_outlined,
                                      size: 42, color: Colors.grey.shade400),
                                  const SizedBox(height: 10),
                                  const Text(
                                    'No Bookings Found',
                                    style: TextStyle(
                                      color: Color(0xFF334155),
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: _filteredBookings.length,
                              separatorBuilder: (_, __) => const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                return _buildBookingCard(_filteredBookings[index]);
                              },
                            ),

                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // Top Header Widget: Back Arrow + Bookings (32) + Notification Bell
  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: const Color(0xFFFAF7F2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () {
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: const Icon(Icons.arrow_back_rounded,
                    color: Color(0xFF064E3B), size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                'Bookings (${_allBookings.length})',
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          // Notification Bell with Red Badge
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(
                  Icons.notifications_none_rounded,
                  color: Color(0xFF064E3B),
                  size: 22,
                ),
              ),
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFFDC2626), // Red Badge
                    shape: BoxShape.circle,
                  ),
                  child: const Text(
                    '2',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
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

  // Package Filter & Search Bar Row
  Widget _buildFilterAndSearchRow() {
    final dbPackageTitles = _activePackages
        .map((p) => (p['title'] ?? '').toString().trim())
        .where((t) => t.isNotEmpty)
        .toList();

    final packageTitlesList = <String>[
      'All Packages',
      if (dbPackageTitles.isEmpty) ...[
        'Economy – 12 Days',
        'Standard – 15 Days',
      ],
      ...dbPackageTitles,
    ].toSet().toList();

    return Column(
      children: [
        Row(
          children: [
            // All Packages Dropdown
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: packageTitlesList.contains(_selectedPackageTitle)
                        ? _selectedPackageTitle
                        : 'All Packages',
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: Color(0xFF0F172A), size: 20),
                    isDense: true,
                    isExpanded: true,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    items: packageTitlesList.map((pkgTitle) {
                      return DropdownMenuItem<String>(
                        value: pkgTitle,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.calendar_month_outlined,
                                color: Color(0xFF475569), size: 16),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                pkgTitle,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedPackageTitle = val);
                      }
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            // Filter Icon Button Square
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFCBD5E1), width: 1.2),
              ),
              child: const Icon(Icons.filter_alt_outlined,
                  color: Color(0xFF0F172A), size: 20),
            ),
          ],
        ),

        const SizedBox(height: 10),

        // Search Bar TextField
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search by Name or Booking ID...',
            hintStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 13),
            prefixIcon: const Icon(Icons.search, color: Color(0xFF475569), size: 20),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
          ),
        ),
      ],
    );
  }

  // Simplified Booking Card Component
  Widget _buildBookingCard(Map<String, dynamic> booking) {
    final bookingCode = booking['booking_code']?.toString() ?? 'UGB-1001';
    final pilgrimName = booking['pilgrim_name']?.toString() ?? 'Ahsan Ali';
    final mobile = booking['mobile']?.toString() ?? '+91 98765 43210';
    final pkgTitle = booking['package_title']?.toString() ?? 'Economy – 12 Days';
    final city = booking['departure_city']?.toString() ?? 'Mumbai';
    final departureDate = booking['departure_date']?.toString() ?? '29 Nov 2026';
    final overallStatus = booking['booking_status']?.toString() ?? 'Confirmed';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Booking ID Tag + Name & Mobile + Call & WhatsApp buttons
          Row(
            children: [
              // Booking ID Pill Tag
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF86EFAC)),
                ),
                child: Text(
                  bookingCode,
                  style: const TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Customer Name & Mobile Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pilgrimName,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const HugeIcon(
                          icon: HugeIcons.strokeRoundedWhatsapp,
                          color: Color(0xFF25D366),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          mobile,
                          style: const TextStyle(
                            color: Color(0xFF334155),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Green Phone Call Button
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Calling $pilgrimName ($mobile)...')),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B), // Dark Green
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF064E3B).withValues(alpha: 0.30),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.phone, color: Colors.white, size: 18),
                  ),
                ),
              ),

              const SizedBox(width: 6),

              // WhatsApp Chat Button
              InkWell(
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Opening WhatsApp chat with $pilgrimName ($mobile)...')),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF25D366), // WhatsApp Green
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF25D366).withValues(alpha: 0.30),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: HugeIcon(
                      icon: HugeIcons.strokeRoundedWhatsapp,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Line 2: Package Name : <package Name>
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Package Name : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: pkgTitle,
                  style: const TextStyle(
                    color: Color(0xFF15803D), // Islamic Green Accent
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Line 3: City : <user city>
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'City : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: city,
                  style: const TextStyle(
                    color: Color(0xFF0369A1), // Soft Blue Accent
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Line 4: Travel Date : <departure date>
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Travel Date : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: departureDate,
                  style: const TextStyle(
                    color: Color(0xFF475569),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Line 5: Booking Status : Confirmed
          RichText(
            text: TextSpan(
              children: [
                const TextSpan(
                  text: 'Booking Status : ',
                  style: TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextSpan(
                  text: overallStatus,
                  style: const TextStyle(
                    color: Color(0xFF15803D), // Green Confirmed Accent
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
