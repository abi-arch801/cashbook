import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../data/app_dummy_state.dart';
import 'rab_screen.dart' show RabState, RabItemData;

class RealisasiScreen extends StatefulWidget {
  const RealisasiScreen({super.key});
  @override
  State<RealisasiScreen> createState() => _RealisasiScreenState();
}

class _RealisasiScreenState extends State<RealisasiScreen> {
  String _selectedFilter = 'Semua';
  final _searchController = TextEditingController();

  // Show approvals as realisasi list (all items from shared state)
  List<AppApprovalItem> get _allItems => AppDummyState.approvals;

  List<AppApprovalItem> get _filtered {
    var list = _allItems;
    if (_selectedFilter != 'Semua') {
      if (_selectedFilter == 'Pending') {
        list = list.where((e) => e.status == 'Pending').toList();
      } else if (_selectedFilter == 'Approved') {
        list = list.where((e) => e.status == 'Approved').toList();
      } else if (_selectedFilter == 'Rejected') {
        list = list.where((e) => e.status == 'Rejected').toList();
      } else if (_selectedFilter == 'Over Qty') {
        list = list
            .where((e) => e.extraStatuses.contains('Over Qty'))
            .toList();
      } else if (_selectedFilter == 'Non-RAB') {
        list = list.where((e) => e.isNonRab).toList();
      }
    }
    if (_searchController.text.isNotEmpty) {
      final q = _searchController.text.toLowerCase();
      list = list
          .where((e) =>
              e.namaItem.toLowerCase().contains(q) ||
              e.divisi.toLowerCase().contains(q) ||
              e.kodeItem.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          _buildFilterRow(),
          Expanded(child: _buildList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showInputSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text('Input Realisasi',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        elevation: 2,
      ),
    );
  }

  Widget _buildHeader() {
    final totalRealisasi =
        _allItems.fold(0.0, (s, e) => s + e.totalRealisasi);
    final pending = _allItems.where((e) => e.status == 'Pending').length;
    final approved = _allItems.where((e) => e.status == 'Approved').length;
    final rejected = _allItems.where((e) => e.status == 'Rejected').length;

    return Container(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Realisasi',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary)),
                        Text('Input & monitoring realisasi vs RAB',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showPeriodSheet(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.3)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.calendar_today_rounded,
                              size: 14, color: AppColors.primary),
                          SizedBox(width: 5),
                          Text('Mei 2026',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary)),
                          SizedBox(width: 3),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              size: 15, color: AppColors.primary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: [
                  _metricBox('Total', 'Rp ${_fmt(totalRealisasi)}',
                      AppColors.primary),
                  _metricBox('Pending', '$pending', AppColors.warning),
                  _metricBox('Approved', '$approved', AppColors.success),
                  _metricBox('Ditolak', '$rejected', AppColors.danger,
                      last: true),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari realisasi...',
                  prefixIcon: const Icon(Icons.search_rounded,
                      color: AppColors.textMuted, size: 18),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close_rounded,
                              size: 18, color: AppColors.textMuted))
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricBox(String label, String value, Color color,
      {bool last = false}) {
    return Expanded(
      child: Container(
        margin: EdgeInsets.only(right: last ? 0 : 8),
        padding:
            const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: color),
                overflow: TextOverflow.ellipsis),
            Text(label,
                style: const TextStyle(
                    fontSize: 10, color: AppColors.textMuted)),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    final filters = [
      'Semua',
      'Pending',
      'Approved',
      'Rejected',
      'Over Qty',
      'Non-RAB'
    ];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: SizedBox(
        height: 34,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: filters.map((f) {
            final isSelected = _selectedFilter == f;
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedFilter = f);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color:
                      isSelected ? AppColors.primary : AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.border),
                ),
                child: Text(f,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondary)),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildList() {
    final items = _filtered;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.receipt_long_outlined,
                size: 60,
                color: AppColors.textMuted.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            const Text('Tidak ada data realisasi',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            const Text('Coba ubah filter atau tambah realisasi baru',
                style: TextStyle(
                    fontSize: 13, color: AppColors.textMuted)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (ctx, i) => _buildCard(items[i]),
      ),
    );
  }

  Widget _buildCard(AppApprovalItem e) {
    final statusStyle = _getStatusStyle(e.status);
    return GestureDetector(
      onTap: () => _showDetailSheet(context, e),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: e.extraStatuses.contains('Over Qty')
                ? AppColors.danger.withValues(alpha: 0.3)
                : e.isNonRab
                    ? AppColors.warning.withValues(alpha: 0.3)
                    : AppColors.border,
          ),
          boxShadow: [AppShadows.subtle],
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: statusStyle.$1,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                            e.status == 'Approved'
                                ? Icons.check_circle_outline_rounded
                                : e.status == 'Rejected'
                                    ? Icons.cancel_outlined
                                    : Icons.pending_outlined,
                            color: statusStyle.$2,
                            size: 18),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.namaItem,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary),
                                overflow: TextOverflow.ellipsis),
                            Text('${e.divisi} • ${e.tanggal}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: statusStyle.$1,
                            borderRadius: BorderRadius.circular(7)),
                        child: Text(e.status,
                            style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: statusStyle.$2)),
                      ),
                    ],
                  ),
                  if (e.extraStatuses.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: e.extraStatuses.map((s) {
                        Color c = AppColors.danger;
                        if (s == 'Harga Lebih Mahal') c = AppColors.orange;
                        if (s == 'Non-RAB') c = AppColors.warning;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: c.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                            border:
                                Border.all(color: c.withValues(alpha: 0.3)),
                          ),
                          child: Text(s,
                              style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: c)),
                        );
                      }).toList(),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _chip(e.kodeItem.isNotEmpty ? e.kodeItem : 'Non-RAB'),
                      _chip('Qty: ${e.qtyDiajukan.toInt()} ${e.qtyUnit}'),
                      _chip(
                          'Harga: Rp ${_fmtSmall(e.hargaRealisasi)}/unit'),
                      if (e.hasAttachment)
                        _chip('📎 Lampiran', isHighlight: true),
                    ],
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
              decoration: const BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(14)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Realisasi',
                            style: TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted)),
                        Text('Rp ${_fmt(e.totalRealisasi)}',
                            style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary)),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      _actionBtn('Detail', Icons.info_outline_rounded,
                          AppColors.info,
                          onTap: () => _showDetailSheet(context, e)),
                      const SizedBox(width: 6),
                      if (e.status == 'Pending')
                        _actionBtn('Batalkan',
                            Icons.cancel_outlined, AppColors.danger,
                            onTap: () => _confirmCancel(e)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, {bool isHighlight = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: isHighlight ? AppColors.primarySurface : AppColors.divider,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isHighlight
                  ? AppColors.primary
                  : AppColors.textSecondary)),
    );
  }

  Widget _actionBtn(String label, IconData icon, Color color,
      {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap ?? () {},
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 11,
                    color: color,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  void _confirmCancel(AppApprovalItem item) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Batalkan Pengajuan?',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Text(
            'Pengajuan "${item.namaItem}" akan dibatalkan.',
            style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Tidak')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final idx = AppDummyState.approvals.indexOf(item);
              if (idx != -1) {
                AppDummyState.approvals.removeAt(idx);
                if (item.kodeItem.isNotEmpty) {
                  final rabIdx = RabState.items.indexWhere(
                      (i) => i.itemCode == item.kodeItem);
                  if (rabIdx != -1) {
                    RabState.items[rabIdx].updateStatus(); // hasPendingApproval is computed
                  }
                }
              }
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Pengajuan dibatalkan'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.danger),
            child: const Text('Batalkan'),
          ),
        ],
      ),
    );
  }

  void _showDetailSheet(BuildContext context, AppApprovalItem e) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.45,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius:
                BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Center(
                  child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(2)))),
              Expanded(
                child: ListView(
                  controller: ctrl,
                  padding:
                      const EdgeInsets.fromLTRB(24, 16, 24, 32),
                  children: [
                    Row(
                      children: [
                        Expanded(
                            child: Text(e.namaItem,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800))),
                        _buildStatusPill(e.status),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${e.divisi} • ${e.tanggal}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                    if (e.extraStatuses.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: e.extraStatuses.map((s) {
                          Color c = AppColors.danger;
                          if (s == 'Harga Lebih Mahal') c = AppColors.orange;
                          if (s == 'Non-RAB') c = AppColors.warning;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: c.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(s,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: c)),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Text('Rp ${_fmt(e.totalRealisasi)}',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppColors.textPrimary,
                            letterSpacing: -1)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        children: [
                          _dRow('Kode Item',
                              e.kodeItem.isEmpty ? 'Non-RAB' : e.kodeItem),
                          const Divider(height: 16),
                          _dRow('Divisi', e.divisi),
                          const Divider(height: 16),
                          _dRow('Qty Diajukan',
                              '${e.qtyDiajukan.toInt()} ${e.qtyUnit}'),
                          const Divider(height: 16),
                          _dRow('Qty Sisa Awal',
                              '${e.qtySisaSaatIni.toInt()} ${e.qtyUnit}'),
                          const Divider(height: 16),
                          _dRow('Harga RAB',
                              e.hargaRAB > 0 ? 'Rp ${_fmt(e.hargaRAB)}' : '-'),
                          const Divider(height: 16),
                          _dRow('Harga Realisasi',
                              'Rp ${_fmt(e.hargaRealisasi)}'),
                          const Divider(height: 16),
                          _dRow('Total Realisasi',
                              'Rp ${_fmt(e.totalRealisasi)}'),
                          const Divider(height: 16),
                          _dRow('Lampiran',
                              e.hasAttachment ? '✅ Ada' : '❌ Tidak Ada'),
                          const Divider(height: 16),
                          _dRow('Approval ID', e.approvalId),
                        ],
                      ),
                    ),
                    if (e.rejectReason.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.dangerLight,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color:
                                  AppColors.danger.withValues(alpha: 0.2)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.cancel_outlined,
                                color: AppColors.danger, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Alasan Ditolak: ${e.rejectReason}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.danger),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    if (e.status == 'Rejected')
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pop(context);
                            _showInputSheetForResubmit(e);
                          },
                          icon: const Icon(Icons.refresh_rounded,
                              size: 16),
                          label: const Text('Ajukan Ulang'),
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(
                                vertical: 14),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusPill(String status) {
    Color bg, fg;
    switch (status) {
      case 'Approved':
        bg = AppColors.successLight;
        fg = AppColors.success;
        break;
      case 'Rejected':
        bg = AppColors.dangerLight;
        fg = AppColors.danger;
        break;
      case 'Revision':
        bg = AppColors.purpleLight;
        fg = AppColors.purple;
        break;
      default:
        bg = AppColors.warningLight;
        fg = AppColors.warning;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(status,
          style: TextStyle(
              fontSize: 12, fontWeight: FontWeight.w700, color: fg)),
    );
  }

  Widget _dRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textMuted)),
        Flexible(
            child: Text(value,
                textAlign: TextAlign.end,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary))),
      ],
    );
  }

  void _showPeriodSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('Pilih Periode',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                'Jan 2026', 'Feb 2026', 'Mar 2026', 'Apr 2026',
                'Mei 2026', 'Jun 2026'
              ]
                  .map((p) => GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Filter: $p'),
                                behavior: SnackBarBehavior.floating),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: p == 'Mei 2026'
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: p == 'Mei 2026'
                                    ? AppColors.primary
                                    : AppColors.border),
                          ),
                          child: Text(p,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: p == 'Mei 2026'
                                      ? Colors.white
                                      : AppColors.textSecondary)),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showInputSheetForResubmit(AppApprovalItem original) {
    _showInputSheet(context, prefillItem: original);
  }

  void _showInputSheet(BuildContext context,
      {AppApprovalItem? prefillItem}) {
    RabItemData? selectedRabItem;
    if (prefillItem != null && prefillItem.kodeItem.isNotEmpty) {
      selectedRabItem = RabState.items.firstWhere(
          (i) => i.itemCode == prefillItem.kodeItem,
          orElse: () => RabState.items.first);
    }
    final qtyCtrl = TextEditingController(
        text: prefillItem != null
            ? prefillItem.qtyDiajukan.toStringAsFixed(0)
            : '');
    final priceCtrl = TextEditingController(
        text: prefillItem != null
            ? prefillItem.hargaRealisasi.toStringAsFixed(0)
            : '');
    bool hasInvoice = prefillItem?.hasAttachment ?? false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                      child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 20),
                  const Text('Input Realisasi Pengeluaran',
                      style: TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  const Text('Pilih item dari Master RAB',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 16),
                  // RAB Item Picker
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: ctx,
                        backgroundColor: Colors.transparent,
                        isScrollControlled: true,
                        builder: (_) => DraggableScrollableSheet(
                          initialChildSize: 0.7,
                          maxChildSize: 0.92,
                          minChildSize: 0.4,
                          builder: (_, ctrl) => Container(
                            decoration: const BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(24)),
                            ),
                            child: Column(
                              children: [
                                const SizedBox(height: 12),
                                Center(
                                    child: Container(
                                        width: 40,
                                        height: 4,
                                        decoration: BoxDecoration(
                                            color: AppColors.border,
                                            borderRadius:
                                                BorderRadius.circular(2)))),
                                const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text('Pilih Item RAB',
                                      style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800)),
                                ),
                                const Divider(height: 1),
                                Expanded(
                                  child: ListView.separated(
                                    controller: ctrl,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 8),
                                    itemCount: RabState.items.length,
                                    separatorBuilder: (_, __) =>
                                        const SizedBox(height: 4),
                                    itemBuilder: (_, i) {
                                      final rab = RabState.items[i];
                                      final hasStock =
                                          rab.qtySisa > 0;
                                      return ListTile(
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 16,
                                                vertical: 4),
                                        leading: Container(
                                          padding:
                                              const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                              color: hasStock
                                                  ? AppColors.primarySurface
                                                  : AppColors.dangerLight,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      10)),
                                          child: Icon(
                                              Icons.inventory_2_outlined,
                                              color: hasStock
                                                  ? AppColors.primary
                                                  : AppColors.danger,
                                              size: 18),
                                        ),
                                        title: Text(rab.itemName,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight:
                                                    FontWeight.w700)),
                                        subtitle: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                                '${rab.itemCode} • Sisa: ${rab.qtySisa.toInt()} ${rab.unit}',
                                                style: const TextStyle(
                                                    fontSize: 11,
                                                    color: AppColors
                                                        .textMuted)),
                                            Text(
                                                'Harga RAB: Rp ${_fmtSmall(rab.hargaSatuan)}',
                                                style: const TextStyle(
                                                    fontSize: 10,
                                                    color:
                                                        AppColors.primary)),
                                          ],
                                        ),
                                        trailing: Container(
                                          padding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3),
                                          decoration: BoxDecoration(
                                            color: AppColors.navy
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(rab.divName,
                                              style: const TextStyle(
                                                  fontSize: 10,
                                                  fontWeight:
                                                      FontWeight.w700,
                                                  color: AppColors.navy)),
                                        ),
                                        onTap: () {
                                          setModalState(() {
                                            selectedRabItem = rab;
                                            priceCtrl.text = rab
                                                .hargaSatuan
                                                .toStringAsFixed(0);
                                            qtyCtrl.clear();
                                          });
                                          Navigator.pop(ctx);
                                        },
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selectedRabItem != null
                            ? AppColors.primarySurface
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: selectedRabItem != null
                                ? AppColors.primary.withValues(alpha: 0.4)
                                : AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            selectedRabItem != null
                                ? Icons.inventory_2_rounded
                                : Icons.search_rounded,
                            color: selectedRabItem != null
                                ? AppColors.primary
                                : AppColors.textMuted,
                            size: 18,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: selectedRabItem != null
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(selectedRabItem!.itemName,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.textPrimary)),
                                      Text(
                                          '${selectedRabItem!.itemCode} • Sisa: ${selectedRabItem!.qtySisa.toInt()} ${selectedRabItem!.unit}',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textMuted)),
                                    ],
                                  )
                                : const Text(
                                    'Pilih Item dari Master RAB...',
                                    style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textMuted)),
                          ),
                          Icon(Icons.keyboard_arrow_down_rounded,
                              color: selectedRabItem != null
                                  ? AppColors.primary
                                  : AppColors.textMuted),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (selectedRabItem != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.2))),
                      child: Column(
                        children: [
                          _infoRow('Divisi', selectedRabItem!.divName),
                          _infoRow('Harga RAB',
                              'Rp ${_fmtSmall(selectedRabItem!.hargaSatuan)}/${selectedRabItem!.unit}'),
                          _infoRow('Qty Sisa RAB',
                              '${selectedRabItem!.qtySisa.toInt()} ${selectedRabItem!.unit}'),
                          _infoRow('Sisa Budget',
                              'Rp ${_fmt(selectedRabItem!.sisaBudget)}'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  Row(
                    children: [
                      Expanded(
                          child: TextField(
                        controller: qtyCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setModalState(() {}),
                        decoration: InputDecoration(
                          labelText: 'Qty',
                          suffixText: selectedRabItem?.unit ?? 'unit',
                        ),
                      )),
                      const SizedBox(width: 12),
                      Expanded(
                          child: TextField(
                        controller: priceCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setModalState(() {}),
                        decoration: const InputDecoration(
                            labelText: 'Harga Satuan',
                            prefixText: 'Rp '),
                      )),
                    ],
                  ),
                  // Live preview
                  if (selectedRabItem != null &&
                      qtyCtrl.text.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Builder(builder: (_) {
                      final qty = double.tryParse(qtyCtrl.text) ?? 0;
                      final price = double.tryParse(priceCtrl.text
                              .replaceAll('.', '')
                              .replaceAll(',', '')) ??
                          selectedRabItem!.hargaSatuan;
                      final total = qty * price;
                      final isOverQty = qty > selectedRabItem!.qtySisa;
                      final isOverPrice =
                          price > selectedRabItem!.hargaSatuan;
                      final statuses = <String>[];
                      if (isOverQty) statuses.add('Over Qty');
                      if (isOverPrice) statuses.add('Harga Lebih Mahal');
                      if (total > selectedRabItem!.sisaBudget &&
                          selectedRabItem!.sisaBudget > 0) {
                        statuses.add('Overbudget');
                      }

                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: statuses.isEmpty
                              ? AppColors.successLight
                              : AppColors.dangerLight,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: statuses.isEmpty
                                  ? AppColors.success.withValues(alpha: 0.3)
                                  : AppColors.danger.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total Realisasi',
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted)),
                                Text('Rp ${_fmt(total)}',
                                    style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary)),
                              ],
                            ),
                            if (statuses.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Wrap(
                                spacing: 6,
                                children: statuses.map((s) {
                                  final c = s == 'Harga Lebih Mahal'
                                      ? AppColors.orange
                                      : AppColors.danger;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                        color: c.withValues(alpha: 0.15),
                                        borderRadius:
                                            BorderRadius.circular(5)),
                                    child: Text(s,
                                        style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: c)),
                                  );
                                }).toList(),
                              ),
                            ],
                          ],
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () =>
                        setModalState(() => hasInvoice = !hasInvoice),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: hasInvoice
                            ? AppColors.primarySurface
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: hasInvoice
                                ? AppColors.primary
                                : AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(
                              hasInvoice
                                  ? Icons.check_circle_rounded
                                  : Icons.attach_file_rounded,
                              color: hasInvoice
                                  ? AppColors.primary
                                  : AppColors.textMuted,
                              size: 20),
                          const SizedBox(width: 10),
                          Text(
                              hasInvoice
                                  ? 'Invoice / Nota terlampir ✓'
                                  : 'Lampirkan Nota / Invoice',
                              style: TextStyle(
                                  fontSize: 13,
                                  color: hasInvoice
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: selectedRabItem == null
                          ? null
                          : () {
                              final qty =
                                  double.tryParse(qtyCtrl.text) ?? 1;
                              final price = double.tryParse(
                                      priceCtrl.text
                                          .replaceAll('.', '')
                                          .replaceAll(',', '')) ??
                                  selectedRabItem!.hargaSatuan;

                              // Compute extra statuses
                              final extraStatuses = <String>[];
                              if (qty > selectedRabItem!.qtySisa) {
                                extraStatuses.add('Over Qty');
                              }
                              if (price > selectedRabItem!.hargaSatuan) {
                                extraStatuses.add('Harga Lebih Mahal');
                              }
                              final total = qty * price;
                              if (total > selectedRabItem!.sisaBudget &&
                                  selectedRabItem!.sisaBudget > 0) {
                                extraStatuses.add('Overbudget');
                              }

                              // Determine priority
                              String priority;
                              if (extraStatuses.length >= 2) {
                                priority = 'critical';
                              } else if (extraStatuses.contains('Over Qty') ||
                                  extraStatuses.contains('Overbudget')) {
                                priority = 'high';
                              } else if (extraStatuses.isNotEmpty) {
                                priority = 'medium';
                              } else {
                                priority = 'low';
                              }

                              // Create approval item
                              final approvalItem = AppApprovalItem(
                                approvalId:
                                    'APR-${DateTime.now().millisecondsSinceEpoch}',
                                namaItem: selectedRabItem!.itemName,
                                kodeItem: selectedRabItem!.itemCode,
                                divisi: selectedRabItem!.divName,
                                kodeDivisi: selectedRabItem!.divCode,
                                qtyUnit: selectedRabItem!.unit,
                                qtyDiajukan: qty,
                                qtySisaSaatIni: selectedRabItem!.qtySisa,
                                hargaRAB: selectedRabItem!.hargaSatuan,
                                hargaRealisasi: price,
                                hasAttachment: hasInvoice,
                                priority: priority,
                                status: 'Pending',
                                extraStatuses: extraStatuses,
                                tanggal: AppDummyState.nowLabel(),
                              );

                              AppDummyState.approvals.insert(0, approvalItem);

                              // hasPendingApproval is now computed from AppDummyState.approvals
                              selectedRabItem!.updateStatus();

                              Navigator.pop(context);

                              setState(() {});

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded,
                                          color: Colors.white, size: 18),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Pengajuan "${selectedRabItem!.itemName}" masuk Approval!',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppColors.success,
                                  behavior: SnackBarBehavior.floating,
                                  duration: const Duration(seconds: 3),
                                ),
                              );
                            },
                      child: Text(
                        selectedRabItem == null
                            ? 'Pilih Item RAB Dahulu'
                            : 'Kirim ke Approval →',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMuted)),
          Text(value,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary)),
        ],
      ),
    );
  }

  (Color, Color) _getStatusStyle(String status) {
    return switch (status) {
      'Approved' => (AppColors.successLight, AppColors.success),
      'Rejected' => (AppColors.dangerLight, AppColors.danger),
      'Revision' => (AppColors.purpleLight, AppColors.purple),
      _ => (AppColors.infoLight, AppColors.info),
    };
  }

  String _fmt(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)} jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)} rb';
    return v.toStringAsFixed(0);
  }

  String _fmtSmall(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)} jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)} rb';
    return v.toStringAsFixed(0);
  }
}
