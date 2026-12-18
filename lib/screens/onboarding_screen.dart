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

                    // Simple & Elegant Flat Next Button
                    _buildNextButton(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Simple & Elegant Flat Next Button (Rich Emerald, Flat Design)
  Widget _buildNextButton() {
    final isLast = _currentPage == _onboardingData.length - 1;

    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B),
        borderRadius: BorderRadius.circular(24),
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
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isLast ? 'Get Started' : 'Next',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
