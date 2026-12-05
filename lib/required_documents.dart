import 'package:flutter/material.dart';

class RequiredDocumentsPage extends StatefulWidget {
  final String schemeName;

  const RequiredDocumentsPage({
    super.key,
    required this.schemeName,
  });

  @override
  State<RequiredDocumentsPage> createState() =>
      _RequiredDocumentsPageState();
}

class _RequiredDocumentsPageState extends State<RequiredDocumentsPage> {
  static const Color primaryBlue = Color(0xFF1769E0);
  static const Color darkBlue = Color(0xFF102A43);
  static const Color background = Color(0xFFF5F8FC);

  final Set<int> _checkedDocuments = {};

  late List<_DocumentItem> _documents;

  @override
  void initState() {
    super.initState();
    _documents = _getDocumentsForScheme(widget.schemeName);
  }

  // ------------------------------------------------------------
  // DOCUMENT DATA
  // ------------------------------------------------------------

  List<_DocumentItem> _getDocumentsForScheme(String scheme) {
    final name = scheme.toLowerCase();

    if (name.contains('pm-kisan')) {
      return [
        _DocumentItem(
          title: 'Aadhaar Card',
          description: 'Valid Aadhaar identity proof of the applicant.',
          icon: Icons.badge_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Land Ownership Record',
          description: 'Document proving ownership of agricultural land.',
          icon: Icons.landscape_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Bank Account Details',
          description: 'Active bank account for receiving benefits.',
          icon: Icons.account_balance_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Mobile Number',
          description: 'Registered mobile number for verification and updates.',
          icon: Icons.phone_android_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Passport Size Photograph',
          description: 'Recent photograph of the applicant.',
          icon: Icons.photo_camera_rounded,
          required: false,
        ),
      ];
    }

    if (name.contains('scholarship')) {
      return [
        _DocumentItem(
          title: 'Aadhaar Card',
          description: 'Identity and address verification document.',
          icon: Icons.badge_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Student ID Card',
          description: 'Valid identification issued by the educational institution.',
          icon: Icons.school_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Previous Academic Mark Sheet',
          description: 'Latest available academic result or mark sheet.',
          icon: Icons.menu_book_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Income Certificate',
          description: 'Valid family income certificate where applicable.',
          icon: Icons.receipt_long_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Bank Account Details',
          description: 'Student or eligible beneficiary bank account details.',
          icon: Icons.account_balance_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Passport Size Photograph',
          description: 'Recent photograph of the student.',
          icon: Icons.photo_camera_rounded,
          required: false,
        ),
      ];
    }

    if (name.contains('ayushman')) {
      return [
        _DocumentItem(
          title: 'Aadhaar Card',
          description: 'Identity verification document.',
          icon: Icons.badge_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Family ID / Ration Card',
          description: 'Family identification document, where applicable.',
          icon: Icons.family_restroom_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Mobile Number',
          description: 'Active mobile number for communication.',
          icon: Icons.phone_android_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Address Proof',
          description: 'Valid document confirming residential address.',
          icon: Icons.home_work_rounded,
          required: false,
        ),
      ];
    }

    if (name.contains('awas')) {
      return [
        _DocumentItem(
          title: 'Aadhaar Card',
          description: 'Identity proof of the applicant.',
          icon: Icons.badge_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Address Proof',
          description: 'Valid proof of current residential address.',
          icon: Icons.home_work_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Income Certificate',
          description: 'Proof of annual family income.',
          icon: Icons.receipt_long_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Bank Account Details',
          description: 'Active bank account information.',
          icon: Icons.account_balance_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Land / Property Documents',
          description: 'Relevant property or land documents, if applicable.',
          icon: Icons.home_rounded,
          required: false,
        ),
      ];
    }

    if (name.contains('skill india')) {
      return [
        _DocumentItem(
          title: 'Aadhaar Card',
          description: 'Identity verification document.',
          icon: Icons.badge_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Educational Certificate',
          description: 'Latest qualification or educational certificate.',
          icon: Icons.school_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Address Proof',
          description: 'Valid residential address proof.',
          icon: Icons.location_on_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Passport Size Photograph',
          description: 'Recent photograph of the applicant.',
          icon: Icons.photo_camera_rounded,
          required: true,
        ),
        _DocumentItem(
          title: 'Bank Account Details',
          description: 'Bank details where required for the selected program.',
          icon: Icons.account_balance_rounded,
          required: false,
        ),
      ];
    }

    // Default documents for categories or other schemes.
    return [
      _DocumentItem(
        title: 'Aadhaar Card',
        description: 'Valid government-issued identity proof.',
        icon: Icons.badge_rounded,
        required: true,
      ),
      _DocumentItem(
        title: 'Address Proof',
        description: 'Valid document confirming residential address.',
        icon: Icons.location_on_rounded,
        required: true,
      ),
      _DocumentItem(
        title: 'Mobile Number',
        description: 'Active mobile number for verification and updates.',
        icon: Icons.phone_android_rounded,
        required: true,
      ),
      _DocumentItem(
        title: 'Bank Account Details',
        description: 'Bank details where financial benefits are applicable.',
        icon: Icons.account_balance_rounded,
        required: false,
      ),
      _DocumentItem(
        title: 'Passport Size Photograph',
        description: 'Recent photograph of the applicant.',
        icon: Icons.photo_camera_rounded,
        required: false,
      ),
    ];
  }

