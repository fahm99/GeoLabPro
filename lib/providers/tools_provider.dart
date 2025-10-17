import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/tool_model.dart';

class ToolsProvider with ChangeNotifier {
  List<ToolModel> _tools = [];
  bool _loading = false;
  String _errorMessage = '';

  List<ToolModel> get tools => _tools;
  bool get loading => _loading;
  String get errorMessage => _errorMessage;

  // Initialize with default tools
  Future<void> initializeTools() async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // In a real implementation, these would be fetched from a database or API
      // For now, we'll use hardcoded values but in a structured way
      _tools = [
        ToolModel(
          id: 'bearing_capacity',
          name: 'حاسبة قدرة التحمل',
          description: 'حساب قدرة التحمل القصوى والمسموحة للأساسات',
          icon: Icons.scale,
          iconColor: Colors.purple,
          inputs: [
            ToolInput(
              id: 'n_value',
              label: 'قيمة N (SPT)',
              unit: '',
              type: 'number',
            ),
            ToolInput(
              id: 'foundation_width',
              label: 'عرض الأساس',
              unit: 'م',
              type: 'number',
            ),
            ToolInput(
              id: 'foundation_depth',
              label: 'عمق الأساس',
              unit: 'م',
              type: 'number',
            ),
            ToolInput(
              id: 'safety_factor',
              label: 'معامل الأمان',
              unit: '',
              type: 'number',
            ),
          ],
          outputs: [
            ToolOutput(
              id: 'max_bearing_capacity',
              label: 'قدرة التحمل القصوى',
              unit: 'طن/م²',
              description: 'الحد الأقصى لقوة التحمل التي يمكن أن يتحملها التربة',
            ),
            ToolOutput(
              id: 'allowable_bearing_capacity',
              label: 'قدرة التحمل المسموحة',
              unit: 'طن/م²',
              description: 'قوة التحمل المسموحة بعد تطبيق معامل الأمان',
            ),
            ToolOutput(
              id: 'recommendation',
              label: 'التوصية',
              unit: '',
              description: 'توصية حول ملاءمة الأساسات',
            ),
          ],
        ),
        ToolModel(
          id: 'settlement',
          name: 'حاسبة الهبوط التفاضلي',
          description: 'حساب الهبوط التفاضلي للأساسات',
          icon: Icons.height,
          iconColor: Colors.indigo,
          inputs: [
            ToolInput(
              id: 'load',
              label: 'الحمل',
              unit: 'طن',
              type: 'number',
            ),
            ToolInput(
              id: 'foundation_area',
              label: 'مساحة الأساس',
              unit: 'م²',
              type: 'number',
            ),
            ToolInput(
              id: 'soil_modulus',
              label: 'معامل مرونة التربة',
              unit: 'كجم/سم²',
              type: 'number',
            ),
            ToolInput(
              id: 'foundation_width',
              label: 'عرض الأساس',
              unit: 'م',
              type: 'number',
            ),
          ],
          outputs: [
            ToolOutput(
              id: 'settlement',
              label: 'الهبوط التفاضلي',
              unit: 'سم',
              description: 'الهبوط المتوقع للأساس',
            ),
            ToolOutput(
              id: 'settlement_rate',
              label: 'معدل الهبوط',
              unit: 'سم/سنة',
              description: 'معدل الهبوط على مر الزمن',
            ),
            ToolOutput(
              id: 'recommendation',
              label: 'التوصية',
              unit: '',
              description: 'توصية حول ملاءمة الهبوط',
            ),
          ],
        ),
      ];
    } catch (e) {
      _errorMessage = 'Failed to initialize tools: $e';
      if (kDebugMode) {
        print('Error initializing tools: $e');
      }
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  ToolModel? getToolById(String id) {
    try {
      return _tools.firstWhere((tool) => tool.id == id);
    } catch (e) {
      return null;
    }
  }

  // Perform tool calculation
  Map<String, dynamic> calculateToolResult(ToolModel tool, Map<String, dynamic> inputs) {
    // In a real implementation, this would perform actual calculations
    // For now, we'll return placeholder results
    final results = <String, dynamic>{};
    
    // Add placeholder results for each output
    for (var output in tool.outputs) {
      if (output.id == 'max_bearing_capacity') {
        results[output.id] = 25.4;
      } else if (output.id == 'allowable_bearing_capacity') {
        results[output.id] = 12.7;
      } else if (output.id == 'recommendation') {
        results[output.id] = 'مناسب للأساسات السطحية';
      } else if (output.id == 'settlement') {
        results[output.id] = 2.3;
      } else if (output.id == 'settlement_rate') {
        results[output.id] = 0.15;
      } else {
        results[output.id] = 'نتيجة محسوبة';
      }
    }
    
    return results;
  }
}