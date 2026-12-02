import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_confirmation_dialog.dart';

class AgentActionRequiredScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentActionRequiredScreen({super.key, this.userData});

  @override
  State<AgentActionRequiredScreen> createState() =>
      _AgentActionRequiredScreenState();
}

class _AgentActionRequiredScreenState
    extends State<AgentActionRequiredScreen> {
  final List<Map<String, dynamic>> _actionItems = [
    {
      'title': 'Flight PNR Confirmation Pending',
      'subtitle': 'Group Booking #5892 (24 Seats)',
      'due': 'Immediate Action Required',
      'type': 'Flight Confirmation',
      'icon': Icons.flight_takeoff_rounded,
    },
    {
      'title': 'Hotel Voucher Generation Error',
      'subtitle': 'Makkah Clock Tower Suite Booking',
      'due': 'Within 2 Hours',
      'type': 'Hotel Voucher',
      'icon': Icons.hotel_rounded,
    },
    {
      'title': 'Passport Name Mismatch in E-Visa',
      'subtitle': 'Pilgrim: Mohammed Rizwan',
      'due': 'Today 04:00 PM',
      'type': 'Visa Correction',
      'icon': Icons.warning_amber_rounded,
    },
    {
      'title': 'Custom Quota Request from Sub-agent',
      'subtitle': 'Requested 10 Extra Seats for Ramadan',
      'due': 'Today 06:00 PM',
      'type': 'Quota Allocation',
      'icon': Icons.groups_outlined,
    },
    {
      'title': 'Refund Request Pending Approval',
      'subtitle': 'Cancellation Request #9921',
      'due': 'Before End of Day',
      'type': 'Refund Approval',
      'icon': Icons.attach_money_rounded,
    },
    {
      'title': 'Bus Transport Allocation Makkah to Madinah',
      'subtitle': 'Group Batch #14 (45 Pilgrims)',
      'due': 'Before Tomorrow 09:00 AM',
      'type': 'Transport Booking',
      'icon': Icons.directions_bus_rounded,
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
                    'Action Items (6)',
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
              color: const Color(0xFFE0F2FE),
              child: Row(
                children: const [
                  Icon(Icons.bolt_rounded, color: Color(0xFF2563EB), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'High-priority operational items requiring quick agency approval/action.',
                      style: TextStyle(
                          color: Color(0xFF1D4ED8),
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
                itemCount: _actionItems.length,
                itemBuilder: (context, index) {
                  final item = _actionItems[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(
                          color: Color(0xFF93C5FD), width: 1.2),
                    ),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE0F2FE),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(item['icon'] as IconData,
                                    color: const Color(0xFF2563EB), size: 22),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item['title'],
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item['subtitle'],
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF475569)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(8),
                              border:
                                  Border.all(color: const Color(0xFFFECACA)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.timer_outlined,
                                    color: Color(0xFFDC2626), size: 16),
                                const SizedBox(width: 6),
                                Text(
                                  'Deadline: ${item['due']}',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFB91C1C)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            height: 42,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                showAnimatedConfirmationModal(
                                  context,
                                  title: 'Action Resolved! ⚡',
                                  message:
                                      '${item['title']} has been processed & resolved.',
                                  icon: Icons.task_alt_rounded,
                                  iconColor: const Color(0xFF2563EB),
                                  primaryColor: const Color(0xFF2563EB),
                                  onConfirm: () {
                                    setState(() {
                                      _actionItems.removeAt(index);
                                    });
                                  },
                                );
                              },
                              icon: const Icon(Icons.check_rounded, size: 18),
                              label: const Text('Resolve Action Now',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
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
