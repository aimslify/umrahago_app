import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_confirmation_dialog.dart';

class AgentActionDocsScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentActionDocsScreen({super.key, this.userData});

  @override
  State<AgentActionDocsScreen> createState() => _AgentActionDocsScreenState();
}

class _AgentActionDocsScreenState extends State<AgentActionDocsScreen> {
  final List<Map<String, dynamic>> _actionDocs = [
    {
      'pilgrim': 'Usman Ali',
      'passportNo': 'Z9012341',
      'docType': 'Passport Front Page',
      'status': 'Pending Verification',
      'uploadedAt': 'Today 09:15 AM',
      'urgency': 'High',
    },
    {
      'pilgrim': 'Zubair Qureshi',
      'passportNo': 'K8172635',
      'docType': 'White Background Photo',
      'status': 'Re-upload Needed',
      'uploadedAt': 'Today 10:30 AM',
      'urgency': 'Action Required',
    },
    {
      'pilgrim': 'Fatima Begum',
      'passportNo': 'L9918273',
      'docType': 'Vaccination Certificate',
      'status': 'Awaiting Agent Approval',
      'uploadedAt': 'Today 11:00 AM',
      'urgency': 'Medium',
    },
    {
      'pilgrim': 'Hassan Raza',
      'passportNo': 'N7716254',
      'docType': 'PAN Card / ID Proof',
      'status': 'Pending Verification',
      'uploadedAt': 'Today 01:20 PM',
      'urgency': 'High',
    },
    {
      'pilgrim': 'Aisha Siddiqui',
      'passportNo': 'M6615243',
      'docType': 'Mahram Relationship Affidavit',
      'status': 'Pending Verification',
      'uploadedAt': 'Today 02:45 PM',
      'urgency': 'High',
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
                    'Action Required Docs (5)',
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFFEFF6FF),
              child: Row(
                children: const [
                  Icon(Icons.info_outline_rounded, color: Color(0xFF2563EB), size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Verify pilgrim documents promptly to ensure timely Umrah e-visa processing.',
                      style: TextStyle(color: Color(0xFF1E40AF), fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(14),
                itemCount: _actionDocs.length,
                itemBuilder: (context, index) {
                  final doc = _actionDocs[index];
                  final isHigh = doc['urgency'] == 'High' || doc['urgency'] == 'Action Required';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: isHigh ? const Color(0xFF93C5FD) : const Color(0xFFE2E8F0),
                      ),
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
                                doc['pilgrim'],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF6FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  doc['uploadedAt'],
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1D4ED8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Passport: ${doc['passportNo']}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8FAFC),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.description_outlined, color: Color(0xFF2563EB), size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        doc['docType'],
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                          color: Color(0xFF1E293B),
                                        ),
                                      ),
                                      Text(
                                        doc['status'],
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: doc['status'].contains('Re-upload')
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFF2563EB),
                                        ),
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
                                child: OutlinedButton(
                                  onPressed: () {
                                    showAnimatedConfirmationModal(
                                      context,
                                      title: 'Re-upload Requested 📩',
                                      message:
                                          'Sent re-upload notification to ${doc['pilgrim']} for ${doc['docType']}.',
                                      icon: Icons.replay_rounded,
                                      iconColor: const Color(0xFF2563EB),
                                      primaryColor: const Color(0xFF2563EB),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: Color(0xFF2563EB)),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text('Reject / Re-upload', style: TextStyle(color: Color(0xFF2563EB))),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    showAnimatedConfirmationModal(
                                      context,
                                      title: 'Document Verified! ✅',
                                      message:
                                          '${doc['docType']} for ${doc['pilgrim']} verified & approved for visa processing.',
                                      icon: Icons.verified_user_rounded,
                                      iconColor: const Color(0xFF16A34A),
                                      primaryColor: const Color(0xFF16A34A),
                                      onConfirm: () {
                                        setState(() {
                                          _actionDocs.removeAt(index);
                                        });
                                      },
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF2563EB),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                  child: const Text('Verify & Approve'),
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
