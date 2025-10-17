// Gemini configuration model for GeoLabPro application

class GeminiConfigModel {
  final String id;
  final String apiKey;
  final String modelName;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  GeminiConfigModel({
    required this.id,
    required this.apiKey,
    required this.modelName,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory GeminiConfigModel.fromJson(Map<String, dynamic> json) {
    return GeminiConfigModel(
      id: json['id'],
      apiKey: json['api_key'],
      modelName: json['model_name'],
      isActive: json['is_active'],
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'api_key': apiKey,
      'model_name': modelName,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
