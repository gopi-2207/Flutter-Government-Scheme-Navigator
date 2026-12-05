import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';
import 'admin_ui.dart';

const Map<String, IconData> kCategoryIcons = {
  'general': Icons.category_rounded,
  'education': Icons.school_rounded,
  'health': Icons.health_and_safety_rounded,
  'agriculture': Icons.agriculture_rounded,
  'housing': Icons.home_work_rounded,
  'employment': Icons.work_rounded,
  'transport': Icons.directions_bus_rounded,
  'finance': Icons.account_balance_wallet_rounded,
  'women': Icons.diversity_1_rounded,
  'identity': Icons.badge_rounded,
};

const List<int> kCategoryColors = [
  0xFF2563EB, 0xFF16A34A, 0xFF7C3AED, 0xFFDC2626,
  0xFFEA580C, 0xFF0891B2, 0xFFDB2777, 0xFF164489,
];

class ManageCategoriesPage extends StatefulWidget {
  const ManageCategoriesPage({super.key});

  @override
  State<ManageCategoriesPage> createState() => _ManageCategoriesPageState();
}

class _ManageCategoriesPageState extends State<ManageCategoriesPage> {
  final _repo = FirestoreRepository.instance;
  final List<StreamSubscription<dynamic>> _subs = [];
  List<Map<String, dynamic>> _cats = [], _services = [], _schemes = [];
  bool _loaded = false;
  String? _error;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _subs.add(_repo.watchCollection('categories').listen((r) {
      if (mounted) setState(() { _cats = r; _loaded = true; });
    }, onError: (Object e) {
      if (mounted) setState(() => _error = e.toString());
    }));
    _subs.add(_repo.watchCollection('services').listen((r) {
      if (mounted) setState(() => _services = r);
    }, onError: (_) {}));
    _subs.add(_repo.watchCollection('schemes').listen((r) {
      if (mounted) setState(() => _schemes = r);
    }, onError: (_) {}));
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  int _count(List<Map<String, dynamic>> rows, String name) => rows
      .where((e) =>
          (e['category'] ?? '').toString().toLowerCase() == name.toLowerCase())
      .length;

