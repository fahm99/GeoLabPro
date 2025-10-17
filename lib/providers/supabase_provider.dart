import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseProvider with ChangeNotifier {
  static final SupabaseProvider _instance = SupabaseProvider._internal();
  factory SupabaseProvider() => _instance;
  SupabaseProvider._internal();

  SupabaseClient? _supabase;
  SupabaseClient get supabase => _supabase!;
  bool get hasSupabase => _supabase != null;

  bool _initialized = false;
  bool get initialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Supabase.initialize(
        url: const String.fromEnvironment('SUPABASE_URL',
            defaultValue: 'https://yekgebxviqvbgmhtnivz.supabase.co'),
        anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY',
            defaultValue:
                'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inlla2dlYnh2aXF2YmdtaHRuaXZ6Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjAxMzIwODIsImV4cCI6MjA3NTcwODA4Mn0.Of_gH6319uBQNogfv2pa0nMBfg4CUSfY8BFwpHseWh4'),
      );

      _supabase = Supabase.instance.client;
      _initialized = true;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Supabase initialization error: $e');
      }
      rethrow;
    }
  }

  // Auth methods
  Future<AuthResponse> signIn(String email, String password) async {
    if (!hasSupabase) await initialize();
    return await _supabase!.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<AuthResponse> signUp(
      String email, String password, String fullName) async {
    if (!hasSupabase) await initialize();
    return await _supabase!.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
      },
    );
  }

  Future<void> signOut() async {
    if (!hasSupabase) return;
    await _supabase!.auth.signOut();
  }

  Session? get session => _supabase?.auth.currentSession;

  Stream<AuthState> get authStateChanges => _supabase != null
      ? _supabase!.auth.onAuthStateChange
      : const Stream.empty();
}
