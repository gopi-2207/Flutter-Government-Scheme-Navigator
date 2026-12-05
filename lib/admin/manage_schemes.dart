import 'package:flutter/material.dart';
import '../services/firestore_repository.dart';
import 'add_scheme.dart';
import 'edit_scheme.dart';

class ManageSchemesPage extends StatelessWidget {
  const ManageSchemesPage({super.key});
  static const blue = Color(0xFF164489);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF4F7FC),
    appBar: AppBar(title: const Text('Manage Schemes'), backgroundColor: blue, foregroundColor: Colors.white),
    floatingActionButton: FloatingActionButton.extended(
      backgroundColor: blue, foregroundColor: Colors.white, icon: const Icon(Icons.add),
      label: const Text('Add Scheme'),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSchemePage())),
    ),
    body: StreamBuilder<List<Map<String,dynamic>>>(
      stream: FirestoreRepository.instance.watchCollection('schemes'),
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Unable to load schemes: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final items = snap.data!;
        if (items.isEmpty) return const Center(child: Text('No schemes yet. Tap Add Scheme to create one.'));
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16,16,16,100),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final item = items[i];
            return Card(
              elevation: 0, color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE4EAF3))),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: const CircleAvatar(backgroundColor: Color(0xFFEAF1FC), child: Icon(Icons.volunteer_activism_outlined,color: blue)),
                title: Text('${item['name'] ?? 'Unnamed scheme'}', style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('${item['category'] ?? 'General'} • ${item['status'] ?? 'Active'}\nBenefit: ${item['benefit'] ?? 'Not specified'}', maxLines: 3, overflow: TextOverflow.ellipsis),
                isThreeLine: true,
                trailing: PopupMenuButton<String>(
                  onSelected: (v) async {
                    try {
                      if (v == 'edit') {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => EditSchemePage(scheme: item)));
                      } else if (v == 'toggle') {
                        await FirestoreRepository.instance.update('schemes', item['id'], {'status': item['status']=='Active'?'Inactive':'Active'});
                      } else if (v == 'delete') {
                        final yes = await showDialog<bool>(context: context, builder: (d)=>AlertDialog(
                          title: const Text('Delete scheme?'), content: Text('Delete ${item['name']} permanently?'),
                          actions: [TextButton(onPressed: ()=>Navigator.pop(d,false),child: const Text('Cancel')), FilledButton(onPressed: ()=>Navigator.pop(d,true),child: const Text('Delete'))],
                        ));
                        if (yes == true) await FirestoreRepository.instance.delete('schemes', item['id']);
                      }
                    } catch(e) { if(context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Action failed: $e'))); }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value:'edit',child:Text('Edit')),
                    PopupMenuItem(value:'toggle',child:Text('Toggle active status')),
                    PopupMenuItem(value:'delete',child:Text('Delete')),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