  void _openForm([Map<String, dynamic>? existing]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: AdminUi.bg,
      builder: (_) => _CategoryForm(existing: existing),
    );
  }

  Future<void> _delete(Map<String, dynamic> c) async {
    final ok = await AdminUi.confirm(context,
        title: 'Delete category?',
        message:
            '"${c['name']}" will be removed. Services and schemes already using this name are not deleted.');
    if (!ok) return;
    try {
      await _repo.delete('categories', c['id'].toString());
      if (mounted) AdminUi.toast(context, 'Category deleted');
    } catch (e) {
      if (mounted) AdminUi.toast(context, 'Delete failed: $e', error: true);
    }
  }

  Future<void> _toggle(Map<String, dynamic> c) async {
    final active = c['status'] != 'Inactive';
    try {
      await _repo.update(
          'categories', c['id'].toString(), {'status': active ? 'Inactive' : 'Active'});
    } catch (e) {
      if (mounted) AdminUi.toast(context, 'Update failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.toLowerCase();
    final list = _cats
        .where((c) => (c['name'] ?? '').toString().toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => (a['name'] ?? '').toString().compareTo((b['name'] ?? '').toString()));
    final active = _cats.where((c) => c['status'] != 'Inactive').length;

    return Scaffold(
      backgroundColor: AdminUi.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AdminUi.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Category'),
      ),
      body: Column(
        children: [
          const AdminHeader(
            title: 'Manage Categories',
            subtitle: 'Organise services and schemes',
            icon: Icons.category_rounded,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(children: [
              Expanded(child: AdminStatTile(label: 'Categories', value: '${_cats.length}', icon: Icons.folder_copy_rounded)),
              const SizedBox(width: 10),
              Expanded(child: AdminStatTile(label: 'Active', value: '$active', icon: Icons.check_circle_rounded, color: AdminUi.green)),
              const SizedBox(width: 10),
              Expanded(child: AdminStatTile(label: 'Inactive', value: '${_cats.length - active}', icon: Icons.pause_circle_rounded, color: AdminUi.amber)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: AdminSearchField(hint: 'Search categories', onChanged: (v) => setState(() => _query = v)),
          ),
          Expanded(child: _body(list)),
        ],
      ),
    );
  }

  Widget _body(List<Map<String, dynamic>> list) {
    if (_error != null) {
      return AdminEmptyState(icon: Icons.error_outline_rounded, title: 'Could not load categories', message: _error!);
    }
    if (!_loaded) return const Center(child: CircularProgressIndicator());
    if (list.isEmpty) {
      return const AdminEmptyState(
          icon: Icons.category_outlined,
          title: 'No categories yet',
          message: 'Tap "New Category" to create your first one.');
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 196,
      ),
      itemCount: list.length,
      itemBuilder: (_, i) => _card(list[i]),
    );
  }

  Widget _card(Map<String, dynamic> c) {
    final name = (c['name'] ?? 'Untitled').toString();
    final color = Color((c['color'] is int) ? c['color'] as int : kCategoryColors.first);
    final icon = kCategoryIcons[c['icon']] ?? Icons.category_rounded;
    final status = (c['status'] ?? 'Active').toString();
    final inactive = status == 'Inactive';
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openForm(c),
      child: Opacity(
        opacity: inactive ? 0.6 : 1,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AdminUi.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const Spacer(),
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.more_vert_rounded, size: 20, color: AdminUi.muted),
                  onSelected: (v) {
                    if (v == 'edit') _openForm(c);
                    if (v == 'toggle') _toggle(c);
                    if (v == 'delete') _delete(c);
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'toggle', child: Text(inactive ? 'Activate' : 'Deactivate')),
                    const PopupMenuItem(value: 'delete', child: Text('Delete')),
                  ],
                ),
              ]),
              const SizedBox(height: 10),
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AdminUi.text)),
              const SizedBox(height: 4),
              Text((c['description'] ?? 'No description').toString(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AdminUi.muted, height: 1.3)),
              const Spacer(),
              Row(children: [
                Expanded(
                  child: Text(
                    '${_count(_services, name)} services · ${_count(_schemes, name)} schemes',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color),
                  ),
                ),
                AdminStatusPill(status),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryForm extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const _CategoryForm({this.existing});

  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _desc;
  late String _icon;
  late int _color;
  late bool _active;
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: (e?['name'] ?? '').toString());
    _desc = TextEditingController(text: (e?['description'] ?? '').toString());
    _icon = kCategoryIcons.containsKey(e?['icon']) ? e!['icon'] as String : 'general';
    _color = (e?['color'] is int) ? e!['color'] as int : kCategoryColors.first;
    _active = (e?['status'] ?? 'Active') != 'Inactive';
    _name.addListener(() => setState(() {}));
    _desc.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final data = {
      'name': _name.text.trim(),
      'description': _desc.text.trim(),
      'icon': _icon,
      'color': _color,
      'status': _active ? 'Active' : 'Inactive',
    };
    try {
      final repo = FirestoreRepository.instance;
      if (_editing) {
        await repo.update('categories', widget.existing!['id'].toString(), data);
      } else {
        await repo.add('categories', data);
      }
      if (!mounted) return;
      Navigator.pop(context);
      AdminUi.toast(context, _editing ? 'Category updated' : 'Category created');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      AdminUi.toast(context, 'Save failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_color);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_editing ? 'Edit Category' : 'New Category',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AdminUi.text)),
              const SizedBox(height: 14),
              // live preview
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [color, color.withValues(alpha: 0.7)]),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(kCategoryIcons[_icon], color: Colors.white),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_name.text.trim().isEmpty ? 'Category name' : _name.text.trim(),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                      Text(_desc.text.trim().isEmpty ? 'Short description' : _desc.text.trim(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white.withValues(alpha: 0.85), fontSize: 12)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: AdminUi.field('Category name', icon: Icons.label_outline_rounded),
                validator: (v) => (v ?? '').trim().length < 2 ? 'Enter a category name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _desc,
                maxLines: 2,
                maxLength: 120,
                decoration: AdminUi.field('Description', icon: Icons.notes_rounded),
              ),
              const SizedBox(height: 8),
              const Text('Icon', style: TextStyle(fontWeight: FontWeight.w800, color: AdminUi.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: kCategoryIcons.entries.map((e) {
                  final on = e.key == _icon;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => setState(() => _icon = e.key),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: on ? color.withValues(alpha: 0.14) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: on ? color : AdminUi.border, width: on ? 2 : 1),
                      ),
                      child: Icon(e.value, color: on ? color : AdminUi.muted),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text('Colour', style: TextStyle(fontWeight: FontWeight.w800, color: AdminUi.text)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: kCategoryColors.map((c) {
                  final on = c == _color;
                  return GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: Border.all(color: on ? AdminUi.text : Colors.transparent, width: 2.5),
                      ),
                      child: on ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _active,
                activeThumbColor: AdminUi.blue,
                title: const Text('Active', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Inactive categories are hidden from citizens'),
                onChanged: (v) => setState(() => _active = v),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : _save,
                  style: FilledButton.styleFrom(
                    backgroundColor: AdminUi.blue,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _busy
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white))
                      : Text(_editing ? 'Save Changes' : 'Create Category',
                          style: const TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}