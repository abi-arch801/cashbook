import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/cash_book_model.dart';
import '../data/repositories/cash_book_repository.dart';

final cashBookRepositoryProvider = Provider<CashBookRepository>((ref) => CashBookRepository());

final cashBookListProvider = FutureProvider<List<CashBookModel>>((ref) async {
  return ref.read(cashBookRepositoryProvider).getAll();
});

final cashBookSummaryProvider = FutureProvider<Map<String, double>>((ref) async {
  return ref.read(cashBookRepositoryProvider).getSummary();
});

final cashTypeFilterProvider = StateProvider<String>((ref) => 'all');
