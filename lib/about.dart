import 'package:flutter/material.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const Color primaryBlue = Color(0xFF1769E0);
  static const Color darkBlue = Color(0xFF102A43);
  static const Color background = Color(0xFFF5F8FC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroSection(),
                    const SizedBox(height: 24),
                    _buildAboutSection(),
                    const SizedBox(height: 20),
                    _buildMissionVision(),
                    const SizedBox(height: 20),
                    _buildFeaturesSection(),
                    const SizedBox(height: 20),
                    _buildHowItHelps(),
                    const SizedBox(height: 20),
                    _buildTechnologyCard(),
                    const SizedBox(height: 20),
                    _buildContactCard(context),
                    const SizedBox(height: 24),
                    _buildFooter(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // HEADER
  // ------------------------------------------------------------

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Material(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.pop(context),
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Icon(
                  Icons.arrow_back_rounded,
                  color: darkBlue,
                  size: 22,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'About',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                    color: darkBlue,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Government System Navigator',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF718096),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  primaryBlue,
                  Color(0xFF104CA6),
                ],
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: Colors.white,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // HERO
  // ------------------------------------------------------------

  Widget _buildHeroSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1769E0),
            Color(0xFF104CA6),
            Color(0xFF102A43),
          ],
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.22),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -35,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Positioned(
            right: 35,
            bottom: -50,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(19),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.22),
                  ),
                ),
                child: const Icon(
                  Icons.account_balance_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Government System\nNavigator',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'A simple and trusted way to discover government services, schemes and citizen benefits.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 14,
                  height: 1.55,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _heroBadge(
                    Icons.verified_user_rounded,
                    'Trusted',
                  ),
                  const SizedBox(width: 8),
                  _heroBadge(
                    Icons.accessibility_new_rounded,
                    'Citizen First',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroBadge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 15,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // ABOUT
  // ------------------------------------------------------------

  Widget _buildAboutSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.info_outline_rounded,
            title: 'What is this app?',
          ),
          const SizedBox(height: 16),
          const Text(
            'Government System Navigator is a citizen-friendly mobile application designed to make government services easier to understand and access.',
            style: TextStyle(
              fontSize: 14,
              height: 1.65,
              color: Color(0xFF4A5568),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Instead of searching through multiple websites or visiting different offices to understand a service, users can explore important information in one organized platform.',
            style: TextStyle(
              fontSize: 14,
              height: 1.65,
              color: Color(0xFF4A5568),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // MISSION + VISION
  // ------------------------------------------------------------

  Widget _buildMissionVision() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _infoMiniCard(
            icon: Icons.flag_rounded,
            title: 'Our Mission',
            text:
                'Make government information simpler, clearer and easier to access.',
            iconBackground: const Color(0xFFEAF2FF),
            iconColor: primaryBlue,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _infoMiniCard(
            icon: Icons.visibility_rounded,
            title: 'Our Vision',
            text:
                'Create a transparent and accessible digital experience for every citizen.',
            iconBackground: const Color(0xFFEAF9F0),
            iconColor: const Color(0xFF168A4A),
          ),
        ),
      ],
    );
  }

  Widget _infoMiniCard({
    required IconData icon,
    required String title,
    required String text,
    required Color iconBackground,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE7EDF5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 22,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.5,
              color: Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // FEATURES
  // ------------------------------------------------------------

  Widget _buildFeaturesSection() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.auto_awesome_rounded,
            title: 'What you can do',
          ),
          const SizedBox(height: 18),
          _featureRow(
            icon: Icons.search_rounded,
            title: 'Find Government Services',
            description:
                'Search and discover useful government schemes and services.',
          ),
          _featureDivider(),
          _featureRow(
            icon: Icons.fact_check_rounded,
            title: 'Check Eligibility',
            description:
                'Understand basic eligibility requirements before applying.',
          ),
          _featureDivider(),
          _featureRow(
            icon: Icons.description_rounded,
            title: 'Know Required Documents',
            description:
                'View important documents needed for different services.',
          ),
          _featureDivider(),
          _featureRow(
            icon: Icons.route_rounded,
            title: 'Understand the Process',
            description:
                'Follow a simple step-by-step application process.',
          ),
          _featureDivider(),
          _featureRow(
            icon: Icons.location_on_rounded,
            title: 'Find Nearby Offices',
            description:
                'Explore nearby service centres and government offices.',
          ),
        ],
      ),
    );
  }

  Widget _featureRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: primaryBlue,
            size: 21,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: darkBlue,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.45,
                  color: Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _featureDivider() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Divider(
        height: 1,
        color: const Color(0xFFE9EEF5),
      ),
    );
  }

  // ------------------------------------------------------------
  // HOW IT HELPS
  // ------------------------------------------------------------

  Widget _buildHowItHelps() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFD5E5FF),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.lightbulb_rounded,
                  color: Color(0xFFFFA000),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Why use Government Navigator?',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: darkBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Government services can sometimes feel complicated because information is spread across different departments and websites.',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Color(0xFF4A5568),
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'This platform brings essential information together in a structured, easy-to-understand experience.',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Color(0xFF4A5568),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // TECHNOLOGY
  // ------------------------------------------------------------

  Widget _buildTechnologyCard() {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.phone_android_rounded,
            title: 'Built for a digital experience',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _techItem(
                icon: Icons.devices_rounded,
                label: 'Mobile',
              ),
              const SizedBox(width: 10),
              _techItem(
                icon: Icons.touch_app_rounded,
                label: 'Easy to Use',
              ),
              const SizedBox(width: 10),
              _techItem(
                icon: Icons.security_rounded,
                label: 'Secure',
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'The prototype focuses on clean navigation, accessible information and a citizen-first user experience.',
            style: TextStyle(
              fontSize: 13,
              height: 1.55,
              color: Color(0xFF718096),
            ),
          ),
        ],
      ),
    );
  }

  Widget _techItem({
    required IconData icon,
    required String label,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          vertical: 13,
          horizontal: 6,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F9FC),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE8EDF4),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: primaryBlue,
              size: 21,
            ),
            const SizedBox(height: 7),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: darkBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // CONTACT
  // ------------------------------------------------------------

  Widget _buildContactCard(BuildContext context) {
    return _sectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle(
            icon: Icons.support_agent_rounded,
            title: 'Need help?',
          ),
          const SizedBox(height: 8),
          const Text(
            'For questions or feedback about this prototype, use the support options below.',
            style: TextStyle(
              fontSize: 13,
              height: 1.5,
              color: Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _contactButton(
                  context,
                  icon: Icons.help_outline_rounded,
                  title: 'Help Centre',
                  onTap: () {
                    _showHelpDialog(context);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _contactButton(
                  context,
                  icon: Icons.feedback_outlined,
                  title: 'Feedback',
                  onTap: () {
                    _showFeedbackDialog(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _contactButton(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Material(
      color: const Color(0xFFF5F8FC),
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 13,
            horizontal: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFE5EBF3),
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: primaryBlue,
                size: 22,
              ),
              const SizedBox(height: 7),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: darkBlue,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // HELP DIALOG
  // ------------------------------------------------------------

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.help_outline_rounded,
                color: primaryBlue,
              ),
              SizedBox(width: 10),
              Text(
                'Help Centre',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: darkBlue,
                ),
              ),
            ],
          ),
          content: const Text(
            'Use the Search and Categories sections to discover services. Open a scheme to view eligibility, required documents and the application process.',
            style: TextStyle(
              height: 1.6,
              color: Color(0xFF4A5568),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Got it',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: primaryBlue,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------
  // FEEDBACK DIALOG
  // ------------------------------------------------------------

  void _showFeedbackDialog(BuildContext context) {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Send Feedback',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: darkBlue,
            ),
          ),
          content: TextField(
            controller: controller,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: 'Tell us what you think...',
              filled: true,
              fillColor: const Color(0xFFF5F8FC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: const BorderSide(
                  color: primaryBlue,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please enter your feedback.'),
                    ),
                  );
                  return;
                }

                Navigator.pop(dialogContext);

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Thank you! Your feedback has been recorded.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  // ------------------------------------------------------------
  // COMMON SECTION CARD
  // ------------------------------------------------------------

  Widget _sectionCard({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE7EDF5),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _sectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: primaryBlue,
            size: 20,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: darkBlue,
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // FOOTER
  // ------------------------------------------------------------

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.account_balance_rounded,
              color: primaryBlue,
              size: 26,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Government System Navigator',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: darkBlue,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Making government information easier to understand.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF8A96A6),
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Version 1.0.0 • Prototype',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFFA0AAB7),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}