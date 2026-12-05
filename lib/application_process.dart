import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/firestore_repository.dart';

class ApplicationProcessPage extends StatefulWidget {
  final String schemeName;

  const ApplicationProcessPage({
    super.key,
    required this.schemeName,
  });

  @override
  State<ApplicationProcessPage> createState() =>
      _ApplicationProcessPageState();
}

class _ApplicationProcessPageState extends State<ApplicationProcessPage> {
  int _expandedStep = 0;

  final List<_ProcessStep> _steps = [
    _ProcessStep(
      number: 1,
      title: 'Check Eligibility',
      shortTitle: 'Eligibility',
      icon: Icons.verified_user_rounded,
      description:
          'Make sure you meet the eligibility conditions before starting your application.',
      details: [
        'Review the age and income requirements.',
        'Check scheme-specific eligibility conditions.',
        'Confirm your state or residence requirements.',
      ],
    ),
    _ProcessStep(
      number: 2,
      title: 'Keep Documents Ready',
      shortTitle: 'Documents',
      icon: Icons.folder_copy_rounded,
      description:
          'Collect all required documents before beginning the application.',
      details: [
        'Keep your identity proof ready.',
        'Prepare address and income documents if required.',
        'Keep bank details or other supporting documents ready.',
      ],
    ),
    _ProcessStep(
      number: 3,
      title: 'Fill Application',
      shortTitle: 'Application',
      icon: Icons.edit_document,
      description:
          'Enter your personal and scheme-related information carefully.',
      details: [
        'Enter your details exactly as shown on official documents.',
        'Upload clear copies of required documents.',
        'Review all information before submitting.',
      ],
    ),
    _ProcessStep(
      number: 4,
      title: 'Submit Application',
      shortTitle: 'Submit',
      icon: Icons.send_rounded,
      description:
          'Submit the completed application through the appropriate official channel.',
      details: [
        'Verify the complete application.',
        'Submit the application.',
        'Save your application or acknowledgement number.',
      ],
    ),
    _ProcessStep(
      number: 5,
      title: 'Application Verification',
      shortTitle: 'Verification',
      icon: Icons.fact_check_rounded,
      description:
          'The concerned department reviews your application and documents.',
      details: [
        'Your information may be verified by the department.',
        'Additional information may be requested if necessary.',
        'Track the application status using the available reference number.',
      ],
    ),
    _ProcessStep(
      number: 6,
      title: 'Receive Benefit',
      shortTitle: 'Benefit',
      icon: Icons.card_giftcard_rounded,
      description:
          'After successful approval, the eligible benefit or service is provided.',
      details: [
        'Wait for the application to be approved.',
        'Check your registered contact details for updates.',
        'Receive the approved benefit according to the scheme rules.',
      ],
    ),
  ];

  void _toggleStep(int index) {
    setState(() {
      _expandedStep = _expandedStep == index ? -1 : index;
    });
  }

