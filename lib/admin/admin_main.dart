import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

import 'components/dashboard_screen.dart';

class Admin extends StatelessWidget {
  const Admin({super.key});

  @override
  Widget build(BuildContext context) {
    // Return just the admin dashboard screen instead of a full MaterialApp
    // The main app will handle the MaterialApp and theming
    return const DashboardScreen();
  }
}

// Remove the AuthWrapper since authentication is handled in the main app
// Directly return the DashboardScreen
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // Since authentication is handled in the main app, we can directly return the dashboard
    return const DashboardScreen();
  }
}
