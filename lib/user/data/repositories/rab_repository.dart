import '../models/rab_model.dart';
import '../models/user_model.dart';
import '../mock/mock_data.dart';

class RabRepository {
  final List<RabModel> _store = List.from(MockData.rabs);

  Future<List<RabModel>> getAll({String? status, UserModel? user}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    var list = List<RabModel>.from(_store);
    if (status != null && status != 'all') list = list.where((r) => r.status == status).toList();
    return list;
  }

  Future<RabModel?> getById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    try { return _store.firstWhere((r) => r.id == id); } catch (_) { return null; }
  }

  Future<RabModel> create(RabModel rab) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _store.add(rab);
    return rab;
  }

  Future<void> submit(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final idx = _store.indexWhere((r) => r.id == id);
    if (idx >= 0) {
      final r = _store[idx];
      _store[idx] = RabModel(
        id: r.id, code: r.code, title: r.title, description: r.description,
        projectId: r.projectId, projectName: r.projectName, departmentId: r.departmentId,
        departmentName: r.departmentName, createdBy: r.createdBy, createdByName: r.createdByName,
        totalBudget: r.totalBudget, approvedBudget: r.approvedBudget, realizedAmount: r.realizedAmount,
        status: 'pending', approvalLevel: 1, maxApprovalLevel: r.maxApprovalLevel,
        items: r.items, createdAt: r.createdAt, submittedAt: DateTime.now(),
      );
    }
  }

  Future<void> delete(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _store.removeWhere((r) => r.id == id);
  }

  Future<Map<String, dynamic>> getSummary() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return {
      'totalBudget': _store.fold<double>(0, (s, r) => s + r.totalBudget),
      'totalRealized': _store.fold<double>(0, (s, r) => s + r.realizedAmount),
      'pendingCount': _store.where((r) => r.status == 'pending').length,
      'approvedCount': _store.where((r) => r.status == 'approved').length,
    };
  }
}
