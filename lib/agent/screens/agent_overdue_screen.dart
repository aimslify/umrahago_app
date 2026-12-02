import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_confirmation_dialog.dart';

class AgentOverdueScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentOverdueScreen({super.key, this.userData});

  @override
  State<AgentOverdueScreen> createState() => _AgentOverdueScreenState();
}

class _AgentOverdueScreenState extends State<AgentOverdueScreen> {
  final List<Map<String, dynamic>> _overdueTasks = [
    {
      'pilgrim': 'Khalid Mansoor',
      'task': 'Passport Submission Pending',
      'package': 'Economy Umrah – 12 Days',
      'overdueBy': '3 Days Overdue',
      'phone': '+91 98765 12345',
      'severity': 'Critical',
    },
    {
      'pilgrim': 'Noman Qureshi',
      'task': '2nd Installment Payment Overdue',
      'package': 'Standard Umrah Package',
      'overdueBy': '2 Days Overdue',
      'phone': '+91 98123 54321',
      'severity': 'Critical',
    },
    {
      'pilgrim': 'Zubair Ahmed',
      'task': 'Vaccination Certificate Re-upload',
      'package': 'Deluxe Umrah Package',
      'overdueBy': '1 Day Overdue',
      'phone': '+91 99887 65432',
      'severity': 'Urgent',
    },
    {
      'pilgrim': 'Tariq Hussain',
      'task': 'Flight Ticket Confirmation Sign-off',
      'package': 'Ramadan Special Group',
      'overdueBy': '4 Days Overdue',
      'phone': '+91 97654 09876',
      'severity': 'Critical',
    },
    {
      'pilgrim': 'Anas Siddiqui',
      'task': 'Room Allocation Preference Form',
      'package': 'Baghdad Ziyarat Package',
      'overdueBy': '2 Days Overdue',
      'phone': '+91 91234 87654',
      'severity': 'Urgent',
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
                    icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Overdue Follow-ups (5)',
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
              color: const Color(0xFFFEE2E2),
              child: Row(
                children: const [
                  Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '5 tasks are overdue! Contact pilgrims immediately to avoid booking cancellation.',
                      style: TextStyle(
                          color: Color(0xFFB91C1C),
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
                itemCount: _overdueTasks.length,
                itemBuilder: (context, index) {
                  final item = _overdueTasks[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFFCA5A5), width: 1.2),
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
                                item['pilgrim'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: const Color(0xFFFECACA)),
                                ),
                                child: Text(
                                  item['overdueBy'],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFFB91C1C),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item['package'],
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFF1F2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFFECDD3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Color(0xFFE11D48), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    item['task'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.5,
                                      color: Color(0xFFBE123C),
                                    ),
                                  ),
                                ),
                              ],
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
                                      title: 'Connecting Urgent Call... 🚨',
                                      message: 'Initiating urgent phone call to ${item['pilgrim']} at ${item['phone']}.',
                                      icon: Icons.phone_forwarded_rounded,
                                      iconColor: const Color(0xFFDC2626),
                                      primaryColor: const Color(0xFFDC2626),
                                    );
                                  },
                                  icon: const Icon(Icons.phone, size: 16, color: Color(0xFFDC2626)),
                                  label: const Text('Urgent Call', style: TextStyle(color: Color(0xFFDC2626))),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFFDC2626)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    showAnimatedConfirmationModal(
                                      context,
                                      title: 'Overdue Task Resolved! 🎉',
                                      message: 'Overdue task for ${item['pilgrim']} has been resolved.',
                                      icon: Icons.check_circle_rounded,
                                      iconColor: const Color(0xFFDC2626),
                                      primaryColor: const Color(0xFFDC2626),
                                      onConfirm: () {
                                        setState(() {
                                          _overdueTasks.removeAt(index);
                                        });
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.check_circle_rounded, size: 16),
                                  label: const Text('Mark Resolved'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFDC2626),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
