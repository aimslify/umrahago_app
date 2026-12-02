import 'package:flutter/material.dart';
import '../../services/api_service.dart';

/// Top Packages Leaderboard Section for Agent Dashboard
class TopPackagesByBookingsSection extends StatelessWidget {
  final List<Map<String, dynamic>> agentTopPackages;

  const TopPackagesByBookingsSection({
    super.key,
    required this.agentTopPackages,
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> displayList = agentTopPackages.isNotEmpty
        ? agentTopPackages
        : [
            {
              'title': 'Economy Umrah – 12 Days',
              'computed_bookings': 12,
              'cover_image_url': ApiService.getImageUrl('makkah_clock.jpg'),
            },
            {
              'title': 'Standard Umrah – 15 Days',
              'computed_bookings': 8,
              'cover_image_url': ApiService.getImageUrl('madinah_prophet_mosque.jpg'),
            },
            {
              'title': 'Premium Umrah – 20 Days',
              'computed_bookings': 7,
              'cover_image_url': ApiService.getImageUrl('makkah_hotel.jpg'),
            },
          ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Title: Top Packages (by Bookings)
        const Text(
          'Top Packages (by Bookings)',
          style: TextStyle(
            color: Color(0xFF0F172A),
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 10),

        // White Container with Package Rows
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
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
            children: [
              for (int i = 0; i < displayList.length; i++) ...[
                _TopPackageItemRow(item: displayList[i], rank: i + 1),
                if (i < displayList.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xFFF1F5F9),
                    indent: 14,
                    endIndent: 14,
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _TopPackageItemRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final int rank;

  const _TopPackageItemRow({
    required this.item,
    required this.rank,
  });

  @override
  Widget build(BuildContext context) {
    final title = item['title']?.toString() ?? 'Umrah Package';
    final durationDays = item['duration_days']?.toString();
    final fullTitle = (durationDays != null && !title.contains('Days'))
        ? '$title – $durationDays Days'
        : title;
    final bookingsCount =
        int.tryParse(item['computed_bookings']?.toString() ?? '0') ?? 0;
    final imageUrl = ApiService.getImageUrl(item['cover_image_url']?.toString());

    Color badgeBg;
    if (rank == 1) {
      badgeBg = const Color(0xFFFEF3C7);
    } else if (rank == 2) {
      badgeBg = const Color(0xFFF1F5F9);
    } else if (rank == 3) {
      badgeBg = const Color(0xFFFFEDD5);
    } else {
      badgeBg = const Color(0xFFF8FAFC);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          // Cover Thumbnail Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 58,
              height: 42,
              color: const Color(0xFFE2E8F0),
              child: Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Image.asset(
                  'assets/images/makkah_hotel.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child:
                        Icon(Icons.mosque, color: Color(0xFF064E3B), size: 22),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Title & Bookings Count Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  fullTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$bookingsCount Bookings',
                  style: const TextStyle(
                    color: Color(0xFF0F172A),
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Medal Ribbon Badge (1 Gold, 2 Silver, 3 Bronze)
          _MedalRibbonBadge(
            rank: rank,
            badgeBg: badgeBg,
          ),
        ],
      ),
    );
  }
}

class _MedalRibbonBadge extends StatelessWidget {
  final int rank;
  final Color badgeBg;

  const _MedalRibbonBadge({
    required this.rank,
    required this.badgeBg,
  });

  @override
  Widget build(BuildContext context) {
    Color medalRingColor;
    Color ribbonColor;

    if (rank == 1) {
      medalRingColor = const Color(0xFFD97706); // Gold
      ribbonColor = const Color(0xFFEA580C);
    } else if (rank == 2) {
      medalRingColor = const Color(0xFF64748B); // Silver
      ribbonColor = const Color(0xFF475569);
    } else {
      medalRingColor = const Color(0xFFC2410C); // Bronze
      ribbonColor = const Color(0xFF9A3412);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Circular Medal Body
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: badgeBg,
            shape: BoxShape.circle,
            border: Border.all(color: medalRingColor, width: 2),
            boxShadow: [
              BoxShadow(
                color: medalRingColor.withValues(alpha: 0.25),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '$rank',
              style: TextStyle(
                color: medalRingColor,
                fontSize: 13,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),

        // Bottom Ribbon Tail
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark, color: ribbonColor, size: 10),
          ],
        ),
      ],
    );
  }
}
