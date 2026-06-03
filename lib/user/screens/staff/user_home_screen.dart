import 'package:flutter/material.dart';
import '../../../admin/theme/app_theme.dart';
import '../../../admin/data/app_dummy_state.dart';
import '../../user_app_shell.dart';
import '../../widgets/user_ui_widgets.dart';
import 'user_submission_detail_screen.dart';

class UserHomeScreen extends StatefulWidget {
  final VoidCallback onCreateRealisasi;
  const UserHomeScreen({super.key, required this.onCreateRealisasi});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  String _filter = 'Semua';

  List<AppApprovalItem> get _myApprovals {
    final items = AppDummyState.approvals
        .where((a) => a.submittedBy == StaffCurrentUser.name)
        .toList();
    if (_filter == 'Semua') return items;
    return items.where((a) => a.status == _filter).toList();
  }

  int _count(String status) => AppDummyState.approvals
      .where((a) => a.submittedBy == StaffCurrentUser.name && a.status == status)
      .length;

  @override
  Widget build(BuildContext context) {
    final recent = _myApprovals.take(5).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
            children: [
              _buildHeader(),
              const SizedBox(height: 18),
              _buildSummary(),
              const SizedBox(height: 16),
              _buildMainCta(),
              const SizedBox(height: 18),
              _buildFilter(),
              const SizedBox(height: 12),
              if (recent.isEmpty)
                UserEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: 'Belum ada pengajuan',
                  message: 'Buat realisasi pertama lu dari tombol utama. Simpel, jangan dibuat kayak sidang anggaran.',
                  buttonLabel: 'Buat Realisasi',
                  onPressed: widget.onCreateRealisasi,
                )
              else
                ...recent.map((a) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: UserSubmissionCard(
                        approval: a,
                        onTap: () => _openDetail(a),
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Halo, ${StaffCurrentUser.name}',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textPrimary),
              ),
              SizedBox(height: 4),
              Text(
                '${StaffCurrentUser.divisionCode} • ${StaffCurrentUser.divisionName}',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: _showNotifications,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppColors.border),
            ),
          ),
          icon: const Icon(Icons.notifications_none_rounded, color: AppColors.textPrimary),
        ),
      ],
    );
  }

  Widget _buildSummary() {
    final total = AppDummyState.approvals
        .where((a) => a.submittedBy == StaffCurrentUser.name)
        .length;
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: 1.8,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _stat('Pending Saya', '${_count('Pending')}', AppColors.warning, Icons.pending_actions_rounded),
        _stat('Approved Saya', '${_count('Approved')}', AppColors.success, Icons.check_circle_rounded),
        _stat('Rejected Saya', '${_count('Rejected')}', AppColors.danger, Icons.cancel_rounded),
        _stat('Bulan Ini', '$total', AppColors.primary, Icons.calendar_month_rounded),
      ],
    );
  }

  Widget _stat(String label, String value, Color color, IconData icon) {
    return UserCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
                Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCta() {
    return InkWell(
      onTap: widget.onCreateRealisasi,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [AppColors.primaryLight, AppColors.primary]),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [AppShadows.elevated],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(16)),
              child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('+ Buat Realisasi', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
                  SizedBox(height: 3),
                  Text('Ajukan pemakaian item RAB kurang dari 1 menit', style: TextStyle(fontSize: 12, color: Colors.white70)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildFilter() {
    final filters = ['Semua', 'Pending', 'Approved', 'Rejected'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Pengajuan Terbaru', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filters.map((f) {
              final selected = _filter == f;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  selected: selected,
                  label: Text(f == 'Semua' ? 'Semua' : statusLabel(f)),
                  onSelected: (_) => setState(() => _filter = f),
                  selectedColor: AppColors.primarySurface,
                  labelStyle: TextStyle(
                    color: selected ? AppColors.primary : AppColors.textSecondary,
                    fontWeight: FontWeight.w800,
                  ),
                  side: const BorderSide(color: AppColors.border),
                  backgroundColor: AppColors.surface,
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  void _openDetail(AppApprovalItem approval) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => UserSubmissionDetailScreen(approval: approval)),
    );
    setState(() {});
  }

  void _showNotifications() {
    final notifications = AppDummyState.approvals
        .where((a) => a.submittedBy == StaffCurrentUser.name)
        .take(6)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.55,
        maxChildSize: 0.88,
        minChildSize: 0.35,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            children: [
              Center(child: Container(width: 42, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 18),
              const Text('Notifikasi', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              if (notifications.isEmpty)
                const UserEmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'Belum ada notifikasi',
                  message: 'Status approval akan muncul di sini.',
                )
              else
                ...notifications.map((a) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: statusColor(a.status).withValues(alpha: 0.12),
                        child: Icon(Icons.notifications_rounded, color: statusColor(a.status), size: 19),
                      ),
                      title: Text('${statusLabel(a.status)}: ${a.namaItem}', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                      subtitle: Text(a.tanggal, style: const TextStyle(fontSize: 11)),
                      onTap: () {
                        Navigator.pop(context);
                        _openDetail(a);
                      },
                    )),
            ],
          ),
        ),
      ),
    );
  }
}
