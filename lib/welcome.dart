import 'package:flutter/material.dart';
import 'dart:math' as math;

import 'onboarding.dart';
import 'login.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with TickerProviderStateMixin {
  static const Color primaryBlue = Color(0xFF1769E0);
  static const Color darkBlue = Color(0xFF0B2D5C);
  static const Color accentPurple = Color(0xFF6C5CE7);
  static const Color accentTeal = Color(0xFF00B4D8);

  late AnimationController _bgController;
  late AnimationController _entranceController;
  late AnimationController _floatController;
  late AnimationController _shimmerController;

  late Animation<double> _fadeIn;
  late Animation<Offset> _slideUp;
  late Animation<double> _logoScale;
  late Animation<double> _buildingFloat;
  late Animation<double> _shimmer;

  @override
  void initState() {
    super.initState();

    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    )..repeat(reverse: true);

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _fadeIn = CurvedAnimation(
      parent: _entranceController,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.1, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.5, curve: Curves.elasticOut),
      ),
    );

    _buildingFloat = Tween<double>(begin: -6, end: 6).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOut,
      ),
    );

    _shimmer = Tween<double>(begin: -1, end: 2).animate(
      CurvedAnimation(
        parent: _shimmerController,
        curve: Curves.easeInOut,
      ),
    );

    _entranceController.forward();
  }

  @override
  void dispose() {
    _bgController.dispose();
    _entranceController.dispose();
    _floatController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // Animated background
          _buildAnimatedBackground(size),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 26),
              child: Column(
                children: [
                  const SizedBox(height: 28),

                  // Logo
                  FadeTransition(
                    opacity: _fadeIn,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: _buildLogo(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title block
                  FadeTransition(
                    opacity: _fadeIn,
                    child: SlideTransition(
                      position: _slideUp,
                      child: _buildTitleBlock(),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Building illustration
                  Expanded(
                    child: FadeTransition(
                      opacity: _fadeIn,
                      child: SlideTransition(
                        position: _slideUp,
                        child: AnimatedBuilder(
                          animation: _buildingFloat,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, _buildingFloat.value),
                              child: child,
                            );
                          },
                          child: _buildBuildingCard(),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Feature chips
                  FadeTransition(
                    opacity: _fadeIn,
                    child: SlideTransition(
                      position: _slideUp,
                      child: _buildFeatureRow(),
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Shimmer CTA
                  FadeTransition(
                    opacity: _fadeIn,
                    child: _buildGetStartedButton(),
                  ),

                  const SizedBox(height: 16),

                  FadeTransition(
                    opacity: _fadeIn,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Color(0xFF12B76A),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Everything you need, in one place.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF98A2B3),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // ANIMATED BACKGROUND
  // ================================================================

  Widget _buildAnimatedBackground(Size size) {
    return AnimatedBuilder(
      animation: _bgController,
      builder: (context, _) {
        final t = _bgController.value;
        return Stack(
          children: [
            // Base gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF7FAFF),
                    Color(0xFFEDF4FF),
                    Colors.white,
                  ],
                ),
              ),
            ),
            // Big blue orb top-right
            Positioned(
              top: -size.width * 0.55 + (t * 40),
              right: -size.width * 0.35 + (t * 20),
              child: _orb(
                size.width * 1.05,
                primaryBlue.withValues(alpha: 0.10),
              ),
            ),
            // Purple orb left
            Positioned(
              top: size.height * 0.32 + (t * 30),
              left: -90,
              child: _orb(220, accentPurple.withValues(alpha: 0.07)),
            ),
            // Teal small orb
            Positioned(
              top: size.height * 0.18 - (t * 20),
              right: 30,
              child: _orb(90, accentTeal.withValues(alpha: 0.10)),
            ),
            // Light blue accent
            Positioned(
              bottom: -80 - (t * 20),
              left: size.width * 0.2,
              child: _orb(160, primaryBlue.withValues(alpha: 0.06)),
            ),
          ],
        );
      },
    );
  }

  Widget _orb(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  // ================================================================
  // LOGO
  // ================================================================

  Widget _buildLogo() {
    return Container(
      width: 96,
      height: 96,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryBlue, accentPurple],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.35),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
          BoxShadow(
            color: accentPurple.withValues(alpha: 0.20),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: const Stack(
        children: [
          Positioned(
            top: 8,
            right: 8,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Colors.white70,
              size: 16,
            ),
          ),
          Center(
            child: Icon(
              Icons.account_balance_rounded,
              size: 50,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // TITLE BLOCK
  // ================================================================

  Widget _buildTitleBlock() {
    return Column(
      children: [
        // Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: primaryBlue.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: primaryBlue.withValues(alpha: 0.18),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_rounded,
                size: 14,
                color: primaryBlue,
              ),
              SizedBox(width: 6),
              Text(
                'GOVERNMENT',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.2,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Main title with gradient
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [darkBlue, primaryBlue, accentPurple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: const Text(
            'System\nNavigator',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 34,
              height: 1.05,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
              color: Colors.white,
            ),
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Your trusted guide to government\n'
          'services, schemes & benefits.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.55,
            color: Color(0xFF68758A),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  // ================================================================
  // BUILDING CARD
  // ================================================================

  Widget _buildBuildingCard() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxHeight: 290),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF4F8FF),
            Color(0xFFE8F1FF),
            Color(0xFFF0F6FF),
          ],
        ),
        borderRadius: BorderRadius.circular(34),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.9),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.12),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Decorative rings
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.65),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 15,
            left: 15,
            child: Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Sparkle stars
          Positioned(
            top: 34,
            left: 44,
            child: Icon(
              Icons.star_rounded,
              size: 18,
              color: accentTeal.withValues(alpha: 0.5),
            ),
          ),
          Positioned(
            bottom: 40,
            right: 44,
            child: Icon(
              Icons.star_rounded,
              size: 14,
              color: accentPurple.withValues(alpha: 0.4),
            ),
          ),

          // Building illustration
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top blue bar
              Container(
                width: 190,
                height: 18,
                decoration: BoxDecoration(
                  color: primaryBlue,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 5),
              // Roof
              ClipPath(
                clipper: TriangleClipper(),
                child: Container(
                  width: 160,
                  height: 55,
                  color: darkBlue,
                ),
              ),
              // Pillars
              Container(
                width: 145,
                height: 95,
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 10,
                ),
                decoration: const BoxDecoration(color: Colors.white),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _pillar(),
                    _pillar(),
                    _pillar(),
                    _pillar(),
                  ],
                ),
              ),
              // Base
              Container(
                width: 175,
                height: 13,
                decoration: BoxDecoration(
                  color: primaryBlue,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _pillar() {
    return Container(
      width: 15,
      height: 65,
      decoration: BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }

  // ================================================================
  // FEATURE ROW (unique chips)
  // ================================================================

  Widget _buildFeatureRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _featureChip(
          icon: Icons.search_rounded,
          text: 'Find',
          color: primaryBlue,
          onTap: () => _goToLogin(),
        ),
        _featureChip(
          icon: Icons.description_rounded,
          text: 'Explore',
          color: accentPurple,
          onTap: () => _goToLogin(),
        ),
        _featureChip(
          icon: Icons.check_circle_rounded,
          text: 'Apply',
          color: accentTeal,
          onTap: () => _goToLogin(),
        ),
      ],
    );
  }

  Widget _featureChip({
    required IconData icon,
    required String text,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: 92,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: color.withValues(alpha: 0.15),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 21),
              ),
              const SizedBox(height: 7),
              Text(
                text,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _goToLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  // ================================================================
  // GET STARTED BUTTON (shimmer)
  // ================================================================

  Widget _buildGetStartedButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const OnboardingPage(),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primaryBlue, accentPurple],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: primaryBlue.withValues(alpha: 0.38),
                blurRadius: 24,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Shimmer sweep
              AnimatedBuilder(
                animation: _shimmer,
                builder: (context, _) {
                  return Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Transform.translate(
                        offset: Offset(
                          _shimmer.value * 300,
                          0,
                        ),
                        child: Container(
                          width: 80,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(alpha: 0.35),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                              stops: const [0.0, 0.5, 1.0],
                              transform: const GradientRotation(
                                math.pi / 4,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
              // Label
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Get Started',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.2,
                    ),
                  ),
                  SizedBox(width: 12),
                  Icon(Icons.arrow_forward_rounded, size: 22),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// TRIANGLE CLIPPER (unchanged)
// ================================================================

class TriangleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}