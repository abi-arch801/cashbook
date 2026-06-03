import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../data/app_dummy_state.dart';
import 'rab_detail_screen.dart';

class DivisionRabDetailScreen extends StatefulWidget {
  final String divCode;
  final String divName;

  const DivisionRabDetailScreen({
    super.key,
    required this.divCode,
    required this.divName,
  });

  @override
  State<DivisionRabDetailScreen> createState() =>
      _DivisionRabDetailScreenState();
}

class _DivisionRabDetailScreenState extends State<DivisionRabDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<AppRabItem> get _items => AppDummyState.rabItems
      .where((i) => i.divCode == widget.divCode)
      .toList();

  List<AppApprovalItem> get _approvals => AppDummyState.approvals
      .where((a) => a.kodeDivisi == widget.divCode)
      .toList();

  List<AppHistoryEntry> get _history => AppDummyState.history
      .where((h) => _items.any((i) => i.itemCode == h.kodeItem))
      .toList();

  bool _isOverQty(AppRabItem item) => item.qtySisa < 0;

  bool _isAlmostEmpty(AppRabItem item) =>
      item.qtySisa >= 0 && item.qtySisa <= item.qtyAwal * 0.2;

  bool _isSafe(AppRabItem item) => !_isOverQty(item) && !_isAlmostEmpty(item);

  Color _statusColor(AppRabItem item) {
    if (_isOverQty(item)) return AppColors.danger;
    if (_isAlmostEmpty(item)) return AppColors.warning;
    return AppColors.success;
  }

  String _statusLabel(AppRabItem item) {
    if (_isOverQty(item)) return 'Over Qty';
    if (_isAlmostEmpty(item)) return 'Hampir Habis';
    return 'Aman';
  }

  @override
  Widget build(BuildContext context) {
    final items = _items;

    final totalRab = items.fold<double>(0.0, (s, i) => s + i.totalRab);
final totalReal = AppDummyState.history
    .where((h) =>
        items.any((i) => i.itemCode == h.kodeItem) &&
        h.status == 'Approved')
    .fold<double>(0.0, (s, h) => s + h.total);

    final double pct = totalRab > 0
        ? (totalReal / totalRab).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final pctColor = pct > 0.9
        ? AppColors.danger
        : pct > 0.7
            ? AppColors.warning
            : AppColors.success;

    final overCount = items.where(_isOverQty).length;
    final pendingCount =
        _approvals.where((a) => a.status == 'Pending').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            color: AppColors.navy,
            child: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 16, 0),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(
                            Icons.arrow_back_rounded,
                            color: Colors.white,
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.divCode,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.white60,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                widget.divName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${items.length} Item',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Row(
                      children: [
                        _kpi('Total RAB', 'Rp ${_fmt(totalRab)}'),
                        _kpiDiv(),
                        _kpi('Realisasi', 'Rp ${_fmt(totalReal)}'),
                        _kpiDiv(),
                        _kpi(
                          'Sisa',
                          'Rp ${_fmt((totalRab - totalReal).abs())}',
                          color: totalReal > totalRab
                              ? const Color(0xFFFF8A8A)
                              : const Color(0xFF86EFAC),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                            value: pct,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.15),
                            valueColor:
                                AlwaysStoppedAnimation<Color>(pctColor),
                            minHeight: 7,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${(pct * 100).toStringAsFixed(1)}% budget terpakai',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white60,
                              ),
                            ),
                            Row(
                              children: [
                                _smallBadge('$overCount Over', Colors.red),
                                const SizedBox(width: 4),
                                _smallBadge(
                                  '$pendingCount Pending',
                                  Colors.orange,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    indicatorColor: Colors.white,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white54,
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Item RAB'),
                      Tab(text: 'Realisasi'),
                      Tab(text: 'Approval'),
                      Tab(text: 'History'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(
                  items: _items,
                  approvals: _approvals,
                  history: _history,
                ),
                _ItemRabTab(
                  items: _items,
                  divCode: widget.divCode,
                  divName: widget.divName,
                ),
                _RealisasiTab(items: _items),
                _ApprovalTab(approvals: _approvals),
                _HistoryTab(history: _history),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpi(String label, String value, {Color? color}) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color ?? Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: Colors.white60),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _kpiDiv() {
    return Container(
      width: 1,
      height: 28,
      color: Colors.white24,
      margin: const EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Widget _smallBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color.withValues(alpha: 0.9),
        ),
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

class _OverviewTab extends StatelessWidget {
  final List<AppRabItem> items;
  final List<AppApprovalItem> approvals;
  final List<AppHistoryEntry> history;

  const _OverviewTab({
    required this.items,
    required this.approvals,
    required this.history,
  });

  bool _isOverQty(AppRabItem item) => item.qtySisa < 0;

  bool _isAlmostEmpty(AppRabItem item) =>
      item.qtySisa >= 0 && item.qtySisa <= item.qtyAwal * 0.2;

  bool _isSafe(AppRabItem item) => !_isOverQty(item) && !_isAlmostEmpty(item);

  @override
  Widget build(BuildContext context) {
    final totalRab = items.fold<double>(0.0, (s, i) => s + i.totalRab);
final totalReal = AppDummyState.history
    .where((h) =>
        items.any((i) => i.itemCode == h.kodeItem) &&
        h.status == 'Approved')
    .fold<double>(0.0, (s, h) => s + h.total);
    final totalQtyAwal = items.fold<double>(0.0, (s, i) => s + i.qtyAwal);
    final totalQtyTerpakai =
        items.fold<double>(0.0, (s, i) => s + i.qtyTerpakai);

    final aman = items.where(_isSafe).length;
    final hampir = items.where(_isAlmostEmpty).length;
    final overQty = items.where(_isOverQty).length;
    final pendingApproval =
        approvals.where((a) => a.status == 'Pending').length;

    final double pctBudget = totalRab > 0
        ? (totalReal / totalRab).clamp(0.0, 1.2).toDouble()
        : 0.0;

    final double pctQty = totalQtyAwal > 0
        ? (totalQtyTerpakai / totalQtyAwal).clamp(0.0, 1.2).toDouble()
        : 0.0;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            _statCard(
              'Total Item',
              '${items.length}',
              Icons.inventory_2_rounded,
              AppColors.primary,
            ),
            _statCard(
              'Total RAB',
              'Rp ${_fmt(totalRab)}',
              Icons.account_balance_wallet_rounded,
              AppColors.navy,
            ),
            _statCard(
              'Realisasi',
              'Rp ${_fmt(totalReal)}',
              Icons.receipt_long_rounded,
              AppColors.warning,
            ),
            _statCard(
              'Sisa Budget',
              'Rp ${_fmt((totalRab - totalReal).abs())}',
              Icons.savings_rounded,
              totalReal > totalRab ? AppColors.danger : AppColors.success,
            ),
          ],
        ),
        const SizedBox(height: 16),
        _progressCard(
          'Progress Budget',
          pctBudget,
          'Rp ${_fmt(totalReal)}',
          'dari Rp ${_fmt(totalRab)}',
        ),
        const SizedBox(height: 10),
        _progressCard(
          'Progress Qty',
          pctQty,
          '${totalQtyTerpakai.toInt()} unit',
          'dari ${totalQtyAwal.toInt()} unit',
        ),
        const SizedBox(height: 16),
        const Text(
          'Status Item RAB',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 2.2,
          children: [
            _statusCard(
              'Aman',
              '$aman',
              AppColors.success,
              Icons.check_circle_rounded,
            ),
            _statusCard(
              'Hampir Habis',
              '$hampir',
              AppColors.warning,
              Icons.warning_rounded,
            ),
            _statusCard(
              'Over Qty',
              '$overQty',
              AppColors.danger,
              Icons.error_rounded,
            ),
            _statusCard(
              'Pending',
              '$pendingApproval',
              AppColors.orange,
              Icons.pending_rounded,
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (history.isNotEmpty) ...[
          const Text(
            'Aktivitas Terbaru',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          ...history.take(5).map((h) {
            final color =
                h.status == 'Approved' ? AppColors.success : AppColors.danger;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      h.status == 'Approved'
                          ? Icons.check_rounded
                          : Icons.close_rounded,
                      color: color,
                      size: 14,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          h.namaItem,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${h.qty.toInt()} ${h.qtyUnit} — Rp ${_fmt(h.total)} • ${h.tanggal}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      h.status,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 14, color: color),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 9,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _progressCard(String label, double pct, String used, String total) {
    final color = pct > 0.9
        ? AppColors.danger
        : pct > 0.7
            ? AppColors.warning
            : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '${(pct * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: LinearProgressIndicator(
              value: pct.clamp(0.0, 1.0).toDouble(),
              backgroundColor: color.withValues(alpha: 0.1),
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                used,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                total,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusCard(
    String label,
    String count,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

class _ItemRabTab extends StatelessWidget {
  final List<AppRabItem> items;
  final String divCode;
  final String divName;

  const _ItemRabTab({
    required this.items,
    required this.divCode,
    required this.divName,
  });

  void _showItemDetail(BuildContext context, AppRabItem item) {
    final totalRealisasi = AppDummyState.history
        .where((h) => h.kodeItem == item.itemCode && h.status == 'Approved')
        .fold<double>(0.0, (s, h) => s + h.total);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          builder: (_, controller) {
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: ListView(
                controller: controller,
                children: [
                  Text(
                    item.itemName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.itemCode,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _detailRow('Divisi', item.divName),
                  _detailRow('Kode Divisi', item.divCode),
                  _detailRow('Qty Awal', '${item.qtyAwal.toInt()} ${item.unit}'),
                  _detailRow('Terpakai', '${item.qtyTerpakai.toInt()} ${item.unit}'),
                  _detailRow('Sisa', '${item.qtySisa.toInt()} ${item.unit}'),
                  _detailRow('Total RAB', 'Rp ${_fmt(item.totalRab)}'),
                  _detailRow('Total Realisasi', 'Rp ${_fmt(totalRealisasi)}'),
                  _detailRow(
                    'Sisa Budget',
                    'Rp ${_fmt((item.totalRab - totalRealisasi).abs())}',
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
Widget _detailRow(String label, String value) {
  return Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    ),
  );
}



  bool _isOverQty(AppRabItem item) => item.qtySisa < 0;

  bool _isAlmostEmpty(AppRabItem item) =>
      item.qtySisa >= 0 && item.qtySisa <= item.qtyAwal * 0.2;

  Color _statusColor(AppRabItem item) {
    if (_isOverQty(item)) return AppColors.danger;
    if (_isAlmostEmpty(item)) return AppColors.warning;
    return AppColors.success;
  }

  String _statusLabel(AppRabItem item) {
    if (_isOverQty(item)) return 'Over Qty';
    if (_isAlmostEmpty(item)) return 'Hampir Habis';
    return 'Aman';
  }

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada item RAB di divisi ini',
          style: TextStyle(color: AppColors.textMuted),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) => _buildItemCard(context, items[i]),
    );
  }

  Widget _buildItemCard(BuildContext context, AppRabItem item) {
    final totalRealisasi = AppDummyState.history
    .where((h) => h.kodeItem == item.itemCode && h.status == 'Approved')
    .fold<double>(0.0, (s, h) => s + h.total);
    final pct = item.pctPemakaian;
    final statusColor = _statusColor(item);
    final statusLabel = _statusLabel(item);

    return GestureDetector(
      onTap: () => _showItemDetail(context, item),
      
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _isOverQty(item)
                ? AppColors.danger.withValues(alpha: 0.3)
                : AppColors.border,
          ),
          boxShadow: [AppShadows.subtle],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: item.itemCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Kode ${item.itemCode} disalin'),
                        backgroundColor: AppColors.success,
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Text(
                      item.itemCode,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.itemName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (item.hasPendingApproval) ...[
                  _chip('Pending', AppColors.orange),
                  const SizedBox(width: 4),
                ],
                _chip(statusLabel, statusColor),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _cell(
                  'Qty Awal',
                  '${item.qtyAwal.toInt()} ${item.unit}',
                  AppColors.textPrimary,
                ),
                _cell(
                  'Terpakai',
                  '${item.qtyTerpakai.toInt()} ${item.unit}',
                  AppColors.warning,
                ),
                _cell(
                  'Sisa',
                  '${item.qtySisa.toInt()} ${item.unit}',
                  item.qtySisa < 0 ? AppColors.danger : AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _cell(
                  'Total RAB',
                  'Rp ${_fmt(item.totalRab)}',
                  AppColors.textPrimary,
                ),
                _cell(
  'Realisasi',
  'Rp ${_fmt(totalRealisasi)}',
  AppColors.primary,
),
                _cell(
                  'Sisa Budget',
                  'Rp ${_fmt(item.sisaBudget.abs())}',
                  item.sisaBudget < 0 ? AppColors.danger : AppColors.success,
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct.clamp(0.0, 1.0).toDouble(),
                backgroundColor: statusColor.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${(pct * 100).toStringAsFixed(0)}% terpakai',
                  style: TextStyle(
                    fontSize: 10,
                    color: statusColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Row(
                  children: [
                    Icon(
                      Icons.open_in_new_rounded,
                      size: 11,
                      color: AppColors.textMuted,
                    ),
                    SizedBox(width: 3),
                    Text(
                      'Detail',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _cell(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

class _RealisasiTab extends StatelessWidget {
  final List<AppRabItem> items;

  const _RealisasiTab({required this.items});

  @override
  Widget build(BuildContext context) {
    final allHistory = AppDummyState.history
        .where((h) => items.any((i) => i.itemCode == h.kodeItem))
        .toList();

    if (allHistory.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 48,
              color: AppColors.textMuted.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum ada realisasi di divisi ini',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    final total = allHistory
        .where((h) => h.status == 'Approved')
        .fold<double>(0.0, (s, h) => s + h.total);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.navy],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.receipt_long_rounded,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Total Realisasi Approved: Rp ${_fmt(total)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${allHistory.length}x transaksi',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        ...allHistory.map((h) {
          final color =
              h.status == 'Approved' ? AppColors.success : AppColors.danger;

          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
              boxShadow: [AppShadows.subtle],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            h.namaItem,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          Text(
                            h.kodeItem,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: color.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        h.status,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: color,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _cell('Qty', '${h.qty.toInt()} ${h.qtyUnit}'),
                    _cell('Harga', 'Rp ${_fmt(h.hargaRealisasi)}'),
                    _cell('Total', 'Rp ${_fmt(h.total)}'),
                    _cell('Tanggal', h.tanggal),
                  ],
                ),
                if (h.status == 'Rejected' && h.alasanReject != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.dangerLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_rounded,
                          size: 12,
                          color: AppColors.danger,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Alasan: ${h.alasanReject}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _cell(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

class _ApprovalTab extends StatefulWidget {
  final List<AppApprovalItem> approvals;

  const _ApprovalTab({required this.approvals});

  @override
  State<_ApprovalTab> createState() => _ApprovalTabState();
}

class _ApprovalTabState extends State<_ApprovalTab> {
  List<AppApprovalItem> get _approvals => widget.approvals;

  void _handleApprove(AppApprovalItem item) {
    final ok = AppDummyState.approveItem(item);

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Approval sudah diproses sebelumnya'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${item.namaItem} disetujui — CashBook & Qty RAB diperbarui',
        ),
        backgroundColor: AppColors.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showRejectDialog(AppApprovalItem item) {
    final reasonCtrl = TextEditingController();
    String? errorText;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialog) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Tolak Approval',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${item.namaItem} — Rp ${_fmt(item.totalRealisasi)}',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Alasan Penolakan *',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: reasonCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Jelaskan alasan penolakan...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      errorText: errorText,
                    ),
                    onChanged: (_) {
                      if (errorText != null) {
                        setDialog(() => errorText = null);
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (reasonCtrl.text.trim().isEmpty) {
                      setDialog(() {
                        errorText = 'Alasan reject wajib diisi.';
                      });
                      return;
                    }

                    Navigator.pop(ctx);

                    final ok = AppDummyState.rejectItem(
                      item,
                      reasonCtrl.text.trim(),
                    );

                    if (!ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Approval sudah diproses sebelumnya'),
                          backgroundColor: AppColors.warning,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                      return;
                    }

                    setState(() {});

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Ditolak — Qty Sisa RAB tidak berubah'),
                        backgroundColor: AppColors.danger,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.danger,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Tolak'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_approvals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.check_circle_outline_rounded,
              size: 48,
              color: AppColors.textMuted.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tidak ada approval di divisi ini',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    final pending = _approvals.where((a) => a.status == 'Pending').toList();
    final done = _approvals.where((a) => a.status != 'Pending').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        if (pending.isNotEmpty) ...[
          _sectionHeader('Menunggu Approval (${pending.length})', AppColors.warning),
          ...pending.map((a) => _buildCard(a, isPending: true)),
          const SizedBox(height: 16),
        ],
        if (done.isNotEmpty) ...[
          _sectionHeader('Riwayat (${done.length})', AppColors.textMuted),
          ...done.map((a) => _buildCard(a, isPending: false)),
        ],
      ],
    );
  }

  Widget _sectionHeader(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildCard(AppApprovalItem a, {required bool isPending}) {
    final color = a.status == 'Approved'
        ? AppColors.success
        : a.status == 'Rejected'
            ? AppColors.danger
            : AppColors.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.25)),
        boxShadow: [AppShadows.subtle],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.namaItem,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color.withValues(alpha: 0.3)),
                ),
                child: Text(
                  a.status,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${a.approvalId} • ${a.tanggal}',
            style: const TextStyle(
              fontSize: 10,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _aCell('Qty', '${a.qtyDiajukan.toInt()} ${a.qtyUnit}'),
              _aCell('Harga', 'Rp ${_fmt(a.hargaRealisasi)}'),
              _aCell('Total', 'Rp ${_fmt(a.totalRealisasi)}'),
            ],
          ),
          if (a.extraStatuses.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: a.extraStatuses.map((s) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    s,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          if (a.status == 'Rejected' && a.rejectReason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.dangerLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Alasan: ${a.rejectReason}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.danger,
                ),
              ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showRejectDialog(a),
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 14,
                      color: AppColors.danger,
                    ),
                    label: const Text(
                      'Tolak',
                      style: TextStyle(color: AppColors.danger),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      side: BorderSide(
                        color: AppColors.danger.withValues(alpha: 0.5),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: () => _handleApprove(a),
                    icon: const Icon(Icons.check_rounded, size: 14),
                    label: const Text('Setujui'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      backgroundColor: AppColors.success,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _aCell(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

class _HistoryTab extends StatelessWidget {
  final List<AppHistoryEntry> history;

  const _HistoryTab({required this.history});

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_rounded,
              size: 48,
              color: AppColors.textMuted.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum ada riwayat aktivitas',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: history.length,
      itemBuilder: (_, i) {
        final h = history[i];
        final color =
            h.status == 'Approved' ? AppColors.success : AppColors.danger;
        final isLast = i == history.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: color.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          h.status == 'Approved'
                              ? Icons.check_rounded
                              : Icons.close_rounded,
                          size: 12,
                          color: color,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: AppColors.divider,
                          margin: const EdgeInsets.symmetric(vertical: 2),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              h.status,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: color,
                              ),
                            ),
                          ),
                          const Spacer(),
                          Text(
                            h.tanggal,
                            style: const TextStyle(
                              fontSize: 9,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        h.namaItem,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${h.qty.toInt()} ${h.qtyUnit} — Rp ${_fmt(h.total)}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (h.alasanReject != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Alasan: ${h.alasanReject}',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.danger,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}