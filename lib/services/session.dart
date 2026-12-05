import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../login.dart';

class Session {
  Session._();

  /// Citizen and admin both sign out and return to the single LoginPage.
  static Future<void> logout(BuildContext context) async {
    final navigator = Navigator.of(context, rootNavigator: true);
    await FirebaseAuth.instance.signOut();
    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  static Future<void> logoutCitizen(BuildContext context) => logout(context);
  static Future<void> logoutAdmin(BuildContext context) => logout(context);
}