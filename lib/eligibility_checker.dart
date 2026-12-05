import 'package:flutter/material.dart';

class EligibilityCheckerPage extends StatefulWidget {
  final String? schemeName;

  const EligibilityCheckerPage({
    super.key,
    this.schemeName,
  });

  @override
  State<EligibilityCheckerPage> createState() =>
      _EligibilityCheckerPageState();
}

class _EligibilityCheckerPageState extends State<EligibilityCheckerPage> {
  int _currentQuestion = 0;

  final Map<int, String> _answers = {};

  final List<_EligibilityQuestion> _questions = [
    _EligibilityQuestion(
      title: 'Are you an Indian citizen?',
      subtitle: 'Most government schemes require Indian citizenship.',
      icon: Icons.flag_rounded,
      options: [
        'Yes, I am an Indian citizen',
        'No',
      ],
    ),
    _EligibilityQuestion(
      title: 'What is your age group?',
      subtitle: 'Age requirements can vary depending on the scheme.',
      icon: Icons.cake_rounded,
      options: [
        'Below 18 years',
        '18 - 30 years',
        '31 - 50 years',
        'Above 50 years',
      ],
    ),
    _EligibilityQuestion(
      title: 'What is your employment status?',
      subtitle: 'This information helps identify suitable schemes.',
      icon: Icons.work_outline_rounded,
      options: [
        'Student',
        'Employed',
        'Self-employed',
        'Unemployed',
        'Retired',
      ],
    ),
    _EligibilityQuestion(
      title: 'What is your annual family income?',
      subtitle: 'Select the range closest to your family income.',
      icon: Icons.currency_rupee_rounded,
      options: [
        'Below ₹1 Lakh',
        '₹1 - ₹2.5 Lakhs',
        '₹2.5 - ₹5 Lakhs',
        '₹5 - ₹10 Lakhs',
        'Above ₹10 Lakhs',
      ],
    ),
    _EligibilityQuestion(
      title: 'Do you have the required documents?',
      subtitle: 'Documents may be required during application.',
      icon: Icons.folder_copy_rounded,
      options: [
        'Yes, I have them',
        'Some documents are available',
        'I need help getting them',
      ],
    ),
  ];

  void _selectAnswer(String answer) {
    setState(() {
      _answers[_currentQuestion] = answer;
    });
  }

