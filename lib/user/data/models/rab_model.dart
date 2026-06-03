class RabItemModel {
  final String id;
  final String description;
  final String costCategory;
  final String unit;
  final double quantity;
  final double unitPrice;

  const RabItemModel({
    required this.id,
    required this.description,
    required this.costCategory,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
  });

  double get totalPrice => quantity * unitPrice;
}

class RabModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final String projectId;
  final String projectName;
  final String departmentId;
  final String departmentName;
  final String createdBy;
  final String createdByName;
  final double totalBudget;
  final double approvedBudget;
  final double realizedAmount;
  final String status;
  final int approvalLevel;
  final int maxApprovalLevel;
  final List<RabItemModel> items;
  final DateTime createdAt;
  final DateTime? submittedAt;
  final DateTime? approvedAt;
  final String? revisionNotes;

  const RabModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.projectId,
    required this.projectName,
    required this.departmentId,
    required this.departmentName,
    required this.createdBy,
    required this.createdByName,
    required this.totalBudget,
    required this.approvedBudget,
    required this.realizedAmount,
    required this.status,
    required this.approvalLevel,
    required this.maxApprovalLevel,
    this.items = const [],
    required this.createdAt,
    this.submittedAt,
    this.approvedAt,
    this.revisionNotes,
  });

  double get remainingBudget => approvedBudget - realizedAmount;
  bool get isEditable => status == 'draft' || status == 'revision';
}
