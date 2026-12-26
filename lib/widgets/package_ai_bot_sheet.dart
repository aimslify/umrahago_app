import 'package:flutter/material.dart';
import '../pilgrim/screens/package_detail_screen.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'agency_banner_card.dart';
import 'package_comparison_ai_sheet.dart';

typedef JsonMap = Map<String, dynamic>;

class ChatMessage {
  final String sender; // 'ai' or 'user'
  final String text;
  final List<JsonMap>? recommendedPackages;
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
  final List<JsonMap> packagesList;
  final Function(String query, int categoryIndex)? onApplyFilter;

  const PackageAiBotSheet({
    super.key,
    required this.packagesList,
    this.onApplyFilter,
  });

  static void show(
      BuildContext context, {
        required List<JsonMap> packagesList,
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
  final List<ChatMessage> _messages = <ChatMessage>[];

  List<JsonMap> _livePackages = <JsonMap>[];
  bool _isLoadingLive = true;
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _livePackages = _filterEligibleLive(widget.packagesList);
    _loadInitialGreeting();
    _fetchFreshLiveCatalog();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchFreshLiveCatalog() async {
    final rawLive = await ApiService.fetchPackages(forcePublicMarketplace: true);
    if (!mounted) return;

    final List<JsonMap> fetched = <JsonMap>[];
    for (final item in rawLive) {
      if (item is Map) {
        fetched.add(JsonMap.from(item));
      }
    }
    final eligible = _filterEligibleLive(fetched);

    setState(() {
      if (eligible.isNotEmpty || _livePackages.isEmpty) {
        _livePackages = eligible;
      }
      _isLoadingLive = false;
    });
  }

  List<JsonMap> _filterEligibleLive(List<JsonMap> list) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return list.where((p) {
      final status = (p['package_status'] ?? p['status'] ?? 'Published')
          .toString()
          .trim()
          .toLowerCase();
      if (status == 'draft' ||
          status == 'unpublished' ||
          status == 'expired' ||
          status == 'soldout') {
        return false;
      }

      if (p.containsKey('available_seats') ||
          p.containsKey('availableSeats') ||
          p.containsKey('availableSeatsCount')) {
        if (_parseSeats(p) <= 0) return false;
      }

      final rawDep =
      (p['dept_date'] ?? p['departure_date'] ?? p['departureDate'] ?? '')
          .toString()
          .trim();
      if (rawDep.isNotEmpty && rawDep.toLowerCase() != 'null') {
        final parsed = DateTime.tryParse(
            rawDep.length >= 10 ? rawDep.substring(0, 10) : rawDep);
        if (parsed != null) {
          final depDay = DateTime(parsed.year, parsed.month, parsed.day);
          if (depDay.isBefore(today)) return false;
        }
      }
      return true;
    }).toList();
  }

  String _resolveTitle(JsonMap p) =>
      (p['pkg_name'] ?? p['title'] ?? p['package_name'] ?? 'Umrah Package')
          .toString()
          .trim();

  String _resolveCategory(JsonMap p) =>
      (p['pkg_cat'] ?? p['category'] ?? '').toString().trim();

  String _resolveCity(JsonMap p) =>
      (p['dept_city'] ?? p['departure_city'] ?? p['departureCity'] ?? '')
          .toString()
          .trim();

  String _resolveAgencyName(JsonMap p) =>
      (p['agency_name'] ??
          p['agencyName'] ??
          (p['agency'] is Map ? p['agency']['agency_name'] : null) ??
          'Verified Partner')
          .toString()
          .trim();

  String _resolveAgencyCity(JsonMap p) =>
      (p['agency_city'] ??
          (p['agency'] is Map ? p['agency']['city'] : null) ??
          _resolveCity(p))
          .toString()
          .trim();

  String? _resolveAgencyLogo(JsonMap p) {
    final raw = p['agency_logo_url'] ??
        p['agency_logo'] ??
        p['logo_url'] ??
        p['logo'] ??
        (p['agency'] is Map
            ? (p['agency']['agency_logo_url'] ??
            p['agency']['agency_logo'] ??
            p['agency']['logo_url'] ??
            p['agency']['logo'])
            : null);
    final clean = (raw ?? '').toString().trim();
    if (clean.isEmpty || clean.startsWith('VERIFIED_PURGED')) return null;
    return clean;
  }

  double _parsePrice(JsonMap p) {
    final raw = p['package_price'] ?? p['price'];
    if (raw == null) return 0;
    if (raw is num) return raw.toDouble();
    return double.tryParse(raw.toString().replaceAll(RegExp(r'[^0-9.]'), '')) ??
        0;
  }

  int _parseDuration(JsonMap p) {
    final raw = p['trip_duration'] ?? p['duration_days'] ?? p['duration'];
    return int.tryParse(
        (raw ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
  }

  int _parseSeats(JsonMap p) {
    final raw =
        p['available_seats'] ?? p['availableSeats'] ?? p['availableSeatsCount'];
    return int.tryParse(
        (raw ?? '').toString().replaceAll(RegExp(r'[^0-9]'), '')) ??
        0;
  }

  int _parseMakkahNights(JsonMap p) {
    final raw = p['makkah_nights'] ?? p['makkahNights'] ?? '';
    return int.tryParse(raw.toString().replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  String _formatINR(double amount) {
    if (amount <= 0) return 'On Request';
    final digits = amount.round().toString();
    if (digits.length <= 3) return '₹$digits';
    final lastThree = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);
    String out = '';
    while (rest.length > 2) {
      out = ',${rest.substring(rest.length - 2)}$out';
      rest = rest.substring(0, rest.length - 2);
    }
    return '₹$rest$out,$lastThree';
  }

  List<Map<String, String>> _buildDynamicQuickPrompts() {
    final cities = _livePackages
        .map(_resolveCity)
        .where((c) => c.isNotEmpty)
        .toSet()
        .take(2)
        .toList();

    return <Map<String, String>>[
      {'label': '💰 Best Budget', 'query': 'budget'},
      for (final city in cities)
        {'label': '✈ Departs $city', 'query': city.toLowerCase()},
      {'label': '👨‍👩‍👧‍👦 Family / Group', 'query': 'family'},
      {'label': '⚖ Compare Live', 'query': 'compare'},
      {'label': '🍱 Meals & Inclusions', 'query': 'meals'},
    ];
  }

  void _loadInitialGreeting() {
    _messages.add(
      ChatMessage(
        sender: 'ai',
        text:
        'Assalamu Alaikum! 🕋 I am your UmrahaGo AI Package Assistant.\n\n'
            'Ask me about your budget, departure city, group size, or meals—I search only our live, bookable packages.',
      ),
    );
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

    Future.delayed(const Duration(milliseconds: 450), () {
      if (!mounted) return;

      final catalog = _livePackages;
      if (catalog.isEmpty) {
        setState(() {
          _isTyping = false;
          _messages.add(
            ChatMessage(
              sender: 'ai',
              text:
              'There are currently no live published packages with available seats. Please pull to refresh or check back shortly.',
            ),
          );
        });
        _scrollToBottom();
        return;
      }

      final searchTerm = (customQuery ?? queryText).toLowerCase();
      String responseText = '';
      List<JsonMap> matches = <JsonMap>[];
      String? filterToApply;

      final budgetMatch =
      RegExp(r'(\d+)\s*(k)?').firstMatch(searchTerm.replaceAll(',', ''));
      final isBudgetQuery = searchTerm.contains('under') ||
          searchTerm.contains('budget') ||
          searchTerm.contains('cheap') ||
          searchTerm.contains('affordable') ||
          searchTerm.contains('economy');

      if (isBudgetQuery) {
        final sortedByPrice = List<JsonMap>.from(catalog)
          ..sort((a, b) => _parsePrice(a).compareTo(_parsePrice(b)));

        if (budgetMatch != null) {
          double limit = double.tryParse(budgetMatch.group(1)!) ?? 0;
          if (budgetMatch.group(2) == 'k') limit *= 1000;
          matches = sortedByPrice
              .where((p) => _parsePrice(p) > 0 && _parsePrice(p) <= limit)
              .toList();
          responseText = matches.isNotEmpty
              ? 'Found ${matches.length} live package(s) under ${_formatINR(limit)}:'
              : 'No live packages found under ${_formatINR(limit)}. Here are the lowest-priced live options right now:';
          if (matches.isEmpty) matches = sortedByPrice.take(3).toList();
        } else {
          matches = sortedByPrice.take(3).toList();
          responseText =
          'Here are the lowest-priced live packages currently available:';
        }
      } else if (searchTerm.contains('compare')) {
        matches = catalog.take(3).toList();
        final lines = matches.map((p) {
          final name = _resolveTitle(p);
          final price = _formatINR(_parsePrice(p));
          final city = _resolveCity(p);
          final dur = _parseDuration(p);
          final durText = dur > 0 ? '${dur}D' : '';
          return '• $name ($city${durText.isNotEmpty ? " • $durText" : ""}) — $price';
        }).join('\n');

        responseText =
        'Live Comparison Preview (${matches.length} of ${catalog.length} live packages):\n\n'
            '$lines\n\n'
            'Tap below to open the side-by-side AI Comparison Matrix:';
        filterToApply = 'compare_action';
      } else if (searchTerm.contains('family') ||
          searchTerm.contains('group')) {
        matches = catalog.where((p) => _parseSeats(p) >= 10).toList()
          ..sort((a, b) => _parseSeats(b).compareTo(_parseSeats(a)));
        responseText = matches.isNotEmpty
            ? 'For families & groups, these ${matches.length} live package(s) have 10+ seats open:'
            : 'Here are our live packages sorted by the most available seats:';
        if (matches.isEmpty) {
          matches = List<JsonMap>.from(catalog)
            ..sort((a, b) => _parseSeats(b).compareTo(_parseSeats(a)));
          matches = matches.take(3).toList();
        }
      } else if (searchTerm.contains('makkah') || searchTerm.contains('night')) {
        matches = List<JsonMap>.from(catalog)
          ..sort((a, b) => _parseMakkahNights(b).compareTo(_parseMakkahNights(a)));
        matches = matches.take(3).toList();
        responseText =
        'Here are live packages offering the longest stays in Makkah:';
      } else if (searchTerm.contains('ziyarat') ||
          searchTerm.contains('meal') ||
          searchTerm.contains('include') ||
          searchTerm.contains('transport')) {
        matches = catalog.take(3).toList();
        final details = matches.map((p) {
          final meal =
          (p['meals_plan'] ?? p['meals'] ?? 'Check details').toString();
          final trans =
          (p['transport_type'] ?? p['transport'] ?? 'Check details')
              .toString();
          return '• ${_resolveTitle(p)}: $meal | $trans';
        }).join('\n');
        responseText =
        'Live inclusions across our current packages:\n\n$details';
      } else {
        matches = catalog.where((p) {
          final haystack = [
            _resolveTitle(p),
            _resolveCity(p),
            _resolveCategory(p),
            _resolveAgencyName(p),
            (p['makkah_hotel'] ?? '').toString(),
            (p['madinah_hotel'] ?? '').toString(),
          ].join(' ').toLowerCase();
          return haystack.contains(searchTerm);
        }).toList();

        if (matches.isNotEmpty) {
          responseText =
          'Found ${matches.length} live package(s) matching "$queryText":';
        } else {
          matches = catalog.take(3).toList();
          responseText =
          'No exact match for "$queryText". Here are our current live packages to explore:';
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
    final height = MediaQuery.of(context).size.height * 0.86;

    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          const Divider(height: 1, color: AppColors.borderLight),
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
          _buildQuickPrompts(),
          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final statusLabel = _isLoadingLive
        ? 'Syncing live packages...'
        : '${_livePackages.length} Live Packages • Online';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        children: [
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
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Image.asset(
              'assets/images/bot.png',
              width: 22,
              height: 22,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.auto_awesome_rounded,
                color: AppColors.royalGold,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Flexible(
                      child: Text(
                        'UmrahaGo AI Assistant',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: 4),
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
                      decoration: BoxDecoration(
                        color: _isLoadingLive
                            ? const Color(0xFFD97706)
                            : const Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        statusLabel,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded,
                color: AppColors.textSecondary, size: 20),
            tooltip: 'Clear Chat',
            onPressed: _resetChat,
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

  Widget _buildMessageBubble(ChatMessage msg) {
    final isUser = msg.sender == 'user';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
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
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                        color: Colors.black.withValues(alpha: 0.03),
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
                if (!isUser && msg.filterQuery == 'compare_action') ...[
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      PackageComparisonAiSheet.show(
                        context,
                        packagesList: _livePackages,
                      );
                    },
                    icon: const Icon(Icons.balance_rounded, size: 16),
                    label: const Text(
                      'Open Live Comparison Matrix',
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.royalGold,
                      foregroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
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

  Widget _buildMiniPackageCard(JsonMap item) {
    final city = _resolveCity(item);
    final price = _formatINR(_parsePrice(item));
    final seats = _parseSeats(item);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD1E7D5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            height: 68,
            child: AgencyBannerCard(
              agencyName: _resolveAgencyName(item),
              agencyCity: _resolveAgencyCity(item),
              agencyLogoUrl: _resolveAgencyLogo(item),
              compact: true,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _resolveTitle(item),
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
                  city.isNotEmpty ? '$city • $price' : price,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.islamicMist,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '$seats seats left',
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => PackageDetailScreen(
                    packageItem: item,
                    allPackagesList: _livePackages,
                  ),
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
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                  'Searching live packages...',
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
    final prompts = _buildDynamicQuickPrompts();
    return Container(
      height: 44,
      color: AppColors.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        itemCount: prompts.length,
        itemBuilder: (context, index) {
          final prompt = prompts[index];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ActionChip(
              label: Text(
                prompt['label']!,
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
                  prompt['label']!,
                  customQuery: prompt['query'],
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
              onSubmitted: _handleUserQuery,
              style:
              const TextStyle(fontSize: 13, color: AppColors.textPrimary),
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