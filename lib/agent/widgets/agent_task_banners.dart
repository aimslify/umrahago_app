import 'package:flutter/material.dart';
import '../../widgets/animated_touch_card.dart';

/// Today's Task Panel with Dark Header & Watermark Sub-Cards
class TodaysTaskBannerCard extends StatelessWidget {
  final VoidCallback? onCallbacksTap;
  final VoidCallback? onActionDocsTap;
  final VoidCallback? onPaymentDueTap;

  const TodaysTaskBannerCard({
    super.key,
    this.onCallbacksTap,
    this.onActionDocsTap,
    this.onPaymentDueTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF86EFAC), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header Title Row with Dark Green Background & White Text
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF059669), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22059669),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.event_available_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Today's Tasks",
                        style: TextStyle(
                          color: Colors.white, // Dark Header with White Text
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Total Tasks Count Pill Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35)),
                  ),
                  child: const Text(
                    '20 Total',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // 3 Sub-Task Cards with Text Above Numbers & Watermark Icons
          Row(
            children: [
              // Sub-task 1: Call-backs
              Expanded(
                child: _TaskSubItemCard(
                  title: 'Call-backs',
                  count: '12',
                  icon: Icons.phone_rounded,
                  iconColor: const Color(0xFF16A34A),
                  bgColor: const Color(0xFFF0FDF4),
                  borderColor: const Color(0xFFBBF7D0),
                  badgeColor: const Color(0xFFDCFCE7),
                  badgeTextColor: const Color(0xFF15803D),
                  onTap: onCallbacksTap,
                ),
              ),

              const SizedBox(width: 6),

              // Sub-task 2: Action Docs
              Expanded(
                child: _TaskSubItemCard(
                  title: 'Action Docs',
                  count: '5',
                  icon: Icons.assignment_outlined,
                  iconColor: const Color(0xFF2563EB),
                  bgColor: const Color(0xFFEFF6FF),
                  borderColor: const Color(0xFFBFDBFE),
                  badgeColor: const Color(0xFFDBEAFE),
                  badgeTextColor: const Color(0xFF1D4ED8),
                  onTap: onActionDocsTap,
                ),
              ),

              const SizedBox(width: 6),

              // Sub-task 3: Payment Due
              Expanded(
                child: _TaskSubItemCard(
                  title: 'Payment Due',
                  count: '3',
                  icon: Icons.monetization_on_rounded,
                  iconColor: const Color(0xFFD97706),
                  bgColor: const Color(0xFFFFFBEB),
                  borderColor: const Color(0xFFFDE68A),
                  badgeColor: const Color(0xFFFEF3C7),
                  badgeTextColor: const Color(0xFFB45309),
                  onTap: onPaymentDueTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Action Required Panel with Dark Amber Header & Watermark Sub-Cards
class ActionRequiredBannerCard extends StatelessWidget {
  final VoidCallback? onPendingTap;
  final VoidCallback? onActionTap;
  final VoidCallback? onOverdueTap;

  const ActionRequiredBannerCard({
    super.key,
    this.onPendingTap,
    this.onActionTap,
    this.onOverdueTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFDBA74), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFF59E0B).withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header Title Row with Dark Amber Background & White Text
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFD97706), Color(0xFFB45309)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x22D97706),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.20),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.bolt_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Action Required',
                        style: TextStyle(
                          color: Colors.white, // Dark Header with White Text
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),

                // Priority Items Pill Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35)),
                  ),
                  child: const Text(
                    '25 Priority',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // 3 Sub-Task Cards with Text Above Numbers & Watermark Icons
          Row(
            children: [
              // Sub-task 1: Pending
              Expanded(
                child: _TaskSubItemCard(
                  title: 'Pending',
                  count: '14',
                  icon: Icons.access_time_rounded,
                  iconColor: const Color(0xFF7C3AED),
                  bgColor: const Color(0xFFF5F3FF),
                  borderColor: const Color(0xFFDDD6FE),
                  badgeColor: const Color(0xFFEDE9FE),
                  badgeTextColor: const Color(0xFF6D28D9),
                  onTap: onPendingTap,
                ),
              ),

              const SizedBox(width: 6),

              // Sub-task 2: Operational Action
              Expanded(
                child: _TaskSubItemCard(
                  title: 'Action',
                  count: '6',
                  icon: Icons.refresh_rounded,
                  iconColor: const Color(0xFF2563EB),
                  bgColor: const Color(0xFFEFF6FF),
                  borderColor: const Color(0xFFBFDBFE),
                  badgeColor: const Color(0xFFDBEAFE),
                  badgeTextColor: const Color(0xFF1D4ED8),
                  onTap: onActionTap,
                ),
              ),

              const SizedBox(width: 6),

              // Sub-task 3: Overdue
              Expanded(
                child: _TaskSubItemCard(
                  title: 'Overdue',
                  count: '5',
                  icon: Icons.warning_amber_rounded,
                  iconColor: const Color(0xFFDC2626),
                  bgColor: const Color(0xFFFEF2F2),
                  borderColor: const Color(0xFFFECACA),
                  badgeColor: const Color(0xFFFEE2E2),
                  badgeTextColor: const Color(0xFFB91C1C),
                  onTap: onOverdueTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Sub-Task Card with Text Above Number & Semi-Transparent Watermark Icon
class _TaskSubItemCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color borderColor;
  final Color badgeColor;
  final Color badgeTextColor;
  final VoidCallback? onTap;

  const _TaskSubItemCard({
    required this.title,
    required this.count,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.borderColor,
    required this.badgeColor,
    required this.badgeTextColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedTouchCard(
      onTap: onTap ?? () {},
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.1),
          boxShadow: [
            BoxShadow(
              color: iconColor.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Center-Right Semi-Transparent Watermark Icon (like Active Package Overview)
            Positioned(
              right: 2,
              top: 0,
              bottom: 0,
              child: Center(
                child: Opacity(
                  opacity: 0.16,
                  child: Icon(icon, size: 34, color: iconColor),
                ),
              ),
            ),

            // Center Column: Text ABOVE the Numbers
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // 1. Text / Title Tag Badge ABOVE the Number
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 5.5, vertical: 1.8),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: badgeTextColor,
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // 2. Large Number / Count BELOW the Text
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      count,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
