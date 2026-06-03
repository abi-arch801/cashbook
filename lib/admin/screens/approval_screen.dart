import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../data/app_dummy_state.dart';
import 'rab_screen.dart' show RabQtyStatus;

class ApprovalScreen extends StatefulWidget {
  const ApprovalScreen({super.key});
  @override
  State<ApprovalScreen> createState() => _ApprovalScreenState();
}

class _ApprovalScreenState extends State<ApprovalScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedPriority = 'Semua';
  final _searchCtrl = TextEditingController();

  List<AppApprovalItem> get _items => AppDummyState.approvals;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<AppApprovalItem> _getFiltered(String? status) {
    var list = status == null
        ? _items
        : _items.where((i) => i.status == status).toList();
    if (_selectedPriority != 'Semua') {
      list = list
          .where((i) => i.priority == _selectedPriority.toLowerCase())
          .toList();
    }
    if (_searchCtrl.text.isNotEmpty) {
      final q = _searchCtrl.text.toLowerCase();
      list = list
          .where((i) =>
              i.namaItem.toLowerCase().contains(q) ||
              i.kodeItem.toLowerCase().contains(q) ||
              i.divisi.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          _buildSummaryCards(),
          _buildSearchBar(),
          _buildPriorityFilter(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(null),
                _buildList('Pending'),
                _buildList('Approved'),
                _buildList('Rejected'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Approval',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                    Text('Decision Center Admin',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ),
              _buildBadgePill(
                  '${_getFiltered('Pending').length} Pending',
                  AppColors.warning),
              const SizedBox(width: 8),
              _buildBadgePill(
                  '${_items.where((i) => i.priority == 'critical').length} Critical',
                  AppColors.danger),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgePill(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget _buildSummaryCards() {
    final data = [
      ('Menunggu', '${_getFiltered('Pending').length}', AppColors.warning,
          Icons.pending_outlined),
      ('Disetujui', '${_getFiltered('Approved').length}', AppColors.success,
          Icons.check_circle_outline_rounded),
      ('Ditolak', '${_getFiltered('Rejected').length}', AppColors.danger,
          Icons.cancel_outlined),
      ('Revisi', '${_getFiltered('Revision').length}', AppColors.purple,
          Icons.edit_note_rounded),
    ];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: data.asMap().entries.map((e) {
          final d = e.value;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: e.key < 3 ? 8 : 0),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: d.$3.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: d.$3.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Icon(d.$4, color: d.$3, size: 18),
                  const SizedBox(height: 4),
                  Text(d.$2,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: d.$3)),
                  Text(d.$1,
                      style: const TextStyle(
                          fontSize: 9, color: AppColors.textMuted)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Cari nama item, kode, atau divisi...',
          prefixIcon: const Icon(Icons.search_rounded,
              size: 18, color: AppColors.textMuted),
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.close_rounded,
                      size: 18, color: AppColors.textMuted))
              : null,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        ),
      ),
    );
  }

  Widget _buildPriorityFilter() {
    final priorities = ['Semua', 'Critical', 'High', 'Medium', 'Low'];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: SizedBox(
        height: 32,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: priorities.map((p) {
            final isSelected = _selectedPriority == p;
            final color = _priorityColor(p.toLowerCase());
            return GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() => _selectedPriority = p);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(right: 8),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: isSelected ? color : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: isSelected ? color : AppColors.border),
                ),
                child: Text(p,
                    style: TextStyle(
                        fontSize: 11,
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

  Widget _buildTabBar() {
    return Container(
      color: AppColors.surface,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textMuted,
        indicatorColor: AppColors.primary,
        indicatorWeight: 2,
        labelStyle:
            const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        tabs: const [
          Tab(text: 'Semua'),
          Tab(text: 'Pending'),
          Tab(text: 'Approved'),
          Tab(text: 'Rejected'),
        ],
      ),
    );
  }

  Widget _buildList(String? filter) {
    final items = _getFiltered(filter);
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.approval_outlined,
                size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
                'Tidak ada ${filter?.toLowerCase() ?? 'data'} approval',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 6),
            const Text('Semua approval sudah diproses',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) => _buildCard(items[i]),
      ),
    );
  }

  Widget _buildCard(AppApprovalItem item) {
    final statusStyle = _getStatusStyle(item.status);
    final pColor = _priorityColor(item.priority);
    final isOverbudget = item.selisih > 0 && item.hargaRAB > 0;

    return GestureDetector(
      onTap: () => _showDetailSheet(item),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: item.priority == 'critical'
                ? AppColors.danger.withValues(alpha: 0.3)
                : AppColors.border,
          ),
          boxShadow: [AppShadows.subtle],
        ),
        child: Column(
          children: [
            if (item.priority == 'critical')
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 6),
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.priority_high_rounded,
                        size: 13, color: Colors.white),
                    SizedBox(width: 5),
                    Text('CRITICAL — Perlu approval segera',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white)),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [pColor.withValues(alpha: 0.8), pColor],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(item.submittedAvatar,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.namaItem,
                                style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary),
                                overflow: TextOverflow.ellipsis),
                            Text(
                                '${item.divisi} • ${item.submittedBy}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                                color: statusStyle.$1,
                                borderRadius: BorderRadius.circular(7)),
                            child: Text(item.status,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: statusStyle.$2)),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: pColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(item.priority.toUpperCase(),
                                style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: pColor,
                                    letterSpacing: 0.5)),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Multi-status chips
                  if (item.extraStatuses.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    _buildMultiStatusChips(item.extraStatuses),
                  ],
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total Realisasi',
                                style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.textMuted)),
                            Text('Rp ${_fmt(item.totalRealisasi)}',
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimary)),
                          ],
                        ),
                      ),
                      if (item.hargaRAB > 0) ...[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Anggaran RAB',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted)),
                              Text('Rp ${_fmt(item.totalRAB)}',
                                  style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Selisih',
                                  style: TextStyle(
                                      fontSize: 10,
                                      color: AppColors.textMuted)),
                              Text(
                                '${item.selisih > 0 ? '+' : ''}Rp ${_fmt(item.selisih.abs())}',
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                    color: isOverbudget
                                        ? AppColors.danger
                                        : AppColors.success),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  // Qty tracking section
                  if (item.kodeItem.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: item.isOverQty
                            ? AppColors.danger.withValues(alpha: 0.05)
                            : AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: item.isOverQty
                                ? AppColors.danger.withValues(alpha: 0.3)
                                : AppColors.primary.withValues(alpha: 0.15)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                    color: AppColors.navy.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(5)),
                                child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.qr_code_rounded,
                                          size: 10, color: AppColors.navy),
                                      const SizedBox(width: 3),
                                      Text(item.kodeItem,
                                          style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.navy)),
                                    ]),
                              ),
                              const SizedBox(width: 8),
                              Text('Qty Tracking',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: item.isOverQty
                                          ? AppColors.danger
                                          : AppColors.primary)),
                              if (item.isOverQty) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                      color: AppColors.danger,
                                      borderRadius: BorderRadius.circular(5)),
                                  child: const Text('OVER QTY',
                                      style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 0.5)),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              _qtyCol(
                                  'Sisa Saat Ini',
                                  '${item.qtySisaSaatIni.toInt()} ${item.qtyUnit}',
                                  AppColors.textPrimary),
                              Container(
                                  width: 1,
                                  height: 30,
                                  color: AppColors.divider,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 8)),
                              _qtyCol(
                                  'Diajukan',
                                  '${item.qtyDiajukan.toInt()} ${item.qtyUnit}',
                                  AppColors.warning),
                              Container(
                                  width: 1,
                                  height: 30,
                                  color: AppColors.divider,
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 8)),
                              _qtyCol(
                                  'Jika Approved',
                                  '${item.qtySetelahApprove.toInt()} ${item.qtyUnit}',
                                  item.qtySetelahApprove < 0
                                      ? AppColors.danger
                                      : AppColors.success),
                            ],
                          ),
                          if (item.isOverQty) ...[
                            const SizedBox(height: 8),
                            Row(children: [
                              const Icon(Icons.error_rounded,
                                  size: 13, color: AppColors.danger),
                              const SizedBox(width: 6),
                              Expanded(
                                  child: Text(
                                'Qty melebihi sisa RAB sebesar ${(item.qtyDiajukan - item.qtySisaSaatIni).toInt()} ${item.qtyUnit}.',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w600),
                              )),
                            ]),
                          ],
                        ],
                      ),
                    ),
                  ],
                  if (item.catatan.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.notes_rounded,
                              size: 14, color: AppColors.primary),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text(item.catatan,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.primary))),
                        ],
                      ),
                    ),
                  ],
                  if (item.rejectReason.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.dangerLight,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.cancel_outlined,
                              size: 14, color: AppColors.danger),
                          const SizedBox(width: 6),
                          Expanded(
                              child: Text(
                                  'Alasan Tolak: ${item.rejectReason}',
                                  style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.danger))),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 10),
                  _buildWorkflowTracker(item.currentStep),
                  Text(item.tanggal,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted)),
                  if (item.status == 'Pending') ...[
                    const SizedBox(height: 12),
                    const Divider(height: 1),
                    const SizedBox(height: 12),
                    _buildApprovalActions(item),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMultiStatusChips(List<String> statuses) {
    Color _chipColor(String s) {
      if (s == 'Over Qty') return AppColors.danger;
      if (s == 'Harga Lebih Mahal') return AppColors.orange;
      if (s == 'Overbudget') return AppColors.danger;
      if (s == 'Non-RAB') return AppColors.warning;
      return AppColors.info;
    }

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: statuses.map((s) {
        final c = _chipColor(s);
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: c.withValues(alpha: 0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                s == 'Over Qty'
                    ? Icons.warning_rounded
                    : s == 'Non-RAB'
                        ? Icons.report_gmailerrorred_rounded
                        : s == 'Harga Lebih Mahal'
                            ? Icons.price_change_rounded
                            : Icons.trending_up_rounded,
                size: 10,
                color: c,
              ),
              const SizedBox(width: 4),
              Text(s,
                  style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: c)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildWorkflowTracker(int currentStep) {
    const steps = [
      'Staff Input',
      'Manager Review',
      'Finance Approval',
      'Selesai'
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Progress Approval',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 8),
        Row(
          children: steps.asMap().entries.map((e) {
            final isDone = e.key < currentStep;
            final isCurrent = e.key == currentStep;
            final isLast = e.key == steps.length - 1;
            final color = isDone
                ? AppColors.success
                : isCurrent
                    ? AppColors.primary
                    : AppColors.divider;
            return Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                            color: color, shape: BoxShape.circle),
                        child: Center(
                          child: isDone
                              ? const Icon(Icons.check_rounded,
                                  size: 12, color: Colors.white)
                              : isCurrent
                                  ? Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                          color: Colors.white,
                                          shape: BoxShape.circle))
                                  : Text('${e.key + 1}',
                                      style: const TextStyle(
                                          fontSize: 9,
                                          color: AppColors.textMuted,
                                          fontWeight: FontWeight.w700)),
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                              height: 2,
                              color: isDone
                                  ? AppColors.success
                                  : AppColors.divider),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    e.value,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: isCurrent
                          ? FontWeight.w700
                          : FontWeight.w400,
                      color: isCurrent
                          ? AppColors.primary
                          : isDone
                              ? AppColors.success
                              : AppColors.textMuted,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildApprovalActions(AppApprovalItem item) {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => _showRejectDialog(item),
            child: _actionBtn('Tolak', Icons.close_rounded, AppColors.danger),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: GestureDetector(
            onTap: () => _showRevisionDialog(item),
            child:
                _actionBtn('Revisi', Icons.edit_rounded, AppColors.warning),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          flex: 2,
          child: GestureDetector(
            onTap: () => _handleApprove(item),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.success,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_rounded, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text('Setuju',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _qtyCol(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 9, color: AppColors.textMuted)),
          Text(value,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color),
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _actionBtn(String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label,
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  void _handleApprove(AppApprovalItem item) {
    HapticFeedback.lightImpact();

    // Guard: approveItem returns false jika sudah bukan Pending atau sudah di-history (deduplikasi)
    final ok = AppDummyState.approveItem(item);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Approval sudah diproses sebelumnya'),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    // RabState.items adalah computed getter dari AppDummyState.rabItems — tidak perlu update manual

    setState(() {});

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: AppColors.success),
            SizedBox(width: 10),
            Text('Approval Disetujui',
                style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.namaItem,
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            _dialogRow('Qty Terpakai', '+${item.qtyDiajukan.toInt()} ${item.qtyUnit}', AppColors.danger),
            _dialogRow('Sisa Setelah Approve',
                '${item.qtySetelahApprove.toInt()} ${item.qtyUnit}',
                AppColors.success),
            _dialogRow('Total Disetujui',
                'Rp ${_fmt(item.totalRealisasi)}', AppColors.primary),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.account_balance_wallet_rounded,
                      size: 16, color: AppColors.success),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Transaksi CashBook otomatis dibuat & Qty Sisa RAB diperbarui',
                      style: TextStyle(
                          fontSize: 12, color: AppColors.success),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _dialogRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12, color: AppColors.textMuted)),
          Text(value,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: color)),
        ],
      ),
    );
  }

  void _showRejectDialog(AppApprovalItem item) {
    final reasonCtrl = TextEditingController();
    String? errorText;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialog) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Tolak Approval', style: TextStyle(fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${item.namaItem} — Rp ${_fmt(item.totalRealisasi)}',
                  style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              const Text('Alasan Penolakan *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Jelaskan alasan penolakan...',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.danger)),
                  focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.danger, width: 2)),
                  errorText: errorText,
                ),
                onChanged: (_) { if (errorText != null) setDialog(() => errorText = null); },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            ElevatedButton(
              onPressed: () {
                if (reasonCtrl.text.trim().isEmpty) {
                  setDialog(() => errorText = 'Alasan reject wajib diisi.');
                  return;
                }
                Navigator.pop(ctx);
                // Guard: rejectItem returns false jika sudah bukan Pending atau sudah di-history
                final ok = AppDummyState.rejectItem(item, reasonCtrl.text.trim());
                if (!ok) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Approval sudah diproses sebelumnya'),
                    backgroundColor: AppColors.warning,
                    behavior: SnackBarBehavior.floating,
                  ));
                  return;
                }

                // RabState.items adalah computed getter — tidak perlu update manual

                setState(() {});
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Ditolak — Qty Sisa RAB tidak berubah'),
                  backgroundColor: AppColors.danger,
                  behavior: SnackBarBehavior.floating,
                ));
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Tolak'),
            ),
          ],
        ),
      ),
    );
  }

  void _showRevisionDialog(AppApprovalItem item) {
    final noteCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Minta Revisi',
            style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Catatan revisi untuk pengaju:'),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                  hintText: 'ex: Mohon lengkapi invoice vendor...'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final idx = AppDummyState.approvals.indexOf(item);
              if (idx == -1) return;
              AppDummyState.approvals[idx].status = 'Revision';
              AppDummyState.approvals[idx].catatan =
                  noteCtrl.text.isEmpty
                      ? 'Mohon lengkapi dokumen pendukung'
                      : noteCtrl.text;
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Permintaan revisi dikirim'),
                  backgroundColor: AppColors.warning,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.warning),
            child: const Text('Kirim Revisi'),
          ),
        ],
      ),
    );
  }

  void _showDetailSheet(AppApprovalItem item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.75,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(item.namaItem,
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800)),
                        ),
                        _buildMultiStatusChips(item.allStatuses),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('${item.divisi} • ${item.submittedBy} • ${item.tanggal}',
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                    const SizedBox(height: 20),
                    Text('Rp ${_fmt(item.totalRealisasi)}',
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
                          _detailRow('Kode Item', item.kodeItem.isEmpty ? 'Non-RAB' : item.kodeItem),
                          const Divider(height: 16),
                          _detailRow('Divisi', item.divisi),
                          const Divider(height: 16),
                          _detailRow('Qty Diajukan', '${item.qtyDiajukan.toInt()} ${item.qtyUnit}'),
                          const Divider(height: 16),
                          _detailRow('Qty Sisa Saat Ini', '${item.qtySisaSaatIni.toInt()} ${item.qtyUnit}'),
                          const Divider(height: 16),
                          _detailRow('Harga RAB', item.hargaRAB > 0 ? 'Rp ${_fmt(item.hargaRAB)}' : '-'),
                          const Divider(height: 16),
                          _detailRow('Harga Realisasi', 'Rp ${_fmt(item.hargaRealisasi)}'),
                          const Divider(height: 16),
                          _detailRow('Total Realisasi', 'Rp ${_fmt(item.totalRealisasi)}'),
                          const Divider(height: 16),
                          _detailRow('Attachment', item.hasAttachment ? '✅ Ada' : '❌ Tidak Ada'),
                          const Divider(height: 16),
                          _detailRow('Submitted by', item.submittedBy),
                          const Divider(height: 16),
                          _detailRow('Approval ID', item.approvalId),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildWorkflowTracker(item.currentStep),
                    if (item.status == 'Pending') ...[
                      const SizedBox(height: 8),
                      _buildApprovalActions(item),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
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
                  color: AppColors.textPrimary)),
        ),
      ],
    );
  }

  (Color, Color) _getStatusStyle(String status) {
    return switch (status) {
      'Pending' => (AppColors.warningLight, AppColors.warning),
      'Approved' => (AppColors.successLight, AppColors.success),
      'Rejected' => (AppColors.dangerLight, AppColors.danger),
      'Revision' => (AppColors.purpleLight, AppColors.purple),
      _ => (AppColors.surfaceVariant, AppColors.textMuted),
    };
  }

  Color _priorityColor(String p) => switch (p) {
        'critical' => AppColors.danger,
        'high' => AppColors.orange,
        'medium' => AppColors.warning,
        _ => AppColors.info,
      };

  String _fmt(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)} jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)} rb';
    return v.toStringAsFixed(0);
  }
}
