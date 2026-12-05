import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firestore_repository.dart';

// ============================================================
// SHARED HELPERS
// ============================================================

const Color _navy = Color(0xFF164489);
const Color _bg = Color(0xFFF4F7FC);
const Color _border = Color(0xFFE4EAF3);

const List<String> _kStatuses = [
  'Submitted',
  'Processing',
  'Approved',
  'Rejected',
];

Color _statusColor(String status) {
  switch (status) {
    case 'Approved':
      return const Color(0xFF16A34A);
    case 'Rejected':
      return const Color(0xFFDC2626);
    case 'Processing':
      return const Color(0xFF1769E0);
    default:
      return const Color(0xFFF59E0B);
  }
}

IconData _statusIcon(String status) {
  switch (status) {
    case 'Approved':
      return Icons.check_circle_rounded;
    case 'Rejected':
      return Icons.cancel_rounded;
    case 'Processing':
      return Icons.autorenew_rounded;
    default:
      return Icons.inbox_rounded;
  }
}

DateTime? _dateOf(dynamic value) => value is Timestamp ? value.toDate() : null;

String _formatDate(DateTime? d) {
  if (d == null) return 'Just now';
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]} ${d.year}';
}

String _refNo(Map<String, dynamic> app) {
  final ref = '${app['referenceNo'] ?? ''}'.trim();
  if (ref.isNotEmpty) return ref;
  final id = '${app['id'] ?? ''}';
  return 'GSN-${(id.length > 6 ? id.substring(0, 6) : id).toUpperCase()}';
}

String _applicantOf(Map<String, dynamic> app) {
  final name = '${app['applicantName'] ?? ''}'.trim();
  if (name.isNotEmpty) return name;
  final email = '${app['userEmail'] ?? ''}'.trim();
  return email.isNotEmpty ? email : 'Citizen';
}

String _serviceOf(Map<String, dynamic> app) {
  final s = '${app['schemeName'] ?? app['serviceName'] ?? ''}'.trim();
  return s.isNotEmpty ? s : 'Application';
}

void _toast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

// ============================================================
// MANAGE APPLICATIONS PAGE
// ============================================================

class ManageApplicationsPage extends StatefulWidget {
  const ManageApplicationsPage({super.key});

  @override
  State<ManageApplicationsPage> createState() => _ManageApplicationsPageState();
}

class _ManageApplicationsPageState extends State<ManageApplicationsPage> {
  final TextEditingController _search = TextEditingController();
  String _filter = 'All';
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _sorted(List<Map<String, dynamic>> items) {
    final list = [...items];
    list.sort((a, b) {
      final da = _dateOf(a['createdAt']) ?? DateTime.now();
      final db = _dateOf(b['createdAt']) ?? DateTime.now();
      return db.compareTo(da);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('Manage Applications'),
        backgroundColor: _navy,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _navy,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.note_add_rounded),
        label: const Text('New Application'),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddApplicationPage()),
        ),
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirestoreRepository.instance.watchCollection('applications'),
        builder: (context, snap) {
          if (snap.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load applications. Check Firestore rules and that you are signed in as an admin.\n${snap.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final all = _sorted(snap.data!);
          final counts = <String, int>{for (final s in _kStatuses) s: 0};
          for (final a in all) {
            final st = '${a['status'] ?? 'Submitted'}';
            counts[st] = (counts[st] ?? 0) + 1;
          }
          final needAction =
              (counts['Submitted'] ?? 0) + (counts['Processing'] ?? 0);

          final q = _query.trim().toLowerCase();
          final visible = all.where((a) {
            final st = '${a['status'] ?? 'Submitted'}';
            if (_filter != 'All' && st != _filter) return false;
            if (q.isEmpty) return true;
            final haystack = [
              _applicantOf(a),
              _serviceOf(a),
              '${a['userEmail'] ?? ''}',
              '${a['phone'] ?? ''}',
              _refNo(a),
            ].join(' ').toLowerCase();
            return haystack.contains(q);
          }).toList();

          return Column(
            children: [
              _summaryCard(all.length, needAction),
              _searchBar(),
              _filterRow(all.length, counts),
              Expanded(
                child: visible.isEmpty
                    ? _emptyState(all.isEmpty)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 110),
                        itemCount: visible.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) =>
                            _applicationCard(context, visible[i]),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ---------------- header ----------------

  Widget _summaryCard(int total, int needAction) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B2D5C), Color(0xFF1769E0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.assignment_turned_in_rounded,
                color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$total total application${total == 1 ? '' : 's'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  needAction == 0
                      ? 'Everything has been reviewed'
                      : '$needAction waiting for review',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: TextField(
        controller: _search,
        onChanged: (v) => setState(() => _query = v),
        decoration: InputDecoration(
          hintText: 'Search name, service, email or reference',
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    _search.clear();
                    setState(() => _query = '');
                  },
                ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: _navy),
          ),
        ),
      ),
    );
  }

