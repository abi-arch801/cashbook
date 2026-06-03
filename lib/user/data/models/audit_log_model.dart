class AuditLogModel {
  final String id;
  final String userId;
  final String userName;
  final String module;
  final String action;
  final String description;
  final String ipAddress;
  final bool isSuccess;
  final DateTime timestamp;

  const AuditLogModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.module,
    required this.action,
    required this.description,
    required this.ipAddress,
    required this.isSuccess,
    required this.timestamp,
  });
}
