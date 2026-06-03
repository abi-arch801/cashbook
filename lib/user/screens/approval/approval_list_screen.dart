import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/approval_provider.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';

class ApprovalListScreen extends ConsumerWidget {
  const ApprovalListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusFilter = ref.watch(approvalStatusFilterProvider);
    final approvals = ref.watch(approvalListProvider(statusFilter));

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            foregroundColor: Colors.white,
            title: const Text('Approval'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                height: 48,
                color: AppTheme.primaryDark,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: ['all', 'pending', 'approved', 'rejected', 'revision'].map((s) {
                    final isSelected = statusFilter == s;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => ref.read(approvalStatusFilterProvider.notifier).state = s,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(_label(s), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                              color: isSelected ? AppTheme.primaryBlue : Colors.white)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
        body: approvals.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) {
            if (list.isEmpty) return const EmptyState(
              icon: Icons.approval_outlined,
              title: 'Tidak Ada Approval',
              subtitle: 'Tidak ada permintaan approval saat ini',
            );
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(approvalListProvider(statusFilter)),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final a = list[i];
                  return GestureDetector(
                    onTap: () => context.push('/approval/${a.id}'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: a.status == 'pending' ? AppTheme.warning.withValues(alpha: 0.4) : AppTheme.divider),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(
                                  color: _statusColor(a.status).withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(_statusIcon(a.status), color: _statusColor(a.status), size: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(a.referenceCode, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                    Text(a.referenceTitle, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                                  ],
                                ),
                              ),
                              StatusBadge(status: a.status, small: true),
                            ],
                          ),
                          const Divider(height: 14),
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 14, color: AppTheme.textSecondary),
                              const SizedBox(width: 4),
                              Text(a.requestedByName, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              const Spacer(),
                              Text(CurrencyUtils.formatIDR(a.amount, compact: true),
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              _Tag('Level ${a.currentLevel}/${a.totalLevels}', Icons.layers_outlined),
                              const SizedBox(width: 8),
                              _Tag(AppDateUtils.timeAgo(a.createdAt), Icons.access_time_outlined),
                              const Spacer(),
                              if (a.status == 'pending')
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: AppTheme.warningLight, borderRadius: BorderRadius.circular(8)),
                                  child: const Text('Perlu Tindakan', style: TextStyle(fontSize: 10, color: AppTheme.warning, fontWeight: FontWeight.w700)),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Color _statusColor(String s) {
    switch (s) {
      case 'pending':  return AppTheme.warning;
      case 'approved': return AppTheme.success;
      case 'rejected': return AppTheme.error;
      case 'revision': return AppTheme.accentBlue;
      default:         return AppTheme.textSecondary;
    }
  }

  IconData _statusIcon(String s) {
    switch (s) {
      case 'pending':  return Icons.hourglass_top;
      case 'approved': return Icons.check_circle_outline;
      case 'rejected': return Icons.cancel_outlined;
      case 'revision': return Icons.edit_note;
      default:         return Icons.description_outlined;
    }
  }

  String _label(String s) {
    const m = {'all': 'Semua', 'pending': 'Menunggu', 'approved': 'Disetujui', 'rejected': 'Ditolak', 'revision': 'Revisi'};
    return m[s] ?? s;
  }
}

class _Tag extends StatelessWidget {
  final String label;
  final IconData icon;
  const _Tag(this.label, this.icon);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 11, color: AppTheme.textSecondary),
      const SizedBox(width: 3),
      Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
    ],
  );
}
