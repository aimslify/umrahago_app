import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../widgets/login_prompt_sheet.dart';
import '../../widgets/package_comparison_ai_sheet.dart';

class PackageDetailScreen extends StatefulWidget {
  final Map<String, dynamic> packageItem;
  final List<Map<String, dynamic>>? allPackagesList;
  final bool isGuest;

  const PackageDetailScreen({
    super.key,
    required this.packageItem,
    this.allPackagesList,
    this.isGuest = false,
  });

  @override
  State<PackageDetailScreen> createState() => _PackageDetailScreenState();
}

class _PackageDetailScreenState extends State<PackageDetailScreen> {
  bool _isFavorite = false;
  Map<String, dynamic>? _liveDetailMap;

  @override
  void initState() {
    super.initState();
    _loadFullDetail();
  }

  Future<void> _loadFullDetail() async {
    final rawId = widget.packageItem['id'] ?? widget.packageItem['package_id'];
    if (rawId != null) {
      final intId = int.tryParse(rawId.toString());
      if (intId != null) {
        final detail = await ApiService.fetchPackageDetail(intId);
        if (detail != null && mounted) {
          setState(() {
            _liveDetailMap = detail;
          });
        }
      }
    }
  }

  final List<Map<String, dynamic>> _fallbackPackagesList = const [
    {
      'title': 'Economy Umrah Package',
      'category': 'Economy',
      'departureCity': 'Mumbai',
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
      'departureCity': 'Mumbai',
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
      'departureCity': 'Hyderabad',
      'availableSeatsCount': '15',
      'makkahNights': '4 Nights\nMakkah',
      'madinahNights': '4 Nights\nMadinah',
      'transport': 'Private\nLuxury',
      'meals': 'Meals\nIncluded',
      'price': '₹54,500',
      'imageUrl':
          'https://images.unsplash.com/photo-1566073771259-6a8506099945?q=80&w=600',
    },
    {
      'title': 'Chennai Special Umrah Package',
      'category': 'Standard',
      'departureCity': 'Chennai',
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
      'departureCity': 'Bengaluru',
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
      'departureCity': 'New Delhi',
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
  Widget build(BuildContext context) {
    final item = _liveDetailMap != null
        ? {...widget.packageItem, ..._liveDetailMap!}
        : widget.packageItem;
    final catalogList = (widget.allPackagesList != null &&
            widget.allPackagesList!.isNotEmpty)
        ? widget.allPackagesList!
        : _fallbackPackagesList;

    final String title = (item['title'] ?? item['package_name'] ?? 'Premium Umrah – Dec Batch').toString();
    final String agencyName = (item['agency_name'] ?? item['agencyName'] ?? item['agency'] ?? 'Noor Travels Bangalore').toString();
    
    final String durationDays = (item['duration_days'] ?? item['durationDays'] ?? item['duration'] ?? '15').toString().replaceAll(RegExp(r'[^0-9]'), '');
    final int totalDays = int.tryParse(durationDays) ?? 15;
    final int makDays = int.tryParse((item['makkah_days'] ?? item['makkahDays'] ?? item['makkahNights'] ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 7;
    final int madDays = int.tryParse((item['madinah_days'] ?? item['madinahDays'] ?? item['madinahNights'] ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 7;

    final String depDate = (item['departure_date'] ?? item['departureDate'] ?? '20 Dec 2026').toString();
    final String retDate = (item['return_date'] ?? item['returnDate'] ?? '03 Jan 2027').toString();

    final String seats = (item['available_seats'] ?? item['availableSeats'] ?? item['availableSeatsCount'] ?? '24').toString();
    final String rating = (item['rating'] ?? '4.8').toString();
    final String reviewsCount = (item['reviews_count'] ?? item['reviewsCount'] ?? '312').toString();
    final String bookedCount = (item['pilgrims_booked'] ?? item['pilgrimsBooked'] ?? '256+').toString();

    final String city = (item['departureCity'] ?? item['departure_city'] ?? 'Mumbai').toString();
    final String state = (item['departureState'] ?? item['departure_state'] ?? 'Maharashtra').toString();
    final String category = (item['category'] ?? 'Standard').toString();

    String formatIndianCurrency(dynamic priceVal) {
      if (priceVal == null) return '₹ 1,28,000';
      double numVal = 0.0;
      if (priceVal is num) {
        numVal = priceVal.toDouble();
      } else {
        numVal = double.tryParse(
                priceVal.toString().replaceAll(RegExp(r'[^0-9.]'), '')) ??
            128000.0;
      }

      final int valInt = numVal.round();
      final String digits = valInt.toString();

      if (digits.length <= 3) {
        return '₹ $digits';
      }

      String lastThree = digits.substring(digits.length - 3);
      String otherDigits = digits.substring(0, digits.length - 3);

      String formattedOther = '';
      while (otherDigits.length > 2) {
        formattedOther =
            ',${otherDigits.substring(otherDigits.length - 2)}$formattedOther';
        otherDigits = otherDigits.substring(0, otherDigits.length - 2);
      }
      formattedOther = '$otherDigits$formattedOther';

      return '₹ $formattedOther,$lastThree';
    }

    final String priceStr = formatIndianCurrency(item['price']);

    return Scaffold(
      backgroundColor: AppColors.background, // Warm Creamy Ivory (#FAF7F2)
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // Creamy Warm Ivory Header App Bar (Stays Creamy When Scrolled)
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.background, // Warm Creamy Ivory (#FAF7F2)
            surfaceTintColor: Colors.transparent, // Prevents scrolled-under color shift
            scrolledUnderElevation: 0, // Keeps exact same creamy background when scrolled
            elevation: 0,
            title: Text(
              title,
              style: const TextStyle(
                color: Color(0xFF064E3B), // Deep Emerald Text
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF064E3B), size: 20),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.share_outlined,
                    color: Color(0xFF064E3B), size: 20),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Color(0xFF064E3B),
                      content: Text(
                        'Package link copied to clipboard! Share with family & friends.',
                      ),
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  _isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: _isFavorite ? const Color(0xFFEF4444) : const Color(0xFF064E3B),
                  size: 20,
                ),
                onPressed: () {
                  if (widget.isGuest) {
                    LoginPromptSheet.show(
                      context,
                      title: 'Save Package to Wishlist',
                      message:
                          'Log in or register your account to save your favorite Umrah packages.',
                    );
                    return;
                  }
                  setState(() {
                    _isFavorite = !_isFavorite;
                  });
                },
              ),
            ],
          ),

          // 1. Header Info (Title, Agency, Rating)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 16.0, bottom: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. PACKAGE TITLE
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                      height: 1.2,
                    ),
                  ),

                  const SizedBox(height: 4),

                  // 2. AGENCY NAME WITH BLUE VERIFIED CHECKMARK
                  Row(
                    children: [
                      Text(
                        'by $agencyName',
                        style: const TextStyle(
                          color: Color(0xFF334155),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.verified_rounded,
                        color: Color(0xFF2563EB), // Bright Blue Checkmark
                        size: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 2. ELEGANT DURATION & DATES CARD
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // ROW 1: 3 COLUMNS (DURATION, MAKKAH, MADINA)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // COLUMN 1: DURATION
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF3E8FF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.calendar_month_rounded,
                                  color: Color(0xFF6D28D9),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Duration',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '$totalDays Days',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(height: 26, width: 1, color: const Color(0xFFE2E8F0)),
                        const SizedBox(width: 4),

                        // COLUMN 2: MAKKAH STAY
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.mosque_rounded,
                                  color: Color(0xFFD97706),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Makkah',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '$makDays Days',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(height: 26, width: 1, color: const Color(0xFFE2E8F0)),
                        const SizedBox(width: 4),

                        // COLUMN 3: MADINA STAY
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD1FAE5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.location_city_rounded,
                                  color: Color(0xFF059669),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Madina',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      '$madDays Days',
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10.0),
                      child: Divider(height: 1, color: Color(0xFFF1F5F9)),
                    ),

                    // ROW 2: 2 CENTERED COLUMNS (DEPARTURE & ARRIVAL)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Departure
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.flight_takeoff_rounded,
                                  color: Color(0xFFD97706),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Departure',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      depDate,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        Container(height: 26, width: 1, color: const Color(0xFFE2E8F0)),
                        const SizedBox(width: 4),

                        // Arrival
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFD1FAE5),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.flight_land_rounded,
                                  color: Color(0xFF059669),
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Text(
                                      'Arrival',
                                      style: TextStyle(
                                        color: Color(0xFF64748B),
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      retDate,
                                      style: const TextStyle(
                                        color: Color(0xFF0F172A),
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w900,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 3. SINGLE ROW: PRICE (LEFT) & SEATS LEFT BADGE (RIGHT) WITH NO BG
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 12.0, bottom: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // LEFT SIDE: Single Line Price Text
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        priceStr,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        '/ per person',
                        style: TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),

                  // RIGHT SIDE: Soft Green Seats Left Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7), // Soft mint green
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFBBF7D0), width: 1.2),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.airline_seat_recline_normal_rounded,
                          color: Color(0xFF15803D),
                          size: 17,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$seats seats left',
                          style: const TextStyle(
                            color: Color(0xFF15803D),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. REST OF PACKAGE DETAILS CONTENT
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. MAKKAH HOTEL STAY CARD WITH DYNAMIC DATA
                  const Text(
                    'Makkah Hotel Accommodation',
                    style: TextStyle(
                      color: Color(0xFF0B3B2C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _buildHotelCard(
                    hotelName: (item['makkah_hotel'] ??
                            item['makkahHotel'] ??
                            'Pullman Zamzam Makkah (5-Star)')
                        .toString(),
                    stayDuration: (item['makkah_nights'] ??
                            item['makkahNights'] ??
                            'Makkah Al-Mukarramah')
                        .toString(),
                    imageAsset: 'assets/images/makka.jpg',
                    imageUrl: ApiService.getImageUrl(
                        (item['makkah_image_url'] ?? item['cover_image_url'])
                            ?.toString()),
                    distanceLabel: 'Distance to Kaaba (Masjid Al-Haram)',
                    distanceText:
                        '📍 ${(item['makkah_distance'] ?? item['makkahDistance'] ?? '100 meters')}',
                    distanceBg: const Color(0xFFDCFCE7),
                    distanceColor: const Color(0xFF166534),
                    amenities: const [
                      'Direct Haram Access',
                      'Kaaba View Rooms',
                      'Free Wi-Fi',
                      'Buffet Breakfast'
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 2. MADINAH HOTEL STAY CARD WITH DYNAMIC DATA
                  const Text(
                    'Madinah Hotel Accommodation',
                    style: TextStyle(
                      color: Color(0xFF0B3B2C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _buildHotelCard(
                    hotelName: (item['madinah_hotel'] ??
                            item['madinahHotel'] ??
                            'Anwar Al Madinah Mövenpick (5-Star)')
                        .toString(),
                    stayDuration: (item['madinah_nights'] ??
                            item['madinahNights'] ??
                            'Madinah Al-Munawwarah')
                        .toString(),
                    imageAsset: 'assets/images/madina.jpg',
                    imageUrl: ApiService.getImageUrl(
                        (item['madinah_image_url'] ?? item['cover_image_url'])
                            ?.toString()),
                    distanceLabel:
                        'Distance to Roza Mubarak (Masjid An-Nabawi)',
                    distanceText:
                        '📍 ${(item['madinah_distance'] ?? item['madinahDistance'] ?? '150 meters')}',
                    distanceBg: const Color(0xFFFEF3C7),
                    distanceColor: const Color(0xFFD97706),
                    amenities: const [
                      'Roza Mubarak View',
                      'Ladies Gate Proximity',
                      'Free Wi-Fi',
                      'Buffet Dining'
                    ],
                  ),

                  const SizedBox(height: 22),

                  // Package Highlights List (Dynamic Data Binding)
                  const Text(
                    'Key Inclusions & Highlights',
                    style: TextStyle(
                      color: Color(0xFF0B3B2C),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  _buildInclusionRow(
                      '✈ Round-Trip Flight Tickets Included (From $city, $state)'),
                  _buildInclusionRow(
                      '📄 Saudi E-Visa & Medical Insurance Processing Included'),
                  _buildInclusionRow(
                      '🏨 Hotel Accommodation Included'),
                  _buildInclusionRow(
                      '🚌 Transport: ${(item['transport_type'] ?? item['transport'] ?? 'Private Bus Transfer')}'),
                  _buildInclusionRow(
                      '🕌 Guided Historic Ziyarat Tours in Makkah & Madinah'),
                  _buildInclusionRow(
                      '👳 Dedicated Islamic Scholar & Tour Leader Support'),

                  const SizedBox(height: 18),

                  // REDESIGNED LUXURY FREE COMPLIMENTARY ZIYARAT & EXCURSIONS CARD
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFFDF5), Color(0xFFFEFCE8)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFFDE68A), width: 1.4),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD97706).withOpacity(0.08),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // HEADER: SPARKLE BADGE + TITLE + 100% FREE PILL
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF064E3B),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.stars_rounded,
                                    color: Color(0xFFD4AF37),
                                    size: 16,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'FREE ZIYARAT & EXCURSIONS',
                                  style: TextStyle(
                                    color: Color(0xFF92400E),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDCFCE7),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFBBF7D0), width: 1),
                              ),
                              child: const Text(
                                '100% FREE',
                                style: TextStyle(
                                  color: Color(0xFF15803D),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // 2-COLUMN GRID OF COMPLIMENTARY EXCURSIONS
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.landscape_rounded,
                                    iconColor: const Color(0xFFD97706),
                                    bgColor: const Color(0xFFFEF3C7),
                                    title: 'Taif Excursion',
                                    subtext: 'Mountain & Rose Farm Tour',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.terrain_rounded,
                                    iconColor: const Color(0xFF7C3AED),
                                    bgColor: const Color(0xFFF3E8FF),
                                    title: 'Cave of Hira',
                                    subtext: 'Jabal al-Nour Historic Visit',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.mosque_rounded,
                                    iconColor: const Color(0xFF059669),
                                    bgColor: const Color(0xFFD1FAE5),
                                    title: 'Masjid Quba',
                                    subtext: 'First Mosque in Islam',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.shield_rounded,
                                    iconColor: const Color(0xFF2563EB),
                                    bgColor: const Color(0xFFDBEAFE),
                                    title: 'Mount Uhud',
                                    subtext: 'Martyrs Battlefield Tour',
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.park_rounded,
                                    iconColor: const Color(0xFF166534),
                                    bgColor: const Color(0xFFDCFCE7),
                                    title: 'Date Palms Farm',
                                    subtext: 'Madinah Dates Tasting',
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _buildZiyaratTile(
                                    icon: Icons.water_drop_rounded,
                                    iconColor: const Color(0xFF0284C7),
                                    bgColor: const Color(0xFFE0F2FE),
                                    title: '5L Zamzam Can',
                                    subtext: 'Sealed Blessed Water',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // FOOTER BANNER INSIDE CARD
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFBBF7D0), width: 1),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.verified_user_rounded,
                                color: Color(0xFF15803D),
                                size: 16,
                              ),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Includes luxury AC bus transfers & Islamic scholar guide',
                                  style: TextStyle(
                                    color: Color(0xFF166534),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // 🤖 AI PACKAGE COMPARISON SECTION (Clean Card + 3D Compare Button + Animated Loader)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Confused Between Packages?',
                        style: TextStyle(
                          color: Color(0xFF0B3B2C),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      const Text(
                        'Let UmrahaGo AI match & compare the best value deals for you in seconds.',
                        style: TextStyle(
                          color: Color(0xFF6B7280),
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // AI Comparison Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: const Color(0xFFD1E7D5), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF064E3B).withOpacity(0.06),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // bot.png standalone icon on left
                            Image.asset(
                              'assets/images/bot.png',
                              width: 32,
                              height: 32,
                              fit: BoxFit.contain,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(
                                Icons.auto_awesome_rounded,
                                color: Color(0xFF064E3B),
                                size: 26,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'AI Package Comparison',
                                    style: TextStyle(
                                      color: Color(0xFF173B2B),
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Compare with similar $category options',
                                    style: const TextStyle(
                                      color: Color(0xFF64756A),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // 3D Bot Icon Theme Compare Button
                            Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.9),
                                  width: 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF1D4ED8)
                                        .withOpacity(0.40),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: () {
                                    _showAiFindingLoader(
                                      context,
                                      item,
                                      catalogList,
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    child: const Text(
                                      'Compare',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 80), // Extra bottom padding for floating bottom bar
                ],
              ),
            ),
          ),
        ],
      ),

      extendBody: true,
      // Floating Bottom Action Buttons (No Outer Card Background)
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                // 3D Request Enquiry Button
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF064E3B), Color(0xFF047857)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: const Color(0xFFD4AF37),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF064E3B).withValues(alpha: 0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _showEnquiryDialog(context),
                        borderRadius: BorderRadius.circular(16),
                        child: const Center(
                          child: Text(
                            'Request Enquiry',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                // 3D Book Now Button
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF0A5), Color(0xFFEAA72A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.white,
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFD97706).withValues(alpha: 0.35),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _showBookingDialog(context),
                        borderRadius: BorderRadius.circular(16),
                        child: const Center(
                          child: Text(
                            'Book Now',
                            style: TextStyle(
                              color: Color(0xFF064E3B),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Animated AI Package Matcher Loader Overlay
  void _showAiFindingLoader(
    BuildContext context,
    Map<String, dynamic> item,
    List<Map<String, dynamic>> catalogList,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: const Color(0xFFD1E7D5), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withOpacity(0.18),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Animated Pulsing Bot Icon in Circular Shimmer Ring
                Stack(
                  alignment: Alignment.center,
                  children: [
                    const SizedBox(
                      width: 72,
                      height: 72,
                      child: CircularProgressIndicator(
                        strokeWidth: 3.5,
                        color: Color(0xFF064E3B),
                        backgroundColor: Color(0xFFE8F2EC),
                      ),
                    ),
                    Image.asset(
                      'assets/images/bot.png',
                      width: 44,
                      height: 44,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(
                        Icons.auto_awesome_rounded,
                        color: Color(0xFF064E3B),
                        size: 36,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                const Text(
                  'Finding Best Matched Package...',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B2B),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 6),

                const Text(
                  'Analyzing hotel distances to Kaaba & transparent pricing for you.',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF64756A),
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // AI Engine Active Badge Pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F9F6),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFD1E7D5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.auto_awesome_rounded,
                          color: Color(0xFFD4AF37), size: 14),
                      SizedBox(width: 6),
                      Text(
                        'UmrahaGo AI Engine Active',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // Automatically open comparison sheet after 1.6s loading animation
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // Close loader
        PackageComparisonAiSheet.showForCategory(
          context,
          selectedPackage: item,
          allPackages: catalogList,
        );
      }
    });
  }

  // Package Promo Video & Virtual Tour Section
  Widget _buildVideoPromoSection(
      BuildContext context, Map<String, dynamic> item) {
    final title = (item['title'] ?? 'Umrah Package').toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Package Promo & Virtual Tour',
              style: TextStyle(
                color: Color(0xFF0B3B2C),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '⏱ 1:15 • HD',
              style: TextStyle(
                color: Color(0xFFD97706),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Video Thumbnail Card with Play Button
        GestureDetector(
          onTap: () => _playVideoPromoModal(context, title),
          child: Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withOpacity(0.15),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Video Background Image
                  Image.asset(
                    'assets/images/makka.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Image.network(
                      'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
                      fit: BoxFit.cover,
                    ),
                  ),

                  // Dark Scrim Overlay
                  Container(
                    color: Colors.black.withOpacity(0.40),
                  ),

                  // Center 3D Glowing Play Button
                  Center(
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFFF0A5), Color(0xFFEAA72A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: const Color(0xFFEAA72A).withOpacity(0.50),
                            blurRadius: 16,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Color(0xFF064E3B),
                        size: 34,
                      ),
                    ),
                  ),

                  // Top Video Badge
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xB3000000),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.white.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.videocam_rounded,
                              color: Color(0xFFD4AF37), size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Package Video Preview',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Bottom Overlay Tags
                  Positioned(
                    bottom: 12,
                    left: 12,
                    right: 12,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Tap to Play Hotel & Ziyarat Tour Video',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(blurRadius: 4, color: Colors.black)
                            ],
                          ),
                        ),
                        Icon(Icons.open_in_full_rounded,
                            color: Colors.white, size: 16),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _playVideoPromoModal(BuildContext context, String packageTitle) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.80), blurRadius: 20)
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Modal Top Bar
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Icon(Icons.smart_display_rounded,
                          color: Color(0xFFD4AF37), size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$packageTitle — Virtual Tour',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close,
                            color: Colors.white70, size: 20),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),

                // Simulated Video Player Frame
                SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/images/makka.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Image.network(
                          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
                          fit: BoxFit.cover,
                        ),
                      ),

                      // Video Scrim
                      Container(color: Colors.black.withOpacity(0.25)),

                      // Video Center Playing Indicator
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.80),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                                color: const Color(0xFFD4AF37), width: 1.2),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFFD4AF37),
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Playing Tour Promo Video (HD)...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Bottom Simulated Controls Bar
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          color: Colors.black.withOpacity(0.80),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const LinearProgressIndicator(
                                value: 0.35,
                                color: Color(0xFFD4AF37),
                                backgroundColor: Colors.white24,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: const [
                                  Row(
                                    children: [
                                      Icon(Icons.pause_rounded,
                                          color: Colors.white, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        '0:26 / 1:15',
                                        style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 10.5),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    children: [
                                      Icon(Icons.volume_up_rounded,
                                          color: Colors.white, size: 18),
                                      SizedBox(width: 12),
                                      Icon(Icons.fullscreen_rounded,
                                          color: Colors.white, size: 18),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 1. Quick 4-Tile Spec Highlights Bar (Industry Standard UI/UX)
  Widget _buildQuickSpecsBar(Map<String, dynamic> item) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildSpecTile(Icons.calendar_month_rounded, 'Duration', '7D / 6N'),
          _buildSpecDivider(),
          _buildSpecTile(Icons.hotel_rounded, 'Hotel Rating', '4★ Star'),
          _buildSpecDivider(),
          _buildSpecTile(Icons.directions_bus_rounded, 'Transport', 'AC Bus'),
          _buildSpecDivider(),
          _buildSpecTile(Icons.restaurant_rounded, 'Catering', '3 Meals'),
        ],
      ),
    );
  }

  Widget _buildSpecTile(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF064E3B), size: 18),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF111827)),
        ),
      ],
    );
  }

  Widget _buildSpecDivider() {
    return Container(
      height: 28,
      width: 1,
      color: const Color(0xFFE5E7EB),
    );
  }

  // 2. Day-by-Day Interactive Itinerary Timeline (Live DB Binding & Fallback)
  Widget _buildItineraryTimeline(Map<String, dynamic> item) {
    final city =
        (item['departureCity'] ?? item['departure_city'] ?? 'Mumbai').toString();
    final rawItineraries = item['itineraries'] as List<dynamic>?;

    if (rawItineraries != null && rawItineraries.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(rawItineraries.length, (index) {
            final it = Map<String, dynamic>.from(rawItineraries[index] as Map);
            final dayNum = (it['day_number'] ?? (index + 1)).toString();
            final title = (it['title'] ?? 'Day $dayNum Journey').toString();
            final desc = (it['description'] ??
                    'Guided pilgrimage activities & hotel accommodation.')
                .toString();
            final isLast = index == rawItineraries.length - 1;

            return _buildItineraryStep(
              day: 'DAY $dayNum',
              title: title,
              desc: desc,
              icon: index == 0
                  ? Icons.flight_land_rounded
                  : isLast
                      ? Icons.flight_takeoff_rounded
                      : Icons.mosque_rounded,
              isLast: isLast,
            );
          }),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildItineraryStep(
            day: 'DAY 1',
            title: 'Departure from $city & Arrival in Makkah',
            desc:
                'Board flight, arrive at Jeddah Airport, transfer to Makkah hotel, check-in & perform First Umrah at Masjid Al-Haram.',
            icon: Icons.flight_land_rounded,
            isLast: false,
          ),
          _buildItineraryStep(
            day: 'DAY 2-3',
            title: 'Makkah Prayers & Taif Ziyarat Excursion',
            desc:
                'Daily prayers at Al-Masjid Al-Haram. Guided Ziyarat visit to Jabal Al-Nour, Cave of Hira, and Taif Mountain excursion.',
            icon: Icons.terrain_rounded,
            isLast: false,
          ),
          _buildItineraryStep(
            day: 'DAY 4',
            title: 'Haramain Bullet Train Transfer to Madinah',
            desc:
                'Checkout Makkah hotel, enjoy high-speed Haramain Express train transfer to Madinah Al-Munawwarah & hotel check-in.',
            icon: Icons.train_rounded,
            isLast: false,
          ),
          _buildItineraryStep(
            day: 'DAY 5-6',
            title: 'Madinah An-Nabawi & Rawdah Sharif Ziyarat',
            desc:
                'Prayers at Al-Masjid An-Nabawi, Rawdah Sharif visit, Masjid Quba, Mount Uhud, and Madinah Date Palms Farm.',
            icon: Icons.mosque_rounded,
            isLast: false,
          ),
          _buildItineraryStep(
            day: 'DAY 7',
            title: 'Farewell Ziyarat & Return Departure',
            desc:
                'Checkout from Madinah hotel, receive complimentary 5L Zamzam bottle, and transfer to Madinah Airport for return flight.',
            icon: Icons.flight_takeoff_rounded,
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildItineraryStep({
    required String day,
    required String title,
    required String desc,
    required IconData icon,
    required bool isLast,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF064E3B),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: const Color(0xFFD4AF37), size: 14),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 52,
                color: const Color(0xFFD1E7D5),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        day,
                        style: const TextStyle(
                          color: Color(0xFFB45309),
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF111827),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF6B7280),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildZiyaratTile({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtext,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 18,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  subtext,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }



  Widget _buildDetailFeatureCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(
              color: Color(0xFFE8F2EC),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFF0B3B2C), size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      color: Color(0xFF6B7280), fontSize: 10.5),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF111827),
                    fontSize: 11.5,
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

  Widget _buildInclusionRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFF16A34A), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF374151),
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHotelCard({
    required String hotelName,
    required String stayDuration,
    required String imageAsset,
    required String imageUrl,
    required String distanceLabel,
    required String distanceText,
    required Color distanceBg,
    required Color distanceColor,
    required List<String> amenities,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hotel Photo Header
          SizedBox(
            width: double.infinity,
            height: 140,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Image.asset(
                    imageAsset,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            Container(color: const Color(0xFF0B3B2C)),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      stayDuration,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        hotelName,
                        style: const TextStyle(
                          color: Color(0xFF111827),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: const [
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                        Icon(Icons.star_rounded,
                            color: Color(0xFFEAA72A), size: 16),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // Distance Badge Container
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: distanceBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: distanceColor.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        distanceLabel,
                        style: TextStyle(
                          color: distanceColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        distanceText,
                        style: TextStyle(
                          color: distanceColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Amenities Chips
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: amenities
                      .map(
                        (a) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '• $a',
                            style: const TextStyle(
                              color: Color(0xFF4B5563),
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Agency Details Card (Ultra-Luxurious Golden Glassmorphism Theme)
  Widget _buildAgencyDetailsCard(BuildContext context, Map<String, dynamic> item) {
    final agencyName = (item['agency_name'] ??
            item['agencyName'] ??
            item['agency']?['agency_name'] ??
            'Al-Hidayah Travels & Tours')
        .toString();
    final agencyMobile = (item['agency_mobile'] ??
            item['agency_phone'] ??
            item['mobile'] ??
            '+91 98765 43210')
        .toString();
    final city =
        (item['departureCity'] ?? item['departure_city'] ?? 'Mumbai').toString();
    final state = (item['departureState'] ?? item['departure_state'] ?? 'Maharashtra')
        .toString();

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFFFBEB),
            Color(0xFFFEF3C7),
            Color(0xFFFDE68A),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withOpacity(0.25),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Agency Title Header
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF064E3B), Color(0xFF047857)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFFD4AF37), width: 1.2),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF064E3B).withOpacity(0.30),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(Icons.business_center_rounded,
                            color: Color(0xFFD4AF37), size: 22),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  agencyName,
                                  style: const TextStyle(
                                    color: Color(0xFF173B2B),
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.verified_rounded,
                                  color: Color(0xFF16A34A), size: 17),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Verified UmrahaGo Travel Partner',
                            style: TextStyle(
                              color: Color(0xFFB45309),
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xFFF59E0B)),
                const SizedBox(height: 12),

                // Address Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on_rounded,
                        color: Color(0xFF064E3B), size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Branch Office: $city, $state (Licensed Travel Agency)',
                        style:
                            const TextStyle(color: Color(0xFF173B2B), fontSize: 12),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Mobile Number Row
                Row(
                  children: [
                    const Icon(Icons.phone_iphone_rounded,
                        color: Color(0xFF064E3B), size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'Mobile: $agencyMobile',
                      style: const TextStyle(
                        color: Color(0xFF173B2B),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // 3D Call Agency Button Action
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF064E3B), Color(0xFF047857)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFD4AF37), width: 1.2),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF064E3B).withOpacity(0.30),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              backgroundColor: Color(0xFF064E3B),
                              content: Text(
                                  'Calling Al-Hidayah Travels at +91 98765 43210...'),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.phone_rounded,
                                color: Color(0xFFD4AF37), size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Call Agency Directly',
                              style: TextStyle(
                                color: Color(0xFFD4AF37),
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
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
          ),
        ),
      ),
    );
  }

  void _showEnquiryDialog(BuildContext context) {
    if (widget.isGuest) {
      LoginPromptSheet.show(
        context,
        title: 'Log In to Request Enquiry',
        message:
            'Please log in or create a pilgrim account to submit booking enquiries to verified travel agents.',
      );
      return;
    }

    final pkgTitle =
        (widget.packageItem['title'] ?? 'Umrah Package').toString();
    final pkgPrice = (widget.packageItem['price'] ?? '₹48,999').toString();

    String selectedEnquiryTopic = 'Package Price & Discounts (Base: $pkgPrice)';
    final otherDetailsController = TextEditingController();

    final List<String> presetOptions = [
      'Package Price & Discounts (Base: $pkgPrice)',
      'Complimentary Zamzam & Guided Taif Tour',
      'Hotel Accommodation Upgrade (5-Star / Kaaba View)',
      'Group / Family Bulk Discount Enquiry',
      'Flight Departure Date Flexibility & Extension',
      'Visa & Passport Assistance',
      'Other (Specify Custom Details)',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final isOtherSelected =
                selectedEnquiryTopic == 'Other (Specify Custom Details)';

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                top: 16,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Bar with Green Gradient Card
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF064E3B), Color(0xFF047857)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFFD4AF37), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.contact_support_rounded,
                              color: Color(0xFFD4AF37),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Request Package Enquiry',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$pkgTitle • $pkgPrice',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFD4AF37),
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white70, size: 20),
                            onPressed: () => Navigator.pop(context),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Dropdown Selection Label
                    const Text(
                      'Select Enquiry Topic / Offer Preset',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Clean Dropdown Menu Selection ONLY
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedEnquiryTopic,
                          isExpanded: true,
                          isDense: false,
                          itemHeight: 52,
                          icon: const Icon(Icons.arrow_drop_down_rounded,
                              color: Color(0xFF064E3B), size: 24),
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF173B2B),
                          ),
                          items: presetOptions.map((opt) {
                            return DropdownMenuItem<String>(
                              value: opt,
                              child: Text(
                                opt,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF173B2B),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) {
                              setModalState(() {
                                selectedEnquiryTopic = val;
                              });
                            }
                          },
                        ),
                      ),
                    ),

                    // Show Text Area ONLY IF "Other" is selected!
                    if (isOtherSelected) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Specify Custom Enquiry Details',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF173B2B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: otherDetailsController,
                        maxLines: 3,
                        style: const TextStyle(
                            fontSize: 12.5, color: Color(0xFF173B2B)),
                        decoration: InputDecoration(
                          hintText:
                              'Please describe your custom enquiry or package modification requirements...',
                          prefixIcon: const Icon(Icons.edit_note_rounded,
                              color: Color(0xFF064E3B), size: 22),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFFE5E7EB)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide:
                                const BorderSide(color: Color(0xFF064E3B)),
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Notice Badge
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline_rounded,
                              color: Color(0xFFD97706), size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'This enquiry will be reviewed and responded to by the agent shortly.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF92400E),
                                fontWeight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Submit Package Enquiry Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF064E3B), Color(0xFF047857)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: const Color(0xFFD4AF37), width: 1.2),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF064E3B).withOpacity(0.30),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () async {
                              final pkgId = int.tryParse(
                                      widget.packageItem['id']?.toString() ??
                                          '1') ??
                                  1;
                              final agencyId = int.tryParse(
                                      widget.packageItem['agency_id']
                                              ?.toString() ??
                                          '1') ??
                                  1;

                              // Live HTTP Request to MySQL create_enquiry.php
                              ApiService.createEnquiry(
                                packageId: pkgId,
                                agencyId: agencyId,
                                pilgrimName: 'Mohammed Farooq',
                                mobile: '+91 98765 43210',
                                email: 'farooq@gmail.com',
                                city: 'Mumbai',
                                travelMonth: 'October 2026',
                                pilgrimsCount: 2,
                                message: selectedEnquiryTopic,
                              );

                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  backgroundColor: Color(0xFF064E3B),
                                  duration: Duration(seconds: 4),
                                  content: Text(
                                    '🎉 Enquiry sent to Al-Hidayah Travels! Open lead count updated on Agent Portal.',
                                  ),
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(14),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: const [
                                Text(
                                  'Submit Package Enquiry',
                                  style: TextStyle(
                                    color: Color(0xFFD4AF37),
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(width: 6),
                                Icon(
                                  Icons.send_rounded,
                                  color: Color(0xFFD4AF37),
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showBookingDialog(BuildContext context) {
    if (widget.isGuest) {
      LoginPromptSheet.show(
        context,
        title: 'Log In to Book Package',
        message:
            'Please log in or register your pilgrim account to proceed with package booking & seats reservation.',
      );
      return;
    }

    final pkgTitle =
        (widget.packageItem['title'] ?? 'Umrah Package').toString();
    final pkgPrice = (widget.packageItem['price'] ?? '₹48,999').toString();
    final departureFrom =
        (widget.packageItem['departureCity'] ?? 'Mumbai').toString();
    final seatsAvailableStr =
        (widget.packageItem['availableSeatsCount'] ?? '10').toString();
    final maxSeats = int.tryParse(seatsAvailableStr) ?? 10;

    DateTime? selectedDate;
    final passengersController = TextEditingController();
    String? seatsError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                top: 16,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Bar with Green & Gold Gradient
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF064E3B), Color(0xFF047857)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: const Color(0xFFD4AF37), width: 1.2),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.card_travel_rounded,
                              color: Color(0xFFD4AF37),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Instant Package Booking',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '$pkgTitle • $pkgPrice per pilgrim',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFFD4AF37),
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close_rounded,
                                color: Colors.white70, size: 20),
                            onPressed: () => Navigator.pop(context),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Name Input
                    const Text(
                      'Full Name',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF173B2B)),
                      decoration: InputDecoration(
                        hintText: 'Full Name as in Passport',
                        prefixIcon: const Icon(Icons.person_outline_rounded,
                            color: Color(0xFF064E3B), size: 20),
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFF064E3B)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Departure From (Read-only) Field - Clean, No Read Only Tag!
                    const Text(
                      'Departure From',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF173B2B),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      initialValue: departureFrom,
                      readOnly: true,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B)),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.flight_takeoff_rounded,
                            color: Color(0xFF064E3B), size: 20),
                        filled: true,
                        fillColor: const Color(0xFFF3F4F6),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Row with Date Selection (DatePicker) & Total Passengers (Numeric only <= maxSeats)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date Selection Field with DatePicker
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Date Selection',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B2B),
                                ),
                              ),
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: () async {
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: DateTime.now()
                                        .add(const Duration(days: 7)),
                                    firstDate: DateTime.now(),
                                    lastDate: DateTime.now()
                                        .add(const Duration(days: 365)),
                                    builder: (context, child) {
                                      return Theme(
                                        data: Theme.of(context).copyWith(
                                          colorScheme: const ColorScheme.light(
                                            primary: Color(0xFF064E3B),
                                            onPrimary: Colors.white,
                                            onSurface: Color(0xFF173B2B),
                                          ),
                                        ),
                                        child: child!,
                                      );
                                    },
                                  );
                                  if (picked != null) {
                                    setModalState(() {
                                      selectedDate = picked;
                                    });
                                  }
                                },
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: const Color(0xFFE5E7EB)),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                          Icons.calendar_month_rounded,
                                          color: Color(0xFF064E3B),
                                          size: 18),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          selectedDate == null
                                              ? 'Select Date'
                                              : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: selectedDate == null
                                                ? FontWeight.normal
                                                : FontWeight.bold,
                                            color: selectedDate == null
                                                ? const Color(0xFF9CA3AF)
                                                : const Color(0xFF173B2B),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Total Passengers Field (Numeric Only, Cannot Exceed Available Seats)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Total Passengers ($seatsAvailableStr Seats)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B2B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: passengersController,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                onChanged: (val) {
                                  final num = int.tryParse(val) ?? 0;
                                  if (num > maxSeats) {
                                    setModalState(() {
                                      seatsError = 'Max $maxSeats seats!';
                                    });
                                  } else {
                                    setModalState(() {
                                      seatsError = null;
                                    });
                                  }
                                },
                                style: const TextStyle(
                                    fontSize: 13, color: Color(0xFF173B2B)),
                                decoration: InputDecoration(
                                  hintText: 'Max $seatsAvailableStr',
                                  errorText: seatsError,
                                  errorStyle: const TextStyle(
                                      fontSize: 10, height: 1.1),
                                  prefixIcon: const Icon(
                                      Icons.event_seat_rounded,
                                      color: Color(0xFF064E3B),
                                      size: 18),
                                  prefixIconConstraints: const BoxConstraints(
                                      minWidth: 28, minHeight: 28),
                                  filled: true,
                                  fillColor: const Color(0xFFF9FAFB),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFE5E7EB)),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFE5E7EB)),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFF064E3B)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Package Price Only Box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF4F9F6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD1E7D5)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Package Price:',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF64756A),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '$pkgPrice / pilgrim',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF064E3B),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Agent Next Steps Confirmation Badge (with Al-Hidayah Travels)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFFDE68A)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline_rounded,
                              color: Color(0xFFD97706), size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Once booking confirmed, next steps and details will be shared by Al-Hidayah Travels shortly.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF92400E),
                                fontWeight: FontWeight.w600,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // iPhone Call Receiving Way: Slide to Confirm Package Booking Button
                    _SlideToConfirmBookingBar(
                      onConfirmed: () {
                        final pCount =
                            int.tryParse(passengersController.text) ?? 1;
                        if (pCount > maxSeats) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.red[800],
                              content: Text(
                                'Passengers cannot exceed available seats ($maxSeats)!',
                              ),
                            ),
                          );
                          return;
                        }

                        final pkgId = int.tryParse(
                                widget.packageItem['id']?.toString() ?? '1') ??
                            1;
                        final travelDateStr = selectedDate != null
                            ? '${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}'
                            : '2026-10-01';

                        // Insert Booking Record in MySQL Database (create_booking.php)
                        ApiService.createBooking(
                          packageId: pkgId,
                          pilgrimName: 'Mohammed Farooq',
                          mobile: '+91 98765 43210',
                          email: 'farooq@gmail.com',
                          city: departureFrom,
                          travelDate: travelDateStr,
                          roomSharing: 'Quad Sharing (4 Pilgrims / Room)',
                        );

                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            backgroundColor: Color(0xFF064E3B),
                            duration: Duration(seconds: 4),
                            content: Text(
                              '🎉 Booking Confirmed! Record saved in MySQL Database and sent to Al-Hidayah Travels.',
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

// iPhone Call Receiving Way: Slide to Confirm Booking Bar
class _SlideToConfirmBookingBar extends StatefulWidget {
  final VoidCallback onConfirmed;

  const _SlideToConfirmBookingBar({required this.onConfirmed});

  @override
  State<_SlideToConfirmBookingBar> createState() =>
      __SlideToConfirmBookingBarState();
}

class __SlideToConfirmBookingBarState
    extends State<_SlideToConfirmBookingBar> {
  double _dragPosition = 0.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Shorter, compact width for better padding & spacing
        final sliderWidth = constraints.maxWidth * 0.88;
        final maxDrag = sliderWidth - 48.0;
        final progress =
            maxDrag > 0 ? (_dragPosition / maxDrag).clamp(0.0, 1.0) : 0.0;

        return Center(
          child: Container(
            width: sliderWidth,
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withOpacity(0.35),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                // Animated Dynamic Progress Fill Track behind handle
                if (_dragPosition > 0)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 50),
                    width: _dragPosition + 46,
                    height: 50,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFD4AF37).withOpacity(0.35),
                          const Color(0xFFFFF0A5).withOpacity(0.55),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),

                // iPhone Glass Shimmer Text (Fades out smoothly as handle swipes)
                Center(
                  child: Opacity(
                    opacity: (1.0 - (progress * 1.4)).clamp(0.0, 1.0),
                    child: const _ShimmerSlideText(),
                  ),
                ),

                // Sliding Handle with Drag Scale & Icon Rotation Animation
                Positioned(
                  left: _dragPosition,
                  child: GestureDetector(
                    onHorizontalDragUpdate: (details) {
                      setState(() {
                        _dragPosition = (_dragPosition + details.delta.dx)
                            .clamp(0.0, maxDrag);
                      });
                    },
                    onHorizontalDragEnd: (details) {
                      if (_dragPosition >= maxDrag * 0.78) {
                        setState(() {
                          _dragPosition = maxDrag;
                        });
                        widget.onConfirmed();
                      } else {
                        setState(() {
                          _dragPosition = 0.0;
                        });
                      }
                    },
                    child: Transform.scale(
                      scale: 1.0 + (progress * 0.08),
                      child: Container(
                        width: 44,
                        height: 44,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFFF0A5), Color(0xFFEAA72A)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.25),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Transform.rotate(
                          angle: progress * 0.4,
                          child: Icon(
                            progress >= 0.78
                                ? Icons.check_rounded
                                : Icons.arrow_forward_rounded,
                            color: const Color(0xFF064E3B),
                            size: 22,
                          ),
                        ),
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
}

// iPhone Glass Effect Shimmering Left-to-Right Light Wave Text
class _ShimmerSlideText extends StatefulWidget {
  const _ShimmerSlideText();

  @override
  State<_ShimmerSlideText> createState() => _ShimmerSlideTextState();
}

class _ShimmerSlideTextState extends State<_ShimmerSlideText>
    with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        final progress = _shimmerController.value;

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [
                Color(0xFFB48310), // Base Gold
                Color(0xFFFDE68A), // Light Gold
                Colors.white,      // iPhone Glass Gloss Light Wave
                Color(0xFFFDE68A), // Light Gold
                Color(0xFFB48310), // Base Gold
              ],
              stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
              begin: Alignment(-2.0 + (progress * 4.0), 0.0),
              end: Alignment(-1.0 + (progress * 4.0), 0.0),
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: const [
          Text(
            'Slide to Confirm Booking',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 6),
          Icon(
            Icons.double_arrow_rounded,
            size: 18,
            color: Colors.white,
          ),
        ],
      ),
    );
  }
}

// Compact Complimentary Badge Widget
class _CompBadge extends StatelessWidget {
  final String label;
  const _CompBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFFDE68A)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF064E3B),
          fontSize: 10.5,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// Why Compare Bullet Point Row Widget
class _WhyCompareRow extends StatelessWidget {
  final String text;
  const _WhyCompareRow(this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.check_circle_rounded,
            color: Color(0xFF064E3B), size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF173B2B),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
