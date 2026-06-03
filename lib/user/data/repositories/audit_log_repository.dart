import '../models/audit_log_model.dart';
import '../mock/mock_data.dart';

class AuditLogRepository {
  final List<AuditLogModel> _store = List.from(MockData.auditLogs);

  Future<List<AuditLogModel>> getAll({String? module}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    var list = List<AuditLogModel>.from(_store)..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    if (module != null && module != 'all') list = list.where((l) => l.module == module).toList();
    return list;
  }
}
