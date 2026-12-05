import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_repository.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get currently logged-in user
  User? get currentUser => _auth.currentUser;

  // Register a new citizen
  Future<UserCredential> register({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user!;
    final normalizedEmail = email.trim().toLowerCase();
    final emailKey = normalizedEmail.replaceAll(RegExp(r'[^a-z0-9]'), '_');
    final pendingRef = _db.collection('users').doc('pending_$emailKey');

    try {
      // Admin-invited placeholder profile (best effort, never blocks signup).
      var hadPending = false;
      try {
        hadPending = (await pendingRef.get()).exists;
      } catch (_) {}

      // Save citizen profile in Firestore
      await FirestoreRepository.instance.saveUserProfile(
        uid: user.uid,
        name: name,
        email: normalizedEmail,
        phone: phone,
        role: 'citizen',
      );

      if (hadPending) {
        try {
          await pendingRef.delete();
        } catch (_) {}
      }

      await user.updateDisplayName(name.trim());
    } catch (_) {
      // Do not leave a login account without a profile behind.
      try {
        await user.delete();
      } catch (_) {}
      rethrow;
    }

    return credential;
  }

  // Login existing user (citizen OR administrator).
  // Returns the role stored in Firestore: 'admin' or 'citizen'.
  Future<String> login({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user!;
    final profile = await _db.collection('users').doc(user.uid).get();
    final data = profile.data();

    if (data == null) {
      // Account exists in Firebase Authentication but has no profile
      // (for example a signup that failed half-way). Create the citizen
      // profile now so the person can continue.
      try {
        await FirestoreRepository.instance.saveUserProfile(
          uid: user.uid,
          name: user.displayName ?? '',
          email: user.email ?? email,
          phone: '',
          role: 'citizen',
        );
        return 'citizen';
      } catch (_) {
        await _auth.signOut();
        throw FirebaseAuthException(
          code: 'profile-not-found',
          message: 'Account profile was not found. Please contact support.',
        );
      }
    }
    if (data['status'] == 'Disabled') {
      await _auth.signOut();
      throw FirebaseAuthException(
        code: 'user-disabled',
        message: 'This account has been disabled. Please contact support.',
      );
    }
    return data['role'] == 'admin' ? 'admin' : 'citizen';
  }

  // Logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  // Listen to login/logout changes
  Stream<User?> get authStateChanges =>
      _auth.authStateChanges();

  // Get citizen profile from Firestore
  Future<DocumentSnapshot<Map<String, dynamic>>> getUserProfile() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in');
    }

    return await _db.collection('users').doc(user.uid).get();
  }
}