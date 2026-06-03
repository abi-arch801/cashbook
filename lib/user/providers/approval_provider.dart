import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/approval_model.dart';
import '../data/repositories/approval_repository.dart';
import 'auth_provider.dart';

final approvalRepositoryProvider = Provider<ApprovalRepository>((ref) => ApprovalRepository());

final approvalStatusFilterProvider = StateProvider<String>((ref) => 'all');

final approvalListProvider = FutureProvider.family<List<ApprovalModel>, String>((ref, status) async {
  final user = ref.watch(authStateProvider).value;
  return ref.read(approvalRepositoryProvider).getAll(status: status, approverId: user?.id);
});

final approvalDetailProvider = FutureProvider.family<ApprovalModel?, String>((ref, id) async {
  return ref.read(approvalRepositoryProvider).getById(id);
});

final pendingApprovalCountProvider = FutureProvider<int>((ref) async {
  final user = ref.watch(authStateProvider).value;
  if (user == null) return 0;
  return ref.read(approvalRepositoryProvider).getPendingCount(user.id);
});
