import 'base_repository.dart';

class UserActivityRepository extends BaseRepository {
  UserActivityRepository(super.supabase);

  @override
  String get tableName => 'reports';

  Future<List<Map<String, dynamic>>> getUserRecentActivity(String userId,
      {int limit = 5}) async {
    final response = await supabase
        .from('reports')
        .select('*, tests(name, material)')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);
    return response;
  }

  Future<Map<String, dynamic>?> getUserLastActivity(String userId) async {
    final response = await supabase
        .from('reports')
        .select('*, tests(name, material)')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1);
    return response.isNotEmpty ? response.first : null;
  }

  Future<Map<String, dynamic>?> getUserLastReport(String userId) async {
    final response = await supabase
        .from('reports')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(1);
    return response.isNotEmpty ? response.first : null;
  }

  Future<Map<String, dynamic>> getTestCountsByMaterial(String userId) async {
    // This will return a map with material as key and count as value
    final response = await supabase
        .from('reports')
        .select('tests(material)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    // Count materials
    final materialCounts = <String, int>{};
    for (var report in response) {
      if (report['test'] != null && report['test']['material'] != null) {
        final material = report['test']['material'];
        materialCounts[material] = (materialCounts[material] ?? 0) + 1;
      }
    }

    return materialCounts.map((key, value) => MapEntry(key, value));
  }
}
