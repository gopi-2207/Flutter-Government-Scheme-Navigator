import 'package:flutter/material.dart';

class NearbyOfficesPage extends StatefulWidget {
  const NearbyOfficesPage({super.key});

  @override
  State<NearbyOfficesPage> createState() => _NearbyOfficesPageState();
}

class _NearbyOfficesPageState extends State<NearbyOfficesPage> {
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  bool _showOnlyOpen = false;

  final List<_Office> _offices = [
    _Office(
      name: 'District Collectorate Service Centre',
      category: 'District Office',
      address: 'District Administrative Campus',
      distance: '2.4 km',
      rating: 4.6,
      isOpen: true,
      hours: '10:00 AM – 5:00 PM',
      phone: '+91 1800 123 4567',
      icon: Icons.account_balance_rounded,
    ),
    _Office(
      name: 'Jan Seva Kendra',
      category: 'CSC',
      address: 'Citizen Service Complex',
      distance: '1.8 km',
      rating: 4.4,
      isOpen: true,
      hours: '9:30 AM – 6:00 PM',
      phone: '+91 1800 234 5678',
      icon: Icons.how_to_reg_rounded,
    ),
    _Office(
      name: 'Municipal Citizen Help Desk',
      category: 'Municipal',
      address: 'Civic Centre',
      distance: '3.1 km',
      rating: 4.2,
      isOpen: false,
      hours: '10:00 AM – 5:30 PM',
      phone: '+91 1800 345 6789',
      icon: Icons.location_city_rounded,
    ),
    _Office(
      name: 'Government Hospital Help Desk',
      category: 'Health',
      address: 'Government Medical Campus',
      distance: '4.7 km',
      rating: 4.5,
      isOpen: true,
      hours: '24 Hours',
      phone: '+91 1800 456 7890',
      icon: Icons.local_hospital_rounded,
    ),
    _Office(
      name: 'Education Support Office',
      category: 'Education',
      address: 'Education Department Campus',
      distance: '5.2 km',
      rating: 4.3,
      isOpen: true,
      hours: '10:00 AM – 5:00 PM',
      phone: '+91 1800 567 8901',
      icon: Icons.school_rounded,
    ),
    _Office(
      name: 'Taluka Seva Sadan',
      category: 'District Office',
      address: 'Taluka Administration Complex',
      distance: '7.6 km',
      rating: 4.1,
      isOpen: false,
      hours: '10:30 AM – 5:30 PM',
      phone: '+91 1800 678 9012',
      icon: Icons.domain_rounded,
    ),
  ];

