// Report model for GeoLabPro application

class ReportModel {
  final String id;
  final String title;
  final String? testId;
  final String userId;
  final String? projectName;
  final String? location;
  final Map<String, dynamic>? data;
  final String status;
  final DateTime? generatedAt;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  ReportModel({
    required this.id,
    required this.title,
    this.testId,
    required this.userId,
    this.projectName,
    this.location,
    this.data,
    required this.status,
    this.generatedAt,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: json['id'],
      title: json['title'],
      testId: json['test_id'],
      userId: json['user_id'],
      projectName: json['project_name'],
      location: json['location'],
      data: json['data'],
      status: json['status'],
      generatedAt: json['generated_at'] != null
          ? DateTime.parse(json['generated_at'])
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'])
          : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'test_id': testId,
      'user_id': userId,
      'project_name': projectName,
      'location': location,
      'data': data,
      'status': status,
      'generated_at': generatedAt?.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
