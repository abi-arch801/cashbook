import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/audit_log_provider.dart';
import '../../providers/auth_provider.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';
import '../../core/constants/permission_constants.dart';

class AuditLogScreen extends ConsumerWidget {
  const AuditLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final moduleFilter = ref.watch(auditLogModuleFilterProvider);
    final logs = ref.watch(auditLogListProvider(moduleFilter));
    final canExport = user?.role.hasPermission(PermissionConstants.moduleAuditLog, PermissionConstants.canExport) ?? false;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            foregroundColor: Colors.white,
            title: const Text('Audit Log'),
            actions: [
              if (canExport)
                IconButton(icon: const Icon(Icons.download_outlined), onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Export log sedang diproses...')));
                }),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(48),
              child: Container(
                height: 48,
                color: AppTheme.primaryDark,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  children: ['all', 'auth', 'rab', 'approval', 'cash_book', 'reports'].map((m) {
                    final isSelected = moduleFilter == m;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => ref.read(auditLogModuleFilterProvider.notifier).state = m,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(_moduleLabel(m), style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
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
        body: logs.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (list) {
            if (list.isEmpty) return const EmptyState(icon: Icons.history, title: 'Tidak Ada Log', subtitle: 'Belum ada aktivitas yang tercatat');
            return RefreshIndicator(
              onRefresh: () async => ref.invalidate(auditLogListProvider(moduleFilter)),
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final log = list[i];
                  return Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.divider),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: _actionColor(log.action).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_actionIcon(log.action), color: _actionColor(log.action), size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(log.description, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: log.isSuccess ? AppTheme.successLight : AppTheme.errorLight,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(log.isSuccess ? 'OK' : 'GAGAL',
                                      style: TextStyle(fontSize: 9, color: log.isSuccess ? AppTheme.success : AppTheme.error, fontWeight: FontWeight.w800)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  _Tag(log.userName),
                                  const SizedBox(width: 6),
                                  _Tag(log.module),
                                  const SizedBox(width: 6),
                                  _Tag(log.action),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('${AppDateUtils.formatDateTime(log.timestamp)} · ${log.ipAddress}',
                                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                            ],
                          ),
                        ),
                      ],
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

  Color _actionColor(String a) {
    switch (a) {
      case 'login':   return AppTheme.success;
      case 'logout':  return AppTheme.textSecondary;
      case 'create':  return AppTheme.accentBlue;
      case 'edit':    return AppTheme.warning;
      case 'delete':  return AppTheme.error;
      case 'approve': return AppTheme.success;
      case 'reject':  return AppTheme.error;
      case 'export':  return AppTheme.primaryBlue;
      default:        return AppTheme.textSecondary;
    }
  }

  IconData _actionIcon(String a) {
    switch (a) {
      case 'login':   return Icons.login;
      case 'logout':  return Icons.logout;
      case 'create':  return Icons.add_circle_outline;
      case 'edit':    return Icons.edit_outlined;
      case 'delete':  return Icons.delete_outline;
      case 'approve': return Icons.check_circle_outline;
      case 'reject':  return Icons.cancel_outlined;
      case 'export':  return Icons.download_outlined;
      default:        return Icons.history;
    }
  }

  String _moduleLabel(String m) {
    const labels = {'all': 'Semua', 'auth': 'Auth', 'rab': 'RAB', 'approval': 'Approval', 'cash_book': 'Buku Kas', 'reports': 'Laporan'};
    return labels[m] ?? m;
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
    decoration: BoxDecoration(color: AppTheme.bgLight, borderRadius: BorderRadius.circular(4)),
    child: Text(label, style: const TextStyle(fontSize: 9, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
  );
}
