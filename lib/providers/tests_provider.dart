import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/test_model.dart';

class TestsProvider with ChangeNotifier {
  List<TestModel> _tests = [];
  bool _loading = false;
  String _errorMessage = '';

  List<TestModel> get tests => _tests;
  bool get loading => _loading;
  String get errorMessage => _errorMessage;
  List<TestModel> get activeTests =>
      _tests.where((test) => test.status == 'active').toList();

  Future<void> fetchTests() async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await Supabase.instance.client
          .from('tests')
          .select()
          .order('created_at', ascending: false);

      _tests = response.map((data) => TestModel.fromJson(data)).toList();
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to fetch tests from database';
      if (kDebugMode) {
        print('Postgrest error fetching tests: $e');
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while fetching tests';
      if (kDebugMode) {
        print('Error fetching tests: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTestById(String id) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (id.isEmpty) {
        throw ArgumentError('Test ID cannot be empty');
      }

      final response = await Supabase.instance.client
          .from('tests')
          .select()
          .eq('id', id)
          .single();

      final test = TestModel.fromJson(response);
      // Replace or add the test to the list
      _tests.removeWhere((t) => t.id == id);
      _tests.add(test);
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to fetch test from database';
      if (kDebugMode) {
        print('Postgrest error fetching test: $e');
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while fetching the test';
      if (kDebugMode) {
        print('Error fetching test: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<TestModel?> createTest(Map<String, dynamic> data) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate required fields
      if (!data.containsKey('name') ||
          data['name'] == null ||
          data['name'].toString().trim().isEmpty) {
        throw ArgumentError('Test name is required');
      }

      if (!data.containsKey('code') ||
          data['code'] == null ||
          data['code'].toString().trim().isEmpty) {
        throw ArgumentError('Test code is required');
      }

      if (!data.containsKey('material') ||
          data['material'] == null ||
          data['material'].toString().trim().isEmpty) {
        throw ArgumentError('Material type is required');
      }

      // Sanitize input data
      final sanitizedData = <String, dynamic>{};
      data.forEach((key, value) {
        if (value != null) {
          sanitizedData[key] = value;
        }
      });

      final response = await Supabase.instance.client
          .from('tests')
          .insert(sanitizedData)
          .select()
          .single();

      final newTest = TestModel.fromJson(response);
      _tests.add(newTest);
      notifyListeners();
      return newTest;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to create test in database';
      if (kDebugMode) {
        print('Postgrest error creating test: $e');
      }
      return null;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while creating the test';
      if (kDebugMode) {
        print('Error creating test: $e');
      }
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateTest(String id, Map<String, dynamic> data) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (id.isEmpty) {
        throw ArgumentError('Test ID cannot be empty');
      }

      // Sanitize input data
      final sanitizedData = <String, dynamic>{};
      data.forEach((key, value) {
        if (value != null) {
          sanitizedData[key] = value;
        }
      });

      await Supabase.instance.client
          .from('tests')
          .update(sanitizedData)
          .eq('id', id);

      // Update the test in the list
      final index = _tests.indexWhere((test) => test.id == id);
      if (index != -1) {
        final updatedTest = _tests[index].copyWith(data);
        _tests[index] = updatedTest;
      }

      notifyListeners();
      return true;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to update test in database';
      if (kDebugMode) {
        print('Postgrest error updating test: $e');
      }
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while updating the test';
      if (kDebugMode) {
        print('Error updating test: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteTest(String id) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (id.isEmpty) {
        throw ArgumentError('Test ID cannot be empty');
      }

      await Supabase.instance.client.from('tests').delete().eq('id', id);

      _tests.removeWhere((test) => test.id == id);
      notifyListeners();
      return true;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to delete test from database';
      if (kDebugMode) {
        print('Postgrest error deleting test: $e');
      }
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while deleting the test';
      if (kDebugMode) {
        print('Error deleting test: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}

// Extension to help with updating test objects
extension TestModelCopyWith on TestModel {
  TestModel copyWith(Map<String, dynamic> data) {
    return TestModel(
      id: data['id'] ?? id,
      name: data['name'] ?? name,
      code: data['code'] ?? code,
      material: data['material'] ?? material,
      description: data['description'] ?? description,
      steps: data['steps'] != null
          ? (data['steps'] as List).map((s) => TestStep.fromJson(s)).toList()
          : steps,
      inputs: data['inputs'] != null
          ? (data['inputs'] as List).map((i) => TestInput.fromJson(i)).toList()
          : inputs,
      status: data['status'] ?? status,
      createdById: data['created_by'] ?? createdById,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
