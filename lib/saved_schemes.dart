import 'dart:async';

import 'package:flutter/material.dart';

import 'scheme_details.dart';
import 'services/saved_schemes_service.dart';

class SavedSchemesPage extends StatefulWidget {
  const SavedSchemesPage({super.key});

  @override
  State<SavedSchemesPage> createState() => _SavedSchemesPageState();
}

class _SavedSchemesPageState extends State<SavedSchemesPage> {
  static const Color primaryBlue = Color(0xFF1769E0);
  static const Color darkBlue = Color(0xFF0B2D5C);

  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'All';

  final SavedSchemesService _service = SavedSchemesService.instance;
  StreamSubscription<List<Map<String, dynamic>>>? _sub;

  List<SavedScheme> _savedSchemes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _sub = _service.watch().listen(
      (rows) {
        if (!mounted) return;
        setState(() {
          _savedSchemes = rows.map(SavedScheme.fromMap).toList();
          _loading = false;
        });
      },
      onError: (_) {
        if (!mounted) return;
        setState(() => _loading = false);
        _toast('Could not load saved schemes. Check your connection.');
      },
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  final List<String> _filters = [
    'All',
    'Education',
    'Healthcare',
    'Agriculture',
    'Housing',
  ];

  @override
  void dispose() {
    _sub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  // ================================================================
  // FILTERED LIST
  // ================================================================

  List<SavedScheme> get _filteredSchemes {
    final query = _searchController.text.trim().toLowerCase();

    return _savedSchemes.where((scheme) {
      final matchesSearch =
          scheme.title.toLowerCase().contains(query) ||
          scheme.category.toLowerCase().contains(query) ||
          scheme.description.toLowerCase().contains(query);

      final matchesFilter =
          _selectedFilter == 'All' ||
          scheme.category == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  // ================================================================
  // OPEN DETAILS
  // ================================================================

  void _openScheme(SavedScheme scheme) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SchemeDetailsPage(
          schemeName: scheme.title,
        ),
      ),
    );
  }

  // ================================================================
  // REMOVE SCHEME
  // ================================================================

  Future<void> _removeScheme(SavedScheme scheme) async {
    try {
      await _service.remove(scheme.title);
    } catch (_) {
      _toast('Could not remove ${scheme.title}. Please try again.');
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${scheme.title} removed from saved schemes'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            _service.save(
              title: scheme.title,
              category: scheme.category,
              description: scheme.description,
            );
          },
        ),
      ),
    );
  }

  // ================================================================
  // CLEAR ALL
  // ================================================================

  Future<void> _clearAll() async {
    if (_savedSchemes.isEmpty) {
      return;
    }

    final backup = List<SavedScheme>.from(_savedSchemes);

    try {
      await _service.removeAll(backup.map((e) => e.title).toList());
    } catch (_) {
      _toast('Could not clear saved schemes. Please try again.');
      return;
    }
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('All saved schemes removed'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            for (final item in backup) {
              _service.save(
                title: item.title,
                category: item.category,
                description: item.description,
              );
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final schemes = _filteredSchemes;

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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ==================================================
                    // SUMMARY CARD
                    // ==================================================

                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFFEAF3FF),
                              Color(0xFFDDEBFF),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(19),
                              ),
                              child: const Icon(
                                Icons.bookmark_rounded,
                                color: primaryBlue,
                                size: 31,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'YOUR COLLECTION',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.4,
                                      color: primaryBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    '${_savedSchemes.length} Saved Schemes',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: darkBlue,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Keep useful schemes close at hand.',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFF667085),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // ==================================================
                    // SEARCH
                    // ==================================================

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Container(
                        height: 55,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(
                            color: const Color(0xFFE5EAF2),
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (_) {
                            setState(() {});
                          },
                          decoration: InputDecoration(
                            hintText: 'Search saved schemes...',
                            hintStyle: const TextStyle(
                              color: Color(0xFF98A2B3),
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(
                              Icons.search_rounded,
                              color: primaryBlue,
                              size: 23,
                            ),
                            suffixIcon:
                                _searchController.text.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() {});
                                        },
                                        icon: const Icon(
                                          Icons.close_rounded,
                                          color: Color(0xFF98A2B3),
                                          size: 20,
                                        ),
                                      )
                                    : null,
                            border: InputBorder.none,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 17),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // ==================================================
                    // FILTERS
                    // ==================================================

                    SizedBox(
                      height: 40,
                      child: ListView.builder(
                        padding:
                            const EdgeInsets.symmetric(horizontal: 20),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemCount: _filters.length,
                        itemBuilder: (context, index) {
                          final filter = _filters[index];

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedFilter = filter;
                              });
                            },
                            child: AnimatedContainer(
                              duration:
                                  const Duration(milliseconds: 220),
                              margin:
                                  const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: _selectedFilter == filter
                                    ? primaryBlue
                                    : Colors.white,
                                borderRadius:
                                    BorderRadius.circular(22),
                                border: Border.all(
                                  color: _selectedFilter == filter
                                      ? primaryBlue
                                      : const Color(0xFFE2E7EF),
                                ),
                              ),
                              child: Text(
                                filter,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _selectedFilter == filter
                                      ? Colors.white
                                      : const Color(0xFF667085),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ==================================================
                    // SECTION TITLE
                    // ==================================================

                    Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          const Text(
                            'Saved for Later',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: darkBlue,
                            ),
                          ),
                          const Spacer(),
                          if (_savedSchemes.isNotEmpty)
                            GestureDetector(
                              onTap: _clearAll,
                              child: const Text(
                                'Clear All',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFDC2626),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // ==================================================
                    // SCHEMES
                    // ==================================================

                    if (_loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: primaryBlue,
                          ),
                        ),
                      )
                    else if (schemes.isEmpty)
                      _buildEmptyState()
                    else
                      ...schemes.map(
                        (scheme) => _schemeCard(scheme),
                      ),

                    const SizedBox(height: 12),

                    // ==================================================
                    // INFORMATION CARD
                    // ==================================================

                    if (_savedSchemes.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: const Color(0xFFE8ECF3),
                            ),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                color: primaryBlue,
                                size: 21,
                              ),
                              SizedBox(width: 11),
                              Expanded(
                                child: Text(
                                  'Saved schemes help you quickly return to important government services.',
                                  style: TextStyle(
                                    fontSize: 10,
                                    height: 1.45,
                                    color: Color(0xFF667085),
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
            ),
          ],
        ),
      ),
    );
  }

  // ================================================================
  // HEADER
  // ================================================================

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 17, 20, 13),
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
                  'MY COLLECTION',
                  style: TextStyle(
                    color: primaryBlue,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Saved Schemes',
                  style: TextStyle(
                    color: darkBlue,
                    fontSize: 21,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF3FF),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.bookmark_rounded,
              color: primaryBlue,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  // ================================================================
  // SCHEME CARD
  // ================================================================

  Widget _schemeCard(SavedScheme scheme) {
    return GestureDetector(
      onTap: () {
        _openScheme(scheme);
      },
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 13),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFE8ECF3),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ICON
            Container(
              width: 57,
              height: 57,
              decoration: BoxDecoration(
                color: scheme.color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                scheme.icon,
                color: scheme.color,
                size: 29,
              ),
            ),

            const SizedBox(width: 13),

            // CONTENT
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          scheme.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: darkBlue,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          _removeScheme(scheme);
                        },
                        child: Container(
                          width: 33,
                          height: 33,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF1F2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.bookmark_rounded,
                            color: Color(0xFFDC2626),
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 5),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.color.withValues(alpha: 0.09),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          scheme.category,
                          style: TextStyle(
                            fontSize: 8,
                            color: scheme.color,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4F7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          scheme.tag,
                          style: const TextStyle(
                            fontSize: 7,
                            color: Color(0xFF667085),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  Text(
                    scheme.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      height: 1.4,
                      color: Color(0xFF667085),
                    ),
                  ),

                  const SizedBox(height: 9),

                  const Row(
                    children: [
                      Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 10,
                          color: primaryBlue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward_rounded,
                        color: primaryBlue,
                        size: 14,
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
  // EMPTY STATE
  // ================================================================

  Widget _buildEmptyState() {
    final bool hasSearch =
        _searchController.text.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 40,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: const Color(0xFFE8ECF3),
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 82,
              height: 82,
              decoration: const BoxDecoration(
                color: Color(0xFFEAF3FF),
                shape: BoxShape.circle,
              ),
              child: Icon(
                hasSearch
                    ? Icons.search_off_rounded
                    : Icons.bookmark_border_rounded,
                color: primaryBlue,
                size: 40,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              hasSearch
                  ? 'No Matching Schemes'
                  : 'No Saved Schemes',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: darkBlue,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              hasSearch
                  ? 'Try another search term or change the filter.'
                  : 'Save useful government schemes here so you can easily find them later.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11,
                height: 1.5,
                color: Color(0xFF667085),
              ),
            ),

            if (hasSearch) ...[
              const SizedBox(height: 17),
              TextButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _selectedFilter = 'All';
                  });
                },
                child: const Text(
                  'Clear Search & Filters',
                  style: TextStyle(
                    color: primaryBlue,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ==================================================================
// SAVED SCHEME MODEL
// ==================================================================

class SavedScheme {
  final String title;
  final String category;
  final String description;
  final IconData icon;
  final Color color;
  final String tag;

  SavedScheme({
    required this.title,
    required this.category,
    required this.description,
    required this.icon,
    required this.color,
    required this.tag,
  });

  factory SavedScheme.fromMap(Map<String, dynamic> map) {
    final category = (map['category'] ?? '').toString();
    return SavedScheme(
      title: (map['title'] ?? '').toString(),
      category: category,
      description: (map['description'] ?? '').toString(),
      icon: _iconFor(category),
      color: _colorFor(category),
      tag: (map['tag'] ?? SavedSchemesService.tagFor(category)).toString(),
    );
  }

  static IconData _iconFor(String category) {
    switch (category) {
      case 'Agriculture':
        return Icons.agriculture_rounded;
      case 'Education':
        return Icons.school_rounded;
      case 'Healthcare':
        return Icons.health_and_safety_rounded;
      case 'Housing':
        return Icons.home_work_rounded;
      default:
        return Icons.account_balance_rounded;
    }
  }

  static Color _colorFor(String category) {
    switch (category) {
      case 'Agriculture':
        return const Color(0xFF16A34A);
      case 'Education':
        return const Color(0xFF7C3AED);
      case 'Healthcare':
        return const Color(0xFFDC2626);
      case 'Housing':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFF1769E0);
    }
  }
}