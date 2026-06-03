class CashBookModel {
  final String id;
  final String code;
  final String description;
  final String type;
  final String category;
  final double amount;
  final double runningBalance;
  final String? projectId;
  final String createdByName;
  final DateTime transactionDate;
  final DateTime createdAt;
  final List<String> attachments;

  const CashBookModel({
    required this.id,
    required this.code,
    required this.description,
    required this.type,
    required this.category,
    required this.amount,
    required this.runningBalance,
    this.projectId,
    required this.createdByName,
    required this.transactionDate,
    required this.createdAt,
    this.attachments = const [],
  });

  bool get isIncome => type == 'income';
}
