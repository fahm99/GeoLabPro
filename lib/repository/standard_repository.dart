import 'base_repository.dart';

class StandardRepository extends BaseRepository {
  StandardRepository(super.supabase);

  @override
  String get tableName => 'standards';

  Future<List<Map<String, dynamic>>> getActiveStandards() async {
    final response =
        await supabase.from(tableName).select().eq('is_active', true);
    return response;
  }

  Future<List<Map<String, dynamic>>> getStandardsByMaterial(
      String material) async {
    final response =
        await supabase.from(tableName).select().eq('material', material);
    return response;
  }

  Future<List<Map<String, dynamic>>> getStandardsByType(
      String standardType) async {
    final response = await supabase
        .from(tableName)
        .select()
        .eq('standard_type', standardType);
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
