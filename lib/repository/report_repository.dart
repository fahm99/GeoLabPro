import 'base_repository.dart';

class ReportRepository extends BaseRepository {
  ReportRepository(super.supabase);

  @override
  String get tableName => 'reports';

  Future<List<Map<String, dynamic>>> getReportsByUser(String userId) async {
    final response =
        await supabase.from(tableName).select().eq('user_id', userId);
    return response;
  }

  Future<List<Map<String, dynamic>>> getReportsByTest(String testId) async {
    final response =
        await supabase.from(tableName).select().eq('test_id', testId);
    return response;
  }

  Future<List<Map<String, dynamic>>> getReportsByStatus(String status) async {
    final response =
        await supabase.from(tableName).select().eq('status', status);
    return response;
  }

  Future<List<Map<String, dynamic>>> getRecentReports(int limit) async {
    final response = await supabase
        .from(tableName)
        .select()
        .order('created_at', ascending: false)
        .limit(limit);
    return response;
  }
}
