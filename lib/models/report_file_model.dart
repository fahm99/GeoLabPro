// Report file model for GeoLabPro application

class ReportFileModel {
  final String id;
  final String reportId;
  final String fileUrl;
  final String fileType;
  final String fileName;
  final int? fileSize;
  final DateTime createdAt;

  ReportFileModel({
    required this.id,
    required this.reportId,
    required this.fileUrl,
    required this.fileType,
    required this.fileName,
    this.fileSize,
    required this.createdAt,
  });

  factory ReportFileModel.fromJson(Map<String, dynamic> json) {
    return ReportFileModel(
      id: json['id'],
      reportId: json['report_id'],
      fileUrl: json['file_url'],
      fileType: json['file_type'],
      fileName: json['file_name'],
      fileSize: json['file_size'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'report_id': reportId,
      'file_url': fileUrl,
      'file_type': fileType,
      'file_name': fileName,
      'file_size': fileSize,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
