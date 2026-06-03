import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../data/app_dummy_state.dart';

class CashBookScreen extends StatefulWidget {
  const CashBookScreen({super.key});
  @override
  State<CashBookScreen> createState() => _CashBookScreenState();
}

class _CashBookScreenState extends State<CashBookScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFilter = 'Semua';
  final _searchController = TextEditingController();

  // Seed entries (always visible)
  static final List<_TxEntry> _seedEntries = [
    _TxEntry('Kas Utama', 'Saldo Awal', 250000000, true, '12 Mei 2026', StatusType.sesuai),
    _TxEntry('Kas Operasional', 'Pembayaran Vendor', 45000000, false, '12 Mei 2026', StatusType.sesuai),
    _TxEntry('Kas Project A', 'Saldo', 250000000, true, '11 Mei 2026', null),
    _TxEntry('Kas Petty Cash', 'ATK & Kebutuhan Kantor', 25000000, false, '11 Mei 2026', StatusType.nonRab),
    _TxEntry('Kas Utama', 'Pembayaran Material', 80000000, false, '10 Mei 2026', StatusType.overbudget),
    _TxEntry('Kas Project B', 'Transfer Dana Proyek', 150000000, true, '10 Mei 2026', null),
    _TxEntry('Kas Operasional', 'Biaya Transportasi', 8500000, false, '09 Mei 2026', StatusType.sesuai),
    _TxEntry('Kas Utama', 'Penerimaan Invoice', 200000000, true, '09 Mei 2026', null),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<_TxEntry> get _allEntries {
    final autoEntries = AppDummyState.cashBookEntries.map((a) => _TxEntry(
          a.name,
          a.description,
          a.amount,
          a.isIncome,
          a.date,
          StatusType.sesuai,
          badge: a.badge,
        )).toList();
    return [...autoEntries, ..._seedEntries];
  }

  List<_TxEntry> get _filtered {
    var list = _allEntries;
    if (_selectedFilter == 'Kas Masuk') {
      list = list.where((e) => e.isIncome).toList();
    } else if (_selectedFilter == 'Kas Keluar') {
      list = list.where((e) => !e.isIncome).toList();
    } else if (_selectedFilter == 'Sesuai RAB') {
      list = list.where((e) => e.status == StatusType.sesuai).toList();
    } else if (_selectedFilter == 'Non RAB') {
      list = list.where((e) => e.status == StatusType.nonRab).toList();
    } else if (_selectedFilter == 'Overbudget') {
      list = list.where((e) => e.status == StatusType.overbudget).toList();
    } else if (_selectedFilter == 'RAB Auto') {
      list = list.where((e) => e.badge != null).toList();
    }
    if (_searchController.text.isNotEmpty) {
      final q = _searchController.text.toLowerCase();
      list = list
          .where((e) =>
              e.name.toLowerCase().contains(q) ||
              e.description.toLowerCase().contains(q))
          .toList();
    }
    return list;
  }

  double get _totalMasuk =>
      _allEntries.where((e) => e.isIncome).fold(0, (s, e) => s + e.amount);
  double get _totalKeluar =>
      _allEntries.where((e) => !e.isIncome).fold(0, (s, e) => s + e.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildListView(_filtered),
                _buildListView(
                    _allEntries.where((e) => e.isIncome).toList()),
                _buildListView(
                    _allEntries.where((e) => !e.isIncome).toList()),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded, size: 20),
        label: const Text('Tambah',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        elevation: 2,
      ),
    );
  }

  Widget _buildHeader() {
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
                        Text('Cash Book',
                            style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary)),
                        Text('Semua Buku Kas',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  _iconBtn(Icons.filter_list_rounded, onTap: _showFilterSheet),
                  const SizedBox(width: 8),
                  _iconBtn(Icons.file_download_outlined,
                      onTap: () => _showExportSheet()),
                ],
              ),
            ),
            _buildSummaryRow(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: _buildSearchBar(),
            ),
            _buildFilterChips(),
            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow() {
    final items = [
      ('Total Masuk', _totalMasuk, AppColors.success,
          Icons.arrow_downward_rounded),
      ('Total Keluar', _totalKeluar, AppColors.danger,
          Icons.arrow_upward_rounded),
      ('Saldo Bersih', _totalMasuk - _totalKeluar, AppColors.primary,
          Icons.account_balance_rounded),
    ];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color: AppColors.surfaceVariant,
      child: Row(
        children: items.asMap().entries.map((e) {
          final item = e.value;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: e.key < 2 ? 8 : 0),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: item.$3.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: item.$3.withValues(alpha: 0.2)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(item.$4, size: 11, color: item.$3),
                      const SizedBox(width: 3),
                      Flexible(
                          child: Text(item.$1,
                              style: TextStyle(
                                  fontSize: 10,
                                  color: item.$3,
                                  fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis)),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text('Rp ${_fmt(item.$2)}',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: item.$3)),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Cari transaksi...',
        prefixIcon: const Icon(Icons.search_rounded,
            color: AppColors.textMuted, size: 18),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() {});
                },
                icon: const Icon(Icons.close_rounded,
                    size: 18, color: AppColors.textMuted),
              )
            : null,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    );
  }

  Widget _buildFilterChips() {
    final filters = [
      'Semua',
      'Kas Masuk',
      'Kas Keluar',
      'Sesuai RAB',
      'Non RAB',
      'Overbudget',
      'RAB Auto',
    ];
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primary : AppColors.surface,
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
        labelStyle: const TextStyle(
            fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
        tabs: const [
          Tab(text: 'Semua'),
          Tab(text: 'Kas Masuk'),
          Tab(text: 'Kas Keluar')
        ],
      ),
    );
  }

  Widget _buildListView(List<_TxEntry> entries) {
    if (entries.isEmpty) {
      return _buildEmptyState(
          'Tidak ada transaksi', 'Coba ubah filter pencarian Anda');
    }
    return RefreshIndicator(
      onRefresh: () async => setState(() {}),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        itemCount: entries.length,
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, i) => _buildTxCard(entries[i]),
      ),
    );
  }

  Widget _buildTxCard(_TxEntry e) {
    return GestureDetector(
      onTap: () => _showDetailSheet(context, e),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: e.badge != null
                  ? AppColors.success.withValues(alpha: 0.3)
                  : AppColors.border),
          boxShadow: [AppShadows.subtle],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (e.isIncome ? AppColors.success : AppColors.danger)
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                e.isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color:
                    e.isIncome ? AppColors.success : AppColors.danger,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('${e.description} • ${e.date}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted),
                      overflow: TextOverflow.ellipsis),
                  if (e.status != null || e.badge != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (e.status != null)
                          StatusBadge(
                              label: _statusLabel(e.status!),
                              type: e.status!),
                        if (e.badge != null) ...[
                          if (e.status != null)
                            const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: AppColors.success.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.auto_awesome_rounded,
                                    size: 9, color: AppColors.success),
                                const SizedBox(width: 3),
                                Text('RAB Auto',
                                    style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.success)),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${e.isIncome ? '+' : '-'}Rp ${_fmt(e.amount)}',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: e.isIncome
                          ? AppColors.success
                          : AppColors.danger),
                ),
                const SizedBox(height: 4),
                const Icon(Icons.chevron_right_rounded,
                    size: 16, color: AppColors.textMuted),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String title, String subtitle) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded,
              size: 60, color: AppColors.textMuted.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(title,
              style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 6),
          Text(subtitle,
              style: const TextStyle(
                  fontSize: 13, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.textSecondary),
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)} jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)} rb';
    return v.toStringAsFixed(0);
  }

  String _statusLabel(StatusType t) => switch (t) {
        StatusType.sesuai => 'Sesuai RAB',
        StatusType.nonRab => 'Non RAB',
        StatusType.overbudget => 'Overbudget',
        StatusType.pending => 'Pending',
        _ => '',
      };

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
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
            const Text('Filter Transaksi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 20),
            const Text('Periode',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: ['Hari Ini', 'Minggu Ini', 'Bulan Ini', 'Bulan Lalu', 'Tahun Ini']
                  .map((p) => GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          setState(() {});
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Filter periode: $p'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(p,
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary)),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() => _selectedFilter = 'Semua');
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Reset',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: const Text('Terapkan'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showExportSheet() {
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
          children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('Export CashBook',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(
                '${_seedEntries.length} transaksi akan di-export',
                style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 20),
            _exportBtn(Icons.picture_as_pdf_rounded, 'Export PDF',
                'cashbook_report_2026.pdf', AppColors.danger),
            const SizedBox(height: 10),
            _exportBtn(Icons.table_chart_rounded, 'Export Excel',
                'cashbook_report_2026.xlsx', AppColors.success),
            const SizedBox(height: 10),
            _exportBtn(Icons.share_rounded, 'Share / WhatsApp',
                'Bagikan laporan', AppColors.info),
          ],
        ),
      ),
    );
  }

  Widget _exportBtn(
      IconData icon, String label, String filename, Color color) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        _showExportProgress(filename);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  Text(filename,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  void _showExportProgress(String filename) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Membuat file...'),
          ],
        ),
      ),
    );
    Future.delayed(const Duration(seconds: 1), () {
      Navigator.pop(context);
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.success),
              SizedBox(width: 10),
              Text('Export Berhasil',
                  style: TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.insert_drive_file_rounded,
                        color: AppColors.success, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(filename,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                          const Text('Berhasil dibuat',
                              style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted)),
                        ],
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
    });
  }

  void _showDetailSheet(BuildContext context, _TxEntry e) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
                child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: (e.isIncome ? AppColors.success : AppColors.danger)
                    .withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                e.isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: e.isIncome ? AppColors.success : AppColors.danger,
                size: 28,
              ),
            ),
            const SizedBox(height: 12),
            Text(e.name,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800),
                textAlign: TextAlign.center),
            const SizedBox(height: 4),
            Text(e.date,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textMuted)),
            if (e.badge != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.successLight,
                  borderRadius: BorderRadius.circular(8),
                  border:
                      Border.all(color: AppColors.success.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome_rounded,
                        size: 12, color: AppColors.success),
                    const SizedBox(width: 6),
                    Text(e.badge!,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.success,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              '${e.isIncome ? '+' : '-'}Rp ${_fmt(e.amount)}',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: e.isIncome ? AppColors.success : AppColors.danger,
                  letterSpacing: -1),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                children: [
                  _detailRow('Keterangan', e.description),
                  const Divider(height: 16),
                  _detailRow(
                      'Kategori', e.isIncome ? 'Kas Masuk' : 'Kas Keluar'),
                  if (e.status != null) ...[
                    const Divider(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Status',
                            style: TextStyle(
                                fontSize: 13, color: AppColors.textMuted)),
                        StatusBadge(
                            label: _statusLabel(e.status!),
                            type: e.status!),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Mode edit dibuka'),
                            behavior: SnackBarBehavior.floating),
                      );
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Edit'),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.border),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _showExportProgress(
                          'tx_${e.name.replaceAll(' ', '_')}.pdf');
                    },
                    icon: const Icon(Icons.print_outlined, size: 16),
                    label: const Text('Cetak'),
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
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
        Text(value,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary)),
      ],
    );
  }

  void _showAddSheet(BuildContext context) {
    bool isIncome = false;
    final amountCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final nameCtrl = TextEditingController();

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
                const Text('Tambah Transaksi',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => isIncome = false),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: !isIncome
                                ? AppColors.danger
                                : AppColors.surfaceVariant,
                            borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(12)),
                            border: Border.all(
                                color: !isIncome
                                    ? AppColors.danger
                                    : AppColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.arrow_upward_rounded,
                                  size: 16,
                                  color: !isIncome
                                      ? Colors.white
                                      : AppColors.textMuted),
                              const SizedBox(width: 6),
                              Text('Kas Keluar',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: !isIncome
                                          ? Colors.white
                                          : AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setModalState(() => isIncome = true),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: isIncome
                                ? AppColors.success
                                : AppColors.surfaceVariant,
                            borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(12)),
                            border: Border.all(
                                color: isIncome
                                    ? AppColors.success
                                    : AppColors.border),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.arrow_downward_rounded,
                                  size: 16,
                                  color: isIncome
                                      ? Colors.white
                                      : AppColors.textMuted),
                              const SizedBox(width: 6),
                              Text('Kas Masuk',
                                  style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: isIncome
                                          ? Colors.white
                                          : AppColors.textMuted)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Nama Akun / Buku Kas'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Nominal', prefixText: 'Rp '),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Keterangan'),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      final amount = double.tryParse(
                              amountCtrl.text.replaceAll('.', '')) ??
                          0;
                      if (amount <= 0 || nameCtrl.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Lengkapi nama akun dan nominal'),
                              behavior: SnackBarBehavior.floating),
                        );
                        return;
                      }
                      AppDummyState.cashBookEntries.insert(
                        0,
                        AppCashBookEntry(
                          id:
                              'CB-MAN-${DateTime.now().millisecondsSinceEpoch}',
                          name: nameCtrl.text,
                          description: descCtrl.text.isEmpty
                              ? 'Manual entry'
                              : descCtrl.text,
                          category:
                              isIncome ? 'Kas Masuk' : 'Kas Keluar',
                          amount: amount,
                          isIncome: isIncome,
                          date: AppDummyState.todayLabel(),
                        ),
                      );
                      Navigator.pop(context);
                      setState(() {});
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                              'Transaksi ${isIncome ? 'masuk' : 'keluar'} berhasil ditambahkan'),
                          backgroundColor: isIncome
                              ? AppColors.success
                              : AppColors.danger,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          isIncome ? AppColors.success : AppColors.danger,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                        isIncome
                            ? 'Simpan Kas Masuk'
                            : 'Simpan Kas Keluar',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TxEntry {
  final String name, description, date;
  final double amount;
  final bool isIncome;
  final StatusType? status;
  final String? badge;
  const _TxEntry(this.name, this.description, this.amount, this.isIncome,
      this.date, this.status,
      {this.badge});
}
