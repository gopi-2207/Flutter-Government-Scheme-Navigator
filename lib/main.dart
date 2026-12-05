import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'admin/admin_dashboard.dart';
import 'firebase_options.dart';
import 'home.dart';
import 'welcome.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const GovernmentNavigatorApp());
}

class GovernmentNavigatorApp extends StatelessWidget {
  const GovernmentNavigatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Government System Navigator',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1769E0),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),
      home: const AuthGate(),
    );
  }
  
}

/// Decides the first screen:
///  - signed-in admin   -> Admin Dashboard
///  - signed-in citizen -> Home
///  - signed out        -> Welcome
/// A user stays signed in until they log out.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Future<Widget> _start = _resolveStartPage();

  Future<Widget> _resolveStartPage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const WelcomePage();

    try {
      final snap = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final data = snap.data();

      if (data == null || data['status'] == 'Disabled') {
        await FirebaseAuth.instance.signOut();
        return const WelcomePage();
      }

      return data['role'] == 'admin'
          ? const AdminDashboardPage()
          : const HomePage();
    } catch (_) {
      // Could not verify the profile (for example offline).
      return const WelcomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _start,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return snapshot.data ?? const WelcomePage();
      },
    );
  }
}