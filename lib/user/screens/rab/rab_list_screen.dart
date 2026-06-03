import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/rab_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../core/constants/permission_constants.dart';

class RabListScreen extends ConsumerWidget {
  const RabListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final statusFilter = ref.watch(rabStatusFilterProvider);
    final rabs = ref.watch(rabListProvider(statusFilter));
    final canCreate = user?.role.hasPermission(PermissionConstants.moduleRab, PermissionConstants.canCreate) ?? false;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            foregroundColor: Colors.white,
            title: const Text('Daftar RAB'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                height: 48,
                color: AppTheme.primaryDark,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: ['all', 'draft', 'pending', 'approved', 'rejected', 'revision'].map((s) {
                    final isSelected = statusFilter == s;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => ref.read(rabStatusFilterProvider.notifier).state = s,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _label(s),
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
        ],
        body: rabs.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) {
            if (list.isEmpty) return EmptyState(
              icon: Icons.description_outlined,
              title: 'Belum Ada RAB',
              subtitle: 'Buat RAB baru untuk memulai',
              actionLabel: canCreate ? 'Buat RAB' : null,
              onAction: canCreate ? () => context.push('/rab/create') : null,
            );
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(rabListProvider(statusFilter)),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (context, i) {
                  final rab = list[i];
                  return GestureDetector(
                    onTap: () => context.push('/rab/${rab.id}'),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.divider),
                        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 8, offset: const Offset(0, 2))],
                      ),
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
                              StatusBadge(status: rab.status, small: true),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(rab.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                          const SizedBox(height: 4),
                          Text(rab.projectName, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary), overflow: TextOverflow.ellipsis),
                          const Divider(height: 16),
                          Row(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Total Anggaran', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                  Text(CurrencyUtils.formatIDR(rab.totalBudget, compact: true),
                                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
                                ],
                              ),
                              const Spacer(),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Level', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                  Text('${rab.approvalLevel}/${rab.maxApprovalLevel}',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              const SizedBox(width: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text('Dibuat', style: TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                  Text(AppDateUtils.timeAgo(rab.createdAt), style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                ],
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
      floatingActionButton: canCreate ? FloatingActionButton(
        onPressed: () => context.push('/rab/create'),
        child: const Icon(Icons.add),
      ) : null,
    );
  }

  String _label(String s) {
    const m = {'all': 'Semua', 'draft': 'Draft', 'pending': 'Menunggu', 'approved': 'Disetujui', 'rejected': 'Ditolak', 'revision': 'Revisi'};
    return m[s] ?? s;
  }
}
