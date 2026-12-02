import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_confirmation_dialog.dart';

class AgentPaymentDueScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentPaymentDueScreen({super.key, this.userData});

  @override
  State<AgentPaymentDueScreen> createState() => _AgentPaymentDueScreenState();
}

class _AgentPaymentDueScreenState extends State<AgentPaymentDueScreen> {
  final List<Map<String, dynamic>> _paymentsDue = [
    {
      'pilgrim': 'Rashid Khan',
      'package': 'Economy Umrah – 12 Days',
      'amount': '₹25,000',
      'installment': '2nd Installment (Balance)',
      'dueDate': 'Today, 28 Aug 2026',
      'phone': '+91 98765 00112',
    },
    {
      'pilgrim': 'Sajid Mir',
      'package': 'Standard Umrah Package',
      'amount': '₹30,000',
      'installment': 'Booking Advance Amount',
      'dueDate': 'Today, 28 Aug 2026',
      'phone': '+91 98123 99887',
    },
    {
      'pilgrim': 'Imran Malik',
      'package': 'Deluxe Umrah Package Series',
      'amount': '₹45,000',
      'installment': 'Final Payment Clearance',
      'dueDate': 'Today, 28 Aug 2026',
      'phone': '+91 99887 11223',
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
                    'Payments Due Today (3)',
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
              color: const Color(0xFFFEF3C7),
              child: Row(
                children: const [
                  Icon(Icons.payment_rounded, color: Color(0xFFD97706), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Total ₹1,00,000 pending collection for today\'s scheduled due dates.',
                      style: TextStyle(color: Color(0xFFB45309), fontWeight: FontWeight.bold, fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: _paymentsDue.length,
                itemBuilder: (context, index) {
                  final pay = _paymentsDue[index];

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xFFFDE68A), width: 1.2),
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
                                pay['pilgrim'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                pay['amount'],
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFFB45309),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            pay['package'],
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFFDE68A)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFFD97706), size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pay['installment'],
                                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Color(0xFFB45309)),
                                      ),
                                      Text(
                                        'Due Date: ${pay['dueDate']}',
                                        style: const TextStyle(fontSize: 11, color: Color(0xFF475569)),
                                      ),
                                    ],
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
                                      title: 'Payment Link Sent! 📲',
                                      message:
                                          'UPI payment link for ${pay['amount']} sent to ${pay['pilgrim']}.',
                                      icon: Icons.send_rounded,
                                      iconColor: const Color(0xFFD97706),
                                      primaryColor: const Color(0xFFD97706),
                                    );
                                  },
                                  icon: const Icon(Icons.send_rounded, size: 16, color: Color(0xFFD97706)),
                                  label: const Text('Send Link', style: TextStyle(color: Color(0xFFD97706))),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFFD97706)),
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
                                      title: 'Payment Recorded! 💰',
                                      message:
                                          'Payment of ${pay['amount']} from ${pay['pilgrim']} recorded successfully.',
                                      icon: Icons.check_circle_rounded,
                                      iconColor: const Color(0xFF16A34A),
                                      primaryColor: const Color(0xFF16A34A),
                                      onConfirm: () {
                                        setState(() {
                                          _paymentsDue.removeAt(index);
                                        });
                                      },
                                    );
                                  },
                                  icon: const Icon(Icons.check_circle_outline, size: 16),
                                  label: const Text('Record Payment'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFD97706),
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
