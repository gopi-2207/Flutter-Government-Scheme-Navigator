import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';

class EditServicePage extends StatefulWidget {
  final Map<String, dynamic> service;

  const EditServicePage({
    super.key,
    required this.service,
  });

  @override
  State<EditServicePage> createState() => _EditServicePageState();
}

class _EditServicePageState extends State<EditServicePage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _documentsController;
  late final TextEditingController _processingController;
  late final TextEditingController _departmentController;
  late final TextEditingController _applicationUrlController;

  late String _selectedCategory;
  late bool _isActive;
  bool _isUpdating = false;

  final List<String> _categories = [
    'Identity',
    'Transport',
    'Education',
    'Health',
    'Employment',
    'Certificates',
  ];

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.service['name']?.toString() ?? '',
    );

    _descriptionController = TextEditingController(
      text: widget.service['description']?.toString() ?? '',
    );

    _documentsController = TextEditingController(
      text: widget.service['documents']?.toString() ?? '',
    );

    _processingController = TextEditingController(
      text: widget.service['processingTime']?.toString() ?? '',
    );

    _departmentController = TextEditingController(
      text: widget.service['department']?.toString() ?? '',
    );

    _applicationUrlController = TextEditingController(
      text: widget.service['applicationUrl']?.toString() ?? '',
    );

    final category = widget.service['category']?.toString() ?? 'Identity';

    _selectedCategory = _categories.contains(category)
        ? category
        : 'Identity';

    _isActive = widget.service['status']?.toString() == 'Active';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _documentsController.dispose();
    _processingController.dispose();
    _departmentController.dispose();
    _applicationUrlController.dispose();
    super.dispose();
  }

  Future<void> _updateService() async {
    if (!_formKey.currentState!.validate()) return;
    final id = widget.service['id']?.toString();
    if (id == null || id.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Missing service document ID')),
      );
      return;
    }
    setState(() => _isUpdating = true);
    try {
      await FirestoreRepository.instance.update('services', id, {
        'name': _nameController.text.trim(),
        'description': _descriptionController.text.trim(),
        'documents': int.tryParse(_documentsController.text.trim()) ?? 0,
        'processingTime': _processingController.text.trim(),
        'category': _selectedCategory,
        'department': _departmentController.text.trim(),
        'applicationUrl': _applicationUrlController.text.trim(),
        'status': _isActive ? 'Active' : 'Inactive',
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service updated in Firebase')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update service: $e')),
      );
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  void _cancel() {
    Navigator.pop(context);
  }

  String? _requiredValidator(
    String? value,
    String fieldName,
  ) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: _isUpdating
              ? null
              : () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: Color(0xFF172B4D),
          ),
        ),
        title: const Text(
          'Edit Service',
          style: TextStyle(
            color: Color(0xFF172B4D),
            fontSize: 19,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              18,
              18,
              18,
              110,
            ),
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildServiceIdCard(),
              const SizedBox(height: 16),
              _buildBasicInformation(),
              const SizedBox(height: 16),
              _buildServiceDetails(),
              const SizedBox(height: 16),
              _buildApplicationInformation(),
              const SizedBox(height: 16),
              _buildStatusCard(),
            ],
          ),
        ),
      ),
      bottomSheet: _buildBottomActions(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF164489),
            Color(0xFF2F6DB5),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF164489).withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.edit_document,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 15),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Update Service',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Modify government service information',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceIdCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFD6E5FA),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.tag_rounded,
              color: Color(0xFF164489),
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'Service ID',
            style: TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12,
            ),
          ),
          const Spacer(),
          Text(
            widget.service['id']?.toString() ?? 'N/A',
            style: const TextStyle(
              color: Color(0xFF164489),
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInformation() {
    return _sectionCard(
      title: 'Basic Information',
      subtitle: 'Update the main information about this service',
      icon: Icons.info_outline_rounded,
      children: [
        _buildLabel('Service Name'),
        _buildTextField(
          controller: _nameController,
          hintText: 'e.g. Aadhaar Update',
          prefixIcon: Icons.miscellaneous_services_outlined,
          validator: (value) =>
              _requiredValidator(value, 'Service name'),
        ),
        const SizedBox(height: 18),
        _buildLabel('Category'),
        _buildCategoryDropdown(),
        const SizedBox(height: 18),
        _buildLabel('Department / Authority'),
        _buildTextField(
          controller: _departmentController,
          hintText: 'e.g. UIDAI',
          prefixIcon: Icons.account_balance_outlined,
          validator: (value) =>
              _requiredValidator(value, 'Department'),
        ),
      ],
    );
  }

  Widget _buildServiceDetails() {
    return _sectionCard(
      title: 'Service Details',
      subtitle: 'Update information visible to citizens',
      icon: Icons.description_outlined,
      children: [
        _buildLabel('Description'),
        _buildTextField(
          controller: _descriptionController,
          hintText: 'Describe this government service...',
          prefixIcon: Icons.notes_rounded,
          maxLines: 5,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Description is required';
            }

            if (value.trim().length < 20) {
              return 'Description should contain at least 20 characters';
            }

            return null;
          },
        ),
        const SizedBox(height: 18),
        _buildLabel('Required Documents'),
        _buildTextField(
          controller: _documentsController,
          hintText: 'e.g. 4',
          prefixIcon: Icons.folder_copy_outlined,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Number of documents is required';
            }

            final number = int.tryParse(value.trim());

            if (number == null || number < 1) {
              return 'Enter a valid document count';
            }

            return null;
          },
        ),
        const SizedBox(height: 18),
        _buildLabel('Processing Time'),
        _buildTextField(
          controller: _processingController,
          hintText: 'e.g. 7–15 Days',
          prefixIcon: Icons.schedule_outlined,
          validator: (value) =>
              _requiredValidator(value, 'Processing time'),
        ),
      ],
    );
  }

  Widget _buildApplicationInformation() {
    return _sectionCard(
      title: 'Application Information',
      subtitle: 'Update where citizens can apply',
      icon: Icons.language_rounded,
      children: [
        _buildLabel('Application Website'),
        _buildTextField(
          controller: _applicationUrlController,
          hintText: 'https://example.gov.in',
          prefixIcon: Icons.link_rounded,
          keyboardType: TextInputType.url,
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Application website is required';
            }

            final url = value.trim();

            if (!url.startsWith('http://') &&
                !url.startsWith('https://')) {
              return 'Enter a valid URL';
            }

            return null;
          },
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.security_rounded,
                size: 19,
                color: Color(0xFF164489),
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Make sure the application link belongs to an '
                  'official government website before saving.',
                  style: TextStyle(
                    color: Color(0xFF31527D),
                    fontSize: 12,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFE5EAF0),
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
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: _isActive
                  ? const Color(0xFFEAF8EF)
                  : const Color(0xFFFFF3F3),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              _isActive
                  ? Icons.check_circle_outline_rounded
                  : Icons.pause_circle_outline_rounded,
              color: _isActive
                  ? const Color(0xFF16A34A)
                  : const Color(0xFFDC2626),
            ),
          ),
          const SizedBox(width: 13),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Service Status',
                  style: TextStyle(
                    color: Color(0xFF172B4D),
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Active services are visible to citizens.',
                  style: TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: _isActive,
            activeThumbColor: const Color(0xFF164489),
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

  Widget _sectionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFE5EAF0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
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
                        fontSize: 11.5,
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

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: const TextStyle(
          color: Color(0xFF172B4D),
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    String? Function(String?)? validator,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(
        color: Color(0xFF172B4D),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(
          color: Color(0xFF94A3B8),
          fontSize: 13,
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.only(
            bottom: maxLines > 1 ? 65 : 0,
          ),
          child: Icon(
            prefixIcon,
            color: const Color(0xFF64748B),
            size: 20,
          ),
        ),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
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

  Widget _buildCategoryDropdown() {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedCategory,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Color(0xFF64748B),
          ),
          style: const TextStyle(
            color: Color(0xFF172B4D),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          items: _categories.map((category) {
            return DropdownMenuItem<String>(
              value: category,
              child: Row(
                children: [
                  const Icon(
                    Icons.category_outlined,
                    size: 19,
                    color: Color(0xFF164489),
                  ),
                  const SizedBox(width: 10),
                  Text(category),
                ],
              ),
            );
          }).toList(),
          onChanged: _isUpdating
              ? null
              : (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
        ),
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(
        18,
        12,
        18,
        14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _isUpdating ? null : _cancel,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  foregroundColor: const Color(0xFF164489),
                  side: const BorderSide(
                    color: Color(0xFF164489),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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
                    _isUpdating ? null : _updateService,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: const Color(0xFF164489),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor:
                      const Color(0xFF9AAAC0),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isUpdating
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment:
                            MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.save_rounded,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Update Service',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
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