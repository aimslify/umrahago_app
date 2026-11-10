import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class FaqScreen extends StatefulWidget {
  final bool isAgentMode;

  const FaqScreen({
    super.key,
    this.isAgentMode = false,
  });

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<Map<String, String>> _pilgrimFaqs = const [
    {
      'q': 'Q1. Can I make payment through UmrahaGo?',
      'a':
          'UmrahaGo is a package discovery & enquiry platform. Payments and final booking agreements are made directly with verified, licensed travel agencies after submitting your enquiry.',
    },
    {
      'q': 'Q2. Does UmrahaGo provide Umrah packages directly?',
      'a':
          'UmrahaGo partners with certified, IATA & Ministry-approved travel agencies across India to list authentic Umrah & Ziyarat packages.',
    },
    {
      'q': 'Q3. How can I find Umrah packages?',
      'a':
          'Use our smart search bar, filter by departure city, budget tier (Economy, Standard, Deluxe, Premium), or package duration.',
    },
    {
      'q': 'Q4. Can I compare two packages?',
      'a':
          'Yes! Tap the "AI Package Comparison" button on any package detail page to generate a side-by-side comparison matrix.',
    },
    {
      'q': 'Q5. How does AI package comparison work?',
      'a':
          'Our AI evaluates hotel star ratings, distance to Al-Haram/Kaaba, meal inclusions, transit comfort, and price to highlight the best value choice.',
    },
    {
      'q': 'Q6. Does AI automatically book my package?',
      'a':
          'No. The AI assists you in discovering and evaluating packages. Booking confirmation is done directly with your selected travel partner.',
    },
    {
      'q': 'Q7. How do I contact a travel agent?',
      'a':
          'Tap "Request Enquiry" or "Book Now" on any package card to connect directly via phone call, WhatsApp, or instant lead form.',
    },
    {
      'q': 'Q8. How do I know whether seats are available?',
      'a':
          'Real-time seat counts (e.g. "12 Seats Available" or "100% Sold Out") are shown live on every package card.',
    },
    {
      'q': 'Q9. Can I find packages within my budget?',
      'a':
          'Yes, search packages ranging from Super Saver Economy (₹44,999) to Executive Deluxe Suites based on your budget preferences.',
    },
    {
      'q': 'Q10. Can I find packages from my city?',
      'a':
          'Yes! We feature PAN India departures from Mumbai, Delhi, Hyderabad, Bengaluru, Chennai, Kozhikode, Kolkata, Ahmedabad, Lucknow, Srinagar, and more.',
    },
    {
      'q': 'Q11. Are hotel details available?',
      'a':
          'Yes! Full hotel names, star ratings, and exact walking distances to Kaaba (Makkah) and Roza Mubarak (Madinah) are displayed.',
    },
    {
      'q': 'Q12. Can I check whether meals and transport are included?',
      'a':
          'Inclusions like 3 meals daily, shared AC bus, private transit, or Haramain Bullet Train are explicitly highlighted in every package spec.',
    },
    {
      'q': 'Q13. Is Ziyarat included in every package?',
      'a':
          'Complimentary Ziyarat excursions (e.g., Cave of Hira, Mount Uhud, Masjid Quba, Taif, Basra Tour) are detailed under package perks.',
    },
    {
      'q': 'Q14. Is Zamzam water included?',
      'a':
          'Most packages include a complimentary 5L Zamzam water bottle allocation per pilgrim upon departure from KSA airports.',
    },
    {
      'q': 'Q15. Can I cancel or modify my booking?',
      'a':
          'Cancellation and date modification policies are governed by your travel partner’s terms and Saudi Ministry guidelines.',
    },
    {
      'q': 'Q16. Does UmrahaGo guarantee the travel agent’s services?',
      'a':
          'All agency partners on UmrahaGo undergo strict verification with valid IATA & Saudi Ministry licenses for pilgrim safety.',
    },
    {
      'q': 'Q17. Can I save my favourite packages?',
      'a':
          'Yes, tap the heart icon on any package card to save it to your Wishlist for easy offline access.',
    },
    {
      'q': 'Q18. How will I receive package updates?',
      'a':
          'You will receive real-time WhatsApp notifications and in-app alerts regarding flight schedules, seat fills, and price drops.',
    },
    {
      'q': 'Q19. Can I enquire about a family or group package?',
      'a':
          'Yes, submit a group enquiry specifying the number of adults, children, and room sharing choices (Quad, Triple, Double).',
    },
    {
      'q': 'Q20. Is UmrahaGo available across India?',
      'a':
          'Yes! UmrahaGo connects pilgrims from all states and cities across India with verified Umrah & Ziyarat travel partners.',
    },
  ];

  final List<Map<String, String>> _agentFaqs = const [
    {
      'q': 'Q1. How can I register as an UmrahaGo agent?',
      'a':
          'Select "Agent Partner" on the login screen, tap "Sign Up", and fill in your agency name, mobile number, and contact details.',
    },
    {
      'q': 'Q2. Is Google login mandatory?',
      'a':
          'No, you can register and login using either your mobile number/email or Google authentication.',
    },
    {
      'q': 'Q3. What details are required for registration?',
      'a':
          'Agency name, contact person name, official mobile number, email address, and operating departure city.',
    },
    {
      'q': 'Q4. Is uploading an agency certificate mandatory?',
      'a':
          'Uploading IATA or Ministry certification is recommended for the "Verified Travel Partner ✓" badge but can be completed in your profile after registration.',
    },
    {
      'q': 'Q5. Can I create my agency profile after registration?',
      'a':
          'Yes, you can complete your agency business details, GSTIN, bank info, and logo anytime from the Agent Profile tab.',
    },
    {
      'q': 'Q6. How can I publish an Umrah package?',
      'a':
          'Go to your Agent Dashboard, tap "Create Package", and complete the 4-step wizard (Basic & Price, Hotels, Perks & Ziyarat, Media & Publish).',
    },
    {
      'q': 'Q7. Can I publish multiple packages?',
      'a':
          'Yes! You can publish unlimited package series for different categories (Economy, Standard, Deluxe, Premium) and Ziyarat destinations (e.g., Baghdad & Basra).',
    },
    {
      'q': 'Q8. What package details should I provide?',
      'a':
          'Title, category, departure city, price per pilgrim, available seats, trip duration, expiry date, hotel stays, transit type, and Ziyarat perks.',
    },
    {
      'q': 'Q9. Can I add Makkah and Madinah hotel distances?',
      'a':
          'Yes! In Step 2, you can specify exact walking distances to Al-Haram/Kaaba in Makkah and Roza Mubarak in Madinah.',
    },
    {
      'q': 'Q10. Can I update package prices?',
      'a':
          'Yes, you can edit pricing, seats, and package information anytime from your Agent Packages screen.',
    },
    {
      'q': 'Q11. Can I update available seats?',
      'a':
          'Yes! Seat counts update automatically when creating new bookings via the "New Booking" button or can be manually adjusted in package settings.',
    },
    {
      'q': 'Q12. How will I receive customer enquiries?',
      'a':
          'Enquiries arrive instantly as lead cards on your dashboard and via real-time WhatsApp notifications.',
    },
    {
      'q': 'Q13. Will UmrahaGo collect customer payments?',
      'a':
          'No. UmrahaGo is a discovery and lead platform. All payments and booking transactions are handled directly between you and the pilgrim.',
    },
    {
      'q': 'Q14. Will UmrahaGo charge commission on my bookings?',
      'a':
          'UmrahaGo charges zero commission per booking, allowing you to retain 100% of your package margins.',
    },
    {
      'q': 'Q15. How can I attract more customers?',
      'a':
          'Provide detailed hotel distances, upload high-quality hotel/poster photos, feature Ziyarat perks, and maintain competitive pricing.',
    },
    {
      'q': 'Q16. Can customers compare my packages with others?',
      'a':
          'Yes, pilgrims can use our 2-Package AI Comparison tool to evaluate packages side-by-side. High-value inclusions help your package stand out.',
    },
    {
      'q': 'Q17. Can I receive enquiries from other cities?',
      'a':
          'Yes! Pilgrims across PAN India search packages based on departure cities and connecting flight options.',
    },
    {
      'q': 'Q18. Can I deactivate a package?',
      'a':
          'Yes, you can mark any package as "Sold Out" or deactivate it from the Agent Packages screen whenever seat blocks are full.',
    },
    {
      'q': 'Q19. What happens if my subscription expires?',
      'a':
          'Your published packages will be paused from public market search until your partner subscription is renewed.',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final faqsList = widget.isAgentMode ? _agentFaqs : _pilgrimFaqs;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF064E3B), Color(0xFF047857)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.20),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.0),
            ),
            child:
                const Icon(Icons.arrow_back, color: Color(0xFFD4AF37), size: 18),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              widget.isAgentMode
                  ? 'Travel Partner FAQs & Guidelines'
                  : 'Pilgrim Frequently Asked Questions',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15.5,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              widget.isAgentMode
                  ? 'Package Creation, Passport Scan & Bookings'
                  : 'Package Discovery, Inclusions & Travel Help',
              style: const TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Search Input Bar
          Container(
            padding: const EdgeInsets.all(14),
            color: Colors.white,
            child: TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() {
                  _searchQuery = val.trim().toLowerCase();
                });
              },
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              decoration: InputDecoration(
                hintText: widget.isAgentMode
                    ? 'Search partner FAQs e.g. package, passport, booking...'
                    : 'Search pilgrim FAQs e.g. payment, budget, Ziyarat...',
                hintStyle:
                    const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12.5),
                prefixIcon:
                    const Icon(Icons.search_rounded, color: Color(0xFF064E3B)),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded,
                            color: Color(0xFF6B7280)),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(0xFFF9FAFB),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Color(0xFF064E3B)),
                ),
              ),
            ),
          ),

          // FAQ Items List
          Expanded(
            child: _buildFaqList(faqsList),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqList(List<Map<String, String>> faqs) {
    final filteredFaqs = faqs.where((faq) {
      if (_searchQuery.isEmpty) return true;
      final q = faq['q']!.toLowerCase();
      final a = faq['a']!.toLowerCase();
      return q.contains(_searchQuery) || a.contains(_searchQuery);
    }).toList();

    if (filteredFaqs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.quiz_outlined, color: Color(0xFF9CA3AF), size: 48),
            SizedBox(height: 12),
            Text(
              'No matching questions found',
              style: TextStyle(
                color: Color(0xFF173B2B),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Try searching with another keyword',
              style: TextStyle(color: Color(0xFF64756A), fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(14),
      physics: const BouncingScrollPhysics(),
      itemCount: filteredFaqs.length,
      itemBuilder: (context, index) {
        final faq = filteredFaqs[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF064E3B).withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(16),
            child: Theme(
              data: Theme.of(context).copyWith(
                dividerColor: Colors.transparent,
              ),
              child: ExpansionTile(
              tilePadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              childrenPadding: const EdgeInsets.only(
                  left: 16, right: 16, bottom: 16, top: 0),
              iconColor: const Color(0xFFD4AF37),
              collapsedIconColor: const Color(0xFF064E3B),
              title: Text(
                faq['q']!,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B2B),
                  height: 1.3,
                ),
              ),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F9F6),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD1E7D5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Answer:',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFD4AF37),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        faq['a']!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF173B2B),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}
}