  final List<String> _categories = [
    'All',
    'CSC',
    'District Office',
    'Municipal',
    'Health',
    'Education',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_Office> get _filteredOffices {
    final query = _searchController.text.trim().toLowerCase();

    return _offices.where((office) {
      final matchesSearch =
          query.isEmpty ||
          office.name.toLowerCase().contains(query) ||
          office.category.toLowerCase().contains(query) ||
          office.address.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == 'All' ||
          office.category == _selectedCategory;

      final matchesOpen = !_showOnlyOpen || office.isOpen;

      return matchesSearch && matchesCategory && matchesOpen;
    }).toList();
  }

  void _refreshOffices() {
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Office list refreshed'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF1769E0),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  void _showOfficeDetails(_Office office) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return _OfficeDetailsSheet(
          office: office,
          onCall: () {
            Navigator.pop(context);
            _showCallDialog(office);
          },
          onDirections: () {
            Navigator.pop(context);
            _showDirectionsDialog(office);
          },
        );
      },
    );
  }

  void _showCallDialog(_Office office) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Contact Office',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                office.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'This prototype would open your phone dialer with:',
              ),
              const SizedBox(height: 8),
              Text(
                office.phone,
                style: const TextStyle(
                  color: Color(0xFF1769E0),
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);

                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Calling feature is available in the full app.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.phone_rounded),
              label: const Text('Call'),
            ),
          ],
        );
      },
    );
  }

  void _showDirectionsDialog(_Office office) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Get Directions',
            style: TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                office.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                office.address,
                style: const TextStyle(
                  color: Colors.black54,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF2FF),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.route_rounded,
                      color: Color(0xFF1769E0),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Approximate distance: ${office.distance}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(context);

                ScaffoldMessenger.of(this.context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Directions feature is available in the full app.',
                    ),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              icon: const Icon(Icons.navigation_rounded),
              label: const Text('Start'),
            ),
          ],
        );
      },
    );
  }

  void _showHelpDialog() {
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
                Icons.support_agent_rounded,
                color: Color(0xFF1769E0),
              ),
              SizedBox(width: 10),
              Text(
                'Need Help?',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          content: const Text(
            'Use the search bar or category filters to find the most suitable government office. You can also open an office card to view its details, contact information and directions.',
            style: TextStyle(
              height: 1.5,
              color: Colors.black54,
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final offices = _filteredOffices;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FC),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: RefreshIndicator(
                color: const Color(0xFF1769E0),
                onRefresh: () async {
                  await Future.delayed(
                    const Duration(milliseconds: 700),
                  );
                  setState(() {});
                },
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
                  children: [
                    _buildSearchBox(),
                    const SizedBox(height: 16),
                    _buildLocationBanner(),
                    const SizedBox(height: 18),
                    _buildMapPreview(offices),
                    const SizedBox(height: 22),
                    _buildSectionTitle(),
                    const SizedBox(height: 12),
                    _buildCategoryFilters(),
                    const SizedBox(height: 12),
                    _buildOpenToggle(),
                    const SizedBox(height: 14),
                    if (offices.isEmpty)
                      _buildEmptyState()
                    else
                      ...offices.map(
                        (office) => Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _buildOfficeCard(office),
                        ),
                      ),
                    const SizedBox(height: 8),
                    _buildHelpCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 12),
      child: Row(
        children: [
          _roundIconButton(
            icon: Icons.arrow_back_rounded,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Nearby Offices',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Find government service centres',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          _roundIconButton(
            icon: Icons.refresh_rounded,
            onTap: _refreshOffices,
          ),
        ],
      ),
    );
  }

  Widget _roundIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFFE3EAF3),
            ),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF1C2733),
            size: 22,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Search offices, services or areas...',
          hintStyle: const TextStyle(
            color: Colors.black38,
            fontSize: 14,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Color(0xFF1769E0),
          ),
          suffixIcon: _searchController.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close_rounded),
                ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 17,
          ),
        ),
      ),
    );
  }

  Widget _buildLocationBanner() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF1769E0),
            Color(0xFF3185F5),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1769E0).withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_on_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Location services',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Find service centres around your area',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.my_location_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapPreview(List<_Office> offices) {
    return Container(
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFFE8EEF5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFDCE5EF),
        ),
      ),
      child: Stack(
        children: [
          // Background roads.
          Positioned(
            left: -30,
            top: 90,
            child: Transform.rotate(
              angle: -0.18,
              child: Container(
                width: 480,
                height: 18,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: 80,
            top: -60,
            child: Transform.rotate(
              angle: 0.72,
              child: Container(
                width: 420,
                height: 14,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: -40,
            top: 155,
            child: Transform.rotate(
              angle: 0.34,
              child: Container(
                width: 480,
                height: 10,
                color: Colors.white,
              ),
            ),
          ),
          Positioned(
            left: 145,
            top: -30,
            child: Transform.rotate(
              angle: -0.32,
              child: Container(
                width: 400,
                height: 8,
                color: Colors.white,
              ),
            ),
          ),

          // Parks / areas.
          Positioned(
            left: 20,
            top: 28,
            child: Container(
              width: 90,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFD7E8D5),
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          ),
          Positioned(
            right: 18,
            bottom: 20,
            child: Container(
              width: 105,
              height: 62,
              decoration: BoxDecoration(
                color: const Color(0xFFD7E8D5),
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),

          // Map label.
          Positioned(
            left: 18,
            top: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.map_rounded,
                    size: 15,
                    color: Color(0xFF1769E0),
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Office map',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Pins.
          _mapPin(left: 105, top: 104),
          _mapPin(left: 190, top: 68),
          _mapPin(left: 270, top: 133),
          _mapPin(left: 330, top: 83),

          // Center location marker.
          Positioned(
            left: 182,
            top: 106,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: const Color(0xFF1769E0).withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 13,
                  height: 13,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1769E0),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 3,
                    ),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            right: 14,
            top: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${offices.length} nearby',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mapPin({
    required double left,
    required double top,
  }) {
    return Positioned(
      left: left,
      top: top,
      child: const Icon(
        Icons.location_on_rounded,
        color: Color(0xFFE74C3C),
        size: 29,
      ),
    );
  }

  Widget _buildSectionTitle() {
    return Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Service centres',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Choose an office for more information',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        Text(
          '${_filteredOffices.length} found',
          style: const TextStyle(
            color: Color(0xFF1769E0),
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final selected = category == _selectedCategory;

          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedCategory = category;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? const Color(0xFF1769E0)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected
                      ? const Color(0xFF1769E0)
                      : const Color(0xFFE0E7EF),
                ),
              ),
              child: Text(
                category,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOpenToggle() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFFE9F8EF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.access_time_filled_rounded,
              size: 18,
              color: Color(0xFF159447),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Show only offices open now',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Switch.adaptive(
            value: _showOnlyOpen,
            activeThumbColor: const Color(0xFF1769E0),
            onChanged: (value) {
              setState(() {
                _showOnlyOpen = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOfficeCard(_Office office) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: () => _showOfficeDetails(office),
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFFE2E8F0),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.035),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF2FF),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      office.icon,
                      color: const Color(0xFF1769E0),
                      size: 26,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                office.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  height: 1.25,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: Colors.grey.shade400,
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: office.isOpen
                                    ? const Color(0xFFE8F8EF)
                                    : const Color(0xFFFFEEEE),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                office.isOpen ? 'OPEN' : 'CLOSED',
                                style: TextStyle(
                                  color: office.isOpen
                                      ? const Color(0xFF148A42)
                                      : const Color(0xFFD64545),
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              office.category,
                              style: const TextStyle(
                                color: Colors.black54,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const Divider(
                height: 1,
                color: Color(0xFFEEF2F6),
              ),
              const SizedBox(height: 13),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 18,
                    color: Color(0xFF1769E0),
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      office.address,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        height: 1.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    office.distance,
                    style: const TextStyle(
                      color: Color(0xFF1769E0),
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.schedule_rounded,
                    size: 17,
                    color: Colors.black45,
                  ),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      office.hours,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.star_rounded,
                    size: 17,
                    color: Color(0xFFFFB000),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    office.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showCallDialog(office),
                      icon: const Icon(
                        Icons.phone_outlined,
                        size: 18,
                      ),
                      label: const Text('Call'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1769E0),
                        side: const BorderSide(
                          color: Color(0xFFD5E2F5),
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _showDirectionsDialog(office),
                      icon: const Icon(
                        Icons.navigation_outlined,
                        size: 18,
                      ),
                      label: const Text('Directions'),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF1769E0),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.fromLTRB(25, 35, 25, 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.location_off_rounded,
              color: Color(0xFF1769E0),
              size: 34,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No offices found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Try changing your search or selecting another category.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 13,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () {
              _searchController.clear();
              setState(() {
                _selectedCategory = 'All';
                _showOnlyOpen = false;
              });
            },
            child: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildHelpCard() {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFF102A43),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Need help?',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Learn how to find the right service centre.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _showHelpDialog,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.white.withValues(alpha: 0.10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            child: const Text(
              'Help',
              style: TextStyle(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Office {
  final String name;
  final String category;
  final String address;
  final String distance;
  final double rating;
  final bool isOpen;
  final String hours;
  final String phone;
  final IconData icon;

  const _Office({
    required this.name,
    required this.category,
    required this.address,
    required this.distance,
    required this.rating,
    required this.isOpen,
    required this.hours,
    required this.phone,
    required this.icon,
  });
}

class _OfficeDetailsSheet extends StatelessWidget {
  final _Office office;
  final VoidCallback onCall;
  final VoidCallback onDirections;

  const _OfficeDetailsSheet({
    required this.office,
    required this.onCall,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD8DEE7),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF2FF),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Icon(
                    office.icon,
                    color: const Color(0xFF1769E0),
                    size: 29,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        office.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        office.category,
                        style: const TextStyle(
                          color: Color(0xFF1769E0),
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _detailRow(
              Icons.location_on_outlined,
              'Address',
              office.address,
            ),
            _detailRow(
              Icons.route_rounded,
              'Distance',
              office.distance,
            ),
            _detailRow(
              Icons.schedule_rounded,
              'Working Hours',
              office.hours,
            ),
            _detailRow(
              Icons.phone_outlined,
              'Contact',
              office.phone,
            ),
            _detailRow(
              Icons.star_outline_rounded,
              'Rating',
              '${office.rating.toStringAsFixed(1)} / 5.0',
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: office.isOpen
                    ? const Color(0xFFEAF8F0)
                    : const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    office.isOpen
                        ? Icons.check_circle_rounded
                        : Icons.cancel_rounded,
                    size: 20,
                    color: office.isOpen
                        ? const Color(0xFF168B46)
                        : const Color(0xFFD64545),
                  ),
                  const SizedBox(width: 9),
                  Text(
                    office.isOpen
                        ? 'This office is currently open'
                        : 'This office is currently closed',
                    style: TextStyle(
                      color: office.isOpen
                          ? const Color(0xFF168B46)
                          : const Color(0xFFD64545),
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onCall,
                    icon: const Icon(Icons.phone_rounded),
                    label: const Text('Call Office'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF1769E0),
                      side: const BorderSide(
                        color: Color(0xFFD5E2F5),
                      ),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: onDirections,
                    icon: const Icon(Icons.navigation_rounded),
                    label: const Text('Directions'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF1769E0),
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(
    IconData icon,
    String title,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF1769E0),
            size: 20,
          ),
          const SizedBox(width: 11),
          SizedBox(
            width: 92,
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black45,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black87,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}