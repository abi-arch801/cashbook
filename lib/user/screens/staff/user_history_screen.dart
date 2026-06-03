import 'package:flutter/material.dart';
import '../../../admin/theme/app_theme.dart';
import '../../../admin/data/app_dummy_state.dart';
import '../../user_app_shell.dart';
import '../../widgets/user_ui_widgets.dart';
import 'user_submission_detail_screen.dart';

class UserHistoryScreen extends StatefulWidget {
  const UserHistoryScreen({super.key});

  @override
  State<UserHistoryScreen> createState() => _UserHistoryScreenState();


}

class _UserHistoryScreenState extends State<UserHistoryScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _filter = 'Semua';
  String _dateFilter = 'Semua Tanggal';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AppApprovalItem> get _items {
    final q = _searchCtrl.text.trim().toLowerCase();
    return AppDummyState.approvals.where((a) {
      final mine = a.submittedBy == StaffCurrentUser.name;
      final statusOk = _filter == 'Semua' || a.status == _filter;
      final dateOk = _dateFilter == 'Semua Tanggal' ||
          (_dateFilter == 'Hari Ini' && a.tanggal.contains(AppDummyState.todayLabel())) ||
          (_dateFilter == 'Minggu Ini' && true) ||
          (_dateFilter == 'Bulan Ini' && a.tanggal.contains('Mei'));
      final searchOk = q.isEmpty || a.namaItem.toLowerCase().contains(q) || a.kodeItem.toLowerCase().contains(q) || a.approvalId.toLowerCase().contains(q);
      return mine && statusOk && dateOk && searchOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Riwayat Pengajuan'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              hintText: 'Cari item, kode, atau nomor pengajuan',
              prefixIcon: Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          _filters(),
          const SizedBox(height: 8),
          _dateFilters(),
          const SizedBox(height: 14),
          if (items.isEmpty)
            const UserEmptyState(
              icon: Icons.history_rounded,
              title: 'Belum ada data',
              message: 'Riwayat pengajuan akan muncul setelah kamu submit realisasi.',
            )
          else
            ...items.map((a) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: UserSubmissionCard(
                    approval: a,
                    onTap: () async {
                      await Navigator.push(context, MaterialPageRoute(builder: (_) => UserSubmissionDetailScreen(approval: a)));
                      setState(() {});
                    },
                  ),
                )),
        ],
      ),
    );
  }

  Widget _filters() {
    final filters = ['Semua', 'Pending', 'Approved', 'Rejected'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final selected = f == _filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              selected: selected,
              label: Text(f == 'Semua' ? 'Semua' : statusLabel(f)),
              onSelected: (_) => setState(() => _filter = f),
              selectedColor: AppColors.primarySurface,
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.border),
              labelStyle: TextStyle(
                color: selected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  Widget _dateFilters() {
    final filters = ['Semua Tanggal', 'Hari Ini', 'Minggu Ini', 'Bulan Ini'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final selected = f == _dateFilter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              selected: selected,
              label: Text(f),
              onSelected: (_) => setState(() => _dateFilter = f),
              selectedColor: AppColors.successLight,
              backgroundColor: AppColors.surface,
              side: const BorderSide(color: AppColors.border),
              labelStyle: TextStyle(
                color: selected ? AppColors.success : AppColors.textSecondary,
                fontWeight: FontWeight.w800,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

}
