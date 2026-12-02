import '../core/utils/json_parsers.dart';

class ActivityLogModel {
  const ActivityLogModel({
    required this.id,
    this.userId,
    required this.userName,
    required this.userRole,
    required this.action,
    required this.entityType,
    required this.entityId,
    required this.description,
    required this.createdAt,
  });

  final int id;
  final int? userId;
  final String userName;
  final String userRole;
  final String action;
  final String entityType;
  final int entityId;
  final String description;
  final String createdAt;

  DateTime? get createdAtDate {
    if (createdAt.trim().isEmpty) return null;
    return DateTime.tryParse(createdAt)?.toLocal();
  }

  String get roleLabel {
    switch (userRole.toLowerCase()) {
      case 'admin':
        return 'Admin';
      case 'petugas':
        return 'Petugas';
      default:
        return 'Sistem';
    }
  }

  factory ActivityLogModel.fromJson(Map<String, dynamic> json) {
    return ActivityLogModel(
      id: JsonParsers.parseInt(json['id']),
      userId: JsonParsers.parseNullableInt(json['user_id']),
      userName: json['user_name']?.toString() ?? 'Sistem',
      userRole: json['user_role']?.toString() ?? 'system',
      action: json['action']?.toString() ?? 'updated',
      entityType: json['entity_type']?.toString() ?? '',
      entityId: JsonParsers.parseInt(json['entity_id']),
      description: json['description']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
    );
  }
}
