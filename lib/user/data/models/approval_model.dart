class ApprovalStepModel {
  final int level;
  final String approverId;
  final String approverName;
  final String approverRole;
  final String status;
  final String? comment;
  final DateTime? actionAt;

  const ApprovalStepModel({
    required this.level,
    required this.approverId,
    required this.approverName,
    required this.approverRole,
    required this.status,
    this.comment,
    this.actionAt,
  });
}

class ApprovalModel {
  final String id;
  final String referenceId;
  final String referenceCode;
  final String referenceTitle;
  final String referenceType;
  final String requestedById;
  final String requestedByName;
  final String department;
  final double amount;
  final String status;
  final int currentLevel;
  final int totalLevels;
  final List<ApprovalStepModel> steps;
  final String? finalComment;
  final DateTime createdAt;
  final DateTime? completedAt;

  const ApprovalModel({
    required this.id,
    required this.referenceId,
    required this.referenceCode,
    required this.referenceTitle,
    required this.referenceType,
    required this.requestedById,
    required this.requestedByName,
    required this.department,
    required this.amount,
    required this.status,
    required this.currentLevel,
    required this.totalLevels,
    required this.steps,
    this.finalComment,
    required this.createdAt,
    this.completedAt,
  });

  bool get isPending => status == 'pending';
  ApprovalStepModel? get currentStep {
    try { return steps.firstWhere((s) => s.level == currentLevel); } catch (_) { return null; }
  }
}
