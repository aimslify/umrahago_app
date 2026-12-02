import 'package:flutter/material.dart';

/// Reusable Standardized Shimmer Skeleton Box
class ShimmerSkeleton extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;
  final Color baseColor;
  final Color highlightColor;

  const ShimmerSkeleton({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 12.0,
    this.baseColor = const Color(0xFFE2E8F0),
    this.highlightColor = const Color(0xFFF8FAFC),
  });

  @override
  State<ShimmerSkeleton> createState() => _ShimmerSkeletonState();
}

class _ShimmerSkeletonState extends State<ShimmerSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();

    _animation = Tween<double>(begin: -2.0, end: 2.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value - 1.0, 0),
              end: Alignment(_animation.value + 1.0, 0),
              colors: [
                widget.baseColor,
                widget.highlightColor,
                widget.baseColor,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Standardized Package Card Shimmer Loader Skeleton
class PackageCardShimmer extends StatelessWidget {
  const PackageCardShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner Image Skeleton
          const ShimmerSkeleton(
            width: double.infinity,
            height: 140,
            borderRadius: 14,
          ),
          const SizedBox(height: 12),

          // Title & Badge Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerSkeleton(width: 160, height: 18, borderRadius: 6),
              ShimmerSkeleton(width: 70, height: 20, borderRadius: 8),
            ],
          ),
          const SizedBox(height: 8),

          // City & Duration Row
          const ShimmerSkeleton(width: 120, height: 14, borderRadius: 4),
          const SizedBox(height: 12),

          // 4-Tile Spec Grid Skeleton
          Row(
            children: const [
              Expanded(
                  child: ShimmerSkeleton(
                      width: double.infinity, height: 38, borderRadius: 8)),
              SizedBox(width: 6),
              Expanded(
                  child: ShimmerSkeleton(
                      width: double.infinity, height: 38, borderRadius: 8)),
              SizedBox(width: 6),
              Expanded(
                  child: ShimmerSkeleton(
                      width: double.infinity, height: 38, borderRadius: 8)),
            ],
          ),
          const SizedBox(height: 12),

          // Price & View Details Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerSkeleton(width: 100, height: 22, borderRadius: 6),
              ShimmerSkeleton(width: 110, height: 38, borderRadius: 10),
            ],
          ),
        ],
      ),
    );
  }
}

/// Standardized Agent Dashboard 3-Card Metrics Shimmer Skeleton
class AgentMetricsShimmer extends StatelessWidget {
  const AgentMetricsShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: ShimmerSkeleton(
            width: double.infinity,
            height: 95,
            borderRadius: 16,
            baseColor: Color(0xFFFEF08A),
            highlightColor: Color(0xFFFEF9C3),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: ShimmerSkeleton(
            width: double.infinity,
            height: 95,
            borderRadius: 16,
            baseColor: Color(0xFFE0E7FF),
            highlightColor: Color(0xFFEEF2FF),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: ShimmerSkeleton(
            width: double.infinity,
            height: 95,
            borderRadius: 16,
            baseColor: Color(0xFFFFE0B2),
            highlightColor: Color(0xFFFFF3E0),
          ),
        ),
      ],
    );
  }
}

/// Standardized Departure Group Card Shimmer Skeleton
class DepartureGroupShimmer extends StatelessWidget {
  const DepartureGroupShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              ShimmerSkeleton(width: 180, height: 16, borderRadius: 6),
              ShimmerSkeleton(width: 60, height: 18, borderRadius: 6),
            ],
          ),
          const SizedBox(height: 8),
          const ShimmerSkeleton(width: 140, height: 12, borderRadius: 4),
          const SizedBox(height: 10),
          const ShimmerSkeleton(
              width: double.infinity, height: 10, borderRadius: 5),
        ],
      ),
    );
  }
}
