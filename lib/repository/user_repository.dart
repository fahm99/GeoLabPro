import 'base_repository.dart';

class UserRepository extends BaseRepository {
  UserRepository(super.supabase);

  @override
  String get tableName => 'users';

  Future<Map<String, dynamic>?> getByEmail(String email) async {
    try {
      final response =
          await supabase.from(tableName).select().eq('email', email);
      return response.isNotEmpty ? response.first : null;
    } catch (e) {
      return null;
    }
  }

  Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    final response = await supabase.from(tableName).select().eq('role', role);
    return response;
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final session = supabase.auth.currentSession;
    if (session == null) return null;

    try {
      final response =
          await supabase.from(tableName).select().eq('id', session.user.id);
      return response.isNotEmpty ? response.first : null;
    } catch (e) {
      return null;
    }
  }
}
