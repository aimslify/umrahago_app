import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_confirmation_dialog.dart';

class AgentPendingFollowupsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentPendingFollowupsScreen({super.key, this.userData});

  @override
  State<AgentPendingFollowupsScreen> createState() =>
      _AgentPendingFollowupsScreenState();
}

class _AgentPendingFollowupsScreenState
    extends State<AgentPendingFollowupsScreen> {
  final List<Map<String, dynamic>> _pendingFollowups = [
    {
      'name': 'Farhan Qureshi',
      'city': 'Mumbai',
      'package': 'Economy Super Saver',
      'lastContact': '2 days ago',
      'status': 'Uncommitted',
      'leadScore': 'Hot Lead',
      'notes': 'Sent itinerary details, awaiting decision on travel date',
    },
    {
      'name': 'Sameer Patel',
      'city': 'Ahmedabad',
      'package': 'Deluxe Umrah Package',
      'lastContact': '3 days ago',
      'status': 'Uncommitted',
      'leadScore': 'Warm Lead',
      'notes': 'Requested discount for group of 6 pilgrims',
    },
    {
      'name': 'Arshad Khan',
      'city': 'Hyderabad',
      'package': 'Standard Umrah Package',
      'lastContact': '1 day ago',
      'status': 'Uncommitted',
      'leadScore': 'Hot Lead',
      'notes': 'Asked about double occupancy room availability',
    },
    {
      'name': 'Naseeruddin Ahmed',
      'city': 'Bengaluru',
      'package': 'Baghdad Ziyarat Package',
      'lastContact': '4 days ago',
      'status': 'Uncommitted',
      'leadScore': 'Cold Lead',
      'notes': 'Inquired about passport expiry criteria',
    },
    {
      'name': 'Waqar Raza',
      'city': 'Lucknow',
      'package': 'Ramadan Special Group',
      'lastContact': '2 days ago',
      'status': 'Uncommitted',
      'leadScore': 'Warm Lead',
      'notes': 'Requires visa documents checklist on WhatsApp',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Color(0xFF0F172A)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Pending Follow-ups (14)',
                    style: TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              color: const Color(0xFFEDE9FE),
              child: Row(
                children: const [
                  Icon(Icons.access_time_rounded,
                      color: Color(0xFF7C3AED), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '14 pilgrims with uncommitted follow-ups awaiting agent response.',
                      style: TextStyle(
                          color: Color(0xFF6D28D9),
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: _pendingFollowups.length,
                itemBuilder: (context, index) {
                  final lead = _pendingFollowups[index];
                  final isHot = lead['leadScore'] == 'Hot Lead';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(
                          color: Color(0xFFDDD6FE), width: 1.2),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                lead['name'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isHot
                                      ? const Color(0xFFFEE2E2)
                                      : const Color(0xFFFEF3C7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  lead['leadScore'],
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isHot
                                        ? const Color(0xFFDC2626)
                                        : const Color(0xFFB45309),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${lead['package']} • ${lead['city']}',
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Last Note: ${lead['notes']}',
                              style: const TextStyle(
                                  fontSize: 12, color: Color(0xFF334155)),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    showAnimatedConfirmationModal(
                                      context,
                                      title: 'Opening WhatsApp... 💬',
                                      message:
                                          'Opening WhatsApp chat for ${lead['name']}.',
                                      icon: Icons.chat_rounded,
                                      iconColor: const Color(0xFF7C3AED),
                                      primaryColor: const Color(0xFF7C3AED),
                                    );
                                  },
                                  icon: const Icon(Icons.chat_bubble_outline,
                                      size: 16, color: Color(0xFF7C3AED)),
                                  label: const Text('WhatsApp',
                                      style:
                                          TextStyle(color: Color(0xFF7C3AED))),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                        color: Color(0xFF7C3AED)),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    showAnimatedConfirmationModal(
                                      context,
                                      title: 'Follow-up Resolved! ✨',
                                      message:
                                          'Follow-up for ${lead['name']} resolved and updated.',
                                      icon: Icons.check_circle_rounded,
                                      iconColor: const Color(0xFF7C3AED),
                                      primaryColor: const Color(0xFF7C3AED),
                                      onConfirm: () {
                                        setState(() {
                                          _pendingFollowups.removeAt(index);
                                        });
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.check, size: 16),
                                  label: const Text('Resolve'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF7C3AED),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
