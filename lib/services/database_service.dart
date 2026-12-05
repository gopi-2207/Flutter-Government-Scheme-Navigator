
import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  static final FirebaseFirestore _db =
      FirebaseFirestore.instance;

  // Add a document
  static Future<String> addData(
    String collection,
    Map<String, dynamic> data,
  ) async {
    final doc = await _db.collection(collection).add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return doc.id;
  }

  // Read all documents
  static Stream<QuerySnapshot<Map<String, dynamic>>> getData(
    String collection,
  ) {
    return _db.collection(collection).snapshots();
  }

  // Read one document
  static Future<DocumentSnapshot<Map<String, dynamic>>> getDocument(
    String collection,
    String documentId,
  ) {
    return _db.collection(collection).doc(documentId).get();
  }

  // Update a document
  static Future<void> updateData(
    String collection,
    String documentId,
    Map<String, dynamic> data,
  ) async {
    await _db.collection(collection).doc(documentId).update({
      ...data,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Delete a document
  static Future<void> deleteData(
    String collection,
    String documentId,
  ) async {
    await _db.collection(collection).doc(documentId).delete();
  }
}
