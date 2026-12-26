import 'package:flutter/material.dart';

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
      },
      {
        'title': 'Standard Umrah – 15 Days',
        'computed_bookings': 8,
      },
      {
        'title': 'Premium Umrah – 20 Days',
        'computed_bookings': 7,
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

        // Stacked Rank Cards with Rank-Based Gradients
        Column(
          children: [
            for (int i = 0; i < displayList.length; i++) ...[
              _TopPackageCardItem(item: displayList[i], rank: i + 1),
              if (i < displayList.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      ],
    );
  }
}

class _TopPackageCardItem extends StatelessWidget {
  final Map<String, dynamic> item;
  final int rank;

  const _TopPackageCardItem({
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

    // Rank-based Gradients, Borders, Shadows & Text Colors
    LinearGradient cardGradient;
    Border cardBorder;
    Color bookingsTextColor;
    List<BoxShadow> cardShadow;
    Color badgeBg;

    if (rank == 1) {
      // 1st Rank: Gold Winner
      cardGradient = const LinearGradient(
        colors: [Color(0xFFFFFDF5), Color(0xFFFEF9C3), Color(0xFFFEF08A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
      cardBorder = Border.all(color: const Color(0xFFEAB308), width: 1.5);
      bookingsTextColor = const Color(0xFF854D0E);
      cardShadow = [
        BoxShadow(
          color: const Color(0xFFEAB308).withValues(alpha: 0.22),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];
      badgeBg = const Color(0xFFFEF3C7);
    } else if (rank == 2) {
      // 2nd Rank: Silver Runner-Up
      cardGradient = const LinearGradient(
        colors: [Color(0xFFF8FAFC), Color(0xFFF1F5F9), Color(0xFFE2E8F0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
      cardBorder = Border.all(color: const Color(0xFF94A3B8), width: 1.5);
      bookingsTextColor = const Color(0xFF334155);
      cardShadow = [
        BoxShadow(
          color: const Color(0xFF64748B).withValues(alpha: 0.16),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];
      badgeBg = const Color(0xFFF1F5F9);
    } else if (rank == 3) {
      // 3rd Rank: Bronze 3rd Place
      cardGradient = const LinearGradient(
        colors: [Color(0xFFFFFAF5), Color(0xFFFFEDD5), Color(0xFFFED7AA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
      cardBorder = Border.all(color: const Color(0xFFF97316), width: 1.5);
      bookingsTextColor = const Color(0xFF9A3412);
      cardShadow = [
        BoxShadow(
          color: const Color(0xFFEA580C).withValues(alpha: 0.18),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ];
      badgeBg = const Color(0xFFFFEDD5);
    } else {
      // 4th Rank & Beyond: Emerald Green
      cardGradient = const LinearGradient(
        colors: [Color(0xFFF0FDF4), Color(0xFFDCFCE7), Color(0xFFBBF7D0)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
      cardBorder = Border.all(color: const Color(0xFF4ADE80), width: 1.2);
      bookingsTextColor = const Color(0xFF166534);
      cardShadow = [
        BoxShadow(
          color: const Color(0xFF16A34A).withValues(alpha: 0.14),
          blurRadius: 8,
          offset: const Offset(0, 3),
        ),
      ];
      badgeBg = const Color(0xFFDCFCE7);
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: cardGradient,
        borderRadius: BorderRadius.circular(16),
        border: cardBorder,
        boxShadow: cardShadow,
      ),
      child: Row(
        children: [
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
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$bookingsCount Bookings',
                  style: TextStyle(
                    color: bookingsTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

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
    } else if (rank == 3) {
      medalRingColor = const Color(0xFFC2410C); // Bronze
      ribbonColor = const Color(0xFF9A3412);
    } else {
      medalRingColor = const Color(0xFF16A34A); // Emerald
      ribbonColor = const Color(0xFF15803D);
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Circular Medal Body
        Container(
          width: 30,
          height: 30,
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
                fontSize: 13.5,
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
