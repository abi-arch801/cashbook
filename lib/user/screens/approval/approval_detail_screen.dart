import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/approval_provider.dart';
import '../../providers/auth_provider.dart';
import '../../data/repositories/approval_repository.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/info_tile.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';
import '../../core/constants/permission_constants.dart';

class ApprovalDetailScreen extends ConsumerWidget {
  final String id;
  const ApprovalDetailScreen({super.key, required this.id});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final approvalAsync = ref.watch(approvalDetailProvider(id));
    final canApprove = user?.role.hasPermission(PermissionConstants.moduleApproval, PermissionConstants.canApprove) ?? false;
    final canReject  = user?.role.hasPermission(PermissionConstants.moduleApproval, PermissionConstants.canReject) ?? false;
    final canRevise  = user?.role.hasPermission(PermissionConstants.moduleApproval, PermissionConstants.canRevise) ?? false;

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: approvalAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (approval) {
          if (approval == null) return const Center(child: Text('Data tidak ditemukan'));
          final isMyTurn = approval.isPending && approval.currentStep?.approverId == user?.id;

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                backgroundColor: AppTheme.primaryDark,
                foregroundColor: Colors.white,
                title: const Text('Detail Approval'),
                leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded), onPressed: () => context.pop()),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Info card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(approval.referenceCode, style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                      Text(approval.referenceTitle, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800), overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                ),
                                StatusBadge(status: approval.status),
                              ],
                            ),
                            const Divider(height: 16),
                            InfoTile(label: 'Pengaju', value: approval.requestedByName),
                            InfoTile(label: 'Departemen', value: approval.department),
                            InfoTile(label: 'Nilai', value: CurrencyUtils.formatIDR(approval.amount), valueColor: AppTheme.primaryBlue),
                            InfoTile(label: 'Tanggal', value: AppDateUtils.formatDate(approval.createdAt)),
                            if (approval.completedAt != null)
                              InfoTile(label: 'Selesai', value: AppDateUtils.formatDate(approval.completedAt!)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Text('Progress: ', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: approval.currentLevel / approval.totalLevels,
                                      backgroundColor: AppTheme.infoLight,
                                      color: approval.status == 'approved' ? AppTheme.success : AppTheme.primaryBlue,
                                      minHeight: 6,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text('Level ${approval.currentLevel}/${approval.totalLevels}',
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Timeline
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Alur Persetujuan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                            const Divider(height: 16),
                            ...approval.steps.map((step) {
                              final isApproved = step.status == 'approved';
                              final isRejected = step.status == 'rejected';
                              final isRevision = step.status == 'revision';
                              final isCurrent  = step.level == approval.currentLevel;
                              final isWaiting  = step.status == 'waiting';

                              Color color;
                              IconData icon;
                              if (isApproved)      { color = AppTheme.success;      icon = Icons.check_circle; }
                              else if (isRejected) { color = AppTheme.error;        icon = Icons.cancel; }
                              else if (isRevision) { color = AppTheme.accentBlue;   icon = Icons.edit_note; }
                              else if (isCurrent)  { color = AppTheme.warning;      icon = Icons.hourglass_top; }
                              else                 { color = AppTheme.divider;      icon = Icons.radio_button_unchecked; }

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Column(
                                      children: [
                                        Container(
                                          width: 32, height: 32,
                                          decoration: BoxDecoration(
                                            color: color.withValues(alpha: 0.12),
                                            shape: BoxShape.circle,
                                            border: Border.all(color: color, width: 2),
                                          ),
                                          child: Icon(icon, color: color, size: 16),
                                        ),
                                        if (step.level < approval.totalLevels)
                                          Container(width: 2, height: 24, color: AppTheme.divider),
                                      ],
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Level ${step.level}: ${step.approverName}',
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                          Text(step.approverRole, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                          if (step.comment != null && step.comment!.isNotEmpty) ...[
                                            const SizedBox(height: 6),
                                            Container(
                                              padding: const EdgeInsets.all(10),
                                              decoration: BoxDecoration(color: AppTheme.bgLight, borderRadius: BorderRadius.circular(8)),
                                              child: Text(step.comment!, style: const TextStyle(fontSize: 12, height: 1.4)),
                                            ),
                                          ],
                                          if (step.actionAt != null)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4),
                                              child: Text(AppDateUtils.formatDateTime(step.actionAt!),
                                                style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (!isWaiting) StatusBadge(status: step.status, small: true),
                                    if (isCurrent && approval.isPending) const StatusBadge(status: 'pending', small: true),
                                  ],
                                ),
                              );
                            }),
                          ],
                        ),
                      ),

                      // Action buttons
                      if (isMyTurn) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.warningLight,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppTheme.warning.withValues(alpha: 0.3)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Tindakan Diperlukan', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.warning)),
                              const SizedBox(height: 4),
                              const Text('Permintaan ini menunggu tindakan Anda', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  if (canReject) Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _action(context, ref, 'reject'),
                                      icon: const Icon(Icons.cancel_outlined, size: 16, color: AppTheme.error),
                                      label: const Text('Tolak', style: TextStyle(color: AppTheme.error, fontSize: 13)),
                                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error), padding: const EdgeInsets.symmetric(vertical: 12)),
                                    ),
                                  ),
                                  if (canReject && canRevise) const SizedBox(width: 8),
                                  if (canRevise) Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _action(context, ref, 'revision'),
                                      icon: const Icon(Icons.edit_note, size: 16),
                                      label: const Text('Revisi', style: TextStyle(fontSize: 13)),
                                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                                    ),
                                  ),
                                ],
                              ),
                              if (canApprove) ...[
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () => _action(context, ref, 'approve'),
                                    icon: const Icon(Icons.check_circle_outline, size: 18),
                                    label: const Text('Setujui', style: TextStyle(fontSize: 14)),
                                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                                  ),
                                ),
                              ],
                            ],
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

  Future<void> _action(BuildContext context, WidgetRef ref, String type) async {
    final titles = {'approve': 'Setujui', 'reject': 'Tolak', 'revision': 'Minta Revisi'};
    final hints = {'approve': 'Catatan persetujuan (opsional)', 'reject': 'Alasan penolakan...', 'revision': 'Jelaskan revisi yang diperlukan...'};
    final commentCtrl = TextEditingController();
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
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
              Text(titles[type]!, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              TextField(
                controller: commentCtrl,
                maxLines: 3,
                autofocus: true,
                decoration: InputDecoration(hintText: hints[type]),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: type == 'approve' ? AppTheme.success : type == 'reject' ? AppTheme.error : AppTheme.accentBlue,
                  ),
                  child: Text(titles[type]!),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );

    if (ok == true) {
      final user = ref.read(authStateProvider).value!;
      final comment = commentCtrl.text.trim();
      final repo = ref.read(approvalRepositoryProvider);
      if (type == 'approve') await repo.approve(id, user.id, comment);
      if (type == 'reject')  await repo.reject(id, user.id, comment);
      if (type == 'revision') await repo.requestRevision(id, user.id, comment);
      ref.invalidate(approvalDetailProvider(id));
      ref.invalidate(approvalListProvider('all'));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(type == 'approve' ? 'Disetujui!' : type == 'reject' ? 'Ditolak.' : 'Revisi diminta.'),
          backgroundColor: type == 'approve' ? AppTheme.success : type == 'reject' ? AppTheme.error : AppTheme.accentBlue,
        ));
        context.pop();
      }
    }
  }
}
