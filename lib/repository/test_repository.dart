import 'base_repository.dart';

class TestRepository extends BaseRepository {
  TestRepository(super.supabase);

  @override
  String get tableName => 'tests';

  Future<List<Map<String, dynamic>>> getActiveTests() async {
    final response =
        await supabase.from(tableName).select().eq('status', 'active');
    return response;
  }

  Future<List<Map<String, dynamic>>> getTestsByMaterial(String material) async {
    final response =
        await supabase.from(tableName).select().eq('material', material);
    return response;
  }

  Future<Map<String, dynamic>?> getByCode(String code) async {
    try {
      final response = await supabase.from(tableName).select().eq('code', code);
      return response.isNotEmpty ? response.first : null;
    } catch (e) {
      return null;
    }
  }
}
