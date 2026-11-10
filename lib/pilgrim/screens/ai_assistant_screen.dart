import 'package:flutter/material.dart';
import '../../agent/widgets/ai_suggestions_card.dart';
import '../../theme/app_theme.dart';
import '../../widgets/package_ai_bot_sheet.dart';
import '../../widgets/umrah_app_bar.dart';
import 'package_detail_screen.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  final List<Map<String, dynamic>> _aiSamplePackages = const [
    {
      'title': 'Economy Umrah Package',
      'category': 'Economy',
      'badgeText': 'ECONOMY',
      'badgeBgColor': AppColors.secondary,
      'location': 'Makkah • Madinah',
      'departureCity': 'Mumbai',
      'departureState': 'Maharashtra',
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
      'title': 'Standard Umrah Package',
      'category': 'Standard',
      'badgeText': 'STANDARD',
      'badgeBgColor': Color(0xFFE86A17),
      'location': 'Makkah • Madinah',
      'departureCity': 'Hyderabad',
      'departureState': 'Telangana',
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
      'title': 'Premium Umrah Package',
      'category': 'Premium',
      'badgeText': 'PREMIUM',
      'badgeBgColor': AppColors.primary,
      'location': 'Makkah • Madinah',
      'departureCity': 'Bengaluru',
      'departureState': 'Karnataka',
      'availableSeatsCount': '12',
      'makkahNights': '5 Nights\nMakkah',
      'madinahNights': '5 Nights\nMadinah',
      'transport': 'Private\nTransport',
      'meals': 'Meals\nIncluded',
      'price': '₹1,19,999',
      'imageUrl':
          'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?q=80&w=600',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAiChatSheet() {
    PackageAiBotSheet.show(
      context,
      packagesList: _aiSamplePackages,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Top Standard App Bar
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
          ),

          // Main Body Content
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
                    // AI Assistant Banner Card Header with bot.png logo
                    _buildAiBannerHeader(),

                    const SizedBox(height: 16),

                    // AI Growth Strategies Card
                    const AiSuggestionsCard(),

                    const SizedBox(height: 20),

                    // Quick AI Package Finder Banner
                    _buildAiChatInteractiveCard(),

                    const SizedBox(height: 20),

                    // Featured AI Recommendations Section
                    const Text(
                      '🤖 Top AI Recommended Packages',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    ..._aiSamplePackages.map(
                      (item) => _buildAiPackageCard(context, item),
                    ),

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

  Widget _buildAiBannerHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF064E3B), Color(0xFF047857)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.royalGold.withOpacity(0.6), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.20),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          // bot.png logo with fallback icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.18),
              shape: BoxShape.circle,
            ),
            child: Image.asset(
              'assets/images/bot.png',
              width: 32,
              height: 32,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.royalGold,
                size: 30,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'UmrahGo AI Assistant',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Smart Growth Strategies, Package Comparisons & AI Recommendations',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiChatInteractiveCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.softGreen),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Image.asset(
            'assets/images/bot.png',
            width: 36,
            height: 36,
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.primary,
              size: 32,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Ask Umrah AI Bot Anything',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Budget guidance, package filters & flight queries',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _openAiChatSheet,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Chat AI',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiPackageCard(BuildContext context, Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 70,
              height: 70,
              child: Image.network(
                (item['imageUrl'] ?? '').toString(),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.primary,
                  child: const Icon(Icons.mosque, color: Colors.white, size: 28),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (item['title'] ?? '').toString(),
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  '${item['departureCity']} • ${item['price']}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${item['makkahNights'].toString().replaceAll('\n', ' ')} | ${item['madinahNights'].toString().replaceAll('\n', ' ')}',
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => PackageDetailScreen(packageItem: item),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.royalGold,
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'View',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
