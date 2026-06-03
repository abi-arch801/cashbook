import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../data/mock/mock_data.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../core/constants/permission_constants.dart';

class RealizationScreen extends ConsumerWidget {
  const RealizationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final canCreate = user?.role.hasPermission(PermissionConstants.moduleRealization, PermissionConstants.canCreate) ?? false;
    final list = MockData.realizations;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        title: const Text('Realisasi'),
      ),
      body: list.isEmpty
          ? EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Belum Ada Realisasi',
              subtitle: 'Input realisasi dari RAB yang sudah disetujui',
              actionLabel: canCreate ? 'Input Realisasi' : null,
              onAction: canCreate ? () => _showForm(context) : null,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final rel = list[i];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.bgCard,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(rel.code, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                Text(rel.rabTitle, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                              ],
                            ),
                          ),
                          StatusBadge(status: rel.status),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(rel.projectName, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      const Divider(height: 16),
                      Row(
                        children: [
                          _RelStat('Budget', CurrencyUtils.formatIDR(rel.totalBudget, compact: true), AppTheme.primaryBlue),
                          const SizedBox(width: 16),
                          _RelStat('Aktual', CurrencyUtils.formatIDR(rel.totalActual, compact: true), AppTheme.success),
                          const SizedBox(width: 16),
                          _RelStat('Sisa', CurrencyUtils.formatIDR(rel.remainingBudget, compact: true), AppTheme.warning),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: rel.progressPercentage / 100,
                                backgroundColor: AppTheme.infoLight,
                                color: rel.progressPercentage > 90 ? AppTheme.error
                                    : rel.progressPercentage > 70 ? AppTheme.warning : AppTheme.success,
                                minHeight: 8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('${rel.progressPercentage.toStringAsFixed(1)}%',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(AppDateUtils.formatDate(rel.realizationDate),
                        style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: canCreate ? FloatingActionButton(
        onPressed: () => _showForm(context),
        child: const Icon(Icons.add),
      ) : null,
    );
  }

  void _showForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _RealizationFormSheet(),
    );
  }
}

class _RelStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _RelStat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
      Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
    ],
  );
}

class _RealizationFormSheet extends StatefulWidget {
  const _RealizationFormSheet();

  @override
  State<_RealizationFormSheet> createState() => _RealizationFormSheetState();
}

class _RealizationFormSheetState extends State<_RealizationFormSheet> {
  final _amountCtrl = TextEditingController();
  String? _selectedRab;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            const Text('Input Realisasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedRab,
              decoration: const InputDecoration(labelText: 'Pilih RAB yang Disetujui'),
              hint: const Text('Pilih RAB'),
              items: const [
                DropdownMenuItem(value: 'rab_001', child: Text('RAB-2024-001: Pengadaan Server')),
                DropdownMenuItem(value: 'rab_005', child: Text('RAB-2024-005: Marketing Campaign')),
              ],
              onChanged: (v) => setState(() => _selectedRab = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah Realisasi (Rp)', prefixText: 'Rp '),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Realisasi berhasil disimpan'), backgroundColor: AppTheme.success),
                  );
                },
                child: const Text('Simpan'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() { _amountCtrl.dispose(); super.dispose(); }
}
