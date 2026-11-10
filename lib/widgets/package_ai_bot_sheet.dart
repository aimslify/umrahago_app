import 'package:flutter/material.dart';
import '../pilgrim/screens/package_detail_screen.dart';
import '../theme/app_theme.dart';
import 'package_comparison_ai_sheet.dart';

class ChatMessage {
  final String sender; // 'ai' or 'user'
  final String text;
  final List<Map<String, dynamic>>? recommendedPackages;
  final String? filterQuery;
  final DateTime timestamp;

  ChatMessage({
    required this.sender,
    required this.text,
    this.recommendedPackages,
    this.filterQuery,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();
}

class PackageAiBotSheet extends StatefulWidget {
  final List<Map<String, dynamic>> packagesList;
  final Function(String query, int categoryIndex)? onApplyFilter;

  const PackageAiBotSheet({
    super.key,
    required this.packagesList,
    this.onApplyFilter,
  });

  static void show(
    BuildContext context, {
    required List<Map<String, dynamic>> packagesList,
    Function(String query, int categoryIndex)? onApplyFilter,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => PackageAiBotSheet(
        packagesList: packagesList,
        onApplyFilter: onApplyFilter,
      ),
    );
  }

  @override
  State<PackageAiBotSheet> createState() => _PackageAiBotSheetState();
}

class _PackageAiBotSheetState extends State<PackageAiBotSheet> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isTyping = false;

  final List<Map<String, dynamic>> _quickPrompts = [
    {
      'label': '💰 Under ₹60,000',
      'query': 'under 60000',
    },
    {
      'label': '✈ Departs Mumbai',
      'query': 'mumbai',
    },
    {
      'label': '👨‍👩‍👧‍👦 Family Friendly',
      'query': 'family',
    },
    {
      'label': '🕌 5 Nights Makkah',
      'query': '5 nights makkah',
    },
    {
      'label': '⚖ Compare Packages',
      'query': 'compare',
    },
    {
      'label': '🍱 Meals & Taif Ziyarat',
      'query': 'ziyarat meals',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialGreeting();
  }

  void _loadInitialGreeting() {
    _messages.add(
      ChatMessage(
        sender: 'ai',
        text:
            'Assalamu Alaikum! 🕋 I am your UmrahGo AI Package Assistant.\n\nTell me your budget, preferred departure city, or number of pilgrims, and I will recommend the perfect package for your sacred journey!',
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleUserQuery(String userText, {String? customQuery}) {
    final queryText = userText.trim();
    if (queryText.isEmpty) return;

    _messageController.clear();
    setState(() {
      _messages.add(ChatMessage(sender: 'user', text: queryText));
      _isTyping = true;
    });
    _scrollToBottom();

    // Process AI response with slight realistic delay
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;

      final searchTerm = (customQuery ?? queryText).toLowerCase();
      String responseText = '';
      List<Map<String, dynamic>> matches = [];
      String? filterToApply;

      if (searchTerm.contains('under 60') ||
          searchTerm.contains('cheap') ||
          searchTerm.contains('budget') ||
          searchTerm.contains('60000') ||
          searchTerm.contains('economy')) {
        matches = widget.packagesList.where((p) {
          final priceStr = (p['price'] ?? '')
              .toString()
              .replaceAll('₹', '')
              .replaceAll(',', '');
          final priceVal = int.tryParse(priceStr) ?? 999999;
          return priceVal <= 60000;
        }).toList();

        responseText = matches.isNotEmpty
            ? '✨ Found ${matches.length} affordable package(s) under ₹60,000 with complete meals and hotel stays:'
            : 'I checked our live catalog! Here are our best value economy options:';
        filterToApply = 'under 60k';
      } else if (searchTerm.contains('mumbai')) {
        matches = widget.packagesList
            .where((p) =>
                (p['departureCity'] ?? '').toString().toLowerCase() == 'mumbai')
            .toList();
        responseText =
            '📍 Here are the packages departing directly from **Mumbai**:';
        filterToApply = 'mumbai';
      } else if (searchTerm.contains('family') || searchTerm.contains('group')) {
        matches = widget.packagesList.where((p) {
          final seats =
              int.tryParse((p['availableSeatsCount'] ?? '0').toString()) ?? 0;
          return seats >= 12;
        }).toList();
        responseText =
            '👨‍👩‍👧‍👦 For family & group bookings, these packages have 12+ seats available with spacious transport:';
      } else if (searchTerm.contains('5 nights') ||
          searchTerm.contains('makkah')) {
        matches = widget.packagesList
            .where((p) =>
                (p['makkahNights'] ?? '').toString().contains('5 Nights'))
            .toList();
        responseText =
            '🕌 Here are top packages offering **5 Full Nights in Makkah** close to Masjid Al-Haram:';
      } else if (searchTerm.contains('compare')) {
        matches = widget.packagesList.take(3).toList();
        responseText =
            '⚖ **AI Package Comparison Matrix Ready!**\n\n'
            '• **Economy**: ₹48,999 (3 Nights Makkah + 3 Madinah, Shared Bus)\n'
            '• **Standard (AI Recommended Winner 🏆)**: ₹54,500 (4 Nights Makkah + 4 Madinah, Private Transport)\n'
            '• **Premium**: ₹1,19,999 (5 Nights Makkah + 5 Madinah, Luxury 5-Star Stay)\n\n'
            'Tap below to open the interactive Side-by-Side Comparison Sheet:';
        filterToApply = 'compare_action';
      } else if (searchTerm.contains('ziyarat') ||
          searchTerm.contains('meal') ||
          searchTerm.contains('include')) {
        matches = widget.packagesList.take(2).toList();
        responseText =
            '🍱 **Yes! All packages include:**\n'
            '• 3 Daily Buffet Meals & Unlimited Zamzam Water\n'
            '• Guided Ziyarat Tours in Makkah (Cave Hira, Jabal Al-Nour) & Madinah (Masjid Quba, Uhud)\n'
            '• Free Complimentary Taif Day Excursion!';
      } else {
        // Generic smart keyword search
        matches = widget.packagesList.where((p) {
          final title = (p['title'] ?? '').toString().toLowerCase();
          final city = (p['departureCity'] ?? '').toString().toLowerCase();
          final category = (p['category'] ?? '').toString().toLowerCase();
          return title.contains(searchTerm) ||
              city.contains(searchTerm) ||
              category.contains(searchTerm);
        }).toList();

        if (matches.isNotEmpty) {
          responseText =
              '🔍 Here are the packages matching "$queryText":';
        } else {
          matches = widget.packagesList.take(2).toList();
          responseText =
              'I searched for "$queryText". Here are our top featured Umrah packages for you to explore:';
        }
      }

      setState(() {
        _isTyping = false;
        _messages.add(
          ChatMessage(
            sender: 'ai',
            text: responseText,
            recommendedPackages: matches.isNotEmpty ? matches : null,
            filterQuery: filterToApply,
          ),
        );
      });
      _scrollToBottom();
    });
  }

  void _resetChat() {
    setState(() {
      _messages.clear();
      _loadInitialGreeting();
    });
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final height = mediaQuery.size.height * 0.85;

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

          // Messages List
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length + (_isTyping ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isTyping) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[index]);
              },
            ),
          ),

