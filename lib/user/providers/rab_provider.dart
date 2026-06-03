import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/rab_model.dart';
import '../data/repositories/rab_repository.dart';
import 'auth_provider.dart';

final rabRepositoryProvider = Provider<RabRepository>((ref) => RabRepository());

final rabStatusFilterProvider = StateProvider<String>((ref) => 'all');

final rabListProvider = FutureProvider.family<List<RabModel>, String>((ref, status) async {
  final user = ref.watch(authStateProvider).value;
  return ref.read(rabRepositoryProvider).getAll(status: status, user: user);
});

final rabDetailProvider = FutureProvider.family<RabModel?, String>((ref, id) async {
  return ref.read(rabRepositoryProvider).getById(id);
});

final rabSummaryProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return ref.read(rabRepositoryProvider).getSummary();
});
