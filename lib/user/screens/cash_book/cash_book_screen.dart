import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/cash_book_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../core/constants/permission_constants.dart';

class CashBookScreen extends ConsumerWidget {
  const CashBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user    = ref.watch(authStateProvider).value;
    final entries = ref.watch(cashBookListProvider);
    final summary = ref.watch(cashBookSummaryProvider);
    final typeFilter = ref.watch(cashTypeFilterProvider);
    final canCreate = user?.role.hasPermission(PermissionConstants.moduleCashBook, PermissionConstants.canCreate) ?? false;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 140,
            backgroundColor: AppTheme.primaryDark,
            foregroundColor: Colors.white,
            title: const Text('Buku Kas'),
            flexibleSpace: FlexibleSpaceBar(
              background: summary.when(
                loading: () => const SizedBox.shrink(),
                error: (_,__) => const SizedBox.shrink(),
                data: (s) => Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [AppTheme.primaryDark, AppTheme.primaryMid],
                        begin: Alignment.topLeft, end: Alignment.bottomRight),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 60, 20, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _SumItem('Pemasukan', CurrencyUtils.formatIDR(s['totalIncome'] ?? 0, compact: true), AppTheme.success),
                      Container(width: 1, height: 40, color: Colors.white24),
                      _SumItem('Pengeluaran', CurrencyUtils.formatIDR(s['totalExpense'] ?? 0, compact: true), const Color(0xFFEF9A9A)),
                      Container(width: 1, height: 40, color: Colors.white24),
                      _SumItem('Saldo', CurrencyUtils.formatIDR(s['balance'] ?? 0, compact: true), Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                height: 48,
                color: AppTheme.primaryDark,
                child: Row(
                  children: ['all', 'income', 'expense'].map((t) {
                    final isSelected = typeFilter == t;
                    return Padding(
                      padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                      child: GestureDetector(
                        onTap: () => ref.read(cashTypeFilterProvider.notifier).state = t,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            t == 'all' ? 'Semua' : t == 'income' ? 'Pemasukan' : 'Pengeluaran',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                              color: isSelected ? AppTheme.primaryBlue : Colors.white),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          entries.when(
            loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator())),
            error: (e, _) => SliverFillRemaining(child: Center(child: Text('$e'))),
            data: (all) {
              final list = typeFilter == 'all' ? all : all.where((e) => e.type == typeFilter).toList();
              if (list.isEmpty) return SliverFillRemaining(
                child: EmptyState(
                  icon: Icons.book_outlined,
                  title: 'Belum Ada Transaksi',
                  subtitle: 'Tambahkan transaksi baru',
                  actionLabel: canCreate ? 'Tambah Transaksi' : null,
                  onAction: canCreate ? () => context.push('/cash-book/new') : null,
                ),
              );
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) {
                    if (i == 0) return const SizedBox(height: 8);
                    if (i == list.length + 1) return const SizedBox(height: 80);
                    final e = list[i - 1];
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: e.isIncome ? AppTheme.successLight : AppTheme.errorLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                e.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                                color: e.isIncome ? AppTheme.success : AppTheme.error,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.description, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text('${e.code} · ${e.category}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary), overflow: TextOverflow.ellipsis),
                                  Text(AppDateUtils.formatDate(e.transactionDate), style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '${e.isIncome ? '+' : '-'} ${CurrencyUtils.formatIDR(e.amount, compact: true)}',
                                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800,
                                    color: e.isIncome ? AppTheme.success : AppTheme.error),
                                ),
                                const SizedBox(height: 2),
                                Text(CurrencyUtils.formatIDR(e.runningBalance, compact: true),
                                  style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                  childCount: list.length + 2,
                ),
              );
            },
          ),
        ],
      ),
      floatingActionButton: canCreate ? FloatingActionButton(
        onPressed: () => context.push('/cash-book/new'),
        child: const Icon(Icons.add),
      ) : null,
    );
  }
}

class _SumItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SumItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 10)),
      const SizedBox(height: 2),
      Text(value, style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w800)),
    ],
  );
}
