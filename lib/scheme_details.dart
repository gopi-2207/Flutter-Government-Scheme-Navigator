import 'package:flutter/material.dart';

import 'required_documents.dart';
import 'eligibility_checker.dart';
import 'application_process.dart';
import 'services/saved_schemes_service.dart';

class SchemeDetailsPage extends StatefulWidget {
  final String schemeName;

  const SchemeDetailsPage({
    super.key,
    required this.schemeName,
  });

  @override
  State<SchemeDetailsPage> createState() => _SchemeDetailsPageState();
}

class _SchemeDetailsPageState extends State<SchemeDetailsPage> {
  static const Color primaryBlue = Color(0xFF1769E0);
  static const Color darkBlue = Color(0xFF0B2D5C);

  bool _isSaved = false;

  late SchemeInfo _scheme;

  @override
  void initState() {
    super.initState();
    _scheme = _getSchemeInfo(widget.schemeName);
    _loadSavedState();
  }

  Future<void> _loadSavedState() async {
    try {
      final saved = await SavedSchemesService.instance.isSaved(_scheme.name);
      if (mounted) setState(() => _isSaved = saved);
    } catch (_) {
      // Leave the bookmark in its default (unsaved) state.
    }
  }

  // ================================================================
  // SCHEME DATA
  // ================================================================

  SchemeInfo _getSchemeInfo(String name) {
    switch (name) {
      case 'PM-KISAN':
        return SchemeInfo(
          name: 'PM-KISAN',
          fullName: 'Pradhan Mantri Kisan Samman Nidhi',
          category: 'Agriculture',
          description:
              'PM-KISAN provides financial assistance to eligible farmer families to support their agricultural and household needs.',
          icon: Icons.agriculture_rounded,
          color: const Color(0xFF16A34A),
          benefits: [
            'Financial support for eligible farmer families',
            'Direct benefit transfer to registered beneficiaries',
            'Support for agricultural and household expenses',
          ],
          eligibility: [
            'Applicant should belong to an eligible farmer family',
            'Applicant must satisfy applicable government eligibility conditions',
            'Valid identification and bank details may be required',
          ],
        );

      case 'National Scholarship':
        return SchemeInfo(
          name: 'National Scholarship',
          fullName: 'National Scholarship Programme',
          category: 'Education',
          description:
              'A collection of scholarship opportunities designed to provide financial support to eligible students for their education.',
          icon: Icons.school_rounded,
          color: const Color(0xFF7C3AED),
          benefits: [
            'Financial assistance for eligible students',
            'Support for educational expenses',
            'Multiple scholarship opportunities under one platform',
          ],
          eligibility: [
            'Student must satisfy the scholarship-specific conditions',
            'Academic and income criteria may apply',
            'Required educational documents must be provided',
          ],
        );

      case 'Ayushman Bharat':
        return SchemeInfo(
          name: 'Ayushman Bharat',
          fullName: 'Ayushman Bharat Health Protection Programme',
          category: 'Healthcare',
          description:
              'A healthcare support programme that provides eligible beneficiaries access to financial protection for covered medical treatment.',
          icon: Icons.health_and_safety_rounded,
          color: const Color(0xFFDC2626),
          benefits: [
            'Healthcare support for eligible beneficiaries',
            'Financial protection for covered treatments',
            'Access to participating healthcare facilities',
          ],
          eligibility: [
            'Eligibility is based on applicable government criteria',
            'Beneficiary details must be verified',
            'Required identification documents may be needed',
          ],
        );

      case 'PM Awas Yojana':
        return SchemeInfo(
          name: 'PM Awas Yojana',
          fullName: 'Pradhan Mantri Awas Yojana',
          category: 'Housing',
          description:
              'A housing support programme designed to assist eligible families in accessing affordable housing solutions.',
          icon: Icons.home_work_rounded,
          color: const Color(0xFF2563EB),
          benefits: [
            'Housing assistance for eligible beneficiaries',
            'Support for affordable housing',
            'Assistance according to applicable scheme guidelines',
          ],
          eligibility: [
            'Applicant must satisfy applicable housing criteria',
            'Household and income conditions may apply',
            'Required identity and address documents may be required',
          ],
        );

      case 'Skill India':
        return SchemeInfo(
          name: 'Skill India',
          fullName: 'Skill Development Initiative',
          category: 'Employment',
          description:
              'Skill development opportunities designed to help citizens improve their skills and employment prospects.',
          icon: Icons.work_outline_rounded,
          color: const Color(0xFF0891B2),
          benefits: [
            'Access to skill development opportunities',
            'Training and learning support',
            'Improved employment readiness',
          ],
          eligibility: [
            'Eligibility depends on the selected training programme',
            'Age and qualification conditions may apply',
            'Applicant may need to complete registration requirements',
          ],
        );

      case 'Beti Bachao Beti Padhao':
        return SchemeInfo(
          name: 'Beti Bachao Beti Padhao',
          fullName: 'Beti Bachao Beti Padhao Initiative',
          category: 'Women & Child',
          description:
              'An initiative focused on improving the welfare, protection and education of the girl child.',
          icon: Icons.family_restroom_rounded,
          color: const Color(0xFFDB2777),
          benefits: [
            'Support for girl child welfare',
            'Promotion of education for girls',
            'Awareness and social support initiatives',
          ],
          eligibility: [
            'Eligibility depends on the applicable programme component',
            'Beneficiary information may need verification',
            'Specific local programme conditions may apply',
          ],
        );

      default:
        return SchemeInfo(
          name: name,
          fullName: '$name Government Service',
          category: 'Government Service',
          description:
              'Explore information about this government service, including its benefits, eligibility requirements, documents and application process.',
          icon: Icons.account_balance_rounded,
          color: primaryBlue,
          benefits: [
            'Access information about the service',
            'Understand applicable government benefits',
            'Learn how to complete the application process',
          ],
          eligibility: [
            'Eligibility depends on the selected service',
            'Applicant information may need verification',
            'Required documents may vary by service',
          ],
        );
    }
  }

