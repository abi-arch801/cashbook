import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/rab_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/repositories/rab_repository.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../core/constants/permission_constants.dart';

class RabDetailScreen extends ConsumerWidget {
  final String id;
  const RabDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user   = ref.watch(authStateProvider).value;
    final rabAsync = ref.watch(rabDetailProvider(id));
    final canSubmit = user?.role.hasPermission(PermissionConstants.moduleRab, PermissionConstants.canSubmit) ?? false;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: rabAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (rab) {
          if (rab == null) return const Center(child: Text('Data tidak ditemukan'));
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: AppTheme.primaryDark,
                foregroundColor: Colors.white,
                title: const Text('Detail RAB'),
                leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => context.pop()),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(color: AppTheme.infoLight, borderRadius: BorderRadius.circular(6)),
                                  child: Text(rab.code, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
                                ),
                                const Spacer(),
                                StatusBadge(status: rab.status),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(rab.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text(rab.description, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.5)),
                            const Divider(height: 20),
                            InfoTile(label: 'Proyek', value: rab.projectName),
                            InfoTile(label: 'Departemen', value: rab.departmentName),
                            InfoTile(label: 'Dibuat oleh', value: rab.createdByName),
                            InfoTile(label: 'Tanggal dibuat', value: AppDateUtils.formatDate(rab.createdAt)),
                            if (rab.submittedAt != null)
                              InfoTile(label: 'Tanggal submit', value: AppDateUtils.formatDate(rab.submittedAt!)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Budget stats
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Ringkasan Anggaran', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: _BudgetBox('Total', CurrencyUtils.formatIDR(rab.totalBudget, compact: true), AppTheme.primaryBlue)),
                                Expanded(child: _BudgetBox('Disetujui', CurrencyUtils.formatIDR(rab.approvedBudget, compact: true), AppTheme.success)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(child: _BudgetBox('Terealisasi', CurrencyUtils.formatIDR(rab.realizedAmount, compact: true), AppTheme.warning)),
                                Expanded(child: _BudgetBox('Sisa', CurrencyUtils.formatIDR(rab.remainingBudget, compact: true), AppTheme.error)),
                              ],
                            ),
                            if (rab.approvalLevel > 0) ...[
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Progress Persetujuan', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                  Text('Level ${rab.approvalLevel}/${rab.maxApprovalLevel}',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: LinearProgressIndicator(
                                  value: rab.approvalLevel / rab.maxApprovalLevel,
                                  backgroundColor: AppTheme.infoLight,
                                  color: rab.status == 'approved' ? AppTheme.success : AppTheme.primaryBlue,
                                  minHeight: 8,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      if (rab.revisionNotes != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: AppTheme.warningLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3))),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.info_outline, color: AppTheme.warning, size: 18),
                              const SizedBox(width: 8),
                              Expanded(child: Text('Catatan Revisi: ${rab.revisionNotes}', style: const TextStyle(fontSize: 12, color: AppTheme.warning, height: 1.4))),
                            ],
                          ),
                        ),
                      ],

                      // Item list
                      if (rab.items.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Rincian Item', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(color: AppTheme.infoLight, borderRadius: BorderRadius.circular(8)),
                                    child: Text('${rab.items.length} item', style: const TextStyle(fontSize: 10, color: AppTheme.primaryBlue, fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                              const Divider(height: 16),
                              ...rab.items.asMap().entries.map((e) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 24, height: 24,
                                      decoration: BoxDecoration(color: AppTheme.infoLight, borderRadius: BorderRadius.circular(6)),
                                      child: Center(child: Text('${e.key + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue))),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(e.value.description, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                          Text('${e.value.quantity} ${e.value.unit} × ${CurrencyUtils.formatIDR(e.value.unitPrice, compact: true)}',
                                            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                        ],
                                      ),
                                    ),
                                    Text(CurrencyUtils.formatIDR(e.value.totalPrice, compact: true),
                                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.primaryBlue)),
                                  ],
                                ),
                              )),
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Total', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                  Text(CurrencyUtils.formatIDR(rab.totalBudget), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Actions
                      if (rab.isEditable && canSubmit) ...[
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              await ref.read(rabRepositoryProvider).submit(id);
                              ref.invalidate(rabDetailProvider(id));
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('RAB berhasil disubmit')));
                                context.pop();
                              }
                            },
                            icon: const Icon(Icons.send_outlined, size: 18),
                            label: const Text('Submit untuk Persetujuan'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _BudgetBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _BudgetBox(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.all(4),
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.07), borderRadius: BorderRadius.circular(12)),
    child: Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
      ],
    ),
  );
}
