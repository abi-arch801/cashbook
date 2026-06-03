class RealizationModel {
  final String id;
  final String code;
  final String rabId;
  final String rabTitle;
  final String projectId;
  final String projectName;
  final double totalBudget;
  final double totalActual;
  final String status;
  final String createdByName;
  final DateTime realizationDate;
  final DateTime createdAt;

  const RealizationModel({
    required this.id,
    required this.code,
    required this.rabId,
    required this.rabTitle,
    required this.projectId,
    required this.projectName,
    required this.totalBudget,
    required this.totalActual,
    required this.status,
    required this.createdByName,
    required this.realizationDate,
    required this.createdAt,
  });

  double get remainingBudget => totalBudget - totalActual;
  double get progressPercentage => totalBudget > 0 ? (totalActual / totalBudget * 100).clamp(0.0, 100.0).toDouble() : 0;
}
