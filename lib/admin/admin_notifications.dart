import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';
import 'admin_ui.dart';

const Map<String, (IconData, int)> kNotifTypes = {
  'Information': (Icons.info_rounded, 0xFF2563EB),
  'Alert': (Icons.warning_amber_rounded, 0xFFDC2626),
  'Deadline': (Icons.event_rounded, 0xFFF59E0B),
  'New Scheme': (Icons.campaign_rounded, 0xFF16A34A),
};
const List<String> kAudiences = ['All Citizens', 'Students', 'Farmers', 'Senior Citizens', 'Women'];

class AdminNotificationsPage extends StatefulWidget {
  const AdminNotificationsPage({super.key});

  @override
  State<AdminNotificationsPage> createState() => _AdminNotificationsPageState();
}

class _AdminNotificationsPageState extends State<AdminNotificationsPage> {
  String _filter = 'All';

  void _compose([Map<String, dynamic>? existing]) {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => NotificationFormPage(existing: existing)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminUi.bg,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _compose(),
        backgroundColor: AdminUi.blue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_notifications_rounded),
        label: const Text('Compose'),
      ),
      body: Column(
        children: [
          const AdminHeader(
            title: 'Notifications',
            subtitle: 'Broadcast updates to citizens',
            icon: Icons.notifications_active_rounded,
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: FirestoreRepository.instance.watchCollection('notifications'),
              builder: (context, snap) {
                if (snap.hasError) {
                  return AdminEmptyState(icon: Icons.error_outline_rounded, title: 'Could not load', message: '${snap.error}');
                }
                if (!snap.hasData) return const Center(child: CircularProgressIndicator());
                final all = [...snap.data!]..sort((a, b) {
                    final da = AdminUi.toDate(a['createdAt']);
                    final db = AdminUi.toDate(b['createdAt']);
                    if (da == null || db == null) return 0;
                    return db.compareTo(da);
                  });
                final published = all.where((n) => n['status'] != 'Draft').length;
                final list = _filter == 'All'
                    ? all
                    : all.where((n) => (n['status'] ?? 'Published') == _filter).toList();
                return Column(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Row(children: [
                      Expanded(child: AdminStatTile(label: 'Total', value: '${all.length}', icon: Icons.notifications_rounded)),
                      const SizedBox(width: 10),
                      Expanded(child: AdminStatTile(label: 'Published', value: '$published', icon: Icons.send_rounded, color: AdminUi.green)),
                      const SizedBox(width: 10),
                      Expanded(child: AdminStatTile(label: 'Drafts', value: '${all.length - published}', icon: Icons.drafts_rounded, color: AdminUi.amber)),
                    ]),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: AdminChipBar(
                      options: const ['All', 'Published', 'Draft'],
                      selected: _filter,
                      onSelected: (v) => setState(() => _filter = v),
                    ),
                  ),
                  Expanded(
                    child: list.isEmpty
                        ? const AdminEmptyState(
                            icon: Icons.notifications_off_outlined,
                            title: 'No notifications',
                            message: 'Tap "Compose" to send an update to citizens.')
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                            itemCount: list.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 12),
                            itemBuilder: (_, i) => _card(list[i]),
                          ),
                  ),
                ]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Map<String, dynamic> n) {
    final type = kNotifTypes[n['type']] ?? kNotifTypes['Information']!;
    final color = Color(type.$2);
    final status = (n['status'] ?? 'Published').toString();
    final id = n['id'].toString();
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AdminUi.border),
          borderRadius: BorderRadius.circular(18),
        ),
        child: IntrinsicHeight(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(width: 6, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(type.$1, color: color, size: 18),
                    const SizedBox(width: 6),
                    Text((n['type'] ?? 'Information').toString(),
                        style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12)),
                    if (n['priority'] == 'High') ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.priority_high_rounded, color: AdminUi.red, size: 16),
                      const Text('High', style: TextStyle(color: AdminUi.red, fontSize: 11, fontWeight: FontWeight.w800)),
                    ],
                    const Spacer(),
                    AdminStatusPill(status),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert_rounded, size: 20, color: AdminUi.muted),
                      onSelected: (v) async {
                        if (v == 'edit') _compose(n);
                        if (v == 'toggle') {
                          try {
                            await FirestoreRepository.instance.update('notifications', id,
                                {'status': status == 'Draft' ? 'Published' : 'Draft'});
                          } catch (e) {
                            if (mounted) AdminUi.toast(context, 'Update failed: $e', error: true);
                          }
                        }
                        if (v == 'delete') {
                          final ok = await AdminUi.confirm(context,
                              title: 'Delete notification?',
                              message: 'Citizens will no longer see this update.');
                          if (ok) {
                            try {
                              await FirestoreRepository.instance.delete('notifications', id);
                            } catch (e) {
                              if (mounted) AdminUi.toast(context, 'Delete failed: $e', error: true);
                            }
                          }
                        }
                      },
                      itemBuilder: (_) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'toggle', child: Text(status == 'Draft' ? 'Publish' : 'Move to draft')),
                        const PopupMenuItem(value: 'delete', child: Text('Delete')),
                      ],
                    ),
                  ]),
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text((n['title'] ?? 'Untitled').toString(),
                          style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: AdminUi.text)),
                      const SizedBox(height: 4),
                      Text((n['message'] ?? n['description'] ?? '').toString(),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AdminUi.muted, height: 1.35, fontSize: 13)),
                      const SizedBox(height: 10),
                      Row(children: [
                        const Icon(Icons.groups_rounded, size: 15, color: AdminUi.muted),
                        const SizedBox(width: 4),
                        Text((n['audience'] ?? 'All Citizens').toString(),
                            style: const TextStyle(fontSize: 11.5, color: AdminUi.muted)),
                        const Spacer(),
                        Text(AdminUi.date(n['createdAt']),
                            style: const TextStyle(fontSize: 11.5, color: AdminUi.muted)),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class NotificationFormPage extends StatefulWidget {
  final Map<String, dynamic>? existing;
  const NotificationFormPage({super.key, this.existing});

  @override
  State<NotificationFormPage> createState() => _NotificationFormPageState();
}

class _NotificationFormPageState extends State<NotificationFormPage> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _message;
  late String _type;
  late String _audience;
  late String _priority;
  late bool _publish;
  bool _busy = false;

  bool get _editing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: (e?['title'] ?? '').toString());
    _message = TextEditingController(text: (e?['message'] ?? e?['description'] ?? '').toString());
    _type = kNotifTypes.containsKey(e?['type']) ? e!['type'] as String : 'Information';
    _audience = kAudiences.contains(e?['audience']) ? e!['audience'] as String : kAudiences.first;
    _priority = (e?['priority'] ?? 'Normal').toString();
    _publish = (e?['status'] ?? 'Published') != 'Draft';
    _title.addListener(() => setState(() {}));
    _message.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final data = {
      'title': _title.text.trim(),
      'message': _message.text.trim(),
      'type': _type,
      'audience': _audience,
      'priority': _priority,
      'status': _publish ? 'Published' : 'Draft',
    };
    try {
      final repo = FirestoreRepository.instance;
      if (_editing) {
        await repo.update('notifications', widget.existing!['id'].toString(), data);
      } else {
        await repo.add('notifications', data);
      }
      if (!mounted) return;
      Navigator.pop(context);
      AdminUi.toast(context, _publish ? 'Notification published' : 'Saved as draft');
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      AdminUi.toast(context, 'Save failed: $e', error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = kNotifTypes[_type]!;
    final color = Color(t.$2);
    return Scaffold(
      backgroundColor: AdminUi.bg,
      body: Column(children: [
        AdminHeader(
          title: _editing ? 'Edit Notification' : 'Compose Notification',
          subtitle: 'Preview updates as you type',
          icon: Icons.edit_notifications_rounded,
        ),
        Expanded(
          child: Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              // live preview
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: color.withValues(alpha: 0.4)),
                ),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  CircleAvatar(backgroundColor: color, child: Icon(t.$1, color: Colors.white, size: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('PREVIEW · $_audience',
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: color)),
                      const SizedBox(height: 3),
                      Text(_title.text.trim().isEmpty ? 'Notification title' : _title.text.trim(),
                          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5)),
                      const SizedBox(height: 3),
                      Text(_message.text.trim().isEmpty ? 'Your message will appear here.' : _message.text.trim(),
                          style: const TextStyle(color: AdminUi.muted, height: 1.35)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              FormSection(title: 'Content', icon: Icons.article_rounded, children: [
                TextFormField(
                  controller: _title,
                  maxLength: 80,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: AdminUi.field('Title', icon: Icons.title_rounded),
                  validator: (v) => (v ?? '').trim().length < 3 ? 'Enter a title (min 3 characters)' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _message,
                  maxLines: 4,
                  maxLength: 300,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: AdminUi.field('Message', icon: Icons.chat_bubble_outline_rounded),
                  validator: (v) => (v ?? '').trim().length < 5 ? 'Enter the message' : null,
                ),
              ]),
              FormSection(title: 'Type', icon: Icons.category_rounded, children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kNotifTypes.entries.map((e) {
                    final on = e.key == _type;
                    final c = Color(e.value.$2);
                    return ChoiceChip(
                      avatar: Icon(e.value.$1, size: 18, color: on ? Colors.white : c),
                      label: Text(e.key),
                      selected: on,
                      showCheckmark: false,
                      selectedColor: c,
                      labelStyle: TextStyle(color: on ? Colors.white : AdminUi.text, fontWeight: FontWeight.w700),
                      onSelected: (_) => setState(() => _type = e.key),
                    );
                  }).toList(),
                ),
              ]),
              FormSection(title: 'Delivery', icon: Icons.send_rounded, children: [
                DropdownButtonFormField<String>(
                  initialValue: _audience,
                  decoration: AdminUi.field('Audience', icon: Icons.groups_rounded),
                  items: kAudiences.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                  onChanged: (v) => setState(() => _audience = v ?? _audience),
                ),
                const SizedBox(height: 14),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'Normal', label: Text('Normal'), icon: Icon(Icons.flag_outlined)),
                    ButtonSegment(value: 'High', label: Text('High priority'), icon: Icon(Icons.flag_rounded)),
                  ],
                  selected: {_priority},
                  onSelectionChanged: (s) => setState(() => _priority = s.first),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _publish,
                  activeThumbColor: AdminUi.blue,
                  title: const Text('Publish now', style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(_publish ? 'Visible to citizens immediately' : 'Saved as a draft, not visible'),
                  onChanged: (v) => setState(() => _publish = v),
                ),
              ]),
            ]),
          ),
        ),
        FormActionBar(label: _publish ? 'Publish' : 'Save Draft', busy: _busy, onSave: _save),
      ]),
    );
  }
}