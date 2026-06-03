import 'package:flutter/material.dart';
import '../../../admin/theme/app_theme.dart';
import '../../../admin/data/app_dummy_state.dart';
import '../../widgets/user_ui_widgets.dart';

class UserSubmissionDetailScreen extends StatefulWidget {
  final AppApprovalItem approval;
  const UserSubmissionDetailScreen({super.key, required this.approval});

  @override
  State<UserSubmissionDetailScreen> createState() => _UserSubmissionDetailScreenState();
}

class _UserSubmissionDetailScreenState extends State<UserSubmissionDetailScreen> {
  AppApprovalItem get approval => widget.approval;

  @override
  Widget build(BuildContext context) {
    final color = statusColor(approval.status);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Detail Pengajuan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 32),
        children: [
          UserCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: color.withValues(alpha: 0.12),
                      child: Icon(_statusIcon(approval.status), color: color),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(statusLabel(approval.status), style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
                          Text(approval.approvalId, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    UserStatusChip(status: approval.status),
                  ],
                ),
                if (approval.extraStatuses.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    children: approval.extraStatuses.map((e) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.dangerLight, borderRadius: BorderRadius.circular(8)),
                      child: Text(e, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: AppColors.danger)),
                    )).toList(),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 14),
          _section('Timeline'),
          UserCard(child: _timeline()),
          const SizedBox(height: 14),
          _section('Data Pengajuan'),
          UserCard(
            child: Column(
              children: [
                _row('Item', approval.namaItem.replaceFirst('Realisasi ', '')),
                _row('Kode Item', approval.kodeItem.isEmpty ? 'Non-RAB' : approval.kodeItem),
                _row('Divisi', approval.divisi),
                _row('Qty Diajukan', '${approval.qtyDiajukan.toInt()} ${approval.qtyUnit}'),
                _row('Qty Sisa Saat Submit', '${approval.qtySisaSaatIni.toInt()} ${approval.qtyUnit}'),
                _row('Jika Approved', '${approval.qtySetelahApprove.toInt()} ${approval.qtyUnit}', color: approval.qtySetelahApprove < 0 ? AppColors.danger : AppColors.success),
                _row('Harga RAB', approval.hargaRAB > 0 ? userMoney(approval.hargaRAB) : '-'),
                _row('Harga Realisasi', userMoney(approval.hargaRealisasi), color: approval.isHargaLebih ? AppColors.danger : AppColors.textPrimary),
                _row('Total', userMoney(approval.totalRealisasi), color: AppColors.primary),
                _row('Bukti', approval.hasAttachment ? 'Ada lampiran' : 'Tidak ada'),
                if (approval.catatan.isNotEmpty) _row('Catatan User', approval.catatan),
              ],
            ),
          ),
          if (approval.status == 'Rejected') ...[
            const SizedBox(height: 14),
            UserCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.error_rounded, color: AppColors.danger),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Alasan Penolakan', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.danger)),
                        const SizedBox(height: 6),
                        Text(approval.rejectReason.isEmpty ? '-' : approval.rejectReason, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (approval.status == 'Approved') ...[
            const SizedBox(height: 14),
            UserCard(
              child: Row(
                children: const [
                  Icon(Icons.account_balance_wallet_rounded, color: AppColors.success),
                  SizedBox(width: 10),
                  Expanded(child: Text('Pengajuan disetujui dan tercatat otomatis di CashBook.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.success))),
                ],
              ),
            ),
          ],
          if (approval.status == 'Pending') ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showEditNoteDialog(context),
                    icon: const Icon(Icons.edit_note_rounded, size: 16),
                    label: const Text('Edit Catatan'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _cancelSubmission(context),
                    icon: const Icon(Icons.cancel_rounded, size: 16, color: AppColors.danger),
                    label: const Text('Batalkan', style: TextStyle(color: AppColors.danger)),
                    style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _showEditNoteDialog(BuildContext context) {
    final ctrl = TextEditingController(text: approval.catatan);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Catatan'),
        content: TextField(
          controller: ctrl,
          maxLines: 4,
          decoration: const InputDecoration(hintText: 'Tulis catatan pengajuan'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              setState(() => approval.catatan = ctrl.text.trim());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Catatan diperbarui'), behavior: SnackBarBehavior.floating),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  void _cancelSubmission(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Batalkan Pengajuan?'),
        content: const Text('Pengajuan pending akan ditandai sebagai Rejected dengan alasan dibatalkan oleh user.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tidak')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              setState(() {
                approval.status = 'Rejected';
                approval.rejectReason = 'Dibatalkan oleh user sebelum approval.';
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pengajuan dibatalkan'), behavior: SnackBarBehavior.floating, backgroundColor: AppColors.danger),
              );
            },
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'Approved':
        return Icons.check_rounded;
      case 'Rejected':
        return Icons.close_rounded;
      default:
        return Icons.hourglass_top_rounded;
    }
  }

  Widget _section(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
    );
  }

  Widget _timeline() {
    final isApproved = approval.status == 'Approved';
    final isRejected = approval.status == 'Rejected';
    final steps = <_TimelineStep>[
      const _TimelineStep('Submitted', true),
      const _TimelineStep('Pending Review', true),
      _TimelineStep(isRejected ? 'Rejected' : 'Approved', isApproved || isRejected),
      _TimelineStep('CashBook Created', isApproved),
    ];

    return Column(
      children: steps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final last = index == steps.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: step.done ? AppColors.primary : AppColors.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(step.done ? Icons.check_rounded : Icons.circle_outlined, size: 14, color: step.done ? Colors.white : AppColors.textMuted),
                ),
                if (!last) Container(width: 2, height: 28, color: step.done ? AppColors.primary : AppColors.border),
              ],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(step.label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: step.done ? AppColors.textPrimary : AppColors.textMuted)),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _row(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Flexible(child: Text(value, textAlign: TextAlign.end, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: color ?? AppColors.textPrimary))),
        ],
      ),
    );
  }
}

class _TimelineStep {
  final String label;
  final bool done;
  const _TimelineStep(this.label, this.done);
}