          // Quick Prompt Chips
          _buildQuickPrompts(),

          // Input Bar
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
          // AI Avatar Icon
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.secondary],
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
              width: 22,
              height: 22,
              errorBuilder: (context, error, stackTrace) => const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.royalGold,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Title & Online Status
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Text(
                      'UmrahGo AI Assistant',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(
                      Icons.verified_rounded,
                      color: AppColors.emerald,
                      size: 15,
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Text(
                      'Package Finder & Advisor • Online',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Reset Chat Button
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppColors.textSecondary, size: 20),
            tooltip: 'Clear Chat',
            onPressed: _resetChat,
          ),

          // Close Button
          IconButton(
            icon: const Icon(Icons.close_rounded, color: AppColors.textSecondary, size: 22),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.sender == 'user';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.royalGold,
                size: 14,
              ),
            ),
            const SizedBox(width: 8),
          ],

          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(16),
                      topRight: const Radius.circular(16),
                      bottomLeft: Radius.circular(isUser ? 16 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 16),
                    ),
                    border: Border.all(
                      color: isUser ? AppColors.primary : AppColors.borderLight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : AppColors.textPrimary,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),

                // Interactive AI Comparison Trigger Button
                if (!isUser && msg.filterQuery == 'compare_action') ...[
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      PackageComparisonAiSheet.show(
                        context,
                        packagesList: widget.packagesList,
                      );
                    },
                    icon: const Icon(Icons.balance_rounded, size: 16),
                    label: const Text(
                      'Open AI Comparison Matrix & Winner',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.royalGold,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],

                // Recommended Package Cards inside AI response
                if (!isUser && msg.recommendedPackages != null) ...[
                  const SizedBox(height: 10),
                  ...msg.recommendedPackages!.map(
                    (pkg) => _buildMiniPackageCard(pkg),
                  ),
                ],
              ],
            ),
          ),

          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildMiniPackageCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD1E7D5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          // Image
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 60,
              height: 60,
              child: Image.network(
                (item['imageUrl'] ?? '').toString(),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: AppColors.primary,
                  child: const Icon(Icons.mosque, color: Colors.white, size: 24),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),

          // Title & Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (item['title'] ?? '').toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${item['departureCity'] ?? 'Mumbai'} • ${item['price'] ?? ''}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.islamicMist,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Seats: ${item['availableSeatsCount'] ?? '10'}',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // View Details Action
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close bottom sheet
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => PackageDetailScreen(packageItem: item),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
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

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.royalGold,
              size: 14,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: const [
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  'AI Bot is finding packages...',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPrompts() {
    return Container(
      height: 42,
      color: AppColors.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: _quickPrompts.length,
        itemBuilder: (context, index) {
          final prompt = _quickPrompts[index];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ActionChip(
              label: Text(
                prompt['label'] as String,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              backgroundColor: const Color(0xFFEDF7F2),
              side: const BorderSide(color: Color(0xFFB8E2CB)),
              onPressed: () {
                _handleUserQuery(
                  prompt['label'] as String,
                  customQuery: prompt['query'] as String,
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 12,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.borderLight)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              onSubmitted: (val) => _handleUserQuery(val),
              style: const TextStyle(fontSize: 13, color: AppColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Ask AI about budget, city, seats...',
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
                filled: true,
                fillColor: AppColors.background,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.borderLight),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: AppColors.primary),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Send Button
          InkWell(
            onTap: () => _handleUserQuery(_messageController.text),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.send_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
