import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import '../../data/mock/mock_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/constants/permission_constants.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  static const _budgetVsActual = [
    ('Hardware & Equipment', 450000000.0, 390000000.0),
    ('Software License',     400000000.0, 0.0),
    ('Professional Services',350000000.0, 115000000.0),
    ('Office Supplies',      170000000.0, 115000000.0),
    ('Training & Development',100000000.0,0.0),
    ('Marketing',            125000000.0, 0.0),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final canExport = user?.role.hasPermission(PermissionConstants.moduleReports, PermissionConstants.canExport) ?? false;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        title: const Text('Laporan'),
        actions: [
          if (canExport)
            PopupMenuButton<String>(
              icon: const Icon(Icons.download_outlined),
              color: Colors.white,
              onSelected: (v) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Export $v sedang diproses...'), backgroundColor: AppTheme.primaryBlue)),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'PDF', child: Row(children: [Icon(Icons.picture_as_pdf, color: AppTheme.error, size: 18), SizedBox(width: 8), Text('Export PDF')])),
                const PopupMenuItem(value: 'Excel', child: Row(children: [Icon(Icons.table_chart, color: AppTheme.success, size: 18), SizedBox(width: 8), Text('Export Excel')])),
              ],
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                Expanded(child: _SummaryCard('Total Anggaran', CurrencyUtils.formatIDR(7900000000, compact: true), AppTheme.primaryBlue, Icons.account_balance_outlined)),
                const SizedBox(width: 10),
                Expanded(child: _SummaryCard('Total Realisasi', CurrencyUtils.formatIDR(3250000000, compact: true), AppTheme.success, Icons.check_circle_outline)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: _SummaryCard('Sisa Anggaran', CurrencyUtils.formatIDR(4650000000, compact: true), AppTheme.warning, Icons.savings_outlined)),
                const SizedBox(width: 10),
                Expanded(child: _SummaryCard('Tingkat Realisasi', '41.1%', AppTheme.accentBlue, Icons.trending_up)),
              ],
            ),
            const SizedBox(height: 20),

            // Budget vs Actual
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Budget vs Aktual', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const Divider(height: 16),
                  ..._budgetVsActual.map((item) {
                    final rate = item.$2 > 0 ? (item.$3 / item.$2).clamp(0.0, 1.0) : 0.0;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(item.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                              Text('${(rate * 100).toStringAsFixed(0)}%',
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800,
                                  color: rate > 0.9 ? AppTheme.error : rate > 0.6 ? AppTheme.warning : AppTheme.success)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: rate.toDouble(),
                              backgroundColor: AppTheme.infoLight,
                              color: rate > 0.9 ? AppTheme.error : rate > 0.6 ? AppTheme.warning : AppTheme.success,
                              minHeight: 8,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Aktual: ${CurrencyUtils.formatIDR(item.$3, compact: true)}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                              Text('Budget: ${CurrencyUtils.formatIDR(item.$2, compact: true)}', style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Approval summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ringkasan Approval', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const Divider(height: 16),
                  Row(
                    children: [
                      _ApprovalStat('${MockData.approvals.where((a) => a.status == 'approved').length}', 'Disetujui', AppTheme.success),
                      _ApprovalStat('${MockData.approvals.where((a) => a.status == 'pending').length}', 'Menunggu', AppTheme.warning),
                      _ApprovalStat('${MockData.approvals.where((a) => a.status == 'rejected').length}', 'Ditolak', AppTheme.error),
                      _ApprovalStat('${MockData.approvals.where((a) => a.status == 'revision').length}', 'Revisi', AppTheme.accentBlue),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Cash flow
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Arus Kas', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                  const Divider(height: 16),
                  _CashItem('Total Pemasukan', CurrencyUtils.formatIDR(1375000000, compact: true), AppTheme.success, Icons.arrow_downward_rounded),
                  const SizedBox(height: 10),
                  _CashItem('Total Pengeluaran', CurrencyUtils.formatIDR(410000000, compact: true), AppTheme.error, Icons.arrow_upward_rounded),
                  const Divider(height: 16),
                  _CashItem('Saldo Berjalan', CurrencyUtils.formatIDR(965000000, compact: true), AppTheme.primaryBlue, Icons.account_balance_wallet_outlined),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _SummaryCard(this.label, this.value, this.color, this.icon);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withValues(alpha: 0.2)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    ),
  );
}

class _ApprovalStat extends StatelessWidget {
  final String count;
  final String label;
  final Color color;
  const _ApprovalStat(this.count, this.label, this.color);

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text(count, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      ],
    ),
  );
}

class _CashItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _CashItem(this.label, this.value, this.color, this.icon);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 20),
      ),
      const SizedBox(width: 12),
      Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
      Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
    ],
  );
}
