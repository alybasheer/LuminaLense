class HistoryModel {
  final String id;
  final String userId;
  final String action;
  final Map<String, dynamic> data;
  final DateTime createdAt;

  HistoryModel({
    required this.id,
    required this.userId,
    required this.action,
    required this.data,
    required this.createdAt,
  });

  factory HistoryModel.fromJson(Map<String, dynamic> json) {
    return HistoryModel(
      id: json['id'],
      userId: json['user_id'],
      action: json['action'],
      data: json['data'] is String ? {} : json['data'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'action': action,
      'data': data,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
