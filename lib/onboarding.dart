import 'package:flutter/material.dart';
import 'login.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController();

  int _currentPage = 0;

  final List<OnboardingData> _pages = [
    OnboardingData(
      title: 'Everything\nIn One Place',
      description:
          'Discover government schemes, services and essential information without searching through multiple websites.',
      icon: Icons.account_balance_rounded,
      label: 'GOVERNMENT SERVICES',
    ),
    OnboardingData(
      title: 'Know Your\nEligibility',
      description:
          'Check whether you qualify for a scheme and understand the requirements before you apply.',
      icon: Icons.fact_check_rounded,
      label: 'SMART ELIGIBILITY',
    ),
    OnboardingData(
      title: 'Apply With\nConfidence',
      description:
          'Find required documents, application steps and nearby offices to complete your application easily.',
      icon: Icons.verified_rounded,
      label: 'EASY APPLICATION',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    } else {
      _openLogin();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _skip() {
    _openLogin();
  }

  void _openLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ----------------------------------------------------------
            // TOP BAR
            // ----------------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Logo
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF3FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.account_balance_rounded,
                      color: Color(0xFF1769E0),
                      size: 24,
                    ),
                  ),

                  // Skip
                  TextButton(
                    onPressed: _skip,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF667085),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ----------------------------------------------------------
            // PAGE CONTENT
            // ----------------------------------------------------------
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildOnboardingPage(_pages[index], index);
                },
              ),
            ),

            // ----------------------------------------------------------
            // BOTTOM CONTROLS
            // ----------------------------------------------------------
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 25),
              child: Column(
                children: [
                  // Page indicator
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _pages.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 28 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? const Color(0xFF1769E0)
                              : const Color(0xFFD8E5F7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Navigation buttons
                  Row(
                    children: [
                      // Back button
                      if (_currentPage > 0)
                        GestureDetector(
                          onTap: _previousPage,
                          child: Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF2F6FC),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.arrow_back_rounded,
                              color: Color(0xFF344054),
                            ),
                          ),
                        )
                      else
                        const SizedBox(width: 56),

                      const SizedBox(width: 14),

                      // Main button
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton(
                            onPressed: _nextPage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1769E0),
                              foregroundColor: Colors.white,
                              elevation: 5,
                              shadowColor:
                                  const Color(0xFF1769E0).withValues(alpha: 0.25),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _currentPage == _pages.length - 1
                                      ? 'Get Started'
                                      : 'Continue',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 21,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // ONBOARDING SCREEN
  // ================================================================

  Widget _buildOnboardingPage(
    OnboardingData data,
    int index,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        children: [
          const SizedBox(height: 25),

          // ----------------------------------------------------------
          // ILLUSTRATION AREA
          // ----------------------------------------------------------
          Expanded(
            flex: 5,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFF4F8FF),
                    Color(0xFFE6F0FF),
                  ],
                ),
                borderRadius: BorderRadius.circular(35),
              ),
              child: Stack(
                children: [
                  // Decorative circles
                  Positioned(
                    top: 20,
                    left: 20,
                    child: _circle(55),
                  ),

                  Positioned(
                    bottom: 25,
                    right: 20,
                    child: _circle(75),
                  ),

                  Positioned(
                    top: 80,
                    right: 25,
                    child: _smallCircle(18),
                  ),

                  // Central illustration
                  Center(
                    child: _buildIllustration(data.icon, index),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          // ----------------------------------------------------------
          // LABEL
          // ----------------------------------------------------------
          Text(
            data.label,
            style: const TextStyle(
              color: Color(0xFF1769E0),
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(height: 12),

          // ----------------------------------------------------------
          // TITLE
          // ----------------------------------------------------------
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF0B2D5C),
              fontSize: 30,
              height: 1.12,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 14),

          // ----------------------------------------------------------
          // DESCRIPTION
          // ----------------------------------------------------------
          Text(
            data.description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF667085),
              fontSize: 14,
              height: 1.55,
            ),
          ),

          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // ================================================================
  // ILLUSTRATION
  // ================================================================

  Widget _buildIllustration(IconData icon, int index) {
    return Container(
      width: 190,
      height: 190,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1769E0).withValues(alpha: 0.12),
            blurRadius: 35,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Outer ring
          Container(
            width: 145,
            height: 145,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFFDCEAFF),
                width: 2,
              ),
            ),
          ),

          // Icon background
          Container(
            width: 95,
            height: 95,
            decoration: BoxDecoration(
              color: const Color(0xFF1769E0),
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF1769E0).withValues(alpha: 0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 48,
            ),
          ),

          // Floating badge
          Positioned(
            top: 22,
            right: 20,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 12,
                  ),
                ],
              ),
              child: Icon(
                index == 0
                    ? Icons.search_rounded
                    : index == 1
                        ? Icons.check_rounded
                        : Icons.arrow_upward_rounded,
                color: const Color(0xFF1769E0),
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.55),
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _smallCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: Color(0xFFBFD9FF),
        shape: BoxShape.circle,
      ),
    );
  }
}

// ================================================================
// DATA MODEL
// ================================================================

class OnboardingData {
  final String title;
  final String description;
  final IconData icon;
  final String label;

  OnboardingData({
    required this.title,
    required this.description,
    required this.icon,
    required this.label,
  });
}