import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/report_model.dart';
import '../models/report_file_model.dart';

class ReportsProvider with ChangeNotifier {
  List<ReportModel> _reports = [];
  List<ReportFileModel> _reportFiles = [];
  bool _loading = false;
  String _errorMessage = '';

  List<ReportModel> get reports => _reports;
  List<ReportFileModel> get reportFiles => _reportFiles;
  bool get loading => _loading;
  String get errorMessage => _errorMessage;

  Future<void> fetchReports({String? userId}) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (userId != null && userId.isEmpty) {
        throw ArgumentError('User ID cannot be empty');
      }

      var query = Supabase.instance.client
          .from('reports')
          .select()
          .order('created_at', ascending: false);

      if (userId != null) {
        query = Supabase.instance.client
            .from('reports')
            .select()
            .eq('user_id', userId)
            .order('created_at', ascending: false);
      }

      final response = await query;
      _reports = response.map((data) => ReportModel.fromJson(data)).toList();
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to fetch reports from database';
      if (kDebugMode) {
        print('Postgrest error fetching reports: $e');
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while fetching reports';
      if (kDebugMode) {
        print('Error fetching reports: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> fetchReportById(String id) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (id.isEmpty) {
        throw ArgumentError('Report ID cannot be empty');
      }

      final response = await Supabase.instance.client
          .from('reports')
          .select()
          .eq('id', id)
          .single();

      final report = ReportModel.fromJson(response);
      // Replace or add the report to the list
      _reports.removeWhere((r) => r.id == id);
      _reports.add(report);
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to fetch report from database';
      if (kDebugMode) {
        print('Postgrest error fetching report: $e');
      }
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while fetching the report';
      if (kDebugMode) {
        print('Error fetching report: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<ReportModel?> createReport(Map<String, dynamic> data) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate required fields
      if (!data.containsKey('title') ||
          data['title'] == null ||
          data['title'].toString().trim().isEmpty) {
        throw ArgumentError('Title is required');
      }

      if (!data.containsKey('user_id') ||
          data['user_id'] == null ||
          data['user_id'].toString().trim().isEmpty) {
        throw ArgumentError('User ID is required');
      }

      // Sanitize input data
      final sanitizedData = <String, dynamic>{};
      data.forEach((key, value) {
        if (value != null) {
          sanitizedData[key] = value;
        }
      });

      final response = await Supabase.instance.client
          .from('reports')
          .insert(sanitizedData)
          .select()
          .single();

      final newReport = ReportModel.fromJson(response);
      _reports.add(newReport);
      notifyListeners();
      return newReport;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to create report in database';
      if (kDebugMode) {
        print('Postgrest error creating report: $e');
      }
      return null;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while creating the report';
      if (kDebugMode) {
        print('Error creating report: $e');
      }
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateReport(String id, Map<String, dynamic> data) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (id.isEmpty) {
        throw ArgumentError('Report ID cannot be empty');
      }

      // Sanitize input data
      final sanitizedData = <String, dynamic>{};
      data.forEach((key, value) {
        if (value != null) {
          sanitizedData[key] = value;
        }
      });

      await Supabase.instance.client
          .from('reports')
          .update(sanitizedData)
          .eq('id', id);

      // Update the report in the list
      final index = _reports.indexWhere((report) => report.id == id);
      if (index != -1) {
        // For simplicity, we'll refetch the report
        await fetchReportById(id);
      }

      notifyListeners();
      return true;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to update report in database';
      if (kDebugMode) {
        print('Postgrest error updating report: $e');
      }
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while updating the report';
      if (kDebugMode) {
        print('Error updating report: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteReport(String id) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (id.isEmpty) {
        throw ArgumentError('Report ID cannot be empty');
      }

      await Supabase.instance.client.from('reports').delete().eq('id', id);

      _reports.removeWhere((report) => report.id == id);
      notifyListeners();
      return true;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to delete report from database';
      if (kDebugMode) {
        print('Postgrest error deleting report: $e');
      }
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while deleting the report';
      if (kDebugMode) {
        print('Error deleting report: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  // Report files methods
  Future<void> fetchReportFiles(String reportId) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (reportId.isEmpty) {
        throw ArgumentError('Report ID cannot be empty');
      }

      final response = await Supabase.instance.client
          .from('report_files')
          .select()
          .eq('report_id', reportId);

      _reportFiles =
          response.map((data) => ReportFileModel.fromJson(data)).toList();
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to fetch report files from database';
      if (kDebugMode) {
        print('Postgrest error fetching report files: $e');
      }
    } catch (e) {
      _errorMessage =
          'An unexpected error occurred while fetching report files';
      if (kDebugMode) {
        print('Error fetching report files: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<ReportFileModel?> uploadReportFile(
      String reportId, String filePath, String fileName) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate inputs
      if (reportId.isEmpty) {
        throw ArgumentError('Report ID cannot be empty');
      }
      if (filePath.isEmpty) {
        throw ArgumentError('File path cannot be empty');
      }
      if (fileName.isEmpty) {
        throw ArgumentError('File name cannot be empty');
      }

      // Validate file exists
      final file = File(filePath);
      if (!await file.exists()) {
        throw Exception('File does not exist');
      }

      // Check file size (limit to 10MB)
      final fileSize = await file.length();
      if (fileSize > 10 * 1024 * 1024) {
        throw Exception('File size exceeds 10MB limit');
      }

      // Upload file to storage
      final uploadedPath = await Supabase.instance.client.storage
          .from('reports')
          .upload('reports/$reportId/$fileName', file);

      // Create report file record
      final data = {
        'report_id': reportId,
        'file_url': uploadedPath,
        'file_type': fileName.split('.').last,
        'file_name': fileName,
        'file_size': fileSize,
      };

      final response = await Supabase.instance.client
          .from('report_files')
          .insert(data)
          .select()
          .single();

      final newReportFile = ReportFileModel.fromJson(response);
      _reportFiles.add(newReportFile);
      notifyListeners();
      return newReportFile;
    } on StorageException catch (e) {
      _errorMessage = 'Failed to upload file to storage';
      if (kDebugMode) {
        print('Storage error uploading report file: $e');
      }
      return null;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to save file record to database';
      if (kDebugMode) {
        print('Postgrest error creating report file record: $e');
      }
      return null;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while uploading the file';
      if (kDebugMode) {
        print('Error uploading report file: $e');
      }
      return null;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteReportFile(String id) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // Validate input
      if (id.isEmpty) {
        throw ArgumentError('File ID cannot be empty');
      }

      await Supabase.instance.client.from('report_files').delete().eq('id', id);

      _reportFiles.removeWhere((file) => file.id == id);
      notifyListeners();
      return true;
    } on PostgrestException catch (e) {
      _errorMessage = 'Failed to delete file record from database';
      if (kDebugMode) {
        print('Postgrest error deleting report file: $e');
      }
      return false;
    } catch (e) {
      _errorMessage = 'An unexpected error occurred while deleting the file';
      if (kDebugMode) {
        print('Error deleting report file: $e');
      }
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
