class NotificationModel {
  final String id;
  final String title;
  final String message;
  final String type;
  final String priority;
  final bool isRead;
  final String? referenceId;
  final String? referenceType;
  final DateTime createdAt;

  const NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.priority,
    required this.isRead,
    this.referenceId,
    this.referenceType,
    required this.createdAt,
  });

  NotificationModel copyWith({bool? isRead}) => NotificationModel(
    id: id, title: title, message: message, type: type, priority: priority,
    isRead: isRead ?? this.isRead, referenceId: referenceId, referenceType: referenceType, createdAt: createdAt,
  );
}
