// Backward-compat re-export — use AppDummyState from lib/data/app_dummy_state.dart
export '../data/app_dummy_state.dart';

// Legacy alias kept so any remaining import of AutoCashBookEntry still compiles.
class AutoCashBookEntry {
  final String name;
  final String description;
  final double amount;
  final bool isIncome;
  final String date;
  final String rabItemCode;

  AutoCashBookEntry({
    required this.name,
    required this.description,
    required this.amount,
    required this.isIncome,
    required this.date,
    required this.rabItemCode,
  });
}

class AppState {
  static final List<AutoCashBookEntry> cashBookEntries = [];
}
