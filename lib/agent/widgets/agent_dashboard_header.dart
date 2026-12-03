import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/crescent_mosque_logo.dart';

/// Sliver Persistent Delegate for Collapsible Greeting Card & Sticky UmrahaGo App Bar
class AgentDashboardSliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String agentName;
  final double topPadding;
  final VoidCallback? onNotificationTap;
  final int notificationCount;

  AgentDashboardSliverHeaderDelegate({
    required this.agentName,
    required this.topPadding,
    this.onNotificationTap,
    this.notificationCount = 3,
  });

  @override
  double get maxExtent => 193.0 + topPadding;

  @override
  double get minExtent => 58.0 + topPadding;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    final totalRange = maxExtent - minExtent;
    final percent = (shrinkOffset / (totalRange > 0 ? totalRange : 1.0)).clamp(0.0, 1.0);

    return Container(
      color: const Color(0xFFFAF7F2), // Warm Cream Ivory Surface
      child: Stack(
        children: [
          // 1. Collapsible Assalamu Alaikum Banner (Positioned below top app bar, shrinks & fades out)
          Positioned(
            top: 58.0 + topPadding,
            left: 10,
            right: 10,
            height: (135.0 * (1.0 - percent)).clamp(0.0, 135.0),
            child: Opacity(
              opacity: (1.0 - percent * 1.6).clamp(0.0, 1.0),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: AgentGreetingBanner(agentName: agentName),
              ),
            ),
          ),

          // 2. Fixed & Sticky UmrahaGo App Bar (Pinned at top)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 58.0 + topPadding,
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFAF7F2).withValues(alpha: 0.96),
                border: Border(
                  bottom: BorderSide(
                    color: percent > 0.8
                        ? const Color(0xFFE5D5C5)
                        : Colors.transparent,
                    width: 1.0,
                  ),
                ),
              ),
              padding: EdgeInsets.only(
                top: topPadding > 0 ? topPadding : 4,
                bottom: 6,
                left: 12,
                right: 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Left: Hamburger Menu Icon in Circle
                  InkWell(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          backgroundColor: AppColors.primary,
                          content: Text('Menu Opened'),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE8DCCB)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.03),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.menu_rounded,
                        color: Color(0xFF064E3B),
                        size: 20,
                      ),
                    ),
                  ),

                  // Center: Crescent Mosque Logo + UmrahaGO Agent Title
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CrescentMosqueLogo(size: 32),
                      const SizedBox(width: 6),
                      RichText(
                        text: const TextSpan(
                          children: [
                            TextSpan(
                              text: 'UmrahaGO ',
                              style: TextStyle(
                                color: Color(0xFF064E3B), // Deep Emerald
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                            TextSpan(
                              text: 'Agent',
                              style: TextStyle(
                                color: Color(0xFFB45309), // Warm Metallic Gold
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Right: Bell Notification Icon with Red Badge Count
                  InkWell(
                    onTap: onNotificationTap,
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE8DCCB)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.notifications_none_rounded,
                            color: Color(0xFF064E3B),
                            size: 20,
                          ),
                        ),
                        if (notificationCount > 0)
                          Positioned(
                            right: 0,
                            top: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFFDC2626),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 1.5),
                              ),
                              constraints: const BoxConstraints(
                                minWidth: 15,
                                minHeight: 15,
                              ),
                              child: Text(
                                '$notificationCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                      ],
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

  @override
  bool shouldRebuild(covariant AgentDashboardSliverHeaderDelegate oldDelegate) {
    return oldDelegate.agentName != agentName ||
        oldDelegate.topPadding != topPadding ||
        oldDelegate.notificationCount != notificationCount;
  }
}

/// Glassmorphism Greeting Banner for Agent Dashboard
class AgentGreetingBanner extends StatelessWidget {
  final String agentName;

  const AgentGreetingBanner({
    super.key,
    required this.agentName,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final shortMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final monthShort = shortMonths[now.month - 1];
    final currentYear = now.year;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFAF7F2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5D5C5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Background Image Overlay on Right Side
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 165,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/makka.jpg',
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Container(color: AppColors.softGreen),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFFAF7F2),
                          const Color(0xFFFAF7F2).withValues(alpha: 0.75),
                          Colors.transparent,
                        ],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Left Greeting Content Column
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: SingleChildScrollView(
                physics: const NeverScrollableScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF86EFAC)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.verified_rounded,
                              color: Color(0xFF15803D), size: 11.5),
                          SizedBox(width: 4),
                          Text(
                            'Verified Agency Partner',
                            style: TextStyle(
                              color: Color(0xFF15803D),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),

                    const Text(
                      'Assalamu Alaikum,',
                      style: TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 1),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        agentName,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Here\'s your business overview for $monthShort $currentYear',
                      style: const TextStyle(
                        color: Color(0xFF475569),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 3D Animated Live Tag Widget
class Animated3DLiveTag extends StatefulWidget {
  const Animated3DLiveTag({super.key});

  @override
  State<Animated3DLiveTag> createState() => _Animated3DLiveTagState();
}

class _Animated3DLiveTagState extends State<Animated3DLiveTag>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.85, end: 1.25).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black, // Background in Black
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.40),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 3D Red Colored Dot Animating
          ScaleTransition(
            scale: _pulseAnimation,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const RadialGradient(
                  colors: [
                    Color(0xFFFF5252), // Bright 3D Red core
                    Color(0xFFDC2626), // Dark Red edge
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.85),
                    blurRadius: 6,
                    spreadRadius: 1.5,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          const Text(
            'LIVE',
            style: TextStyle(
              color: Colors.white, // Text in White
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}
