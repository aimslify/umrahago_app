import 'package:flutter/material.dart';
import '../services/api_service.dart';

/// Pixel-perfect Package Card matching user layout requirements:
/// - Heart Icon at Top Right Corner of Package Card
/// - Left Image Column: Single Vertical Photo (Hotel Al-Olayan Al-Khalil Makkah)
/// - Details Area:
///   - Top Row: Premium Gold Badge
///   - Title & Agency Name
///   - Departs In Badge
///   - Clean Details Column: 14 Days | Makkah 7D | Madina 7D, Makkah Hotel, Madinah Hotel
///   - Line 3: Madinah Hotel (Left) + Seats Left Badge (Right)
///   - Line 4: Price & per person (Right Aligned)
class ExactPackageCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteTap;
  final bool isFavorite;

  const ExactPackageCard({
    Key? key,
    required this.item,
    this.onTap,
    this.onFavoriteTap,
    this.isFavorite = false,
  }) : super(key: key);

  @override
  State<ExactPackageCard> createState() => _ExactPackageCardState();
}

class _ExactPackageCardState extends State<ExactPackageCard> {
  bool _isFav = false;

  @override
  void initState() {
    super.initState();
    _isFav = widget.isFavorite;
  }

  String _formatCurrency(dynamic priceVal) {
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

  String _calculateDaysRemaining(dynamic departureDateVal) {
    if (departureDateVal == null || departureDateVal.toString().isEmpty) {
      return 'Departs in 5 Days';
    }

    try {
      final DateTime depDate = DateTime.parse(departureDateVal.toString());
      final int diff = depDate.difference(DateTime.now()).inDays;
      if (diff > 0) {
        return 'Departs in $diff Days';
      } else if (diff == 0) {
        return 'Departs Today';
      } else {
        return 'Departs Soon';
      }
    } catch (_) {
      return 'Departs in 5 Days';
    }
  }

  String _cleanDistanceString(dynamic value, String defaultStr) {
    if (value == null || value.toString().trim().isEmpty) return defaultStr;
    String str = value.toString().trim();
    str = str.replaceAll(RegExp(r'📍|meters|meter'), 'm').trim();
    if (!str.toLowerCase().contains('m')) {
      str = '$str m';
    }
    return str;
  }

  @override
  Widget build(BuildContext context) {
    final map = widget.item;

    final String title =
        (map['title'] ?? map['package_name'] ?? 'Economy Umrah – Dec Batch')
            .toString();
    final String agencyName = (map['agency_name'] ??
            map['agencyName'] ??
            map['agency'] ??
            'Noor Travels Bangalore')
        .toString();
    final String durationDays = (map['duration_days'] ??
            map['durationDays'] ??
            map['duration'] ??
            '14')
        .toString()
        .replaceAll(RegExp(r'[^0-9]'), '');

    final int totalDays = int.tryParse(durationDays) ?? 14;
    final int rawMakDays = int.tryParse(
            (map['makkah_days'] ?? map['makkahDays'] ?? '').toString()) ??
        (totalDays / 2).ceil();
    final int rawMadDays = int.tryParse(
            (map['madinah_days'] ?? map['madinahDays'] ?? '').toString()) ??
        (totalDays - rawMakDays);
    final String staySplitText = '$totalDays Days | Makkah ${rawMakDays}D | Madina ${rawMadDays}D';

    final String makkahDistance = _cleanDistanceString(
        map['makkah_distance'] ?? map['makkahDistance'], '550 m');
    final String madinahDistance = _cleanDistanceString(
        map['madinah_distance'] ?? map['madinahDistance'], '400 m');

    final String formattedPrice = _formatCurrency(map['price']);
    final String seatsLeft = (map['available_seats'] ??
            map['availableSeats'] ??
            map['availableSeatsCount'] ??
            '12')
        .toString();
    final String departsText =
        _calculateDaysRemaining(map['departure_date'] ?? map['departureDate']);
    final String badgeText =
        (map['badge_text'] ?? map['badgeText'] ?? map['category'] ?? 'Premium')
            .toString();

    final String rawImageUrl = (map['cover_image_url'] ??
            map['coverImageUrl'] ??
            map['imageUrl'] ??
            map['imageAsset'])
        ?.toString() ??
        '';
    final String fullImageUrl = ApiService.getImageUrl(rawImageUrl);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFECEFF3), width: 1.1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(10),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // 1. LEFT COLUMN: Single Column Vertical Cover Photo
                      Align(
                        alignment: Alignment.topLeft,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 95,
                            height: 152, // Height: 152px
                            color: const Color(0xFFF1F5F9),
                            child: Image.network(
                              fullImageUrl.isNotEmpty
                                  ? fullImageUrl
                                  : 'https://cf.bstatic.com/xdata/images/hotel/max1024x768/221977792.jpg', // Hotel Al-Olayan Al-Khalil Makkah
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Image.asset(
                                  'assets/images/makka.jpg',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                      child: Icon(Icons.location_city_rounded,
                                          color: Color(0xFF064E3B), size: 36),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      // 2. RIGHT DETAILS COLUMN
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Row 1 (Above Package Name): Gold Premium Badge (Left)
                            Row(
                              children: [
                                // Gold Yellow Premium Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFDE047), // Bright Gold Yellow
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.star_rounded,
                                          size: 12, color: Color(0xFF0F172A)),
                                      const SizedBox(width: 2.5),
                                      Text(
                                        badgeText,
                                        style: const TextStyle(
                                          color: Color(0xFF0F172A),
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 5),

                            // Row 2: Title
                            Padding(
                              padding: const EdgeInsets.only(right: 28), // Reserve space for top right heart icon
                              child: Text(
                                title,
                                style: const TextStyle(
                                  color: Color(0xFF0F172A),
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            const SizedBox(height: 3),

                            // Row 3: Agency Name
                            Row(
                              children: [
                                const Icon(
                                  Icons.home_work_outlined,
                                  color: Color(0xFF6B21A8),
                                  size: 13,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    agencyName,
                                    style: const TextStyle(
                                      color: Color(0xFF475569),
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 5),

                            // Row 4: Departs In Badge
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFE4E6), // Soft Pink
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                '🚀 $departsText',
                                style: const TextStyle(
                                  color: Color(0xFF881337), // Dark Maroon
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),

                            const SizedBox(height: 6),

                            // BOTTOM SECTION: Clean Column for Stay Duration Split, Makkah & Madinah
                            Padding(
                              padding: EdgeInsets.zero,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Line 1: 14 Days | Makkah 7D | Madina 7D (Bigger text size)
                                  Row(
                                    children: [
                                      const Icon(
                                          Icons.calendar_month_outlined,
                                          color: Color(0xFF1E1B4B),
                                          size: 15),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          staySplitText,
                                          style: const TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontSize: 11.5, // Bigger text size
                                            fontWeight: FontWeight.w800,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 2),

                                  // Line 2: Makkah Hotel (Bigger text size)
                                  Row(
                                    children: [
                                      const Icon(Icons.mosque_rounded,
                                          color: Color(0xFF4C1D95),
                                          size: 15),
                                      const SizedBox(width: 5),
                                      const Text(
                                        'Makkah: ',
                                        style: TextStyle(
                                          color: Color(0xFF64748B),
                                          fontSize: 11, // Bigger text size
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          makkahDistance,
                                          style: const TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontSize: 11.5, // Bigger text size
                                            fontWeight: FontWeight.w800,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 2),

                                  // Line 3: Madinah Hotel (Left) + Seats Left Badge (Right)!
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            const Icon(Icons.mosque_outlined,
                                                color: Color(0xFF047857),
                                                size: 15),
                                            const SizedBox(width: 5),
                                            const Text(
                                              'Madinah: ',
                                              style: TextStyle(
                                                color: Color(0xFF64748B),
                                                fontSize: 11, // Bigger text size
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            Expanded(
                                              child: Text(
                                                madinahDistance,
                                                style: const TextStyle(
                                                  color: Color(0xFF047857),
                                                  fontSize: 11.5, // Bigger text size
                                                  fontWeight: FontWeight.w800,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                      const SizedBox(width: 6),

                                      // Seats Left Badge (On the right of Madinah line!)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFDCFCE7), // Soft Light Mint Green
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Seats Left: $seatsLeft',
                                          style: const TextStyle(
                                            color: Color(0xFF15803D), // Dark Green
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 2),

                                  // Line 4: Price Text Block (Right Aligned)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            alignment: Alignment.centerRight,
                                            child: Text(
                                              formattedPrice,
                                              style: const TextStyle(
                                                color: Color(0xFF0F172A),
                                                fontSize: 23.5, // Large Price Text
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: -0.5,
                                              ),
                                            ),
                                          ),
                                          const Text(
                                            'per person',
                                            style: TextStyle(
                                              color: Color(0xFF64748B),
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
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

              // WISHLIST HEART ICON AT TOP RIGHT CORNER OF PACKAGE CARD
              Positioned(
                top: 8,
                right: 8,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isFav = !_isFav;
                    });
                    if (widget.onFavoriteTap != null) {
                      widget.onFavoriteTap!();
                    }
                  },
                  borderRadius: BorderRadius.circular(20),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Icon(
                      _isFav
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: _isFav
                          ? const Color(0xFFE11D48)
                          : const Color(0xFF0F172A),
                      size: 20,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
