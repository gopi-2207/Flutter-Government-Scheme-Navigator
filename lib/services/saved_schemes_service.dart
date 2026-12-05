import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Persists each citizen's saved schemes in Firestore (`saved_schemes`),
/// so bookmarks survive refresh, restart and re-login.
class SavedSchemesService {
  SavedSchemesService._();
  static final SavedSchemesService instance = SavedSchemesService._();

  final CollectionReference<Map<String, dynamic>> _col =
      FirebaseFirestore.instance.collection('saved_schemes');

  String? get uid => FirebaseAuth.instance.currentUser?.uid;

  String _docId(String uid, String title) =>
      '${uid}_${title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';

  static String tagFor(String category) {
    switch (category) {
      case 'Agriculture':
        return 'FARMERS';
      case 'Education':
        return 'STUDENTS';
      case 'Healthcare':
        return 'HEALTH';
      case 'Housing':
        return 'HOUSING';
      default:
        return category.toUpperCase();
    }
  }

  /// Live list of the signed-in user's saved schemes (newest first).
  Stream<List<Map<String, dynamic>>> watch() {
    final id = uid;
    if (id == null) return Stream.value(const []);
    return _col.where('userId', isEqualTo: id).snapshots().map((snap) {
      final list = snap.docs.map((d) => {'id': d.id, ...d.data()}).toList();
      list.sort((a, b) {
        final ta = a['savedAt'];
        final tb = b['savedAt'];
        if (ta is Timestamp && tb is Timestamp) return tb.compareTo(ta);
        return 0;
      });
      return list;
    });
  }

  Future<bool> isSaved(String title) async {
    final id = uid;
    if (id == null) return false;
    final doc = await _col.doc(_docId(id, title)).get();
    return doc.exists;
  }

  Future<void> save({
    required String title,
    required String category,
    required String description,
  }) async {
    final id = uid;
    if (id == null) throw StateError('Please sign in to save schemes.');
    await _col.doc(_docId(id, title)).set({
      'userId': id,
      'title': title,
      'category': category,
      'description': description,
      'tag': tagFor(category),
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> remove(String title) async {
    final id = uid;
    if (id == null) return;
    await _col.doc(_docId(id, title)).delete();
  }

  Future<void> removeAll(List<String> titles) async {
    final id = uid;
    if (id == null) return;
    final batch = FirebaseFirestore.instance.batch();
    for (final t in titles) {
      batch.delete(_col.doc(_docId(id, t)));
    }
    await batch.commit();
  }
}