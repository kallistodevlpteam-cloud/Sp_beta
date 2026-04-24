import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/auth_provider.dart' as app_auth;

class AuthWrapperScreen extends StatefulWidget {
  const AuthWrapperScreen({super.key});

  @override
  State<AuthWrapperScreen> createState() => _AuthWrapperScreenState();
}

class _AuthWrapperScreenState extends State<AuthWrapperScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuthState();
  }

  Future<void> _checkAuthState() async {
    // Wait for the auth state stream to emit its first resolved state.
    // This reliably waits for IndexedDB session to be restored on the Web.
    final user = await FirebaseAuth.instance.authStateChanges().first;
    if (user == null) {
      context.go('/login');
    } else {
      final authProvider = context.read<app_auth.AuthProvider>();
      // Ensure profile data is loaded so we know the role
      if (authProvider.user == null || authProvider.user?.role == null) {
        await authProvider.fetchProfile();
      }
      
      if (!mounted) return;
      
      final role = authProvider.user?.role ?? 'INDIVIDUAL';
      if (role == 'FIRM' || role == 'sp_organisation') {
        context.go('/firm-home');
      } else if (role == 'LABOUR_CONTRACTOR' || role == 'sp_contractor') {
        context.go('/labour-contractor-home');
      } else {
        context.go('/individual-home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/images/kallisto_logo.png',
              height: 48,
              errorBuilder: (_, __, ___) => const Text(
                'Kallisto',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF421D5E),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(color: Color(0xFF421D5E)),
          ],
        ),
      ),
    );
  }
}
