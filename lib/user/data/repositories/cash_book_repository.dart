import '../models/cash_book_model.dart';
import '../mock/mock_data.dart';

class CashBookRepository {
  final List<CashBookModel> _store = List.from(MockData.cashBook);

  Future<List<CashBookModel>> getAll() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List.from(_store);
  }

  Future<Map<String, double>> getSummary() async {
    await Future.delayed(const Duration(milliseconds: 200));
    final income  = _store.where((e) => e.isIncome).fold<double>(0, (s, e) => s + e.amount);
    final expense = _store.where((e) => !e.isIncome).fold<double>(0, (s, e) => s + e.amount);
    return {'totalIncome': income, 'totalExpense': expense, 'balance': income - expense};
  }
}
