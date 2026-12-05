import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Shared Firestore data layer used by Citizen and Administrator screens.
class FirestoreRepository {
  FirestoreRepository._();
  static final FirestoreRepository instance = FirestoreRepository._();

  final FirebaseFirestore db = FirebaseFirestore.instance;
  final FirebaseAuth auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> collection(String name) =>
      db.collection(name);

  Stream<List<Map<String, dynamic>>> watchCollection(
    String name, {
    bool activeOnly = false,
  }) {
    Query<Map<String, dynamic>> query = collection(name);
    if (activeOnly) query = query.where('status', isEqualTo: 'Active');
    return query.snapshots().map((snapshot) => snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data()})
        .toList());
  }

  Stream<Map<String, dynamic>?> watchDocument(String name, String id) =>
      collection(name).doc(id).snapshots().map((doc) =>
          doc.exists ? {'id': doc.id, ...?doc.data()} : null);

  Future<String> add(String name, Map<String, dynamic> data) async {
    final user = auth.currentUser;
    final ref = await collection(name).add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'createdBy': user?.uid,
    });
    return ref.id;
  }

  Future<void> set(String name, String id, Map<String, dynamic> data) =>
      collection(name).doc(id).set({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> update(String name, String id, Map<String, dynamic> data) =>
      collection(name).doc(id).update({
        ...data,
        'updatedAt': FieldValue.serverTimestamp(),
        'updatedBy': auth.currentUser?.uid,
      });

  Future<void> delete(String name, String id) =>
      collection(name).doc(id).delete();

  Future<bool> isAdmin([String? uid]) async {
    final id = uid ?? auth.currentUser?.uid;
    if (id == null) return false;
    final snap = await collection('users').doc(id).get();
    return snap.data()?['role'] == 'admin' &&
        snap.data()?['status'] != 'Disabled';
  }

  Future<void> saveUserProfile({
    required String uid,
    required String name,
    required String email,
    required String phone,
    String role = 'citizen',
  }) async {
    await collection('users').doc(uid).set({
      'uid': uid,
      'name': name.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      'role': role,
      'status': 'Active',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
