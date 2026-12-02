import 'package:flutter/material.dart';
import '../models/user_role.dart';
import 'main_navigation_screen.dart';

class AppOnboardingScreen extends StatefulWidget {
  const AppOnboardingScreen({super.key});

  @override
  State<AppOnboardingScreen> createState() => _AppOnboardingScreenState();
}

class _AppOnboardingScreenState extends State<AppOnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _onboardingData = [
    {
      'title': 'Plan Your\nUmrah Journey',
      'subtitle':
          'Discover curated Umrah packages\nthat suit your needs and budget.',
      'image': 'assets/images/onboarding_1.png',
    },
    {
      'title': 'Connect with\nTrusted Agents',
      'subtitle':
          'Get connected to verified and\nreliable Umrah travel agents with ease.',
      'image': 'assets/images/onboarding_2.png',
    },
    {
      'title': 'Exclusive\nPackages & Offers',
      'subtitle':
          'Enjoy the best Umrah packages,\nseasonal deals, and special offers\nall in one place.',
      'image': 'assets/images/onboarding_3.png',
    },
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _navigateToMain({UserRole role = UserRole.pilgrimUser}) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(initialRole: role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7F2), // Warm Creamy Ivory Background
      body: SafeArea(
        top: true,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              const SizedBox(height: 8),

              // 1. Flexible Hero Image Area (Flex: 5 - Adaptive on all devices below SafeArea)
              Expanded(
                flex: 5,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _onboardingData.length,
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  itemBuilder: (context, index) {
                    final item = _onboardingData[index];
                    return Image.asset(
                      item['image']!,
                      fit: BoxFit.contain, // Clean original image without elevated box
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                        color: const Color(0xFF064E3B),
                        child: const Center(
                          child: Icon(
                            Icons.mosque,
                            color: Color(0xFFD4AF37),
                            size: 80,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // 2. Flexible Slide Title, Subtitle & Dots Area (Flex: 3)
              Expanded(
                flex: 3,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _onboardingData[_currentPage]['title']!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF043829), // Rich Deep Emerald Highlight
                          fontSize: 29, // Enlarged Title
                          fontWeight: FontWeight.w800, // Extra Bold (800)
                          height: 1.15,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      _onboardingData[_currentPage]['subtitle']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFF556B60),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Dots Indicator
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _onboardingData.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 8,
                          width: _currentPage == index ? 22 : 8,
                          decoration: BoxDecoration(
                            color: _currentPage == index
                                ? const Color(0xFF064E3B)
                                : const Color(0xFFD1D5DB),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 3. Bottom Action Row (Skip on Left, 3D Glossy Bubble Effect Capsule Button on Right)
              Padding(
                padding: const EdgeInsets.only(bottom: 16, top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Skip Text Button
                    TextButton(
                      onPressed: () => _navigateToMain(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                      child: const Text(
                        'Skip',
                        style: TextStyle(
                          color: Color(0xFF064E3B),
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    // 3D Glossy Bubble Effect Capsule Button (Royal Emerald + Metallic Gold Ring)
                    _build3DBubbleButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 3D GLOSSY BUBBLE EFFECT CAPSULE BUTTON
  Widget _build3DBubbleButton() {
    final isLast = _currentPage == _onboardingData.length - 1;

    return Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFFD4AF37), // Metallic Gold Ring Border
          width: 1.8,
        ),
        boxShadow: [
          // 3D Bottom Bubble Shadow Glow
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.40),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
          BoxShadow(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.25),
            blurRadius: 6,
            offset: const Offset(0, -1),
          ),
        ],
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0D7A5D),
            Color(0xFF064E3B),
            Color(0xFF032B20),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (_currentPage < _onboardingData.length - 1) {
              _pageController.nextPage(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeInOut,
              );
            } else {
              _navigateToMain();
            }
          },
          borderRadius: BorderRadius.circular(30),
          child: Stack(
            children: [
              // Top Glossy Reflection Overlay
              Positioned(
                top: 0,
                left: 12,
                right: 12,
                height: 18,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                    gradient: LinearGradient(
                      colors: [
                        Colors.white.withValues(alpha: 0.35),
                        Colors.white.withValues(alpha: 0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),

              // Button Text & Trailing Icon
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isLast ? 'Get Started  ' : 'Next  ',
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 0.3,
                        shadows: [
                          Shadow(
                            color: Colors.black38,
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
