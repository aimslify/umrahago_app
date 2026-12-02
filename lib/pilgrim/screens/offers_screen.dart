import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_touch_card.dart';
import '../../widgets/three_d_dual_color_button.dart';
import '../../widgets/umrah_app_bar.dart';

class OffersScreen extends StatelessWidget {
  const OffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          // Top Bar
          UmrahAppBar(
            currentLocation: 'Bengaluru, India',
            onLocationTap: () {},
            onNotificationTap: () {},
            notificationCount: 3,
          ),

          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Title
                    const Text(
                      'Exclusive Offers',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Save More on Your Blessed Journey',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Big Arch Promo Banner
                    _buildArchPromoBanner(context),

                    const SizedBox(height: 24),

                    // Section Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        Text(
                          'Our Offers',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'View All ➔',
                          style: TextStyle(
                            color: AppColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Offer 1: Family Package
                    _buildOfferCard(
                      context,
                      title: 'Family Package',
                      subtitle: 'Up to 15% Off',
                      imageUrl:
                          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=400',
                    ),

                    const SizedBox(height: 12),

                    // Offer 2: Group Booking
                    _buildOfferCard(
                      context,
                      title: 'Group Booking',
                      subtitle: 'Special Discount',
                      imageUrl:
                          'https://images.unsplash.com/photo-1564769625905-50e93615e769?q=80&w=400',
                    ),

                    const SizedBox(height: 80), // Space for nav bar
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArchPromoBanner(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF041A13),
            Color(0xFF064E3B),
            Color(0xFF07271D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.30),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '20% OFF',
                style: TextStyle(
                  color: Color(0xFFFFF0A5),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                  shadows: [
                    Shadow(
                      color: AppColors.royalGold,
                      blurRadius: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                'on Your First Booking',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: 130,
                child: ThreeDDualColorButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: AppColors.primary,
                        content: Text('Promo Code 20% OFF Applied!'),
                      ),
                    );
                  },
                  text: 'Book Now ➔',
                  height: 42,
                  lightColor: const Color(0xFFFFF0A5),
                  darkColor: const Color(0xFFEAA72A),
                  darkBaseColor: const Color(0xFFB45309),
                  textColor: const Color(0xFF07271D),
                ),
              ),
            ],
          ),

          // Gift Box Icon / Graphic on Right
          Positioned(
            right: 0,
            bottom: 0,
            top: 0,
            child: Icon(
              Icons.card_giftcard_rounded,
              color: AppColors.royalGold.withValues(alpha: 0.85),
              size: 80,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required String imageUrl,
  }) {
    return AnimatedTouchCard(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.primary,
            content: Text('Selected $title'),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image Thumbnail
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(18)),
              child: Image.network(
                imageUrl,
                width: 90,
                height: 80,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios_rounded,
                color: AppColors.textSecondary, size: 16),
            const SizedBox(width: 14),
          ],
        ),
      ),
    );
  }
}
