import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../screens/login_page.dart';
import '../screens/verification_page.dart';

class AuthWrapper extends StatelessWidget {
  final Widget child;

  const AuthWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          // Show loading while checking auth state
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // Get current session
        final session = Supabase.instance.client.auth.currentSession;

        // If user is authenticated and email is verified, show the child widget (home page)
        if (session?.user != null &&
            (session!.user.emailConfirmedAt != null ||
                session.user.userMetadata?['email_verified'] == true)) {
          return child;
        }

        // If user is authenticated but email is not verified, show verification page
        if (session?.user != null &&
            session!.user.emailConfirmedAt == null &&
            session.user.userMetadata?['email_verified'] != true) {
          return Directionality(
            textDirection: TextDirection.rtl,
            child: VerificationPage(
              email: session.user.email,
            ),
          );
        }

        // If no valid session, show login page
        return const Directionality(
          textDirection: TextDirection.rtl,
          child: LoginPage(),
        );
      },
    );
  }
}