  Widget _filterRow(int total, Map<String, int> counts) {
    final options = ['All', ..._kStatuses];
    return SizedBox(
      height: 50,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final label = options[i];
          final count = label == 'All' ? total : (counts[label] ?? 0);
          final selected = _filter == label;
          final color = label == 'All' ? _navy : _statusColor(label);
          return ChoiceChip(
            label: Text('$label ($count)'),
            selected: selected,
            showCheckmark: false,
            selectedColor: color,
            backgroundColor: Colors.white,
            side: BorderSide(color: selected ? color : _border),
            labelStyle: TextStyle(
              color: selected ? Colors.white : Colors.black87,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
            onSelected: (_) => setState(() => _filter = label),
          );
        },
      ),
    );
  }

  Widget _emptyState(bool noApplicationsAtAll) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              noApplicationsAtAll
                  ? Icons.assignment_outlined
                  : Icons.search_off_rounded,
              size: 56,
              color: Colors.black26,
            ),
            const SizedBox(height: 12),
            Text(
              noApplicationsAtAll
                  ? 'No applications yet'
                  : 'No applications match your filters',
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
            const SizedBox(height: 6),
            Text(
              noApplicationsAtAll
                  ? 'Citizen submissions will appear here automatically. You can also tap New Application to add one.'
                  : 'Try a different status or search term.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- list card ----------------

  Widget _applicationCard(BuildContext context, Map<String, dynamic> app) {
    final status = '${app['status'] ?? 'Submitted'}';
    final color = _statusColor(status);
    final urgent = '${app['priority'] ?? ''}' == 'Urgent';
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openReview(context, app),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 6,
                height: 66,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _applicantOf(app),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        if (urgent)
                          const Padding(
                            padding: EdgeInsets.only(left: 6),
                            child: Icon(Icons.priority_high_rounded,
                                size: 18, color: Color(0xFFDC2626)),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _serviceOf(app),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.black87, fontSize: 13),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_statusIcon(status), size: 13, color: color),
                              const SizedBox(width: 4),
                              Text(
                                status,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${_refNo(app)} • ${_formatDate(_dateOf(app['createdAt']))}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.black45, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }

  void _openReview(BuildContext context, Map<String, dynamic> app) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _ReviewSheet(application: app),
    );
  }
}

// ============================================================
// REVIEW SHEET (view details, change status, remarks, delete)
// ============================================================

class _ReviewSheet extends StatefulWidget {
  final Map<String, dynamic> application;
  const _ReviewSheet({required this.application});

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  late String _status;
  late final TextEditingController _remarks;
  bool _saving = false;

  Map<String, dynamic> get app => widget.application;

