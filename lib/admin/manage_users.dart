import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';
import 'admin_ui.dart';

class ManageUsersPage extends StatefulWidget {
  const ManageUsersPage({super.key});

  @override
  State<ManageUsersPage> createState() => _ManageUsersPageState();
}

class _ManageUsersPageState extends State<ManageUsersPage> {
  final _repo = FirestoreRepository.instance;
  final List<StreamSubscription<dynamic>> _subs = [];
  List<Map<String, dynamic>> _users = [], _apps = [];
  bool _loaded = false;
  String? _error;
  String _query = '';
  String _filter = 'All';

  @override
  void initState() {
    super.initState();
    _subs.add(_repo.watchCollection('users').listen((r) {
      if (mounted) setState(() { _users = r; _loaded = true; });
    }, onError: (Object e) {
      if (mounted) setState(() => _error = e.toString());
    }));
    _subs.add(_repo.watchCollection('applications').listen((r) {
      if (mounted) setState(() => _apps = r);
    }, onError: (_) {}));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  String _status(Map<String, dynamic> u) => (u['status'] ?? 'Active').toString();

  int _appsOf(Map<String, dynamic> u) {
    final uid = (u['uid'] ?? u['id']).toString();
    return _apps.where((a) => a['userId'] == uid).length;
  }

  String _initial(Map<String, dynamic> u) {
    final n = (u['name'] ?? '').toString().trim();
    return n.isEmpty ? 'U' : n[0].toUpperCase();
  }

  Future<void> _toggle(Map<String, dynamic> u) async {
    final disabled = _status(u) == 'Disabled';
    try {
      await _repo.update('users', u['id'].toString(), {'status': disabled ? 'Active' : 'Disabled'});
      if (mounted) AdminUi.toast(context, disabled ? 'User enabled' : 'User disabled');
    } catch (e) {
      if (mounted) AdminUi.toast(context, 'Action failed: $e', error: true);
    }
  }

  Future<void> _delete(Map<String, dynamic> u) async {
    final ok = await AdminUi.confirm(context,
        title: 'Delete profile?',
        message:
            'This removes ${u['name'] ?? 'this user'}\'s profile record only. Their Firebase login account is not deleted.');
    if (!ok) return;
    try {
      await _repo.delete('users', u['id'].toString());
      if (mounted) AdminUi.toast(context, 'Profile deleted');
    } catch (e) {
      if (mounted) AdminUi.toast(context, 'Delete failed: $e', error: true);
    }
  }

  void _details(Map<String, dynamic> u) {
    final disabled = _status(u) == 'Disabled';
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AdminUi.blue.withValues(alpha: 0.12),
                child: Text(_initial(u),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AdminUi.blue)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((u['name'] ?? 'Citizen').toString(),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  AdminStatusPill(_status(u)),
                ]),
              ),
            ]),
            const SizedBox(height: 18),
            _row(Icons.mail_outline_rounded, 'Email', (u['email'] ?? '—').toString()),
            _row(Icons.phone_outlined, 'Phone', ((u['phone'] ?? '').toString().isEmpty ? '—' : u['phone']).toString()),
            _row(Icons.event_available_rounded, 'Joined', AdminUi.date(u['createdAt'])),
            _row(Icons.assignment_turned_in_outlined, 'Applications', '${_appsOf(u)}'),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () { Navigator.pop(ctx); _toggle(u); },
                  icon: Icon(disabled ? Icons.lock_open_rounded : Icons.block_rounded),
                  label: Text(disabled ? 'Enable' : 'Disable'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () { Navigator.pop(ctx); _delete(u); },
                  style: FilledButton.styleFrom(backgroundColor: AdminUi.red),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: const Text('Delete'),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  Widget _row(IconData i, String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(children: [
          Icon(i, size: 19, color: AdminUi.blue),
          const SizedBox(width: 12),
          SizedBox(width: 92, child: Text(k, style: const TextStyle(color: AdminUi.muted))),
          Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final citizens = _users.where((u) => u['role'] != 'admin').toList();
    final active = citizens.where((u) => _status(u) == 'Active').length;
    final disabled = citizens.where((u) => _status(u) == 'Disabled').length;
    final pending = citizens.where((u) => _status(u) == 'Pending').length;
    final q = _query.toLowerCase();
    final list = citizens.where((u) {
      final okF = _filter == 'All' || _status(u) == _filter;
      final okQ = (u['name'] ?? '').toString().toLowerCase().contains(q) ||
          (u['email'] ?? '').toString().toLowerCase().contains(q) ||
          (u['phone'] ?? '').toString().contains(q);
      return okF && okQ;
    }).toList()
      ..sort((a, b) {
        final da = AdminUi.toDate(a['createdAt']);
        final db = AdminUi.toDate(b['createdAt']);
        if (da == null || db == null) return 0;
        return db.compareTo(da);
      });

    return Scaffold(
      backgroundColor: AdminUi.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddUserPage())),
        backgroundColor: AdminUi.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add User'),
      ),
      body: Column(children: [
        const AdminHeader(
          title: 'Manage Users',
          subtitle: 'Registered citizens',
          icon: Icons.people_alt_rounded,
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(children: [
            Row(children: [
              Expanded(child: AdminStatTile(label: 'Total', value: '${citizens.length}', icon: Icons.groups_rounded)),
              const SizedBox(width: 10),
              Expanded(child: AdminStatTile(label: 'Active', value: '$active', icon: Icons.verified_user_rounded, color: AdminUi.green)),
            ]),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: AdminStatTile(label: 'Disabled', value: '$disabled', icon: Icons.block_rounded, color: AdminUi.red)),
              const SizedBox(width: 10),
              Expanded(child: AdminStatTile(label: 'Pending', value: '$pending', icon: Icons.hourglass_top_rounded, color: AdminUi.amber)),
            ]),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: AdminSearchField(hint: 'Search name, email or phone', onChanged: (v) => setState(() => _query = v)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: AdminChipBar(
            options: const ['All', 'Active', 'Disabled', 'Pending'],
            selected: _filter,
            onSelected: (v) => setState(() => _filter = v),
          ),
        ),
        Expanded(child: _body(list)),
      ]),
    );
  }

  Widget _body(List<Map<String, dynamic>> list) {
    if (_error != null) {
      return AdminEmptyState(icon: Icons.error_outline_rounded, title: 'Unable to load users', message: _error!);
    }
    if (!_loaded) return const Center(child: CircularProgressIndicator());
    if (list.isEmpty) {
      return const AdminEmptyState(
          icon: Icons.person_search_rounded,
          title: 'No users found',
          message: 'New registrations appear here automatically.');
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final u = list[i];
        final apps = _appsOf(u);
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => _details(u),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AdminUi.border),
            ),
            child: Row(children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AdminUi.blue.withValues(alpha: 0.12),
                child: Text(_initial(u),
                    style: const TextStyle(fontWeight: FontWeight.w900, color: AdminUi.blue, fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text((u['name'] ?? 'Citizen').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  Text((u['email'] ?? '').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: AdminUi.muted, fontSize: 12.5)),
                  const SizedBox(height: 6),
                  Row(children: [
                    const Icon(Icons.assignment_outlined, size: 14, color: AdminUi.muted),
                    const SizedBox(width: 4),
                    Text('$apps application${apps == 1 ? '' : 's'}',
                        style: const TextStyle(fontSize: 11.5, color: AdminUi.muted)),
                    const SizedBox(width: 10),
                    Text('Joined ${AdminUi.date(u['createdAt'])}',
                        style: const TextStyle(fontSize: 11.5, color: AdminUi.muted)),
                  ]),
                ]),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                AdminStatusPill(_status(u)),
                const SizedBox(height: 8),
                const Icon(Icons.chevron_right_rounded, color: AdminUi.muted),
              ]),
            ]),
          ),
        );
      },
    );
  }
}

