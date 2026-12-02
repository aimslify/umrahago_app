import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

/// Helper function to show State-Wise Package Views Bottom Sheet
void showAgentStateViewsModal(
  BuildContext context, {
  required List<dynamic> stateViewsList,
  required int totalPackageViews,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalContext) {
      return Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedEye,
                      color: Color(0xFFEA580C),
                      size: 22.0,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'State-Wise Package Views',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF064E3B),
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Color(0xFF6B7280), size: 20),
                  onPressed: () => Navigator.pop(modalContext),
                ),
              ],
            ),
            const SizedBox(height: 14),
            stateViewsList.isEmpty
                ? const Center(
                    child: Text('No state views data available yet.',
                        style: TextStyle(color: Color(0xFF64756A))),
                  )
                : Column(
                    children: stateViewsList.map((st) {
                      final stateName = st['state_name'] ?? 'State';
                      final views =
                          int.tryParse(st['views_count'].toString()) ?? 0;
                      final pct = totalPackageViews > 0
                          ? (views / totalPackageViews * 100)
                              .toStringAsFixed(1)
                          : '0.0';

                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF3E0),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFD8A8)),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.map_rounded,
                                    color: Color(0xFFEA580C), size: 18),
                                const SizedBox(width: 10),
                                Text(
                                  stateName,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF173B2B),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  '$views Views',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFEA580C),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                        color: const Color(0xFFFFD8A8)),
                                  ),
                                  child: Text(
                                    '$pct%',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFB45309),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ),
      );
    },
  );
}
