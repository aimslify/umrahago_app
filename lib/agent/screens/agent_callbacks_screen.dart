import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_confirmation_dialog.dart';

class AgentCallbacksScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const AgentCallbacksScreen({super.key, this.userData});

  @override
  State<AgentCallbacksScreen> createState() => _AgentCallbacksScreenState();
}

class _AgentCallbacksScreenState extends State<AgentCallbacksScreen> {
  String _searchQuery = '';
  String _selectedFilter = 'All Today';

  final List<Map<String, dynamic>> _callbacks = [
    {
      'name': 'Abdul Rahaman',
      'phone': '+91 98765 43210',
      'package': 'Economy Umrah – 12 Days',
      'time': '10:30 AM Today',
      'status': 'Scheduled',
      'notes': 'Wants to discuss quad sharing for family of 4',
      'avatar': 'AR',
    },
    {
      'name': 'Zaid Shaikh',
      'phone': '+91 98123 45678',
      'package': 'Deluxe Umrah Package Series',
      'time': '11:45 AM Today',
      'status': 'Urgent',
      'notes': 'Inquired about 5-star hotel near Makkah Haram',
      'avatar': 'ZS',
    },
    {
      'name': 'Mohammed Farooq',
      'phone': '+91 99887 76655',
      'package': 'Ramadan Special Group',
      'time': '02:00 PM Today',
      'status': 'Scheduled',
      'notes': 'Requested flight details from Mumbai',
      'avatar': 'MF',
    },
    {
      'name': 'Syed Ibrahim',
      'phone': '+91 97654 32109',
      'package': 'Standard Umrah Package',
      'time': '03:15 PM Today',
      'status': 'Follow-up',
      'notes': 'Requested payment plan details',
      'avatar': 'SI',
    },
    {
      'name': 'Tariq Mansoor',
      'phone': '+91 91234 56789',
      'package': 'Baghdad Ziyarat Package',
      'time': '04:30 PM Today',
      'status': 'Scheduled',
      'notes': 'Confirming visa document checklist',
      'avatar': 'TM',
    },
    {
      'name': 'Bilal Ahmed',
      'phone': '+91 95432 10987',
      'package': 'Premium Umrah – 20 Days',
      'time': '05:45 PM Today',
      'status': 'Follow-up',
      'notes': 'Callback regarding infant discount',
      'avatar': 'BA',
    },
  ];

