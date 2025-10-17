import 'base_repository.dart';

class GeminiRepository extends BaseRepository {
  GeminiRepository(super.supabase);

  @override
  String get tableName => 'gemini_config';

  Future<Map<String, dynamic>?> getActiveConfig() async {
    try {
      final response =
          await supabase.from(tableName).select().eq('is_active', true);
      return response.isNotEmpty ? response.first : null;
    } catch (e) {
      return null;
    }
  }

  Future<void> setActiveConfig(String id) async {
    // Deactivate all configs
    await supabase.from(tableName).update({'is_active': false});

    // Activate the specified config
    await supabase.from(tableName).update({'is_active': true}).eq('id', id);
  }
}
