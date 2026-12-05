import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';
import 'admin_ui.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  final _repo = FirestoreRepository.instance;
  final List<StreamSubscription<dynamic>> _subs = [];
  List<Map<String, dynamic>> _users = [], _apps = [], _services = [], _schemes = [];
  final Set<String> _ready = {};
  String? _error;
  int _months = 6;

  @override
  void initState() {
    super.initState();
    _listen('users', (r) => _users = r);
    _listen('applications', (r) => _apps = r);
    _listen('services', (r) => _services = r);
    _listen('schemes', (r) => _schemes = r);
  }

  void _listen(String name, void Function(List<Map<String, dynamic>>) assign) {
    _subs.add(_repo.watchCollection(name).listen((rows) {
      if (!mounted) return;
      setState(() {
        assign(rows);
        _ready.add(name);
      });
    }, onError: (Object e) {
      if (mounted) setState(() => _error = '$name: $e');
    }));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  // ---------------- derived data ----------------
  List<Map<String, dynamic>> get _citizens =>
      _users.where((u) => u['role'] != 'admin' && u['status'] != 'Pending').toList();

  String _bucket(dynamic s) {
    final v = (s ?? '').toString().toLowerCase();
    if (v == 'approved') return 'Approved';
    if (v == 'rejected') return 'Rejected';
    if (v == 'submitted' || v == 'pending' || v == 'under review') return 'Pending';
    return 'Other';
  }

  List<DateTime> get _monthStarts {
    final n = DateTime.now();
    return List.generate(_months, (i) => DateTime(n.year, n.month - (_months - 1 - i), 1));
  }

  int _inMonth(List<Map<String, dynamic>> rows, DateTime m) => rows.where((r) {
        final d = AdminUi.toDate(r['createdAt']);
        return d != null && d.year == m.year && d.month == m.month;
      }).length;

  static const _mn = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];

  Map<String, int> _group(Iterable<Map<String, dynamic>> rows, String key, {String empty = 'Unspecified'}) {
    final out = <String, int>{};
    for (final r in rows) {
      final v = (r[key] ?? '').toString().trim();
      final k = v.isEmpty ? empty : v;
      out[k] = (out[k] ?? 0) + 1;
    }
    return out;
  }

  List<MapEntry<String, int>> _sorted(Map<String, int> m) =>
      m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminUi.bg,
      body: Column(children: [
        const AdminHeader(
          title: 'Analytics',
          subtitle: 'Live data from your database',
          icon: Icons.insights_rounded,
        ),
        Expanded(child: _content()),
      ]),
    );
  }

  Widget _content() {
    if (_error != null) {
      return AdminEmptyState(icon: Icons.error_outline_rounded, title: 'Could not load analytics', message: _error!);
    }
    if (_ready.length < 4) return const Center(child: CircularProgressIndicator());

    final citizens = _citizens;
    final activeCitizens = citizens.where((u) => (u['status'] ?? 'Active') == 'Active').length;
    final buckets = _group(_apps.map((a) => {'s': _bucket(a['status'])}), 's');
    final pending = buckets['Pending'] ?? 0;
    final activeServices = _services.where((s) => s['status'] != 'Inactive').length;
    final activeSchemes = _schemes.where((s) => s['status'] != 'Inactive').length;

    return ListView(padding: const EdgeInsets.all(16), children: [
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.2,
        children: [
          AdminStatTile(label: 'Citizens', value: '${citizens.length}', icon: Icons.groups_rounded),
          AdminStatTile(label: 'Active citizens', value: '$activeCitizens', icon: Icons.verified_user_rounded, color: AdminUi.green),
          AdminStatTile(label: 'Applications', value: '${_apps.length}', icon: Icons.assignment_rounded, color: AdminUi.accent),
          AdminStatTile(label: 'Pending review', value: '$pending', icon: Icons.hourglass_top_rounded, color: AdminUi.amber),
          AdminStatTile(label: 'Active services', value: '$activeServices/${_services.length}', icon: Icons.account_balance_rounded),
          AdminStatTile(label: 'Active schemes', value: '$activeSchemes/${_schemes.length}', icon: Icons.volunteer_activism_rounded, color: AdminUi.green),
        ],
      ),
      const SizedBox(height: 16),
      _trendCard(citizens),
      _statusCard(buckets),
      _topSchemesCard(),
      _categoryCard(),
      _recentUsersCard(citizens),
    ]);
  }

  // ---------------- cards ----------------
  Widget _trendCard(List<Map<String, dynamic>> citizens) {
    final months = _monthStarts;
    final users = months.map((m) => _inMonth(citizens, m)).toList();
    final apps = months.map((m) => _inMonth(_apps, m)).toList();
    final maxV = [...users, ...apps, 1].reduce((a, b) => a > b ? a : b);
    return FormSection(title: 'Registrations & applications', icon: Icons.show_chart_rounded, children: [
      AdminChipBar(
        options: const ['3 months', '6 months', '12 months'],
        selected: '$_months months',
        onSelected: (v) => setState(() => _months = int.parse(v.split(' ').first)),
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 170,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: List.generate(months.length, (i) {
            double h(int v) => (v / maxV) * 110;
            return Expanded(
              child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                  _bar(h(users[i]), AdminUi.accent, users[i]),
                  const SizedBox(width: 2),
                  _bar(h(apps[i]), AdminUi.green, apps[i]),
                ]),
                const SizedBox(height: 6),
                Text(_mn[months[i].month - 1], style: const TextStyle(fontSize: 10, color: AdminUi.muted)),
              ]),
            );
          }),
        ),
      ),
      const SizedBox(height: 10),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        _legend(AdminUi.accent, 'New citizens'),
        const SizedBox(width: 18),
        _legend(AdminUi.green, 'Applications'),
      ]),
    ]);
  }

  Widget _bar(double height, Color color, int value) => Column(mainAxisSize: MainAxisSize.min, children: [
        if (value > 0)
          Text('$value', style: const TextStyle(fontSize: 9, color: AdminUi.muted)),
        Container(
          width: _months > 6 ? 8 : 13,
          height: height < 3 ? 3 : height,
          decoration: BoxDecoration(
            color: value == 0 ? color.withValues(alpha: 0.25) : color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ]);

  Widget _legend(Color c, String t) => Row(children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 6),
        Text(t, style: const TextStyle(fontSize: 12, color: AdminUi.muted)),
      ]);

  Widget _statusCard(Map<String, int> buckets) {
    final total = _apps.length;
    const colors = {
      'Approved': AdminUi.green,
      'Pending': AdminUi.amber,
      'Rejected': AdminUi.red,
      'Other': AdminUi.muted,
    };
    return FormSection(title: 'Application status', icon: Icons.fact_check_rounded, children: [
      if (total == 0)
        const Text('No applications submitted yet.', style: TextStyle(color: AdminUi.muted))
      else ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 14,
            child: Row(
              children: colors.entries
                  .where((e) => (buckets[e.key] ?? 0) > 0)
                  .map((e) => Expanded(flex: buckets[e.key]!, child: Container(color: e.value)))
                  .toList(),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ...colors.entries.where((e) => (buckets[e.key] ?? 0) > 0).map((e) {
          final v = buckets[e.key]!;
          return _barRow(e.key, v, total, e.value, '$v  (${(v * 100 / total).round()}%)');
        }),
      ],
    ]);
  }

  Widget _topSchemesCard() {
    final top = _sorted(_group(_apps, 'schemeName')).take(5).toList();
    final maxV = top.isEmpty ? 1 : top.first.value;
    return FormSection(title: 'Most applied schemes', icon: Icons.emoji_events_rounded, children: [
      if (top.isEmpty)
        const Text('No applications yet.', style: TextStyle(color: AdminUi.muted))
      else
        ...top.map((e) => _barRow(e.key, e.value, maxV, AdminUi.accent, '${e.value}')),
    ]);
  }

  Widget _categoryCard() {
    final counts = <String, int>{};
    for (final r in [..._services, ..._schemes]) {
      final k = (r['category'] ?? 'Uncategorised').toString();
      counts[k] = (counts[k] ?? 0) + 1;
    }
    final list = _sorted(counts);
    final maxV = list.isEmpty ? 1 : list.first.value;
    return FormSection(title: 'Services & schemes by category', icon: Icons.pie_chart_rounded, children: [
      if (list.isEmpty)
        const Text('No services or schemes yet.', style: TextStyle(color: AdminUi.muted))
      else
        ...list.map((e) => _barRow(e.key, e.value, maxV, AdminUi.blue, '${e.value}')),
    ]);
  }

  Widget _recentUsersCard(List<Map<String, dynamic>> citizens) {
    final recent = [...citizens]..sort((a, b) {
        final da = AdminUi.toDate(a['createdAt']);
        final db = AdminUi.toDate(b['createdAt']);
        if (da == null || db == null) return 0;
        return db.compareTo(da);
      });
    return FormSection(title: 'Recent registrations', icon: Icons.person_add_alt_1_rounded, children: [
      if (recent.isEmpty)
        const Text('No citizens registered yet.', style: TextStyle(color: AdminUi.muted))
      else
        ...recent.take(5).map((u) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: AdminUi.blue.withValues(alpha: 0.12),
                  child: Text(
                      (u['name'] ?? 'U').toString().isEmpty ? 'U' : (u['name'] ?? 'U').toString()[0].toUpperCase(),
                      style: const TextStyle(color: AdminUi.blue, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text((u['name'] ?? 'Citizen').toString(),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                Text(AdminUi.date(u['createdAt']),
                    style: const TextStyle(fontSize: 12, color: AdminUi.muted)),
              ]),
            )),
    ]);
  }

  Widget _barRow(String label, int value, int max, Color color, String trailing) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(children: [
        Row(children: [
          Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          ),
          Text(trailing, style: const TextStyle(fontSize: 12, color: AdminUi.muted)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: max == 0 ? 0 : value / max,
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
        ),
      ]),
    );
  }
}