  Future<void> _rescheduleItem(Map<String, dynamic> item) async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 90)),
    );
    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (pickedTime == null || !mounted) return;

    final formattedTime = pickedTime.format(context);
    final formattedDate =
        "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";

    setState(() {
      item['time'] = "$formattedDate at $formattedTime";
    });

    await showAnimatedConfirmationModal(
      context,
      title: 'Call-back Rescheduled! 📅',
      message:
          'Successfully rescheduled call-back for ${item['name']} to $formattedDate at $formattedTime.',
      icon: Icons.event_available_rounded,
      iconColor: const Color(0xFFD97706),
      primaryColor: const Color(0xFFD97706),
      buttonText: 'Got It',
    );
  }

  void _markNotInterested(int index, Map<String, dynamic> item) {
    showAnimatedConfirmationModal(
      context,
      title: 'Moved to Closed Enquiries 📁',
      message:
          '${item['name']} has been marked as not interested and archived under closed enquiries.',
      icon: Icons.archive_rounded,
      iconColor: const Color(0xFFDC2626),
      primaryColor: const Color(0xFFDC2626),
      buttonText: 'Done',
      onConfirm: () {
        setState(() {
          _callbacks.removeAt(index);
        });
      },
    );
  }

  void _moveToLead(int index, Map<String, dynamic> item) {
    showAnimatedConfirmationModal(
      context,
      title: 'Moved to Active Leads! 🎉',
      message:
          'Great news! ${item['name']} has been converted into an active lead for agency follow-up.',
      icon: Icons.person_add_alt_1_rounded,
      iconColor: const Color(0xFF16A34A),
      primaryColor: const Color(0xFF16A34A),
      buttonText: 'View Active Leads',
      onConfirm: () {
        setState(() {
          _callbacks.removeAt(index);
        });
      },
    );
  }

  void _makePhoneCall(Map<String, dynamic> item) {
    showAnimatedConfirmationModal(
      context,
      title: 'Connecting Call... 📞',
      message: 'Initiating phone call to ${item['name']} at ${item['phone']}.',
      icon: Icons.phone_forwarded_rounded,
      iconColor: const Color(0xFF16A34A),
      primaryColor: const Color(0xFF16A34A),
      buttonText: 'Close',
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredList = _callbacks.where((c) {
      final nameMatches = c['name']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
      final packageMatches = c['package']
          .toString()
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());

      if (_selectedFilter == 'Urgent') {
        return (nameMatches || packageMatches) && c['status'] == 'Urgent';
      } else if (_selectedFilter == 'Scheduled') {
        return (nameMatches || packageMatches) && c['status'] == 'Scheduled';
      }
      return nameMatches || packageMatches;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar
            Container(
              color: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Color(0xFF0F172A)),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Scheduled Call-backs (${_callbacks.length})',
                    style: const TextStyle(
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
              color: Colors.white,
              child: Column(
                children: [
                  TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: 'Search pilgrim name or package...',
                      prefixIcon:
                          const Icon(Icons.search, color: Color(0xFF16A34A)),
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _buildFilterChip('All Today'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Urgent'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Scheduled'),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: filteredList.isEmpty
                  ? const Center(
                      child: Text('No call-backs found.',
                          style: TextStyle(color: Color(0xFF64748B))),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(14),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        final isUrgent = item['status'] == 'Urgent';

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                            side: BorderSide(
                              color: isUrgent
                                  ? const Color(0xFFFCA5A5)
                                  : const Color(0xFF86EFAC),
                              width: 1.2,
                            ),
                          ),
                          elevation: 2,
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Top Header Row with Avatar, Name, Package, Scheduled Time, & Call Button Top Right
                                Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: isUrgent
                                          ? const Color(0xFFFEE2E2)
                                          : const Color(0xFFDCFCE7),
                                      child: Text(
                                        item['avatar'],
                                        style: TextStyle(
                                          color: isUrgent
                                              ? const Color(0xFFDC2626)
                                              : const Color(0xFF15803D),
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item['name'],
                                            style: const TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          Text(
                                            item['package'],
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF475569),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    // Scheduled Time Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isUrgent
                                            ? const Color(0xFFFEF2F2)
                                            : const Color(0xFFF0FDF4),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isUrgent
                                              ? const Color(0xFFFECACA)
                                              : const Color(0xFFBBF7D0),
                                        ),
                                      ),
                                      child: Text(
                                        item['time'],
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: isUrgent
                                              ? const Color(0xFFB91C1C)
                                              : const Color(0xFF15803D),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Call Button Top Right Corner
                                    Material(
                                      color: const Color(0xFF16A34A),
                                      shape: const CircleBorder(),
                                      elevation: 2,
                                      child: InkWell(
                                        customBorder: const CircleBorder(),
                                        onTap: () => _makePhoneCall(item),
                                        child: const Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Icon(Icons.call_rounded,
                                              color: Colors.white, size: 18),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.notes_rounded,
                                          size: 16, color: Color(0xFF64748B)),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          item['notes'],
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF334155)),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                // Bottom Action Buttons: Reschedule, Not Interested, Move to Lead
                                Row(
                                  children: [
                                    // 1. Reschedule Button
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _rescheduleItem(item),
                                        icon: const Icon(
                                            Icons.event_repeat_rounded,
                                            size: 14,
                                            color: Color(0xFFD97706)),
                                        label: const Text('Reschedule',
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFFD97706))),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 10),
                                          side: const BorderSide(
                                              color: Color(0xFFFDE68A)),
                                          backgroundColor:
                                              const Color(0xFFFFFBEB),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),

                                    // 2. Not Interested Button
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: () =>
                                            _markNotInterested(index, item),
                                        icon: const Icon(
                                            Icons.block_rounded,
                                            size: 14,
                                            color: Color(0xFFDC2626)),
                                        label: const Text('Not Interested',
                                            style: TextStyle(
                                                fontSize: 11,
                                                color: Color(0xFFDC2626))),
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 10),
                                          side: const BorderSide(
                                              color: Color(0xFFFECACA)),
                                          backgroundColor:
                                              const Color(0xFFFEF2F2),
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(10)),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),

                                    // 3. Move to Lead Button
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        onPressed: () =>
                                            _moveToLead(index, item),
                                        icon: const Icon(
                                            Icons.person_add_alt_1_rounded,
                                            size: 14),
                                        label: const Text('Move to Lead',
                                            style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold)),
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 4, vertical: 10),
                                          backgroundColor:
                                              const Color(0xFF16A34A),
                                          foregroundColor: Colors.white,
                                          elevation: 1,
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

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFFDCFCE7),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF15803D) : const Color(0xFF475569),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (val) {
        if (val) setState(() => _selectedFilter = label);
      },
    );
  }
}
