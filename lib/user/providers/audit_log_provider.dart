import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/audit_log_model.dart';
import '../data/repositories/audit_log_repository.dart';

final auditLogRepositoryProvider = Provider<AuditLogRepository>((ref) => AuditLogRepository());

final auditLogModuleFilterProvider = StateProvider<String>((ref) => 'all');

final auditLogListProvider = FutureProvider.family<List<AuditLogModel>, String>((ref, module) async {
  return ref.read(auditLogRepositoryProvider).getAll(module: module);
});
