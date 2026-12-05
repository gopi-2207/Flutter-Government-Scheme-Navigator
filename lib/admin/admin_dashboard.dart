import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/firestore_repository.dart';
import '../services/session_navigation.dart';

import 'admin_profile.dart';
import 'manage_services.dart';
import 'add_service.dart';
import 'manage_schemes.dart';
import 'add_scheme.dart';
import 'manage_categories.dart';
import 'manage_users.dart';
import 'manage_documents.dart';
import 'manage_applications.dart';
import 'admin_notifications.dart';
import 'analytics.dart';
import 'admin_settings.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() =>
      _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  // ============================================================
  // COLORS
  // ============================================================

  static const Color navy = Color(0xFF0B2D5C);
  static const Color primaryBlue = Color(0xFF1769E0);
  static const Color background = Color(0xFFF5F7FA);
  static const Color textDark = Color(0xFF172B4D);
  static const Color textGrey = Color(0xFF667085);
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFDC2626);

  // ============================================================
  // DASHBOARD DATA
  // ============================================================

  int totalServices = 0;
  int totalSchemes = 0;
  int totalUsers = 0;
  int totalApplications = 0;
  bool hasNotifications = false;

  bool _loading = true;
  String? _loadError;

  List<Map<String, dynamic>> _services = [];
  List<Map<String, dynamic>> _schemes = [];
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _applications = [];

  final List<StreamSubscription<List<Map<String, dynamic>>>> _subs = [];
  final Set<String> _loaded = {};

  @override
  void initState() {
    super.initState();
    _listenToDatabase();
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    super.dispose();
  }

  void _listenToDatabase() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    _loaded.clear();
    _loading = true;
    _loadError = null;

    void listen(
      String collection,
      void Function(List<Map<String, dynamic>> rows) onRows,
    ) {
      _subs.add(
        FirestoreRepository.instance.watchCollection(collection).listen(
          (rows) {
            if (!mounted) return;
            setState(() {
              onRows(rows);
              _loaded.add(collection);
              _loading = _loaded.length < 5;
            });
          },
          onError: (Object e) {
            if (!mounted) return;
            setState(() {
              _loadError = 'Could not load $collection data.';
              _loading = false;
            });
          },
        ),
      );
    }

    listen('services', (rows) {
      _services = rows;
      totalServices = rows.length;
    });
    listen('schemes', (rows) {
      _schemes = rows;
      totalSchemes = rows.length;
    });
    listen('users', (rows) {
      _users = rows
          .where((u) =>
              u['role'] != 'admin' &&
              !(u['id'] as String).startsWith('pending_'))
          .toList();
      totalUsers = _users.length;
    });
    listen('applications', (rows) {
      _applications = rows;
      totalApplications = rows.length;
    });
    listen('notifications', (rows) {
      hasNotifications = rows.isNotEmpty;
    });
  }

  // ------------------------------------------------------------
  // Helpers for real data
  // ------------------------------------------------------------

  DateTime? _timeOf(Map<String, dynamic> row, {bool preferUpdated = false}) {
    final created = row['createdAt'];
    final updated = row['updatedAt'];
    final value = preferUpdated ? (updated ?? created) : (created ?? updated);
    return value is Timestamp ? value.toDate() : null;
  }

  String _ago(DateTime? time) {
    if (time == null) return 'Just now';
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) {
      return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    }
    if (diff.inDays < 30) {
      return '${diff.inDays} day${diff.inDays == 1 ? '' : 's'} ago';
    }
    return '${time.day}/${time.month}/${time.year}';
  }

  List<Map<String, dynamic>> get _recentApplications {
    final list = List<Map<String, dynamic>>.from(_applications);
    list.sort((a, b) {
      final ta = _timeOf(a) ?? DateTime.fromMillisecondsSinceEpoch(0);
      final tb = _timeOf(b) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return tb.compareTo(ta);
    });
    return list.take(4).toList();
  }

  List<Map<String, dynamic>> get _recentActivity {
    final events = <Map<String, dynamic>>[];

    for (final u in _users) {
      events.add({
        'time': _timeOf(u),
        'icon': Icons.person_add_alt_1_rounded,
        'color': success,
        'title': 'New citizen registered',
        'description':
            '${u['name'] ?? u['email'] ?? 'A citizen'} created an account.',
      });
    }
    for (final item in _services) {
      final created = _timeOf(item);
      final updated = _timeOf(item, preferUpdated: true);
      final edited = created != null &&
          updated != null &&
          updated.difference(created).inSeconds > 5;
      events.add({
        'time': updated ?? created,
        'icon': edited ? Icons.edit_document : Icons.add_business_rounded,
        'color': primaryBlue,
        'title': edited ? 'Service updated' : 'Service added',
        'description': '${item['name'] ?? 'A service'}',
      });
    }
    for (final item in _schemes) {
      final created = _timeOf(item);
      final updated = _timeOf(item, preferUpdated: true);
      final edited = created != null &&
          updated != null &&
          updated.difference(created).inSeconds > 5;
      events.add({
        'time': updated ?? created,
        'icon': edited
            ? Icons.edit_note_rounded
            : Icons.volunteer_activism_rounded,
        'color': const Color(0xFF7C3AED),
        'title': edited ? 'Scheme updated' : 'Scheme added',
        'description': '${item['name'] ?? item['title'] ?? 'A scheme'}',
      });
    }
    for (final item in _applications) {
      events.add({
        'time': _timeOf(item),
        'icon': Icons.assignment_turned_in_rounded,
        'color': warning,
        'title': 'Application ${(item['status'] ?? 'submitted').toString().toLowerCase()}',
        'description':
            '${item['schemeName'] ?? item['serviceName'] ?? 'An application'}'
            ' by ${item['applicantName'] ?? item['userEmail'] ?? 'a citizen'}.',
      });
    }

    events.sort((a, b) {
      final ta = (a['time'] as DateTime?) ??
          DateTime.fromMillisecondsSinceEpoch(0);
      final tb = (b['time'] as DateTime?) ??
          DateTime.fromMillisecondsSinceEpoch(0);
      return tb.compareTo(ta);
    });
    return events.take(4).toList();
  }

  // ============================================================
  // OPEN PAGE
  // ============================================================

  void _openPage(Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  void _logout() {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.logout_rounded,
                color: error,
              ),
              SizedBox(width: 10),
              Text(
                'Logout',
                style: TextStyle(
                  color: textDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout from the administrator portal?',
            style: TextStyle(
              color: textGrey,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: textGrey,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);

                SessionNavigation.logoutToLogin(Navigator.of(context));
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: error,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // REFRESH
  // ============================================================

  Future<void> _refreshDashboard() async {
    _listenToDatabase();
    await Future.delayed(const Duration(milliseconds: 700));

    if (!mounted) return;
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dashboard data refreshed from database.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        elevation: 0,
        backgroundColor: navy,
        foregroundColor: Colors.white,
        titleSpacing: 0,
        title: const Row(
          children: [
            Icon(
              Icons.account_balance_rounded,
              size: 23,
            ),
            SizedBox(width: 10),
            Text(
              'Admin Dashboard',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              _openPage(
                AdminNotificationsPage(),
              );
            },
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(
                  Icons.notifications_none_rounded,
                  size: 26,
                ),
                if (hasNotifications)
                Positioned(
                  right: -1,
                  top: -2,
                  child: Container(
                    width: 9,
                    height: 9,
                    decoration: BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: navy,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: IconButton(
              tooltip: 'Admin Profile',
              onPressed: () {
                _openPage(
                  AdminProfilePage(),
                );
              },
              icon: const CircleAvatar(
                radius: 16,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person_rounded,
                  color: navy,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),

      // ========================================================
      // DRAWER
      // ========================================================

      drawer: _buildDrawer(),

      // ========================================================
      // BODY
      // ========================================================

      body: RefreshIndicator(
        color: primaryBlue,
        onRefresh: _refreshDashboard,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(
            16,
            18,
            16,
            30,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeCard(),

              const SizedBox(height: 20),

              _buildSectionTitle(
                'Overview',
                'Current system statistics',
              ),

              const SizedBox(height: 12),

              _buildStatisticsGrid(),

              const SizedBox(height: 24),

              _buildSectionTitle(
                'Quick Actions',
                'Frequently used administration tools',
              ),

              const SizedBox(height: 12),

              _buildQuickActions(),

              const SizedBox(height: 24),

              _buildSectionTitle(
                'Recent Applications',
                'Latest citizen application activity',
              ),

              const SizedBox(height: 12),

              _buildRecentApplications(),

              const SizedBox(height: 24),

              _buildSectionTitle(
                'System Activity',
                'Recent administrative activity',
              ),

              const SizedBox(height: 12),

              _buildActivityCard(),

              const SizedBox(height: 24),

              _buildSectionTitle(
                'Management Modules',
                'Access all administrator functions',
              ),

              const SizedBox(height: 12),

              _buildManagementModules(),

              const SizedBox(height: 25),

              _buildFooter(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // DRAWER
  // ============================================================

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Colors.white,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(
                20,
                24,
                20,
                24,
              ),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF0B2D5C),
                    Color(0xFF1769E0),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: navy,
                      size: 35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Government System',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Text(
                    'Navigator',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 15,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Administrator',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  vertical: 10,
                ),
                children: [
                  _drawerItem(
                    icon: Icons.dashboard_rounded,
                    title: 'Dashboard',
                    selected: true,
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),

                  _drawerItem(
                    icon: Icons.miscellaneous_services_rounded,
                    title: 'Manage Services',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        ManageServicesPage(),
                      );
                    },
                  ),

                  _drawerItem(
                    icon: Icons.volunteer_activism_rounded,
                    title: 'Manage Schemes',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        ManageSchemesPage(),
                      );
                    },
                  ),

                  _drawerItem(
                    icon: Icons.category_rounded,
                    title: 'Categories',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        ManageCategoriesPage(),
                      );
                    },
                  ),

                  _drawerItem(
                    icon: Icons.people_alt_rounded,
                    title: 'Users',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        ManageUsersPage(),
                      );
                    },
                  ),

                  // ==================================================
                  // DOCUMENTS
                  // ==================================================

                  _drawerItem(
                    icon: Icons.description_rounded,
                    title: 'Documents',
                    onTap: () {
                      Navigator.pop(context);

                      _openPage(
                        ManageDocumentsPage(),
                      );
                    },
                  ),

                  _drawerItem(
                    icon: Icons.assignment_rounded,
                    title: 'Applications',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        ManageApplicationsPage(),
                      );
                    },
                  ),

                  _drawerItem(
                    icon: Icons.notifications_active_rounded,
                    title: 'Notifications',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        AdminNotificationsPage(),
                      );
                    },
                  ),

                  _drawerItem(
                    icon: Icons.analytics_rounded,
                    title: 'Analytics',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        AnalyticsPage(),
                      );
                    },
                  ),

                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),
                    child: Divider(),
                  ),

                  _drawerItem(
                    icon: Icons.person_rounded,
                    title: 'Admin Profile',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        AdminProfilePage(),
                      );
                    },
                  ),

                  _drawerItem(
                    icon: Icons.settings_rounded,
                    title: 'Settings',
                    onTap: () {
                      Navigator.pop(context);
                      _openPage(
                        AdminSettingsPage(),
                      );
                    },
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.fromLTRB(
                12,
                5,
                12,
                15,
              ),
              child: _drawerItem(
                icon: Icons.logout_rounded,
                title: 'Logout',
                iconColor: error,
                textColor: error,
                onTap: () {
                  Navigator.pop(context);
                  _logout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool selected = false,
    Color? iconColor,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFFEAF2FF)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        dense: true,
        leading: Icon(
          icon,
          color: iconColor ??
              (selected ? primaryBlue : textGrey),
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ??
                (selected ? primaryBlue : textDark),
            fontSize: 13,
            fontWeight:
                selected ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
        trailing: selected
            ? const Icon(
                Icons.chevron_right_rounded,
                color: primaryBlue,
              )
            : null,
        onTap: onTap,
      ),
    );
  }

  // ============================================================
  // WELCOME CARD
  // ============================================================

  Widget _buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF0B2D5C),
            Color(0xFF1769E0),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryBlue.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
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
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius:
                        BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'ADMINISTRATOR PORTAL',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Welcome, Administrator',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Manage government services, welfare schemes, '
                  'citizens and applications from one place.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    _openPage(
                      AdminProfilePage(),
                    );
                  },
                  icon: const Icon(
                    Icons.person_outline_rounded,
                    size: 17,
                  ),
                  label: const Text(
                    'View Profile',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: navy,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white24,
              ),
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: Colors.white,
              size: 35,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _buildSectionTitle(
    String title,
    String subtitle,
  ) {
    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: textGrey,
                  fontSize: 11.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // STATISTICS
  // ============================================================

  Widget _buildStatisticsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: [
        _statCard(
          title: 'Services',
          value: totalServices.toString(),
          subtitle: 'Government services',
          icon: Icons.miscellaneous_services_rounded,
          color: primaryBlue,
          onTap: () {
            _openPage(
              ManageServicesPage(),
            );
          },
        ),
        _statCard(
          title: 'Schemes',
          value: totalSchemes.toString(),
          subtitle: 'Welfare schemes',
          icon: Icons.volunteer_activism_rounded,
          color: const Color(0xFF7C3AED),
          onTap: () {
            _openPage(
              ManageSchemesPage(),
            );
          },
        ),
        _statCard(
          title: 'Users',
          value: totalUsers.toString(),
          subtitle: 'Registered citizens',
          icon: Icons.people_alt_rounded,
          color: success,
          onTap: () {
            _openPage(
              ManageUsersPage(),
            );
          },
        ),
        _statCard(
          title: 'Applications',
          value: totalApplications.toString(),
          subtitle: 'Total applications',
          icon: Icons.assignment_rounded,
          color: warning,
          onTap: () {
            _openPage(
              ManageApplicationsPage(),
            );
          },
        ),
      ],
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: const Color(0xFFE8ECF2),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 21,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: Colors.grey.shade400,
                    size: 12,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                value,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textGrey,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // QUICK ACTIONS
  // ============================================================

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _quickAction(
            icon: Icons.add_business_rounded,
            title: 'Add Service',
            subtitle: 'Create service',
            color: primaryBlue,
            onTap: () {
              _openPage(
                AddServicePage(),
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _quickAction(
            icon: Icons.add_circle_outline_rounded,
            title: 'Add Scheme',
            subtitle: 'Create scheme',
            color: const Color(0xFF7C3AED),
            onTap: () {
              _openPage(
                AddSchemePage(),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE8ECF2),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius:
                      BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RECENT APPLICATIONS
  // ============================================================

  Widget _buildRecentApplications() {
    final applications = _recentApplications;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8ECF2),
        ),
      ),
      child: Column(
        children: [
          if (applications.isEmpty)
            Padding(
              padding: const EdgeInsets.all(22),
              child: Text(
                _loadError ??
                    (_loading
                        ? 'Loading applications...'
                        : 'No applications submitted yet.'),
                style: const TextStyle(
                  color: textGrey,
                  fontSize: 12,
                ),
              ),
            ),
          ...applications.map(
            (application) {
              final name =
                  (application['applicantName'] ?? '').toString().trim();
              return _applicationTile(
                name: name.isNotEmpty
                    ? name
                    : (application['userEmail'] ?? 'Citizen').toString(),
                service: (application['schemeName'] ??
                        application['serviceName'] ??
                        'Application')
                    .toString(),
                status: (application['status'] ?? 'Submitted').toString(),
                time: _ago(_timeOf(application)),
                icon: Icons.description_rounded,
              );
            },
          ),
          const Divider(
            height: 1,
            indent: 18,
            endIndent: 18,
          ),
          InkWell(
            onTap: () {
              _openPage(
                ManageApplicationsPage(),
              );
            },
            child: const Padding(
              padding: EdgeInsets.all(15),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.center,
                children: [
                  Text(
                    'View All Applications',
                    style: TextStyle(
                      color: primaryBlue,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(
                    Icons.arrow_forward_rounded,
                    color: primaryBlue,
                    size: 17,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _applicationTile({
    required String name,
    required String service,
    required String status,
    required String time,
    required IconData icon,
  }) {
    Color statusColor;

    switch (status) {
      case 'Approved':
      case 'Completed':
        statusColor = success;
        break;
      case 'Processing':
      case 'Submitted':
        statusColor = primaryBlue;
        break;
      case 'Rejected':
        statusColor = error;
        break;
      default:
        statusColor = warning;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 12,
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF2FF),
              borderRadius:
                  BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.person_rounded,
              color: primaryBlue,
              size: 22,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      icon,
                      size: 13,
                      color: textGrey,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        service,
                        maxLines: 1,
                        overflow:
                            TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: textGrey,
                          fontSize: 10.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment:
                CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius:
                      BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                time,
                style: const TextStyle(
                  color: textGrey,
                  fontSize: 8.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SYSTEM ACTIVITY
  // ============================================================

  Widget _buildActivityCard() {
    final events = _recentActivity;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE8ECF2),
        ),
      ),
      child: events.isEmpty
          ? Text(
              _loading ? 'Loading activity...' : 'No activity yet.',
              style: const TextStyle(color: textGrey, fontSize: 12),
            )
          : Column(
              children: [
                for (int i = 0; i < events.length; i++)
                  _activityItem(
                    icon: events[i]['icon'] as IconData,
                    color: events[i]['color'] as Color,
                    title: events[i]['title'] as String,
                    description: events[i]['description'] as String,
                    time: _ago(events[i]['time'] as DateTime?),
                    isLast: i == events.length - 1,
                  ),
              ],
            ),
    );
  }

  Widget _activityItem({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
    required String time,
    bool isLast = false,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: isLast ? 0 : 16,
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: color,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    color: textGrey,
                    fontSize: 10,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            time,
            style: const TextStyle(
              color: textGrey,
              fontSize: 8.5,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MANAGEMENT MODULES
  // ============================================================

  Widget _buildManagementModules() {
    final List<Map<String, dynamic>> modules = [
      {
        'title': 'Services',
        'subtitle': 'Manage government services',
        'icon': Icons.miscellaneous_services_rounded,
        'color': primaryBlue,
        'page': ManageServicesPage(),
      },
      {
        'title': 'Schemes',
        'subtitle': 'Manage welfare schemes',
        'icon': Icons.volunteer_activism_rounded,
        'color': const Color(0xFF7C3AED),
        'page': ManageSchemesPage(),
      },
      {
        'title': 'Categories',
        'subtitle': 'Manage categories',
        'icon': Icons.category_rounded,
        'color': const Color(0xFF0891B2),
        'page': ManageCategoriesPage(),
      },
      {
        'title': 'Users',
        'subtitle': 'Manage citizens',
        'icon': Icons.people_alt_rounded,
        'color': success,
        'page': ManageUsersPage(),
      },
      {
        'title': 'Documents',
        'subtitle': 'Manage documents',
        'icon': Icons.folder_copy_rounded,
        'color': warning,
        'page': ManageDocumentsPage(),
      },
      {
        'title': 'Applications',
        'subtitle': 'Track applications',
        'icon': Icons.assignment_rounded,
        'color': const Color(0xFFEA580C),
        'page': ManageApplicationsPage(),
      },
      {
        'title': 'Notifications',
        'subtitle': 'Send notifications',
        'icon': Icons.notifications_active_rounded,
        'color': const Color(0xFFDB2777),
        'page': AdminNotificationsPage(),
      },
      {
        'title': 'Analytics',
        'subtitle': 'View system statistics',
        'icon': Icons.analytics_rounded,
        'color': const Color(0xFF9333EA),
        'page': AnalyticsPage(),
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: modules.length,
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, index) {
        final Map<String, dynamic> module =
            modules[index];

        return _moduleCard(
          title: module['title'] as String,
          subtitle: module['subtitle'] as String,
          icon: module['icon'] as IconData,
          color: module['color'] as Color,
          page: module['page'] as Widget,
        );
      },
    );
  }

  Widget _moduleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required Widget page,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: () {
          _openPage(page);
        },
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE8ECF2),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 39,
                    height: 39,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.10),
                      borderRadius:
                          BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 21,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 11,
                    color: Colors.grey.shade400,
                  ),
                ],
              ),
              const Spacer(),
              Text(
                title,
                style: const TextStyle(
                  color: textDark,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: textGrey,
                  fontSize: 9.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildFooter() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FF),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.account_balance_rounded,
            color: primaryBlue,
            size: 25,
          ),
          SizedBox(height: 8),
          Text(
            'Government System Navigator',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 3),
          Text(
            'Administrator Portal • Version 1.0.0',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textGrey,
              fontSize: 9.5,
            ),
          ),
          SizedBox(height: 8),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                Icons.security_rounded,
                color: success,
                size: 14,
              ),
              SizedBox(width: 5),
              Text(
                'Secure administrative access',
                style: TextStyle(
                  color: textGrey,
                  fontSize: 9,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}