  void _startApplication() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.open_in_new_rounded,
                  color: Color(0xFF1769E0),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Ready to Apply?',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'You are ready to start the application process for '
            '${widget.schemeName}.',
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Color(0xFF5F6B7A),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await _saveApplicationRequest();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1769E0),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Continue',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveApplicationRequest() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in before starting an application.')),
      );
      return;
    }
    try {
      await FirestoreRepository.instance.add('applications', {
        'userId': user.uid,
        'userEmail': user.email ?? '',
        'schemeName': widget.schemeName,
        'applicantName': user.displayName ?? '',
        'status': 'Submitted',
        'description': 'Application started from the citizen app',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Application request saved successfully.')),
      );
      _showApplicationMessage();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save application: $e')),
      );
    }
  }

  void _showApplicationMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF173B70),
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        content: const Row(
          children: [
            Icon(
              Icons.info_outline_rounded,
              color: Colors.white,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                'For the prototype, the application portal will open here.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroCard(),
                    const SizedBox(height: 24),
                    _buildProgressSection(),
                    const SizedBox(height: 24),
                    _buildTimeline(),
                    const SizedBox(height: 24),
                    _buildHelpfulTips(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomButton(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FA),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFF172B4D),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Application Process',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B4D),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Step-by-step application guide',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF7A8798),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F1FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.route_rounded,
              color: Color(0xFF1769E0),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1769E0),
            Color(0xFF124DA8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(
            color: Color(0x301769E0),
            blurRadius: 20,
            offset: Offset(0, 10),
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
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            right: 20,
            bottom: -55,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.06),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.account_balance_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'GOVERNMENT SERVICE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                widget.schemeName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Follow these simple steps to complete your application successfully.',
                style: TextStyle(
                  color: Color(0xFFDCEAFF),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _heroMiniStat(
                    Icons.list_alt_rounded,
                    '${_steps.length}',
                    'Steps',
                  ),
                  const SizedBox(width: 12),
                  _heroMiniStat(
                    Icons.description_outlined,
                    'Ready',
                    'Guide',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroMiniStat(
    IconData icon,
    String value,
    String label,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: Colors.white,
            ),
            const SizedBox(width: 9),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFFCFE0FF),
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

  Widget _buildProgressSection() {
    final progress =
        _expandedStep < 0 ? 0.0 : (_expandedStep + 1) / _steps.length;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFE5EBF3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Application Journey',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B4D),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF7F0),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_steps.length} Steps',
                  style: const TextStyle(
                    color: Color(0xFF16824A),
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE9EEF5),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF1769E0),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _expandedStep >= 0
                ? 'Currently viewing Step ${_expandedStep + 1} of ${_steps.length}'
                : 'Tap any step below to view details',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF7A8798),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeline() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How to Apply',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: Color(0xFF172B4D),
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Complete each stage in the order shown below.',
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF7A8798),
          ),
        ),
        const SizedBox(height: 18),
        ...List.generate(
          _steps.length,
          (index) => _buildTimelineItem(
            _steps[index],
            index,
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineItem(
    _ProcessStep step,
    int index,
  ) {
    final bool expanded = _expandedStep == index;
    final bool last = index == _steps.length - 1;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: expanded
                        ? const Color(0xFF1769E0)
                        : Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: expanded
                          ? const Color(0xFF1769E0)
                          : const Color(0xFFD9E2EF),
                      width: 2,
                    ),
                    boxShadow: expanded
                        ? const [
                            BoxShadow(
                              color: Color(0x251769E0),
                              blurRadius: 10,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    step.icon,
                    size: 19,
                    color: expanded
                        ? Colors.white
                        : const Color(0xFF60738D),
                  ),
                ),
                if (!last)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 5),
                      color: const Color(0xFFDCE4EF),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: GestureDetector(
              onTap: () => _toggleStep(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: expanded
                      ? const Color(0xFFF5F9FF)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: expanded
                        ? const Color(0xFFBFD6F7)
                        : const Color(0xFFE3E9F1),
                  ),
                  boxShadow: expanded
                      ? const [
                          BoxShadow(
                            color: Color(0x101769E0),
                            blurRadius: 14,
                            offset: Offset(0, 5),
                          ),
                        ]
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                'STEP ${step.number}',
                                style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 1,
                                  fontWeight: FontWeight.w900,
                                  color: expanded
                                      ? const Color(0xFF1769E0)
                                      : const Color(0xFF8A97A8),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                step.title,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF172B4D),
                                ),
                              ),
                            ],
                          ),
                        ),
                        AnimatedRotation(
                          turns: expanded ? 0.5 : 0,
                          duration: const Duration(milliseconds: 250),
                          child: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: Color(0xFF718096),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Text(
                      step.description,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.45,
                        color: Color(0xFF66758A),
                      ),
                    ),
                    AnimatedCrossFade(
                      duration: const Duration(milliseconds: 250),
                      crossFadeState: expanded
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      firstChild: const SizedBox.shrink(),
                      secondChild: Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Column(
                          children: step.details
                              .map(
                                (detail) => Padding(
                                  padding:
                                      const EdgeInsets.only(bottom: 9),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(
                                          top: 3,
                                        ),
                                        width: 17,
                                        height: 17,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE5F5EC),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: const Icon(
                                          Icons.check_rounded,
                                          size: 12,
                                          color: Color(0xFF16824A),
                                        ),
                                      ),
                                      const SizedBox(width: 9),
                                      Expanded(
                                        child: Text(
                                          detail,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            height: 1.4,
                                            color: Color(0xFF536275),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpfulTips() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFF3DFAC),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEFC7),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              color: Color(0xFFC88900),
              size: 22,
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Helpful Tip',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF6B4D00),
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Keep your mobile number and email active so you can receive important application updates.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.45,
                    color: Color(0xFF80672A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 18,
            offset: Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        height: 54,
        child: ElevatedButton(
          onPressed: _startApplication,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1769E0),
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(17),
            ),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.play_arrow_rounded,
                size: 23,
              ),
              SizedBox(width: 8),
              Text(
                'Start Application',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(width: 7),
              Icon(
                Icons.arrow_forward_rounded,
                size: 19,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProcessStep {
  final int number;
  final String title;
  final String shortTitle;
  final IconData icon;
  final String description;
  final List<String> details;

  const _ProcessStep({
    required this.number,
    required this.title,
    required this.shortTitle,
    required this.icon,
    required this.description,
    required this.details,
  });
}