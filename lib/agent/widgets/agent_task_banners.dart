import 'package:flutter/material.dart';
import '../../widgets/animated_touch_card.dart';

/// Today's Task Clean Panel Widget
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
            color: const Color(0xFF10B981).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header: Icon + Title + Total Task Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.event_available_rounded,
                        color: Color(0xFF15803D),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        "Today's Tasks",
                        style: TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Total Tasks Count Pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: const Text(
                  '20 Total',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // 3 Short & Sweet Interactive Sub-Task Cards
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

/// Action Required Clean Panel Widget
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
            color: const Color(0xFFF59E0B).withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2.5),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8.5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header: Icon + Title + Priority Pill
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: Color(0xFFD97706),
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Action Required',
                        style: TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              // Priority Items Pill
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFBEB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: const Text(
                  '25 Priority',
                  style: TextStyle(
                    color: Color(0xFFB45309),
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // 3 Short & Sweet Interactive Sub-Task Cards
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
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: iconColor.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 1.5),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Centered Compact Circle Icon Sphere
            Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 2,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
              child: Icon(icon, color: iconColor, size: 15),
            ),

            const SizedBox(height: 3),

            // Centered Count Number
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                count,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFF0F172A),
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
              ),
            ),

            const SizedBox(height: 2),

            // Centered Title Tag Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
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
          ],
        ),
      ),
    );
  }
}
