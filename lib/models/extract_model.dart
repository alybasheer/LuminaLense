class ExtractModel {
  final String id;
  final String userId;
  final String title;
  final Map<String, dynamic> content;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExtractModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExtractModel.fromJson(Map<String, dynamic> json) {
    return ExtractModel(
      id: json['id'],
      userId: json['user_id'],
      title: json['title'],
      content: json['content'] is String ? {} : json['content'],
      status: json['status'] ?? 'active',
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'content': content,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