  @override
  void initState() {
    super.initState();
    final current = '${app['status'] ?? 'Submitted'}';
    _status = _kStatuses.contains(current) ? current : 'Submitted';
    _remarks = TextEditingController(text: '${app['remarks'] ?? ''}');
  }

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await FirestoreRepository.instance.update(
        'applications',
        '${app['id']}',
        {
          'status': _status,
          'remarks': _remarks.text.trim(),
          'reviewedAt': FieldValue.serverTimestamp(),
          'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
        },
      );
      if (!mounted) return;
      Navigator.pop(context);
      _toast(context, 'Application marked as $_status');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _toast(context, 'Could not update: $e');
    }
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        title: const Text('Delete application?'),
        content: Text(
            'Permanently delete ${_refNo(app)} from ${_applicantOf(app)}? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(d, false),
              child: const Text('Cancel')),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626)),
              onPressed: () => Navigator.pop(d, true),
              child: const Text('Delete')),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    try {
      await FirestoreRepository.instance
          .delete('applications', '${app['id']}');
      if (!mounted) return;
      Navigator.pop(context);
      _toast(context, 'Application deleted');
    } catch (e) {
      if (!mounted) return;
      _toast(context, 'Delete failed: $e');
    }
  }

  Widget _row(IconData icon, String label, String value) {
    if (value.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: _navy),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        const TextStyle(color: Colors.black45, fontSize: 11)),
                const SizedBox(height: 1),
                Text(value,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 20 + bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(_refNo(app),
              style: const TextStyle(
                  color: Colors.black45,
                  fontSize: 12,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(_serviceOf(app),
              style:
                  const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          _row(Icons.person_outline_rounded, 'Applicant', _applicantOf(app)),
          _row(Icons.email_outlined, 'Email', '${app['userEmail'] ?? ''}'),
          _row(Icons.phone_outlined, 'Phone', '${app['phone'] ?? ''}'),
          _row(Icons.category_outlined, 'Type',
              '${app['applicationType'] ?? ''}'),
          _row(Icons.flag_outlined, 'Priority', '${app['priority'] ?? ''}'),
          _row(Icons.event_outlined, 'Submitted',
              _formatDate(_dateOf(app['createdAt']))),
          _row(Icons.notes_rounded, 'Notes', '${app['description'] ?? ''}'),
          const Divider(height: 28),
          const Text('Update status',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _kStatuses.map((s) {
              final color = _statusColor(s);
              final selected = _status == s;
              return ChoiceChip(
                avatar: Icon(_statusIcon(s),
                    size: 16, color: selected ? Colors.white : color),
                label: Text(s),
                selected: selected,
                showCheckmark: false,
                selectedColor: color,
                backgroundColor: Colors.white,
                side: BorderSide(color: selected ? color : _border),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w700,
                ),
                onSelected: (_) => setState(() => _status = s),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _remarks,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: 'Admin remarks (optional)',
              alignLabelWithHint: true,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              IconButton.outlined(
                onPressed: _saving ? null : _delete,
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Color(0xFFDC2626)),
                tooltip: 'Delete',
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: _navy,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save changes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ADD APPLICATION FORM
// ============================================================

class AddApplicationPage extends StatefulWidget {
  const AddApplicationPage({super.key});

  @override
  State<AddApplicationPage> createState() => _AddApplicationPageState();
}

class _AddApplicationPageState extends State<AddApplicationPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _target = TextEditingController();
  final _notes = TextEditingController();

  String _type = 'Scheme';
  String _priority = 'Normal';
  String _status = 'Submitted';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _target.dispose();
    _notes.dispose();
    super.dispose();
  }

  InputDecoration _dec(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: _navy, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
        ),
      );

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 10),
        child: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w800, fontSize: 14, color: _navy)),
      );

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final admin = FirebaseAuth.instance.currentUser;
      final ref =
          'GSN-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
      await FirestoreRepository.instance.add('applications', {
        // userId is the admin's uid so Firestore rules accept the create.
        'userId': admin?.uid,
        'createdByAdmin': true,
        'referenceNo': ref,
        'applicantName': _name.text.trim(),
        'userEmail': _email.text.trim().toLowerCase(),
        'phone': _phone.text.trim(),
        'applicationType': _type,
        'schemeName': _target.text.trim(),
        'priority': _priority,
        'status': _status,
        'description': _notes.text.trim(),
      });
      if (!mounted) return;
      Navigator.pop(context);
      _toast(context, 'Application $ref created');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _toast(context, 'Could not save application: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final collection = _type == 'Service' ? 'services' : 'schemes';
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        title: const Text('New Application'),
        backgroundColor: _navy,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            _section('APPLICANT'),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: _dec('Full name', Icons.person_outline_rounded),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter the applicant name' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: _dec('Email address', Icons.email_outlined),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return 'Enter an email address';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(t)) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: _dec('Phone number (optional)', Icons.phone_outlined),
            ),
            _section('APPLYING FOR'),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                      value: 'Scheme',
                      icon: Icon(Icons.volunteer_activism_rounded),
                      label: Text('Scheme')),
                  ButtonSegment(
                      value: 'Service',
                      icon: Icon(Icons.miscellaneous_services_rounded),
                      label: Text('Service')),
                ],
                selected: {_type},
                onSelectionChanged: (v) => setState(() {
                  _type = v.first;
                  _target.clear();
                }),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _target,
              decoration: _dec('$_type name', Icons.account_balance_outlined),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'Enter or pick a ${_type.toLowerCase()}'
                  : null,
            ),
            const SizedBox(height: 8),
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreRepository.instance.watchCollection(collection),
              builder: (context, snap) {
                final names = (snap.data ?? [])
                    .map((e) => '${e['name'] ?? e['title'] ?? ''}'.trim())
                    .where((n) => n.isNotEmpty)
                    .toSet()
                    .toList()
                  ..sort();
                if (names.isEmpty) return const SizedBox.shrink();
                return Wrap(
                  spacing: 8,
                  runSpacing: 0,
                  children: names
                      .map((n) => ActionChip(
                            label: Text(n, style: const TextStyle(fontSize: 12)),
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: _border),
                            onPressed: () => setState(() => _target.text = n),
                          ))
                      .toList(),
                );
              },
            ),
            _section('PROCESSING'),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _priority,
                    decoration: _dec('Priority', Icons.flag_outlined),
                    items: const ['Normal', 'Urgent']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _priority = v ?? 'Normal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _status,
                    decoration: _dec('Status', Icons.timeline_rounded),
                    items: _kStatuses
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (v) => setState(() => _status = v ?? 'Submitted'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              decoration:
                  _dec('Notes (optional)', Icons.notes_rounded),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: _navy,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text(_saving ? 'Saving…' : 'Create application'),
            ),
          ],
        ),
      ),
    );
  }
}