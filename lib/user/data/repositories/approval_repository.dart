import '../models/approval_model.dart';
import '../mock/mock_data.dart';

class ApprovalRepository {
  final List<ApprovalModel> _store = List.from(MockData.approvals);

  Future<List<ApprovalModel>> getAll({String? status, String? approverId}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    var list = List<ApprovalModel>.from(_store);
    if (status != null && status != 'all') list = list.where((a) => a.status == status).toList();
    return list;
  }

  Future<ApprovalModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try { return _store.firstWhere((a) => a.id == id); } catch (_) { return null; }
  }

  Future<int> getPendingCount(String approverId) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return _store.where((a) => a.status == 'pending').length;
  }

  Future<void> approve(String id, String userId, String comment) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _store.indexWhere((a) => a.id == id);
    if (idx >= 0) {
      final a = _store[idx];
      final updatedSteps = a.steps.map((s) => s.level == a.currentLevel
          ? ApprovalStepModel(level: s.level, approverId: s.approverId, approverName: s.approverName, approverRole: s.approverRole, status: 'approved', comment: comment, actionAt: DateTime.now())
          : s).toList();
      final isComplete = a.currentLevel >= a.totalLevels;
      _store[idx] = ApprovalModel(
        id: a.id, referenceId: a.referenceId, referenceCode: a.referenceCode, referenceTitle: a.referenceTitle,
        referenceType: a.referenceType, requestedById: a.requestedById, requestedByName: a.requestedByName,
        department: a.department, amount: a.amount, steps: updatedSteps,
        status: isComplete ? 'approved' : 'pending',
        currentLevel: isComplete ? a.currentLevel : a.currentLevel + 1,
        totalLevels: a.totalLevels,
        finalComment: isComplete ? comment : null,
        createdAt: a.createdAt, completedAt: isComplete ? DateTime.now() : null,
      );
    }
  }

  Future<void> reject(String id, String userId, String comment) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _store.indexWhere((a) => a.id == id);
    if (idx >= 0) {
      final a = _store[idx];
      final updatedSteps = a.steps.map((s) => s.level == a.currentLevel
          ? ApprovalStepModel(level: s.level, approverId: s.approverId, approverName: s.approverName, approverRole: s.approverRole, status: 'rejected', comment: comment, actionAt: DateTime.now())
          : s).toList();
      _store[idx] = ApprovalModel(id: a.id, referenceId: a.referenceId, referenceCode: a.referenceCode, referenceTitle: a.referenceTitle, referenceType: a.referenceType, requestedById: a.requestedById, requestedByName: a.requestedByName, department: a.department, amount: a.amount, steps: updatedSteps, status: 'rejected', currentLevel: a.currentLevel, totalLevels: a.totalLevels, finalComment: comment, createdAt: a.createdAt, completedAt: DateTime.now());
    }
  }

  Future<void> requestRevision(String id, String userId, String comment) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final idx = _store.indexWhere((a) => a.id == id);
    if (idx >= 0) {
      final a = _store[idx];
      final updatedSteps = a.steps.map((s) => s.level == a.currentLevel
          ? ApprovalStepModel(level: s.level, approverId: s.approverId, approverName: s.approverName, approverRole: s.approverRole, status: 'revision', comment: comment, actionAt: DateTime.now())
          : s).toList();
      _store[idx] = ApprovalModel(id: a.id, referenceId: a.referenceId, referenceCode: a.referenceCode, referenceTitle: a.referenceTitle, referenceType: a.referenceType, requestedById: a.requestedById, requestedByName: a.requestedByName, department: a.department, amount: a.amount, steps: updatedSteps, status: 'revision', currentLevel: a.currentLevel, totalLevels: a.totalLevels, finalComment: comment, createdAt: a.createdAt);
    }
  }
}
