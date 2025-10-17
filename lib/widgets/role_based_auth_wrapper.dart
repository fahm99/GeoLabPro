import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/user_provider.dart';
import '../screens/login_page.dart';
import '../screens/verification_page.dart';
import '../screens/home_page.dart'; // Import user home page
import 'package:GeoLabPro/admin/admin_main.dart'
    as admin_app; // Import admin app with prefix to avoid conflicts

class RoleBasedAuthWrapper extends StatefulWidget {
  const RoleBasedAuthWrapper({super.key});

  @override
  State<RoleBasedAuthWrapper> createState() => _RoleBasedAuthWrapperState();
}

class _RoleBasedAuthWrapperState extends State<RoleBasedAuthWrapper> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Get current session
        final session = Supabase.instance.client.auth.currentSession;

        // If user is authenticated and email is verified, check their role
        if (session?.user != null &&
            (session!.user.emailConfirmedAt != null ||
                session.user.userMetadata?['email_verified'] == true)) {
          // Fetch user data to determine role
          return RoleChecker(session: session);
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

class RoleChecker extends StatefulWidget {
  final Session session;

  const RoleChecker({super.key, required this.session});

  @override
  State<RoleChecker> createState() => _RoleCheckerState();
}

class _RoleCheckerState extends State<RoleChecker> {
  bool _loading = true;
  String? _userRole;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchUserRole();
    });
  }

  Future<void> _fetchUserRole() async {
    try {
      // Use the context from the widget tree after it's built
      final userProvider = Provider.of<UserProvider>(context, listen: false);

      // Fetch user data
      await userProvider.fetchUser(widget.session.user.id);

      if (mounted) {
        setState(() {
          _userRole = userProvider.user?.role;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
          // Default to user role if there's an error
          _userRole = 'user';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      // Show error and default to user interface
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              const Text('حدث خطأ أثناء تحميل بيانات المستخدم'),
              const SizedBox(height: 8),
              Text(_error!,
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _loading = true;
                    _error = null;
                  });
                  _fetchUserRole();
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    // Route based on user role
    if (_userRole == 'admin') {
      // Show admin interface
      return const admin_app.Admin();
    } else {
      // Show user interface (default)
      return const UserAppWrapper();
    }
  }
}

class UserAppWrapper extends StatelessWidget {
  const UserAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Show the user home page
    return const Directionality(
      textDirection: TextDirection.rtl,
      child: HomePage(),
    );
  }
}
