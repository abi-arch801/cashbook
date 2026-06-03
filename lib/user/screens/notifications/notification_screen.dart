import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/notification_provider.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';

class NotificationScreen extends ConsumerWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationListProvider);
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        title: Row(
          children: [
            const Text('Notifikasi'),
            if (unread > 0) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(color: AppTheme.error, borderRadius: BorderRadius.circular(12)),
                child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await ref.read(notificationRepositoryProvider).markAllAsRead();
              ref.invalidate(notificationListProvider);
              ref.invalidate(unreadCountProvider);
            },
            child: const Text('Baca Semua', style: TextStyle(color: Colors.white70, fontSize: 12)),
          ),
        ],
      ),
      body: notifications.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (list) {
          if (list.isEmpty) return const EmptyState(
            icon: Icons.notifications_none_outlined,
            title: 'Tidak Ada Notifikasi',
            subtitle: 'Semua notifikasi Anda akan muncul di sini',
          );
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(notificationListProvider);
              ref.invalidate(unreadCountProvider);
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: list.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final n = list[i];
                return GestureDetector(
                  onTap: () async {
                    await ref.read(notificationRepositoryProvider).markAsRead(n.id);
                    ref.invalidate(notificationListProvider);
                    ref.invalidate(unreadCountProvider);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: n.isRead ? AppTheme.bgCard : AppTheme.infoLight,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: n.isRead ? AppTheme.divider : AppTheme.lightBlue.withValues(alpha: 0.5)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(
                            color: _priorityColor(n.priority).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(_typeIcon(n.type), color: _priorityColor(n.priority), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(n.title,
                                      style: TextStyle(fontSize: 13, fontWeight: n.isRead ? FontWeight.w500 : FontWeight.w700),
                                      overflow: TextOverflow.ellipsis),
                                  ),
                                  if (!n.isRead)
                                    Container(width: 8, height: 8, margin: const EdgeInsets.only(left: 6),
                                      decoration: const BoxDecoration(color: AppTheme.primaryBlue, shape: BoxShape.circle)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(n.message, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary, height: 1.4)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  _PriorityTag(n.priority),
                                  const SizedBox(width: 8),
                                  Text(AppDateUtils.timeAgo(n.createdAt), style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ],
                          ),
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
    );
  }

  Color _priorityColor(String p) {
    switch (p) {
      case 'critical': return AppTheme.error;
      case 'high':     return AppTheme.warning;
      case 'medium':   return AppTheme.accentBlue;
      default:         return AppTheme.textSecondary;
    }
  }

  IconData _typeIcon(String t) {
    switch (t) {
      case 'approval_alert':   return Icons.approval_outlined;
      case 'approval_success': return Icons.check_circle_outline;
      case 'revision_alert':   return Icons.edit_note;
      case 'budget_limit':     return Icons.warning_amber_outlined;
      default:                 return Icons.info_outline;
    }
  }
}

class _PriorityTag extends StatelessWidget {
  final String priority;
  const _PriorityTag(this.priority);

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (priority) {
      case 'critical': color = AppTheme.error;       label = 'Kritis';  break;
      case 'high':     color = AppTheme.warning;      label = 'Tinggi';  break;
      case 'medium':   color = AppTheme.accentBlue;   label = 'Sedang';  break;
      default:         color = AppTheme.textSecondary; label = 'Rendah'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
      child: Text(label, style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w700)),
    );
  }
}