  void _nextQuestion() {
    if (!_answers.containsKey(_currentQuestion)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          backgroundColor: const Color(0xFF173B70),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: Colors.white,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Please select an option to continue.',
                ),
              ),
            ],
          ),
        ),
      );
      return;
    }

    if (_currentQuestion < _questions.length - 1) {
      setState(() {
        _currentQuestion++;
      });
    } else {
      _showResult();
    }
  }

  void _previousQuestion() {
    if (_currentQuestion > 0) {
      setState(() {
        _currentQuestion--;
      });
    }
  }

  bool _calculateEligibility() {
    int score = 0;

    for (final answer in _answers.values) {
      if (answer.toLowerCase().startsWith('yes')) {
        score += 2;
      }

      if (answer.contains('Below ₹1') ||
          answer.contains('1 - 2.5') ||
          answer.contains('2.5 - 5')) {
        score += 1;
      }

      if (answer == 'Student' ||
          answer == 'Unemployed') {
        score += 1;
      }

      if (answer == 'Some documents are available') {
        score += 1;
      }
    }

    return score >= 4;
  }

  void _showResult() {
    final bool likelyEligible = _calculateEligibility();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _buildResultSheet(likelyEligible);
      },
    );
  }

  void _restartChecker() {
    setState(() {
      _currentQuestion = 0;
      _answers.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final question = _questions[_currentQuestion];

    final double progress =
        (_currentQuestion + 1) / _questions.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  30,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroCard(),
                    const SizedBox(height: 22),
                    _buildProgress(progress),
                    const SizedBox(height: 24),
                    _buildQuestionCard(question),
                    const SizedBox(height: 20),
                    _buildInformationCard(),
                  ],
                ),
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        18,
        14,
        18,
        14,
      ),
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
                  'Eligibility Checker',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B4D),
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Find services you may qualify for',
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
              Icons.fact_check_rounded,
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
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1769E0),
            Color(0xFF124DA8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(27),
        boxShadow: const [
          BoxShadow(
            color: Color(0x301769E0),
            blurRadius: 20,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -35,
            child: Container(
              width: 125,
              height: 125,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            right: 15,
            bottom: -65,
            child: Container(
              width: 115,
              height: 115,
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
                      Icons.auto_awesome_rounded,
                      size: 15,
                      color: Colors.white,
                    ),
                    SizedBox(width: 7),
                    Text(
                      'SMART CHECK',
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
              const SizedBox(height: 17),
              Text(
                widget.schemeName == null
                    ? 'Find Your Benefits'
                    : widget.schemeName!,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'Answer a few simple questions to understand whether you may be eligible.',
                style: TextStyle(
                  color: Color(0xFFDCEAFF),
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _heroStat(
                    Icons.help_outline_rounded,
                    '${_questions.length}',
                    'Questions',
                  ),
                  const SizedBox(width: 10),
                  _heroStat(
                    Icons.timer_outlined,
                    '< 2 min',
                    'Quick',
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(
    IconData icon,
    String value,
    String label,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 11,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFFCFE0FF),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(double progress) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: const Color(0xFFE4EAF2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.timeline_rounded,
                size: 20,
                color: Color(0xFF1769E0),
              ),
              const SizedBox(width: 9),
              const Expanded(
                child: Text(
                  'Your Progress',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF172B4D),
                  ),
                ),
              ),
              Text(
                '${_currentQuestion + 1}/${_questions.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1769E0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE9EEF5),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(
                Color(0xFF1769E0),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${(progress * 100).round()}% completed',
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF7A8798),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(
    _EligibilityQuestion question,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 15,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(17),
            ),
            child: Icon(
              question.icon,
              color: const Color(0xFF1769E0),
              size: 25,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            question.title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Color(0xFF172B4D),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            question.subtitle,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Color(0xFF718096),
            ),
          ),
          const SizedBox(height: 20),
          ...List.generate(
            question.options.length,
            (index) => _buildOption(
              question.options[index],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOption(String option) {
    final bool selected =
        _answers[_currentQuestion] == option;

    return GestureDetector(
      onTap: () => _selectAnswer(option),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 11),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFFF0F6FF)
              : const Color(0xFFFAFBFD),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? const Color(0xFF1769E0)
                : const Color(0xFFE1E7EF),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration:
                  const Duration(milliseconds: 180),
              width: 23,
              height: 23,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected
                    ? const Color(0xFF1769E0)
                    : Colors.white,
                border: Border.all(
                  color: selected
                      ? const Color(0xFF1769E0)
                      : const Color(0xFFC7D1DF),
                  width: 1.5,
                ),
              ),
              child: selected
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 15,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: selected
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: selected
                      ? const Color(0xFF1769E0)
                      : const Color(0xFF344054),
                ),
              ),
            ),
            if (selected)
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 13,
                color: Color(0xFF1769E0),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF7FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFD4E6FA),
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius:
                  BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.privacy_tip_outlined,
              color: Color(0xFF1769E0),
              size: 20,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  'Your information',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF173B70),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'This prototype does not submit your answers to a government department. Use the result only as a preliminary guide.',
                  style: TextStyle(
                    fontSize: 10.5,
                    height: 1.45,
                    color: Color(0xFF61758E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    final bool isFirst =
        _currentQuestion == 0;

    final bool isLast =
        _currentQuestion == _questions.length - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        20,
        12,
        20,
        16,
      ),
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
      child: Row(
        children: [
          if (!isFirst)
            SizedBox(
              width: 52,
              height: 52,
              child: OutlinedButton(
                onPressed: _previousQuestion,
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      const Color(0xFF1769E0),
                  side: const BorderSide(
                    color: Color(0xFFD1DCEB),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                  padding: EdgeInsets.zero,
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 21,
                ),
              ),
            ),
          if (!isFirst)
            const SizedBox(width: 12),
          Expanded(
            child: SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: _nextQuestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF1769E0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    Text(
                      isLast
                          ? 'View Result'
                          : 'Continue',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isLast
                          ? Icons.verified_rounded
                          : Icons.arrow_forward_rounded,
                      size: 19,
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

  Widget _buildResultSheet(
    bool likelyEligible,
  ) {
    final Color resultColor = likelyEligible
        ? const Color(0xFF16824A)
        : const Color(0xFFD46A00);

    final Color resultBackground = likelyEligible
        ? const Color(0xFFEAF8F0)
        : const Color(0xFFFFF4E5);

    return Container(
      padding: const EdgeInsets.fromLTRB(
        22,
        12,
        22,
        30,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(32),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 45,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD9E0E9),
                borderRadius:
                    BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 25),
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: resultBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(
                likelyEligible
                    ? Icons.verified_rounded
                    : Icons.info_rounded,
                size: 42,
                color: resultColor,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              likelyEligible
                  ? 'You May Be Eligible'
                  : 'Eligibility Needs Verification',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: Color(0xFF172B4D),
              ),
            ),
            const SizedBox(height: 9),
            Text(
              widget.schemeName == null
                  ? 'Based on the information you provided, you may qualify for one or more government services.'
                  : 'Based on your answers, you may meet some of the basic requirements for ${widget.schemeName}.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Color(0xFF69788C),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: resultBackground,
                borderRadius:
                    BorderRadius.circular(18),
                border: Border.all(
                  color:
                      resultColor.withValues(alpha: 0.18),
                ),
              ),
              child: Row(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: resultColor,
                    size: 22,
                  ),
                  const SizedBox(width: 11),
                  const Expanded(
                    child: Text(
                      'This is a preliminary result for guidance only. Final eligibility is determined by the concerned government department.',
                      style: TextStyle(
                        fontSize: 11.5,
                        height: 1.45,
                        color: Color(0xFF5F6B7A),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  _restartChecker();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(0xFF1769E0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Check Again',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor:
                      const Color(0xFF1769E0),
                  side: const BorderSide(
                    color: Color(0xFFCAD7E8),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(16),
                  ),
                ),
                child: const Text(
                  'Close',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EligibilityQuestion {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<String> options;

  const _EligibilityQuestion({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.options,
  });
}