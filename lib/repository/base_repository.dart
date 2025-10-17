import 'package:supabase_flutter/supabase_flutter.dart';

abstract class BaseRepository {
  final SupabaseClient supabase;

  BaseRepository(this.supabase);

  String get tableName;

  Future<List<Map<String, dynamic>>> getAll() async {
    final response = await supabase.from(tableName).select();
    return response;
  }

  Future<Map<String, dynamic>?> getById(String id) async {
    try {
      final response = await supabase.from(tableName).select().eq('id', id);
      return response.isNotEmpty ? response.first : null;
    } catch (e) {
      return null;
    }
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> data) async {
    final response = await supabase.from(tableName).insert(data).select();
    return response.first;
  }

  Future<void> update(String id, Map<String, dynamic> data) async {
    await supabase.from(tableName).update(data).eq('id', id);
  }

  Future<void> delete(String id) async {
    await supabase.from(tableName).delete().eq('id', id);
  }
}