  // ------------------------------------------------------------
  // MAIN UI
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final requiredCount =
        _documents.where((document) => document.required).length;

    final checkedRequiredCount = _documents
        .asMap()
        .entries
        .where(
          (entry) =>
              entry.value.required && _checkedDocuments.contains(entry.key),
        )
        .length;

    final progress = requiredCount == 0
        ? 0.0
        : checkedRequiredCount / requiredCount;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeroCard(),
                    const SizedBox(height: 18),
                    _buildProgressCard(
                      requiredCount,
                      checkedRequiredCount,
                      progress,
                    ),
                    const SizedBox(height: 22),
                    _buildSectionHeading(),
                    const SizedBox(height: 12),
                    ..._documents.asMap().entries.map(
                          (entry) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildDocumentCard(
                              entry.key,
                              entry.value,
                            ),
                          ),
                        ),
                    const SizedBox(height: 8),
                    _buildImportantNote(),
                    const SizedBox(height: 18),
                    _buildChecklistButton(),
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
            color: Colors.black.withValues(alpha: 0.035),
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
                  'Required Documents',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: darkBlue,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Prepare before you apply',
                  style: TextStyle(
                    fontSize: 11.5,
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
              color: const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.description_rounded,
              color: primaryBlue,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // HERO CARD
  // ------------------------------------------------------------

  Widget _buildHeroCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF1769E0),
            Color(0xFF104CA6),
          ],
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.20),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -28,
            top: -32,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.folder_copy_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
              const SizedBox(height: 17),
              const Text(
                'Documents for',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                widget.schemeName,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Keep these documents ready to make your application process easier.',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 12.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // PROGRESS
  // ------------------------------------------------------------

  Widget _buildProgressCard(
    int requiredCount,
    int checkedRequiredCount,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE5EBF3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF9F0),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: const Icon(
                  Icons.checklist_rounded,
                  color: Color(0xFF168A4A),
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Document Checklist',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: darkBlue,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Mark documents you already have',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$checkedRequiredCount/$requiredCount',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: primaryBlue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: const Color(0xFFE9EEF5),
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF1769E0),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // SECTION HEADING
  // ------------------------------------------------------------

  Widget _buildSectionHeading() {
    final requiredCount =
        _documents.where((document) => document.required).length;

    final optionalCount =
        _documents.where((document) => !document.required).length;

    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Documents',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: darkBlue,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Review everything before applying',
                style: TextStyle(
                  fontSize: 11.5,
                  color: Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '$requiredCount required',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: Color(0xFFE05252),
              ),
            ),
            Text(
              '$optionalCount optional',
              style: const TextStyle(
                fontSize: 10,
                color: Color(0xFF8A96A6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // DOCUMENT CARD
  // ------------------------------------------------------------

  Widget _buildDocumentCard(
    int index,
    _DocumentItem document,
  ) {
    final isChecked = _checkedDocuments.contains(index);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isChecked
            ? const Color(0xFFF0FAF4)
            : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isChecked
              ? const Color(0xFFB9E5CA)
              : const Color(0xFFE5EBF3),
          width: isChecked ? 1.4 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isChecked
                  ? const Color(0xFFDDF5E6)
                  : const Color(0xFFEAF2FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              document.icon,
              color: isChecked
                  ? const Color(0xFF168A4A)
                  : primaryBlue,
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        document.title,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: darkBlue,
                        ),
                      ),
                    ),
                    if (document.required) ...[
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF0F0),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Required',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFD64545),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  document.description,
                  style: const TextStyle(
                    fontSize: 11.5,
                    height: 1.4,
                    color: Color(0xFF718096),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              setState(() {
                if (isChecked) {
                  _checkedDocuments.remove(index);
                } else {
                  _checkedDocuments.add(index);
                }
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: isChecked
                    ? const Color(0xFF168A4A)
                    : Colors.white,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(
                  color: isChecked
                      ? const Color(0xFF168A4A)
                      : const Color(0xFFCBD5E1),
                  width: 1.5,
                ),
              ),
              child: isChecked
                  ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 18,
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // IMPORTANT NOTE
  // ------------------------------------------------------------

  Widget _buildImportantNote() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E8),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFF5D98A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFFFE9B3),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFFB77900),
              size: 21,
            ),
          ),
          const SizedBox(width: 11),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Important',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF8A6100),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Document requirements may vary depending on your state, category and application type. Always verify the latest requirements with the official department before submitting.',
                  style: TextStyle(
                    fontSize: 11.5,
                    height: 1.5,
                    color: Color(0xFF7A6540),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // CHECKLIST BUTTON
  // ------------------------------------------------------------

  Widget _buildChecklistButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton.icon(
        onPressed: _showChecklistSummary,
        icon: const Icon(
          Icons.check_circle_outline_rounded,
          size: 21,
        ),
        label: const Text(
          'View My Checklist',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // CHECKLIST SUMMARY
  // ------------------------------------------------------------

  void _showChecklistSummary() {
    final checked = _documents
        .asMap()
        .entries
        .where((entry) => _checkedDocuments.contains(entry.key))
        .map((entry) => entry.value)
        .toList();

    final remaining = _documents
        .asMap()
        .entries
        .where((entry) => !_checkedDocuments.contains(entry.key))
        .map((entry) => entry.value)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: const BoxConstraints(
            maxHeight: 650,
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 25),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5DCE6),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 45,
                    height: 45,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.fact_check_rounded,
                      color: primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'My Document Checklist',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: darkBlue,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _summaryHeader(
                        'Ready',
                        checked.length,
                        const Color(0xFF168A4A),
                      ),
                      if (checked.isEmpty)
                        _emptySummary(
                          'No documents marked as ready yet.',
                          Icons.inventory_2_outlined,
                        )
                      else
                        ...checked.map(
                          (document) => _summaryRow(
                            document,
                            true,
                          ),
                        ),
                      const SizedBox(height: 15),
                      _summaryHeader(
                        'Still to prepare',
                        remaining.length,
                        const Color(0xFFD64545),
                      ),
                      if (remaining.isEmpty)
                        _emptySummary(
                          'You have checked all listed documents.',
                          Icons.verified_rounded,
                        )
                      else
                        ...remaining.map(
                          (document) => _summaryRow(
                            document,
                            false,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(sheetContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryHeader(
    String title,
    int count,
    Color color,
  ) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(width: 7),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryRow(
    _DocumentItem document,
    bool checked,
  ) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(
            checked
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            color: checked
                ? const Color(0xFF168A4A)
                : const Color(0xFFADB7C4),
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              document.title,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: darkBlue,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptySummary(
    String text,
    IconData icon,
  ) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FC),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: const Color(0xFF8A96A6),
            size: 19,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 11.5,
                color: Color(0xFF718096),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// DOCUMENT MODEL
// ============================================================

class _DocumentItem {
  final String title;
  final String description;
  final IconData icon;
  final bool required;

  const _DocumentItem({
    required this.title,
    required this.description,
    required this.icon,
    required this.required,
  });
}