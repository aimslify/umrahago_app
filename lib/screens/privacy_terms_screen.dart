import 'package:flutter/material.dart';
import '../widgets/crescent_mosque_logo.dart';

class PrivacyTermsScreen extends StatefulWidget {
  final bool isAgentMode;
  final int initialTabIndex;

  const PrivacyTermsScreen({
    super.key,
    this.isAgentMode = false,
    this.initialTabIndex = 0,
  });

  @override
  State<PrivacyTermsScreen> createState() => _PrivacyTermsScreenState();
}

class _PrivacyTermsScreenState extends State<PrivacyTermsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, dynamic>> _privacySections = const [
    {
      'icon': Icons.security_rounded,
      'title': '1. Information We Collect',
      'content':
          'When you use UmrahaGo as a pilgrim, we collect basic details including your name, phone number, email address, departure city, and preferred travel dates. This data is collected solely to assist you in discovering, comparing, and connecting with verified Umrah travel partners.',
    },
    {
      'icon': Icons.verified_user_rounded,
      'title': '2. How We Use Your Information',
      'content':
          'Your information is used to match you with suitable Umrah & Baghdad packages, send enquiry details to your selected licensed travel agency, provide booking status tracking, and send important travel updates regarding your pilgrimage itinerary.',
    },
    {
      'icon': Icons.shield_rounded,
      'title': '3. Information Sharing & Agency Handover',
      'content':
          'UmrahaGo never sells your personal data. Your contact details and enquiry parameters are shared strictly and exclusively with the verified, IATA & Ministry-approved travel partner whose package you explicitly choose to inquire about or book.',
    },
    {
      'icon': Icons.lock_outline_rounded,
      'title': '4. Data Security & Encryption',
      'content':
          'We implement industry-standard 256-bit SSL encryption and secure cloud infrastructure to safeguard your personal data, lead requests, and uploaded identification documents against unauthorized access, disclosure, or alteration.',
    },
    {
      'icon': Icons.stay_current_portrait_rounded,
      'title': '5. Device Permissions & App Storage',
      'content':
          'UmrahaGo may request permission to access your device location (to suggest nearest departure airports) and camera/gallery (for scanning passport/visa documents). You can modify or revoke these permissions in your device settings at any time.',
    },
    {
      'icon': Icons.contact_mail_rounded,
      'title': '6. Your Privacy Rights & Contact',
      'content':
          'You have the right to request access to your stored personal information, update incorrect details, or request account data deletion by contacting our privacy team at support@umrahago.com.',
    },
  ];

  final List<Map<String, dynamic>> _termsSections = const [
    {
      'icon': Icons.storefront_rounded,
      'title': '1. Platform Role & Marketplace Model',
      'content':
          'UmrahaGo operates as an authentic technology discovery marketplace connecting pilgrims with certified, Ministry-approved travel agencies. UmrahaGo is not a direct tour operator; final travel contracts and visa processing are fulfilled directly by the partner agency.',
    },
    {
      'icon': Icons.payments_rounded,
      'title': '2. Pricing & Minimum Baseline',
      'content':
          'All package prices are transparently displayed in local currency (INR, SAR, AED). As per platform guidelines, full-service Umrah packages carry a baseline minimum price of ₹1,00,000 per pilgrim to ensure hotel standards, meals, and flight quality.',
    },
    {
      'icon': Icons.flight_takeoff_rounded,
      'title': '3. Itineraries & Service Inclusions',
      'content':
          'Package details including hotel star ratings, walking distance to Al-Haram (Makkah) or Masjid an-Nabawi (Madinah), meal plans, transit type, and Ziyarat tours are provided by the listing agency partner. Agencies must honor listed inclusions.',
    },
    {
      'icon': Icons.cancel_outlined,
      'title': '4. Cancellations & Refund Policy',
      'content':
          'Cancellation rules, refund timelines, and date modifications are governed directly by your chosen travel partner’s official cancellation terms and applicable Saudi Ministry regulations.',
    },
    {
      'icon': Icons.gavel_rounded,
      'title': '5. Pilgrim Responsibilities',
      'content':
          'Pilgrims are responsible for submitting accurate personal documentation (valid passport with min. 6 months validity, passport photos, vaccination certificates) and abiding by the laws and religious guidelines of the Kingdom of Saudi Arabia.',
    },
    {
      'icon': Icons.support_agent_rounded,
      'title': '6. Support & Concierge Assistance',
      'content':
          'UmrahaGo provides 24/7 digital concierge support. If you experience discrepancies between a listed package and services provided by an agency, our team will mediate and assist in resolving issues promptly.',
    },
  ];

  final List<Map<String, dynamic>> _ksaGuidelines = const [
    {
      'icon': Icons.policy_rounded,
      'title': '1. Saudi Ministry of Hajj & Umrah Protocols',
      'content':
          'All pilgrimages listed on UmrahaGo adhere strictly to official Nusuk visa protocols, transit procedures, and Meeqat Ihram requirements established by the Ministry of Hajj & Umrah.',
    },
    {
      'icon': Icons.health_and_safety_rounded,
      'title': '2. Health & Travel Insurance',
      'content':
          'Umrah visas issued through licensed partners include mandatory KSA health insurance coverage for emergency medical treatments during your stay in Makkah and Madinah.',
    },
    {
      'icon': Icons.water_drop_rounded,
      'title': '3. Zamzam Water Allocation',
      'content':
          'Pilgrims are entitled to a complimentary 5L Zamzam water bottle allocation at departure airports in Jeddah (JED) or Madinah (MED) as per official airline and Ministry regulations.',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTabIndex.clamp(0, 2),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filterSections(
      List<Map<String, dynamic>> sections) {
    if (_searchQuery.trim().isEmpty) return sections;
    final q = _searchQuery.toLowerCase();
    return sections.where((sec) {
      final title = (sec['title'] ?? '').toString().toLowerCase();
      final content = (sec['content'] ?? '').toString().toLowerCase();
      return title.contains(q) || content.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAF7F2),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE8DCCB)),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Color(0xFF064E3B),
              size: 19,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CrescentMosqueLogo(size: 28),
            const SizedBox(width: 8),
            Text(
              widget.isAgentMode
                  ? 'Agent Privacy & Terms'
                  : 'Privacy Policy & Terms',
              style: const TextStyle(
                color: Color(0xFF064E3B),
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFF064E3B),
          indicatorWeight: 3.0,
          labelColor: const Color(0xFF064E3B),
          unselectedLabelColor: const Color(0xFF64748B),
          labelStyle: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
          tabs: const [
            Tab(text: 'Privacy Policy'),
            Tab(text: 'Terms of Service'),
            Tab(text: 'KSA Guidelines'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Search Filter Header Bar
          Container(
            padding: const EdgeInsets.all(14),
            color: const Color(0xFFFAF7F2),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _searchQuery = val),
              decoration: InputDecoration(
                hintText: 'Search privacy policies, terms, or guidelines...',
                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 12.5,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF064E3B),
                  size: 20,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          color: Color(0xFF64748B),
                          size: 18,
                        ),
                        onPressed: () {
                          setState(() {
                            _searchController.clear();
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE8DCCB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE8DCCB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: Color(0xFF064E3B),
                    width: 1.5,
                  ),
                ),
              ),
            ),
          ),

          // Tab Body Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSectionList(_filterSections(_privacySections)),
                _buildSectionList(_filterSections(_termsSections)),
                _buildSectionList(_filterSections(_ksaGuidelines)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionList(List<Map<String, dynamic>> sections) {
    if (sections.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 48,
                color: Colors.grey.shade400,
              ),
              const SizedBox(height: 12),
              const Text(
                'No matching policy terms found.',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64748B),
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Try searching with another keyword.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      physics: const BouncingScrollPhysics(),
      itemCount: sections.length + 1,
      itemBuilder: (context, index) {
        if (index == sections.length) {
          return _buildFooterBrandingCard();
        }

        final sec = sections[index];
        final iconData = (sec['icon'] as IconData?) ?? Icons.gavel_rounded;
        final title = (sec['title'] ?? '').toString();
        final content = (sec['content'] ?? '').toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5D5C5)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF064E3B).withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: ExpansionTile(
            shape: const Border(),
            initiallyExpanded: index == 0,
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFFECFDF5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                iconData,
                color: const Color(0xFF064E3B),
                size: 20,
              ),
            ),
            title: Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B2B),
              ),
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              const SizedBox(height: 12),
              Text(
                content,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF475569),
                  height: 1.45,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFooterBrandingCard() {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFECFDF5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CrescentMosqueLogo(size: 24),
              SizedBox(width: 8),
              Text(
                'UmrahaGo Transparency Commitment',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'We are dedicated to maintaining honest pricing, authentic agency verification, and sacred pilgrimage reliability.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              color: Color(0xFF047857),
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
