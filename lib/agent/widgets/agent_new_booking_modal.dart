import 'package:flutter/material.dart';

/// Helper function to show the Agent New Booking Modal Bottom Sheet
void showAgentNewBookingModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalContext) => const AgentNewBookingModalContent(),
  );
}

class AgentNewBookingModalContent extends StatefulWidget {
  const AgentNewBookingModalContent({super.key});

  @override
  State<AgentNewBookingModalContent> createState() =>
      _AgentNewBookingModalContentState();
}

class _AgentNewBookingModalContentState
    extends State<AgentNewBookingModalContent> {
  final pilgrimNameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();

  String selectedPackage = 'Economy Super Saver (₹44,999)';
  String selectedCity = 'Mumbai';
  String roomSharing = 'Quad Sharing (4 Pilgrims / Room)';
  DateTime travelDate = DateTime.now().add(const Duration(days: 30));

  final packagesList = const [
    'Economy Super Saver (₹44,999)',
    'Standard Umrah Package (₹54,500)',
    'Deluxe Umrah Package (₹1,59,999)',
    'Baghdad Ziyarat Package (₹64,999)',
  ];

  final citiesList = const [
    'Mumbai',
    'New Delhi',
    'Hyderabad',
    'Bengaluru',
    'Chennai',
    'Kozhikode',
    'Ahmedabad',
    'Lucknow',
  ];

  final roomOptions = const [
    'Quad Sharing (4 Pilgrims / Room)',
    'Triple Sharing (3 Pilgrims / Room)',
    'Double Occupancy (2 Pilgrims / Room)',
    'Single Private Room',
  ];

  @override
  void dispose() {
    pilgrimNameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Modal Top Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.airplane_ticket_rounded,
                        color: Color(0xFFD4AF37), size: 22),
                    SizedBox(width: 10),
                    Text(
                      'Create New Pilgrim Booking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Form Fields Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section 1: Pilgrim Personal Details
                  _buildModalSectionTitle(
                      '1. Pilgrim Contact Details', Icons.person_rounded),
                  const SizedBox(height: 10),

                  _buildModalFieldLabel('Pilgrim Full Name'),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: pilgrimNameController,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF173B2B)),
                    decoration: _buildModalInputDecoration(
                      hint: 'e.g. Mohammed Farooq',
                      icon: Icons.person_outline_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildModalFieldLabel('Mobile Number'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: mobileController,
                              keyboardType: TextInputType.phone,
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF173B2B)),
                              decoration: _buildModalInputDecoration(
                                hint: '+91 98765 43210',
                                icon: Icons.phone_android_rounded,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildModalFieldLabel('Email Address'),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: emailController,
                              keyboardType: TextInputType.emailAddress,
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF173B2B)),
                              decoration: _buildModalInputDecoration(
                                hint: 'farooq@gmail.com',
                                icon: Icons.mail_outline_rounded,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Section 2: Package & Departure Details
                  _buildModalSectionTitle(
                      '2. Package & Departure Details', Icons.luggage_rounded),
                  const SizedBox(height: 10),

                  _buildModalFieldLabel('Select Package Series'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedPackage,
                    isExpanded: true,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF064E3B)),
                    items: packagesList.map((p) {
                      return DropdownMenuItem(value: p, child: Text(p));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => selectedPackage = val);
                      }
                    },
                    decoration: _buildModalInputDecoration(
                      hint: 'Select Package',
                      icon: Icons.card_travel_rounded,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildModalFieldLabel('Departure City'),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              initialValue: selectedCity,
                              isExpanded: true,
                              style: const TextStyle(
                                  fontSize: 13, color: Color(0xFF173B2B)),
                              items: citiesList.map((c) {
                                return DropdownMenuItem(
                                    value: c, child: Text(c));
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => selectedCity = val);
                                }
                              },
                              decoration: _buildModalInputDecoration(
                                hint: 'City',
                                icon: Icons.location_city_rounded,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildModalFieldLabel('Tentative Departure'),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: travelDate,
                                  firstDate: DateTime.now(),
                                  lastDate: DateTime.now()
                                      .add(const Duration(days: 365)),
                                );
                                if (picked != null) {
                                  setState(() => travelDate = picked);
                                }
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 11),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                      color: const Color(0xFFE5E7EB)),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.event_rounded,
                                        color: Color(0xFF064E3B), size: 18),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        '${travelDate.day}/${travelDate.month}/${travelDate.year}',
                                        style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF173B2B)),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Section 3: Room Sharing Choice
                  _buildModalSectionTitle(
                      '3. Room Sharing Preference', Icons.hotel_rounded),
                  const SizedBox(height: 10),

                  _buildModalFieldLabel('Room Sharing Choice'),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: roomSharing,
                    isExpanded: true,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF173B2B)),
                    items: roomOptions.map((r) {
                      return DropdownMenuItem(value: r, child: Text(r));
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => roomSharing = val);
                      }
                    },
                    decoration: _buildModalInputDecoration(
                      hint: 'Room Sharing',
                      icon: Icons.bedroom_parent_rounded,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Button: Confirm Booking
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final name = pilgrimNameController.text.trim().isEmpty
                            ? 'Mohammed Farooq'
                            : pilgrimNameController.text.trim();
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF064E3B),
                            duration: const Duration(seconds: 4),
                            content: Text(
                                '🎉 New Booking Created for $name ($selectedPackage)!'),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_rounded,
                          color: Color(0xFFD4AF37), size: 20),
                      label: const Text(
                        'Confirm & Create Booking',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF064E3B),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModalSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF064E3B), size: 18),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF064E3B),
          ),
        ),
      ],
    );
  }

  Widget _buildModalFieldLabel(String labelText) {
    return RichText(
      text: TextSpan(
        text: labelText,
        style: const TextStyle(
          color: Color(0xFF173B2B),
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildModalInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 18),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF064E3B)),
      ),
    );
  }
}
