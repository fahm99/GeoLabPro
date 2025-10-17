import 'package:flutter/material.dart';
import 'package:GeoLabPro/admin/admin_main.dart';
import 'package:GeoLabPro/models/standard_model.dart';
import 'package:GeoLabPro/providers/gemini_provider.dart';
import 'package:GeoLabPro/screens/assistant_page.dart';
import 'package:GeoLabPro/screens/forgot_password_page.dart';
import 'package:GeoLabPro/screens/home_page.dart';
import 'package:GeoLabPro/screens/lab_page.dart';
import 'package:GeoLabPro/screens/login_page.dart';
import 'package:GeoLabPro/screens/notifications_page.dart';
import 'package:GeoLabPro/screens/settings_page.dart';
import 'package:GeoLabPro/screens/signup_page.dart';
import 'package:GeoLabPro/screens/standard_details_page.dart';
import 'package:GeoLabPro/screens/verification_page.dart';
import 'package:GeoLabPro/screens/start_page.dart';
import 'package:GeoLabPro/widgets/role_based_auth_wrapper.dart'; // Add role-based auth wrapper
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'providers/supabase_provider.dart';
import 'providers/user_provider.dart';
import 'providers/tests_provider.dart';
import 'providers/standards_provider.dart';
import 'providers/reports_provider.dart';
import 'providers/tools_provider.dart';
// Import admin screens

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL',
        defaultValue: ''),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY',
        defaultValue:
            ''),
  );

  // Initialize WebView for web platform (Chrome)

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SupabaseProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => TestsProvider()),
        ChangeNotifierProvider(create: (_) => StandardsProvider()),
        ChangeNotifierProvider(create: (_) => ReportsProvider()),
        ChangeNotifierProvider(create: (_) => ToolsProvider()),
        ChangeNotifierProvider(
            create: (_) => GeminiProvider()), // Updated provider name
      ],
      child: const UserApp(),
    ),
  );
}

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeoLabPro - المعمل الجيوتقني الذكي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Tajawal',
        primarySwatch: Colors.yellow,
        scaffoldBackgroundColor: const Color(0xFFF8F7F6),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      initialRoute: '/',
      // Remove the home property since we're defining routes
      routes: {
        '/': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child:
                  RoleBasedAuthWrapper(), // Root route uses role-based auth wrapper
            ),
        '/start': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: StartPage(),
            ),
        '/login': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: LoginPage(),
            ),
        '/signup': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: SignupPage(),
            ),
        '/forgot-password': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: ForgotPasswordPage(),
            ),
        '/verification': (context) => Directionality(
              textDirection: TextDirection.rtl,
              child: VerificationPage(
                email: ModalRoute.of(context)?.settings.arguments as String?,
              ),
            ),
        '/home': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: HomePage(),
            ),
        '/lab': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: LabPage(),
            ),
        '/assistant': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: AssistantPage(),
            ),
        '/notifications': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: NotificationsPage(),
            ),
        '/settings': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: SettingsPage(),
            ),
        '/standard-details': (context) => Directionality(
              textDirection: TextDirection.rtl,
              child: StandardDetailsPage(
                standard:
                    ModalRoute.of(context)?.settings.arguments as StandardModel,
              ),
            ),
        // Admin routes
        '/admin': (context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: Admin(),
            ),
      },
    );
  }
}