  // ================================================================
  // SAVE / UNSAVE
  // ================================================================

  Future<void> _toggleSaved() async {
    final willSave = !_isSaved;
    setState(() => _isSaved = willSave);

    try {
      if (willSave) {
        await SavedSchemesService.instance.save(
          title: _scheme.name,
          category: _scheme.category,
          description: _scheme.description,
        );
      } else {
        await SavedSchemesService.instance.remove(_scheme.name);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSaved = !willSave);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e is StateError
                ? e.message
                : 'Could not update saved schemes. Please try again.',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          willSave
              ? '${_scheme.name} saved successfully'
              : '${_scheme.name} removed from saved schemes',
        ),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ================================================================
  // REQUIRED DOCUMENTS
  // ================================================================

  void _openDocuments() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RequiredDocumentsPage(
          schemeName: _scheme.name,
        ),
      ),
    );
  }

  // ================================================================
  // ELIGIBILITY
  // ================================================================

  void _openEligibility() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EligibilityCheckerPage(
          schemeName: _scheme.name,
        ),
      ),
    );
  }

  // ================================================================
  // APPLICATION PROCESS
  // ================================================================

  void _openApplicationProcess() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ApplicationProcessPage(
          schemeName: _scheme.name,
        ),
      ),
    );
  }

  // ================================================================
  // APPLY
  // ================================================================

  void _applyNow() {
    _openApplicationProcess();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),

      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 30),
                child: Column(
                  children: [
                    _buildHero(),

                    const SizedBox(height: 18),

                    _buildQuickActions(),

                    const SizedBox(height: 22),

                    _buildSection(
                      title: 'About This Scheme',
                      icon: Icons.info_outline_rounded,
                      child: Text(
                        _scheme.description,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 1.6,
                          color: Color(0xFF667085),
                        ),
                      ),
                    ),

                    const SizedBox(height: 15),

                    _buildSection(
                      title: 'Key Benefits',
                      icon: Icons.card_giftcard_rounded,
                      child: Column(
                        children: _scheme.benefits
                            .map(
                              (benefit) => _benefitItem(benefit),
                            )
                            .toList(),
                      ),
                    ),

                    const SizedBox(height: 15),

                    _buildSection(
                      title: 'Basic Eligibility',
                      icon: Icons.verified_user_outlined,
                      child: Column(
                        children: _scheme.eligibility
                            .map(
                              (item) => _eligibilityItem(item),
                            )
                            .toList(),
                      ),
                    ),

                    const SizedBox(height: 15),

                    _buildInformationCard(),

                    const SizedBox(height: 20),

                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        height: 57,
                        child: ElevatedButton(
                          onPressed: _applyNow,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor:
                                primaryBlue.withValues(alpha: 0.25),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment:
                                MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 21,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Start Application',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    const Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 30),
                      child: Text(
                        'Application availability and eligibility may vary according to official government guidelines.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 9,
                          height: 1.4,
                          color: Color(0xFF98A2B3),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // ============================================================
      // BOTTOM ACTION
      // ============================================================

      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 20,
                offset: const Offset(0, -5),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _openDocuments,
                  icon: const Icon(
                    Icons.description_outlined,
                    size: 19,
                  ),
                  label: const Text(
                    'Documents',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: primaryBlue,
                    side: const BorderSide(
                      color: Color(0xFFBFD5F5),
                    ),
                    minimumSize: const Size(0, 50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openEligibility,
                  icon: const Icon(
                    Icons.fact_check_outlined,
                    size: 19,
                  ),
                  label: const Text(
                    'Check Eligibility',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 50),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 15, 20, 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pop(context);
            },
            child: Container(
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.045),
                    blurRadius: 12,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFF344054),
                size: 22,
              ),
            ),
          ),

          const SizedBox(width: 13),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SCHEME INFORMATION',
                  style: TextStyle(
                    color: primaryBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Scheme Details',
                  style: TextStyle(
                    color: darkBlue,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          GestureDetector(
            onTap: _toggleSaved,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 45,
              height: 45,
              decoration: BoxDecoration(
                color: _isSaved
                    ? primaryBlue
                    : const Color(0xFFEAF3FF),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(
                _isSaved
                    ? Icons.bookmark_rounded
                    : Icons.bookmark_border_rounded,
                color: _isSaved
                    ? Colors.white
                    : primaryBlue,
                size: 23,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // HERO
  // ================================================================

  Widget _buildHero() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _scheme.color,
              _scheme.color.withValues(alpha: 0.78),
            ],
          ),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -25,
              top: -25,
              child: Container(
                width: 115,
                height: 115,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Positioned(
              right: 25,
              bottom: -50,
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 62,
                      height: 62,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        _scheme.icon,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius:
                                  BorderRadius.circular(7),
                            ),
                            child: Text(
                              _scheme.category.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.7,
                              ),
                            ),
                          ),

                          const SizedBox(height: 7),

                          Text(
                            _scheme.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Text(
                  _scheme.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    height: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Government Scheme',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // QUICK ACTIONS
  // ================================================================

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: _quickAction(
              icon: Icons.description_outlined,
              title: 'Documents',
              subtitle: 'What you need',
              onTap: _openDocuments,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: _quickAction(
              icon: Icons.fact_check_outlined,
              title: 'Eligibility',
              subtitle: 'Check yourself',
              onTap: _openEligibility,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: _quickAction(
              icon: Icons.timeline_rounded,
              title: 'How to Apply',
              subtitle: 'Application steps',
              onTap: _openApplicationProcess,
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 108,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: const Color(0xFFE8ECF3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 37,
              height: 37,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF3FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: primaryBlue,
                size: 19,
              ),
            ),

            const Spacer(),

            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: darkBlue,
              ),
            ),

            const SizedBox(height: 3),

            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 8,
                color: Color(0xFF98A2B3),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // SECTION
  // ================================================================

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFE8ECF3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3FF),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(
                    icon,
                    color: primaryBlue,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: darkBlue,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            child,
          ],
        ),
      ),
    );
  }

  // ================================================================
  // BENEFIT ITEM
  // ================================================================

  Widget _benefitItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: const BoxDecoration(
              color: Color(0xFFECFDF3),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_rounded,
              color: Color(0xFF12B76A),
              size: 14,
            ),
          ),

          const SizedBox(width: 9),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                height: 1.45,
                color: Color(0xFF667085),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // ELIGIBILITY ITEM
  // ================================================================

  Widget _eligibilityItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.arrow_right_rounded,
            color: primaryBlue,
            size: 20,
          ),

          const SizedBox(width: 5),

          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                height: 1.45,
                color: Color(0xFF667085),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // INFORMATION CARD
  // ================================================================

  Widget _buildInformationCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: const Color(0xFFFFFBEB),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: const Color(0xFFFDE68A),
          ),
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: Color(0xFFD97706),
              size: 22,
            ),
            SizedBox(width: 11),
            Expanded(
              child: Text(
                'Information shown here is for prototype purposes. Always verify the latest eligibility requirements, documents and application instructions through the official government portal before applying.',
                style: TextStyle(
                  fontSize: 10,
                  height: 1.5,
                  color: Color(0xFF92400E),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================================================================
// SCHEME MODEL
// ==================================================================

class SchemeInfo {
  final String name;
  final String fullName;
  final String category;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> benefits;
  final List<String> eligibility;

  SchemeInfo({
    required this.name,
    required this.fullName,
    required this.category,
    required this.description,
    required this.icon,
    required this.color,
    required this.benefits,
    required this.eligibility,
  });
}