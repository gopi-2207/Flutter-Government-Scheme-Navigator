import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../login.dart';
import '../welcome.dart';

/// Shared logout navigation for citizens and administrators.
///
/// After logout the whole back stack is cleared and the Login page is
/// shown. Pressing back on the Login page returns to the Welcome page.
class SessionNavigation {
  SessionNavigation._();

  static Future<void> logoutToLogin(NavigatorState navigator) async {
    await FirebaseAuth.instance.signOut();

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const WelcomePage()),
      (route) => false,
    );
    navigator.push(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }
}