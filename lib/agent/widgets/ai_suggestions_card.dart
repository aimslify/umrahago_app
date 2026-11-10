import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';

class AiSuggestionsCard extends StatefulWidget {
  const AiSuggestionsCard({super.key});

  @override
  State<AiSuggestionsCard> createState() => _AiSuggestionsCardState();
}

class _AiSuggestionsCardState extends State<AiSuggestionsCard> {
  bool _isRefreshing = false;

  // 3 Top AI Growth Strategy Suggestions
  final List<Map<String, dynamic>> _aiStrategies = const [
    {
      'tag': '⚡ LEAD CONVERSION',
      'tagColor': Color(0xFFD97706),
      'tagBg': Color(0xFFFEF3C7),
      'title': 'Automate Fast WhatsApp Follow-Ups for 16 Pending Leads',
      'insight':
          'Research shows leads contacted within 15 minutes have a 3.8x higher conversion rate. You currently have 16 open enquiries pending response.',
      'actionLabel': 'Send WhatsApp Quotes',
      'icon': Icons.flash_on_rounded,
    },
    {
      'tag': '🌙 SEASONAL GROWTH',
      'tagColor': Color(0xFF065F46),
      'tagBg': Color(0xFFDCFCE7),
      'title': 'Launch "Ramadan Early Bird" 15-Day Package',
      'insight':
          'Search demand for Ramadan Makkah stays within 150m of Kaaba has spiked by +42% this month. Creating an Early Bird bundle will lock in bookings 60 days early.',
      'actionLabel': 'Create Package',
      'icon': Icons.star_rounded,
    },
    {
      'tag': '👥 GROUP INCENTIVES',
      'tagColor': Color(0xFF2563EB),
      'tagBg': Color(0xFFDBEAFE),
      'title': 'Offer Free Taif Ziyarat for Family Bookings (4+ Pilgrims)',
      'insight':
          'Family group bookings drive 68% of overall agent revenue. Offering a complimentary Taif day-trip increases group booking speed by 27%.',
      'actionLabel': 'Apply Incentive',
      'icon': Icons.groups_rounded,
    },
  ];

  void _refreshAiInsights() {
    setState(() => _isRefreshing = true);
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) {
        setState(() => _isRefreshing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: AppColors.primary,
            content:
                Text('✨ AI Strategies Updated Based on Latest Booking Trends!'),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF8F6), // Unique Acoustic Soft Teal Tint
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF99F6E4), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0D9488).withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with AI Badge & Refresh Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D9488), Color(0xFF0F766E)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Image.asset(
                      'assets/images/bot.png',
                      width: 22,
                      height: 22,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(
                        Icons.auto_awesome_rounded,
                        color: AppColors.royalGold,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'AI Growth Strategies',
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 1),
                      Text(
                        '3 Top Recommendations',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 10.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              IconButton(
                icon: _isRefreshing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(Icons.refresh_rounded,
                        color: AppColors.primary, size: 20),
                onPressed: _refreshAiInsights,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 3 Strategy Cards
          ..._aiStrategies.map((s) => _buildStrategyItem(context, s)),
        ],
      ),
    );
  }

  Widget _buildStrategyItem(BuildContext context, Map<String, dynamic> item) {
    return AnimatedTouchCard(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('Executing Strategy: ${item['title']}'),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF99F6E4).withOpacity(0.6)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: item['tagBg'] as Color,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item['tag'] as String,
                    style: TextStyle(
                      color: item['tagColor'] as Color,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                Icon(
                  item['icon'] as IconData,
                  color: item['tagColor'] as Color,
                  size: 18,
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              item['title'] as String,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 4),

            Text(
              item['insight'] as String,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11.5,
                height: 1.35,
              ),
            ),

            const SizedBox(height: 10),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item['actionLabel'] as String,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    color: Colors.white,
                    size: 13,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
