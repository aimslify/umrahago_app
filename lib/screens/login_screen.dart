import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/user_role.dart';
import '../widgets/animated_touch_card.dart';
import '../widgets/crescent_mosque_logo.dart';
import '../widgets/kaaba_background_painter.dart';
import 'main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  final UserRole initialRole;

  const LoginScreen({super.key, this.initialRole = UserRole.pilgrimUser});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late UserRole _selectedRole;
  bool _isSignUpMode = false;

  final _formKey = GlobalKey<FormState>();
  final _mobileEmailController =
      TextEditingController(text: '+91 98765 43210');
  final _passwordController = TextEditingController(text: '123456');
  final _fullNameController = TextEditingController();
  final _agencyNameController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;

  // Animation Controllers
  late AnimationController _entranceController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _selectedRole = widget.initialRole;

    // Entrance Fade & Slide Animation Setup
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    ));

    // Ambient Logo Pulse Animation Setup
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _pulseController.dispose();
    _mobileEmailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _agencyNameController.dispose();
    super.dispose();
  }

  void _handleLoginSubmit() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      Future.delayed(const Duration(milliseconds: 1000), () {
        if (mounted) {
          setState(() => _isLoading = false);

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => MainNavigationScreen(
                initialRole: _selectedRole,
              ),
            ),
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: const Color(0xFF041A13),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // 1. Deep Royal Emerald Night Sky Background
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF041A13),
                  Color(0xFF07271D),
                  Color(0xFF0B3B2C),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 2. Kaaba Illustration Custom Painter Layer
          CustomPaint(
            painter: KaabaBackgroundPainter(),
          ),

          // 3. Translucent Royal Atmosphere Gradient Overlay
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF041A13).withOpacity(0.90),
                  const Color(0xFF07271D).withOpacity(0.85),
                  Colors.black.withOpacity(0.75),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),

          // 4. Main Royal Login Content with Entrance Animation
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: SlideTransition(
                position: _slideAnimation,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),

                      // Animated Glowing Crescent Mosque Logo & Title
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color:
                                    const Color(0xFFD4AF37).withOpacity(0.35),
                                blurRadius: 28,
                                spreadRadius: 4,
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              CrescentMosqueLogo(size: 54),
                              SizedBox(width: 12),
                              Text(
                                'UmrahaGo',
                                style: TextStyle(
                                  color: Color(0xFFFFF0A5),
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.0,
                                  shadows: [
                                    Shadow(
                                      color: Color(0xFFD4AF37),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Your Sacred Journey • Our Royal Commitment',
                        style: TextStyle(
                          color: Color(0xFFD4AF37),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),

                      const SizedBox(height: 26),

                      // Dual User Role Selector Segment Switcher
                      Container(
                        width: screenWidth,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.10),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: const Color(0xFFD4AF37).withOpacity(0.50),
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.20),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Pilgrim User Button Segment
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() => _selectedRole =
                                      UserRole.pilgrimUser);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                  decoration: BoxDecoration(
                                    gradient: _selectedRole ==
                                            UserRole.pilgrimUser
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFFFFF0A5),
                                              Color(0xFFEAA72A),
                                              Color(0xFFD4AF37),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                    color: _selectedRole == UserRole.pilgrimUser
                                        ? null
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: _selectedRole ==
                                            UserRole.pilgrimUser
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFFD4AF37)
                                                  .withOpacity(0.40),
                                              blurRadius: 8,
                                            )
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.person_rounded,
                                        size: 18,
                                        color: _selectedRole ==
                                                UserRole.pilgrimUser
                                            ? const Color(0xFF07271D)
                                            : Colors.white70,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Pilgrim Portal',
                                        style: TextStyle(
                                          color: _selectedRole ==
                                                  UserRole.pilgrimUser
                                              ? const Color(0xFF07271D)
                                              : Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            // Travel Agent Partner Segment
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() => _selectedRole =
                                      UserRole.travelAgent);
                                },
                                borderRadius: BorderRadius.circular(14),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 11),
                                  decoration: BoxDecoration(
                                    gradient: _selectedRole ==
                                            UserRole.travelAgent
                                        ? const LinearGradient(
                                            colors: [
                                              Color(0xFFFFF0A5),
                                              Color(0xFFEAA72A),
                                              Color(0xFFD4AF37),
                                            ],
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                          )
                                        : null,
                                    color: _selectedRole == UserRole.travelAgent
                                        ? null
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: _selectedRole ==
                                            UserRole.travelAgent
                                        ? [
                                            BoxShadow(
                                              color: const Color(0xFFD4AF37)
                                                  .withOpacity(0.40),
                                              blurRadius: 8,
                                            )
                                          ]
                                        : null,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.business_center_rounded,
                                        size: 18,
                                        color: _selectedRole ==
                                                UserRole.travelAgent
                                            ? const Color(0xFF07271D)
                                            : Colors.white70,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Agent Partner',
                                        style: TextStyle(
                                          color: _selectedRole ==
                                                  UserRole.travelAgent
                                              ? const Color(0xFF07271D)
                                              : Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 22),

                      // Royal Glassmorphism Form Container Card
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFD4AF37).withOpacity(0.40),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.35),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Form(
                              key: _formKey,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                child: Column(
                                  key: ValueKey(
                                      '${_selectedRole.name}_$_isSignUpMode'),
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          _isSignUpMode
                                              ? (_selectedRole ==
                                                      UserRole.travelAgent
                                                  ? 'Register Agency Account'
                                                  : 'Create Pilgrim Account')
                                              : (_selectedRole ==
                                                      UserRole.travelAgent
                                                  ? 'Partner Portal Login'
                                                  : 'Welcome Back, Pilgrim'),
                                          style: const TextStyle(
                                            color: Color(0xFF064E3B),
                                            fontSize: 19,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFFEF3C7),
                                            borderRadius:
                                                BorderRadius.circular(8),
                                            border: Border.all(
                                                color: const Color(0xFFFDE68A)),
                                          ),
                                          child: Text(
                                            _selectedRole ==
                                                    UserRole.travelAgent
                                                ? 'AGENT'
                                                : 'PILGRIM',
                                            style: const TextStyle(
                                              color: Color(0xFFB45309),
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _isSignUpMode
                                          ? 'Fill in your details to get started with UmrahaGo'
                                          : 'Enter your registered credentials to continue',
                                      style: const TextStyle(
                                          color: Color(0xFF64756A),
                                          fontSize: 12),
                                    ),

                                    const SizedBox(height: 20),

                                    if (_isSignUpMode) ...[
                                      TextFormField(
                                        controller: _fullNameController,
                                        style: const TextStyle(
                                            fontSize: 13,
                                            color: Color(0xFF173B2B)),
                                        decoration: _buildInputDecoration(
                                          label: 'Full Name',
                                          icon: Icons.person_outline_rounded,
                                        ),
                                        validator: (val) =>
                                            val == null || val.isEmpty
                                                ? 'Please enter your name'
                                                : null,
                                      ),
                                      const SizedBox(height: 14),

                                      if (_selectedRole ==
                                          UserRole.travelAgent) ...[
                                        TextFormField(
                                          controller: _agencyNameController,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF173B2B)),
                                          decoration: _buildInputDecoration(
                                            label: 'Agency Name',
                                            icon: Icons.business_outlined,
                                          ),
                                          validator: (val) =>
                                              val == null || val.isEmpty
                                                  ? 'Please enter agency name'
                                                  : null,
                                        ),
                                        const SizedBox(height: 14),
                                      ],
                                    ],

                                    // Mobile or Email Input
                                    TextFormField(
                                      controller: _mobileEmailController,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF173B2B)),
                                      decoration: _buildInputDecoration(
                                        label: 'Mobile Number or Email',
                                        icon: Icons.phone_android_rounded,
                                      ),
                                      validator: (val) =>
                                          val == null || val.isEmpty
                                              ? 'Please enter mobile or email'
                                              : null,
                                    ),

                                    const SizedBox(height: 14),

                                    // Password Input
                                    TextFormField(
                                      controller: _passwordController,
                                      obscureText: _obscurePassword,
                                      style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF173B2B)),
                                      decoration: _buildInputDecoration(
                                        label: 'Password',
                                        icon: Icons.lock_outline_rounded,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _obscurePassword
                                                ? Icons.visibility_off_outlined
                                                : Icons.visibility_outlined,
                                            color: const Color(0xFF064E3B),
                                            size: 20,
                                          ),
                                          onPressed: () {
                                            setState(() => _obscurePassword =
                                                !_obscurePassword);
                                          },
                                        ),
                                      ),
                                      validator: (val) =>
                                          val == null || val.length < 6
                                              ? 'Password must be at least 6 characters'
                                              : null,
                                    ),

                                    if (!_isSignUpMode) ...[
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: TextButton(
                                          onPressed: () {},
                                          child: const Text(
                                            'Forgot Password?',
                                            style: TextStyle(
                                              color: Color(0xFFB45309),
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ] else
                                      const SizedBox(height: 20),

                                    // Login / Sign Up 3D Metallic Gold Button
                                    AnimatedTouchCard(
                                      onTap: _isLoading
                                          ? () {}
                                          : _handleLoginSubmit,
                                      child: SizedBox(
                                        width: double.infinity,
                                        height: 50,
                                        child: ElevatedButton(
                                          onPressed: _isLoading
                                              ? null
                                              : _handleLoginSubmit,
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF064E3B),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                            elevation: 4,
                                            shadowColor: const Color(0xFF064E3B)
                                                .withOpacity(0.40),
                                          ),
                                          child: _isLoading
                                              ? const SizedBox(
                                                  width: 24,
                                                  height: 24,
                                                  child:
                                                      CircularProgressIndicator(
                                                    color: Color(0xFFD4AF37),
                                                    strokeWidth: 2.5,
                                                  ),
                                                )
                                              : Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      _isSignUpMode
                                                          ? Icons
                                                              .how_to_reg_rounded
                                                          : Icons
                                                              .login_rounded,
                                                      color: const Color(
                                                          0xFFD4AF37),
                                                      size: 20,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      _isSignUpMode
                                                          ? 'Create Account'
                                                          : 'Login to Portal',
                                                      style: const TextStyle(
                                                        fontSize: 15.5,
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        letterSpacing: 0.3,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ),
                                    ),

                                    const SizedBox(height: 16),

                                    // Toggle Sign In / Sign Up Mode
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          _isSignUpMode
                                              ? 'Already have an account?'
                                              : "Don't have an account?",
                                          style: const TextStyle(
                                            color: Color(0xFF64756A),
                                            fontSize: 13,
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            setState(() => _isSignUpMode =
                                                !_isSignUpMode);
                                          },
                                          child: Text(
                                            _isSignUpMode ? 'Login' : 'Sign Up',
                                            style: const TextStyle(
                                              color: Color(0xFF064E3B),
                                              fontSize: 13,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Demo Credentials Info Card
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF8EB),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFDE68A)),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.10),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.stars_rounded,
                                color: Color(0xFFD4AF37), size: 20),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Demo Credentials Loaded • Tap Login to Explore Portal',
                                style: TextStyle(
                                  color: Color(0xFF78350F),
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF64756A), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF064E3B), width: 1.8),
      ),
    );
  }
}
