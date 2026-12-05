import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';

class EditSchemePage extends StatefulWidget {
  final Map<String, dynamic> scheme;

  const EditSchemePage({
    super.key,
    required this.scheme,
  });

  @override
  State<EditSchemePage> createState() => _EditSchemePageState();
}

class _EditSchemePageState extends State<EditSchemePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _benefitController;
  late final TextEditingController _eligibilityController;
  late final TextEditingController _documentsController;
  late final TextEditingController _departmentController;
  late final TextEditingController _applicationUrlController;
  late final TextEditingController _processingController;

  String? _selectedCategory;
  bool _isActive = true;
  bool _isUpdating = false;

  final List<String> _categories = [
    'Education',
    'Health',
    'Employment',
    'Women & Child',
    'Agriculture',
    'Financial Support',
    'Housing',
    'Social Welfare',
    'Senior Citizens',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.scheme['name']?.toString() ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.scheme['description']?.toString() ?? '',
    );

    _benefitController = TextEditingController(
      text: widget.scheme['benefit']?.toString() ?? '',
    );

    _eligibilityController = TextEditingController(
      text: widget.scheme['eligibility']?.toString() ?? '',
    );

    _documentsController = TextEditingController(
      text: widget.scheme['documents']?.toString() ?? '',
    );

    _departmentController = TextEditingController(
      text: widget.scheme['department']?.toString() ?? '',
    );

    _applicationUrlController = TextEditingController(
      text: widget.scheme['applicationUrl']?.toString() ?? '',
    );

    _processingController = TextEditingController(
      text: widget.scheme['processingTime']?.toString() ?? '',
    );

    final category = widget.scheme['category']?.toString();

    if (category != null && _categories.contains(category)) {
      _selectedCategory = category;
    }

    _isActive =
        widget.scheme['status']?.toString().toLowerCase() != 'inactive';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _benefitController.dispose();
    _eligibilityController.dispose();
    _documentsController.dispose();
    _departmentController.dispose();
    _applicationUrlController.dispose();
    _processingController.dispose();
    super.dispose();
  }

  Future<void> _updateScheme() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a scheme category')),
      );
      return;
    }
    final id = widget.scheme['id']?.toString();
    if (id == null || id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing scheme document ID')),
      );
      return;
    }
    setState(() => _isUpdating = true);
    try {
      await FirestoreRepository.instance.update('schemes', id, {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'benefit': _benefitController.text.trim(),
        'eligibility': _eligibilityController.text.trim(),
        'documents': int.tryParse(_documentsController.text.trim()) ?? 0,
        'category': _selectedCategory,
        'department': _departmentController.text.trim(),
        'applicationUrl': _applicationUrlController.text.trim(),
        'processingTime': _processingController.text.trim(),
        'status': _isActive ? 'Active' : 'Inactive',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Scheme updated in Firebase')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update scheme: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  void _cancel() {
    if (_isUpdating) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF164489),
        foregroundColor: Colors.white,
        title: const Text(
          'Edit Scheme',
          style: TextStyle(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              16,
              18,
              16,
              110,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 900,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSchemeIdCard(),
                    const SizedBox(height: 18),

                    _buildBasicInformationCard(),
                    const SizedBox(height: 16),

                    _buildEligibilityBenefitCard(),
                    const SizedBox(height: 16),

                    _buildApplicationCard(),
                    const SizedBox(height: 16),

                    _buildStatusCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildSchemeIdCard() {
    final schemeId =
        widget.scheme['id']?.toString() ?? 'SCH001';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFC9DBF5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF164489),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.edit_note_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Editing Scheme',
                  style: TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Scheme ID: $schemeId',
                  style: const TextStyle(
                    color: Color(0xFF526581),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'EDIT',
              style: TextStyle(
                color: Color(0xFF164489),
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInformationCard() {
    return _buildSectionCard(
      title: 'Basic Information',
      subtitle: 'Update the main details of this government scheme.',
      icon: Icons.info_outline_rounded,
      children: [
        _buildTextField(
          controller: _nameController,
          label: 'Scheme Name',
          hint: 'e.g. PM Kisan Samman Nidhi',
          icon: Icons.badge_outlined,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Scheme name is required';
            }

            if (value.trim().length < 3) {
              return 'Enter a valid scheme name';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),

        _buildDropdown(),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _departmentController,
          label: 'Department / Authority',
          hint: 'e.g. Ministry of Agriculture',
          icon: Icons.account_balance_outlined,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Department / Authority is required';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _descriptionController,
          label: 'Scheme Description',
          hint: 'Describe the purpose of the scheme...',
          icon: Icons.description_outlined,
          maxLines: 5,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Scheme description is required';
            }

            if (value.trim().length < 20) {
              return 'Description should contain at least 20 characters';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildEligibilityBenefitCard() {
    return _buildSectionCard(
      title: 'Eligibility & Benefits',
      subtitle: 'Update eligibility and financial or service benefits.',
      icon: Icons.stars_outlined,
      children: [
        _buildTextField(
          controller: _benefitController,
          label: 'Scheme Benefit',
          hint: 'e.g. ₹6,000 financial assistance per year',
          icon: Icons.currency_rupee_rounded,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Scheme benefit is required';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _eligibilityController,
          label: 'Eligibility Criteria',
          hint: 'e.g. Eligible farmer families',
          icon: Icons.verified_user_outlined,
          maxLines: 4,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Eligibility criteria is required';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _documentsController,
          label: 'Required Documents',
          hint: 'e.g. 4',
          icon: Icons.folder_copy_outlined,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Number of required documents is required';
            }

            final number = int.tryParse(value.trim());

            if (number == null || number <= 0) {
              return 'Enter a valid number greater than 0';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildApplicationCard() {
    return _buildSectionCard(
      title: 'Application Details',
      subtitle: 'Update processing and online application information.',
      icon: Icons.assignment_outlined,
      children: [
        _buildTextField(
          controller: _processingController,
          label: 'Processing Time',
          hint: 'e.g. 15–30 Days',
          icon: Icons.schedule_outlined,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Processing time is required';
            }

            return null;
          },
        ),
        const SizedBox(height: 16),

        _buildTextField(
          controller: _applicationUrlController,
          label: 'Application Website',
          hint: 'https://example.gov.in',
          icon: Icons.language_outlined,
          keyboardType: TextInputType.url,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Application website is required';
            }

            final url = value.trim();

            if (!url.startsWith('http://') &&
                !url.startsWith('https://')) {
              return 'Enter a valid URL starting with http:// or https://';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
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
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFE8F7EE),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.power_settings_new_rounded,
              color: Color(0xFF16A34A),
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Scheme Status',
                  style: TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Control whether citizens can view this scheme.',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: _isActive,
            activeThumbColor: const Color(0xFF16A34A),
            onChanged: _isUpdating
                ? null
                : (value) {
                    setState(() {
                      _isActive = value;
                    });
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedCategory,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Category',
        hintText: 'Select scheme category',
        prefixIcon: const Icon(
          Icons.category_outlined,
          color: Color(0xFF164489),
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFF164489),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFDC2626),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFDC2626),
            width: 1.5,
          ),
        ),
      ),
      items: _categories.map((category) {
        return DropdownMenuItem<String>(
          value: category,
          child: Text(category),
        );
      }).toList(),
      onChanged: _isUpdating
          ? null
          : (value) {
              setState(() {
                _selectedCategory = value;
              });
            },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select a category';
        }

        return null;
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_isUpdating,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: validator,
      textInputAction:
          maxLines > 1
              ? TextInputAction.newline
              : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: maxLines > 1,
        prefixIcon: Padding(
          padding: EdgeInsets.only(
            top: maxLines > 1 ? 13 : 0,
          ),
          child: Icon(
            icon,
            color: const Color(0xFF164489),
          ),
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE2E8F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFF164489),
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFDC2626),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFDC2626),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: const Color(0xFF164489),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Color(0xFF172B4D),
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12.5,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...children,
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          16,
          12,
          16,
          12,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: Color(0xFFE2E8F0),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isUpdating ? null : _cancel,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  foregroundColor: const Color(0xFF475569),
                  side: const BorderSide(
                    color: Color(0xFFCBD5E1),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text(
                  'Cancel',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed:
                    _isUpdating ? null : _updateScheme,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  backgroundColor: const Color(0xFF164489),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: _isUpdating
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.save_outlined,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Update Scheme',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}