class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final email = _email.text.trim().toLowerCase();
    final key = email.replaceAll(RegExp(r'[^a-z0-9]'), '_');
    try {
      await FirestoreRepository.instance.set('users', 'pending_$key', {
        'uid': 'pending_$key',
        'name': _name.text.trim(),
        'email': email,
        'phone': _phone.text.trim(),
        'role': 'citizen',
        'status': 'Pending',
        'accountStatus': 'Invitation pending',
      });
      if (!mounted) return;
      Navigator.pop(context);
      AdminUi.toast(context, 'Profile created. The citizen must register with this email to activate login.');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      AdminUi.toast(context, 'Could not create profile: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminUi.bg,
      body: Column(children: [
        const AdminHeader(
          title: 'Add Citizen',
          subtitle: 'Create a pending profile',
          icon: Icons.person_add_alt_1_rounded,
        ),
        Expanded(
          child: Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Container(
                padding: const EdgeInsets.all(14),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AdminUi.amber.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.info_outline_rounded, color: AdminUi.amber),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'This creates a pending profile. The citizen activates it by registering in the app with the same email address.',
                      style: TextStyle(height: 1.35),
                    ),
                  ),
                ]),
              ),
              FormSection(title: 'Citizen details', icon: Icons.person_rounded, children: [
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: AdminUi.field('Full name', icon: Icons.person_outline_rounded),
                  validator: (v) => (v ?? '').trim().length < 3 ? 'Enter the full name' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: AdminUi.field('Email address', icon: Icons.mail_outline_rounded),
                  validator: (v) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch((v ?? '').trim())
                      ? null
                      : 'Enter a valid email',
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: AdminUi.field('Phone number (optional)', icon: Icons.phone_outlined),
                ),
              ]),
            ]),
          ),
        ),
        FormActionBar(label: 'Create Profile', busy: _busy, onSave: _save),
      ]),
    );
  }
}