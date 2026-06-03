import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import 'rab_detail_screen.dart';
import '../data/app_dummy_state.dart';
import 'full_rab_screen.dart';
import 'division_rab_detail_screen.dart';

class RabScreen extends StatefulWidget {
  const RabScreen({super.key});
  @override
  State<RabScreen> createState() => _RabScreenState();
}

class _RabScreenState extends State<RabScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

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
              children: const [
                MasterRabTab(),
                RealisasiRabTab(),
                MonitoringTab(),
                ImportExcelTab(),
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
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('RAB Live Monitor',
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary)),
                    Text('Rencana Anggaran Biaya • Realtime',
                        style: TextStyle(
                            fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FullRabScreen())),
                icon: const Icon(Icons.open_in_new_rounded, color: AppColors.primary, size: 20),
                tooltip: 'Full RAB Data',
              ),
              _liveChip(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _liveChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.successLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.success.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: const BoxDecoration(
                color: AppColors.success, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          const Text('LIVE',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: AppColors.success,
                  letterSpacing: 1)),
        ],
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
        indicatorWeight: 2.5,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        labelStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
        tabs: const [
          Tab(text: 'Master RAB'),
          Tab(text: 'Realisasi'),
          Tab(text: 'Monitoring'),
          Tab(text: 'Import Excel'),
        ],
      ),
    );
  }
}

// ============================================================
//  SHARED DATA MODEL
// ============================================================
class RabItemData {
  final String divCode;
  final String divName;
  final String itemCode;
  final String itemName;
  final String category;
  final String unit;
  final double qtyAwal;
  double qtyTerpakai;
  final double hargaSatuan;
  RabQtyStatus qtyStatus;
  bool get hasPendingApproval => AppDummyState.approvals
      .any((a) => a.kodeItem == itemCode && a.status == 'Pending');
  int get pendingCount => AppDummyState.approvals
      .where((a) => a.kodeItem == itemCode && a.status == 'Pending')
      .length;
  String? generatedCode;

  RabItemData({
    required this.divCode,
    required this.divName,
    required this.itemCode,
    required this.itemName,
    required this.category,
    required this.unit,
    required this.qtyAwal,
    this.qtyTerpakai = 0,
    required this.hargaSatuan,
    this.qtyStatus = RabQtyStatus.aman,
    this.generatedCode,
  });

  double get qtySisa => qtyAwal - qtyTerpakai;
  double get pctPemakaian =>
      qtyAwal > 0 ? (qtyTerpakai / qtyAwal).clamp(0.0, 1.2).toDouble() : 0.0;
  double get totalRab => qtyAwal * hargaSatuan;
  double get totalRealisasi => AppDummyState.history
      .where((h) => h.kodeItem == itemCode && h.status == 'Approved')
      .fold<double>(0.0, (sum, h) => sum + h.total);
  double get sisaBudget => totalRab - totalRealisasi;

  void updateStatus() {
    if (qtyTerpakai > qtyAwal) {
      qtyStatus = RabQtyStatus.overQty;
    } else if (qtySisa / qtyAwal < 0.15) {
      qtyStatus = RabQtyStatus.hampirHabis;
    } else {
      qtyStatus = RabQtyStatus.aman;
    }
    // Pending approval tidak lagi menimpa status utama agar Over Qty/Hampir Habis tetap terbaca.
  }
}

enum RabQtyStatus {
  aman,
  hampirHabis,
  overQty,
  overbudget,
  nonRab,
  pendingApproval,
  approved,
  rejected
}

// RabState — computed gateway ke AppDummyState.rabItems (single source of truth)
class RabState {
  // items adalah computed getter — selalu sinkron dengan AppDummyState.rabItems
  static List<RabItemData> get items {
    return AppDummyState.rabItems.map((r) {
      final item = RabItemData(
        divCode: r.divCode,
        divName: r.divName,
        itemCode: r.itemCode,
        itemName: r.itemName,
        category: r.category,
        unit: r.unit,
        qtyAwal: r.qtyAwal,
        qtyTerpakai: r.qtyTerpakai,
        hargaSatuan: r.hargaSatuan,
        generatedCode: r.generatedCode,
      );
      item.updateStatus();
      return item;
    }).toList();
  }

  static List<String> get divisions =>
      AppDummyState.divCodes.map((c) => '$c — ${AppDummyState.divNameFromCode(c)}').toList();

  static int get nextDivNum {
    if (AppDummyState.rabItems.isEmpty) return 1;
    final nums = AppDummyState.rabItems.map((i) {
      final m = RegExp(r'DIV-(\d+)').firstMatch(i.divCode);
      return m != null ? int.tryParse(m.group(1)!) ?? 0 : 0;
    }).toList();
    return nums.fold(0, (a, b) => a > b ? a : b) + 1;
  }

  static int nextItemNum(String divCode) {
    final divItems = AppDummyState.rabItems.where((i) => i.divCode == divCode).toList();
    if (divItems.isEmpty) return 1;
    final nums = divItems.map((i) {
      // Fix: pakai r'ITM-(\d+)$' (end anchor tanpa backslash ganda)
      final m = RegExp(r'ITM-(\d+)$').firstMatch(i.itemCode);
      return m != null ? int.tryParse(m.group(1)!) ?? 0 : 0;
    }).toList();
    return nums.fold(0, (a, b) => a > b ? a : b) + 1;
  }
}

// ============================================================
//  TAB 1: MASTER RAB
// ============================================================
class MasterRabTab extends StatefulWidget {
  const MasterRabTab({super.key});
  @override
  State<MasterRabTab> createState() => _MasterRabTabState();
}

class _MasterRabTabState extends State<MasterRabTab> {
  String _filterDiv = 'Semua';
  String _filterStatus = 'Semua';
  String _sortBy = 'Kode';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<RabItemData> get _filtered {
    var list = RabState.items.toList();
    if (_filterDiv != 'Semua') list = list.where((e) => e.divCode == _filterDiv).toList();
    if (_filterStatus != 'Semua') {
      list = list.where((e) {
        if (_filterStatus == 'Over Qty') return e.qtyStatus == RabQtyStatus.overQty;
        if (_filterStatus == 'Hampir Habis') return e.qtyStatus == RabQtyStatus.hampirHabis;
        if (_filterStatus == 'Aman') return e.qtyStatus == RabQtyStatus.aman;
        return true;
      }).toList();
    }
    final q = _searchCtrl.text.toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((e) =>
          e.itemName.toLowerCase().contains(q) ||
          e.itemCode.toLowerCase().contains(q) ||
          e.divCode.toLowerCase().contains(q)).toList();
    }
    if (_sortBy == 'Nama') list.sort((a, b) => a.itemName.compareTo(b.itemName));
    if (_sortBy == 'Kode') list.sort((a, b) => a.itemCode.compareTo(b.itemCode));
    if (_sortBy == 'Sisa%') list.sort((a, b) => a.pctPemakaian.compareTo(b.pctPemakaian));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSummaryBanner(),
        _buildSearchBar(),
        _buildFilterChips(),
        Expanded(
          child: _filtered.isEmpty ? _buildEmpty() : _buildList(),
        ),
      ],
    );
  }

  Widget _buildSummaryBanner() {
    final items = RabState.items;
    final overQty = items.where((i) => i.qtyStatus == RabQtyStatus.overQty).length;
    final hampir = items.where((i) => i.qtyStatus == RabQtyStatus.hampirHabis).length;
    final pending = items.where((i) => i.hasPendingApproval).length;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      color: AppColors.primarySurface,
      child: Column(
        children: [
          Row(
            children: [
              _sumChip('Total Items', '${items.length}', AppColors.primary),
              _sumChip('Over Qty', '$overQty', AppColors.danger),
              _sumChip('Hampir Habis', '$hampir', AppColors.warning),
              _sumChip('Pending', '$pending', AppColors.orange),
            ],
          ),
          if (overQty > 0 || hampir > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.danger.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.danger.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.warning_rounded, color: AppColors.danger, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '\$overQty item over qty  •  \$hampir item hampir habis  •  \$pending menunggu approval',
                      style: const TextStyle(fontSize: 11, color: AppColors.danger, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FullRabScreen())),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.table_chart_rounded, size: 14, color: AppColors.primary),
                  SizedBox(width: 6),
                  Text('Lihat Full RAB Data', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  SizedBox(width: 4),
                  Icon(Icons.arrow_forward_ios_rounded, size: 11, color: AppColors.primary),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sumChip(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari nama item, kode divisi/item...',
                prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        onPressed: () { _searchCtrl.clear(); setState(() {}); },
                        icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.textMuted))
                    : null,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => _showAddItemSheet(),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.add_rounded, size: 14, color: Colors.white),
                  SizedBox(width: 4),
                  Text('Tambah', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    final divs = ['Semua', 'DIV-001', 'DIV-002', 'DIV-003', 'DIV-004'];
    final statuses = ['Semua', 'Aman', 'Hampir Habis', 'Over Qty'];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        children: [
          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                const Padding(
                  padding: EdgeInsets.only(right: 6, top: 3),
                  child: Text('Divisi:', style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                ),
                ...divs.map((d) => _filterChip(d, _filterDiv == d, () => setState(() => _filterDiv = d), AppColors.primary)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                const Padding(
                  padding: EdgeInsets.only(right: 6, top: 3),
                  child: Text('Status:', style: TextStyle(fontSize: 11, color: AppColors.textMuted, fontWeight: FontWeight.w600)),
                ),
                ...statuses.map((s) {
                  final color = s == 'Over Qty' ? AppColors.danger
                      : s == 'Hampir Habis' ? AppColors.warning
                      : AppColors.primary;
                  return _filterChip(s, _filterStatus == s, () => setState(() => _filterStatus = s), color);
                }),
                const SizedBox(width: 12),
                _sortBtn('Kode'), _sortBtn('Nama'), _sortBtn('Sisa%'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, bool isSelected, VoidCallback onTap, Color color) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? color : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? color : AppColors.border),
        ),
        child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.textSecondary)),
      ),
    );
  }

  Widget _sortBtn(String label) {
    final isSelected = _sortBy == label;
    return GestureDetector(
      onTap: () => setState(() => _sortBy = label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.navy : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? AppColors.navy : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sort_rounded, size: 10, color: isSelected ? Colors.white : AppColors.textMuted),
            const SizedBox(width: 3),
            Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: isSelected ? Colors.white : AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    final items = _filtered;
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) => _buildItemCard(items[i]),
    );
  }

  Widget _buildItemCard(RabItemData item) {
    final pct = item.pctPemakaian;
    final statusColor = _qtyStatusColor(item.qtyStatus);

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => RabDetailScreen(item: item, onUpdate: () => setState(() {}))),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: item.qtyStatus == RabQtyStatus.overQty ? AppColors.danger.withValues(alpha: 0.35)
                : item.qtyStatus == RabQtyStatus.hampirHabis ? AppColors.warning.withValues(alpha: 0.35)
                : AppColors.border,
          ),
          boxShadow: [AppShadows.subtle],
        ),
        child: Column(
          children: [
            // Critical banner
            if (item.qtyStatus == RabQtyStatus.overQty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.error_rounded, size: 12, color: Colors.white),
                    SizedBox(width: 5),
                    Text('OVER QTY — Melebihi sisa RAB', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
              ),
            if (item.qtyStatus == RabQtyStatus.hampirHabis)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_rounded, size: 12, color: Colors.white),
                    SizedBox(width: 5),
                    Text('HAMPIR HABIS — Sisa < 15%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Code badges row
                  Row(
                    children: [
                      _codeBadge(item.divCode, AppColors.primary),
                      const SizedBox(width: 6),
                      _codeBadge(item.itemCode, AppColors.navy),
                      const Spacer(),
                      _qtyStatusBadge(item.qtyStatus),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Name + div
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.itemName,
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                            Text('${item.divName} • ${item.category}',
                                style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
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
                        icon: const Icon(Icons.copy_rounded, size: 16, color: AppColors.textMuted),
                        tooltip: 'Copy kode',
                        constraints: const BoxConstraints(maxWidth: 32, maxHeight: 32),
                        padding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  // Qty tracking row
                  Row(
                    children: [
                      _qtyCell('Qty Awal', '${item.qtyAwal.toInt()} ${item.unit}', AppColors.textPrimary),
                      _qtyCellDivider(),
                      _qtyCell('Terpakai', '${item.qtyTerpakai.toInt()} ${item.unit}', statusColor),
                      _qtyCellDivider(),
                      _qtyCell('Sisa', '${item.qtySisa.toInt()} ${item.unit}', item.qtySisa < 0 ? AppColors.danger : AppColors.success),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Animated progress bar
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Pemakaian Qty',
                                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                                Text('${(pct * 100).toStringAsFixed(1)}%',
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor)),
                              ],
                            ),
                            const SizedBox(height: 5),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: pct.clamp(0.0, 1.0).toDouble()),
                                duration: const Duration(milliseconds: 700),
                                curve: Curves.easeOutCubic,
                                builder: (ctx, value, _) => LinearProgressIndicator(
                                  value: value,
                                  backgroundColor: statusColor.withValues(alpha: 0.1),
                                  valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                                  minHeight: 7,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Budget row
                  Row(
                    children: [
                      Expanded(
                        child: _budgetMini('Total RAB', 'Rp ${_fmt(item.totalRab)}'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _budgetMini('Realisasi', 'Rp ${_fmt(item.totalRealisasi)}'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _budgetMini('Sisa Budget',
                            'Rp ${_fmt(item.sisaBudget.abs())}',
                            color: item.sisaBudget < 0 ? AppColors.danger : AppColors.success),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => RabDetailScreen(item: item, onUpdate: () => setState(() {})))),
                          icon: const Icon(Icons.open_in_new_rounded, size: 13),
                          label: const Text('Detail'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            side: const BorderSide(color: AppColors.border),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: () => _showRealisasiSheet(item),
                          icon: const Icon(Icons.receipt_long_rounded, size: 13),
                          label: const Text('Input Realisasi'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                      ),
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

  Widget _codeBadge(String code, Color color) {
    return GestureDetector(
      onTap: () {
        Clipboard.setData(ClipboardData(text: code));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kode $code disalin'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.qr_code_rounded, size: 10, color: color),
            const SizedBox(width: 3),
            Text(code, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _qtyStatusBadge(RabQtyStatus status) {
    final label = _qtyStatusLabel(status);
    final color = _qtyStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget _qtyCell(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
          const SizedBox(height: 1),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _qtyCellDivider() => Container(width: 1, height: 28, color: AppColors.divider, margin: const EdgeInsets.symmetric(horizontal: 8));

  Widget _budgetMini(String label, String value, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
          Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color ?? AppColors.textPrimary), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.assignment_outlined, size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          const Text('Belum ada data RAB', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('Tambah item atau import dari Excel', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _showAddItemSheet(),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: const Text('Tambah Item RAB'),
          ),
        ],
      ),
    );
  }

  void _showRealisasiSheet(RabItemData item) {
    final qtyCtrl = TextEditingController();
    final hargaCtrl = TextEditingController(text: item.hargaSatuan.toStringAsFixed(0));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: _RealisasiSheet(
            item: item,
            qtyCtrl: qtyCtrl,
            hargaCtrl: hargaCtrl,
            onConfirm: (qty) {
              Navigator.pop(ctx);
              setState(() {
                // Add pending approval to AppDummyState so hasPendingApproval getter returns true
                final harga = double.tryParse(hargaCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? item.hargaSatuan;
                AppDummyState.approvals.insert(0, AppApprovalItem(
                  approvalId: 'APR-${DateTime.now().millisecondsSinceEpoch}',
                  namaItem: 'Realisasi ${item.itemName}',
                  kodeItem: item.itemCode,
                  divisi: item.divName,
                  kodeDivisi: item.divCode,
                  qtyUnit: item.unit,
                  qtyDiajukan: qty,
                  qtySisaSaatIni: item.qtySisa,
                  hargaRAB: item.hargaSatuan,
                  hargaRealisasi: harga,
                  submittedBy: 'Admin User',
                  submittedAvatar: 'A',
                  priority: qty > item.qtySisa ? 'critical' : 'medium',
                  status: 'Pending',
                  currentStep: 0,
                  extraStatuses: qty > item.qtySisa ? ['Over Qty'] : [],
                  tanggal: AppDummyState.nowLabel(),
                ));
                item.updateStatus();
              });
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Realisasi ${qty.toInt()} ${item.unit} menunggu approval — Qty Sisa belum berubah'),
                backgroundColor: AppColors.warning,
                behavior: SnackBarBehavior.floating,
              ));
            },
          ),
        ),
      ),
    );
  }

  void _showAddItemSheet() {
    String selectedDiv = 'DIV-001';
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController();
    final hargaCtrl = TextEditingController();
    final unitCtrl = TextEditingController(text: 'pcs');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final num = RabState.nextItemNum(selectedDiv).toString().padLeft(3, '0');
          final generatedCode = '$selectedDiv-ITM-$num';
          return Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 16),
                  const Text('Tambah Item RAB', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 16),
                  // Auto-generated code display
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 16),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Kode Auto Generated', style: TextStyle(fontSize: 10, color: AppColors.primary)),
                            Text(generatedCode, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.navy)),
                          ],
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: generatedCode));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Kode $generatedCode disalin'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating),
                            );
                          },
                          child: const Icon(Icons.copy_rounded, size: 16, color: AppColors.primary),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Divisi picker
                  const Text('Divisi', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(border: Border.all(color: AppColors.border), borderRadius: BorderRadius.circular(10)),
                    child: DropdownButton<String>(
                      value: selectedDiv,
                      isExpanded: true,
                      underline: const SizedBox(),
                      items: ['DIV-001', 'DIV-002', 'DIV-003', 'DIV-004']
                          .map((d) => DropdownMenuItem(value: d, child: Text(d, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) => setSheet(() => selectedDiv = v!),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Item RAB')),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: qtyCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Qty Awal'))),
                      const SizedBox(width: 10),
                      Expanded(child: TextField(controller: unitCtrl, decoration: const InputDecoration(labelText: 'Satuan'))),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(controller: hargaCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Harga Satuan', prefixText: 'Rp ')),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final name = nameCtrl.text.trim();
                        final qty = double.tryParse(qtyCtrl.text) ?? 0;
                        final harga = double.tryParse(hargaCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                        final unit = unitCtrl.text.trim().isEmpty ? 'pcs' : unitCtrl.text.trim();
                        if (name.isEmpty || qty <= 0 || harga <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                            content: Text('Nama, Qty, dan Harga wajib diisi'),
                            backgroundColor: AppColors.danger,
                            behavior: SnackBarBehavior.floating,
                          ));
                          return;
                        }
                        final divName = AppDummyState.divNameFromCode(selectedDiv);
                        final newCode = AppDummyState.addRabItem(
                          divCode: selectedDiv,
                          divName: divName,
                          itemName: name,
                          category: 'Material',
                          unit: unit,
                          qtyAwal: qty,
                          hargaSatuan: harga,
                        );
                        Navigator.pop(ctx);
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Item $newCode berhasil ditambahkan ke RAB'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating),
                        );
                      },
                      icon: const Icon(Icons.check_rounded, size: 16),
                      label: const Text('Simpan Item RAB'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  String _qtyStatusLabel(RabQtyStatus s) => switch (s) {
        RabQtyStatus.aman => 'Aman',
        RabQtyStatus.hampirHabis => 'Hampir Habis',
        RabQtyStatus.overQty => 'Over Qty',
        RabQtyStatus.overbudget => 'Overbudget',
        RabQtyStatus.nonRab => 'Non-RAB',
        RabQtyStatus.pendingApproval => 'Pending',
        RabQtyStatus.approved => 'Approved',
        RabQtyStatus.rejected => 'Rejected',
      };

  Color _qtyStatusColor(RabQtyStatus s) => switch (s) {
        RabQtyStatus.aman => AppColors.success,
        RabQtyStatus.hampirHabis => AppColors.warning,
        RabQtyStatus.overQty => AppColors.danger,
        RabQtyStatus.overbudget => AppColors.danger,
        RabQtyStatus.nonRab => AppColors.orange,
        RabQtyStatus.pendingApproval => AppColors.warning,
        RabQtyStatus.approved => AppColors.navy,
        RabQtyStatus.rejected => AppColors.danger,
      };

  String _fmt(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

// ============================================================
//  REALISASI INPUT SHEET (shared)
// ============================================================
class _RealisasiSheet extends StatefulWidget {
  final RabItemData item;
  final TextEditingController qtyCtrl;
  final TextEditingController hargaCtrl;
  final void Function(double qty) onConfirm;
  const _RealisasiSheet({required this.item, required this.qtyCtrl, required this.hargaCtrl, required this.onConfirm});
  @override
  State<_RealisasiSheet> createState() => _RealisasiSheetState();
}

class _RealisasiSheetState extends State<_RealisasiSheet> {
  double _qtyInput = 0;
  double _hargaInput = 0;
  bool _isOverQty = false;

  void _onQtyChanged(String v) {
    setState(() {
      _qtyInput = double.tryParse(v) ?? 0;
      _isOverQty = _qtyInput > widget.item.qtySisa;
    });
  }

  void _onHargaChanged(String v) {
    setState(() => _hargaInput = double.tryParse(v) ?? 0);
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final prediksiSisa = item.qtySisa - _qtyInput;
    final hargaDiff = _hargaInput - item.hargaSatuan;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Text('Input Realisasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.navy.withValues(alpha: 0.3))),
                  child: Row(
                    children: [
                      const Icon(Icons.qr_code_rounded, size: 10, color: AppColors.navy),
                      const SizedBox(width: 3),
                      Text(item.itemCode, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.navy)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text('${item.itemName} • ${item.divName}', style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
            const SizedBox(height: 16),

            // Realtime preview box
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _isOverQty ? AppColors.dangerLight : AppColors.primarySurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _isOverQty ? AppColors.danger.withValues(alpha: 0.4) : AppColors.primary.withValues(alpha: 0.2)),
              ),
              child: Column(
                children: [
                  _previewRow('Qty Awal', '${item.qtyAwal.toInt()} ${item.unit}', AppColors.textPrimary),
                  _previewRow('Terpakai Saat Ini', '${item.qtyTerpakai.toInt()} ${item.unit}', AppColors.info),
                  _previewRow('Sisa Saat Ini', '${item.qtySisa.toInt()} ${item.unit}',
                      item.qtySisa < 0 ? AppColors.danger : AppColors.success),
                  if (_qtyInput > 0) ...[
                    const Divider(height: 12),
                    _previewRow('Qty Yang Dipakai', '${_qtyInput.toInt()} ${item.unit}', AppColors.warning,
                        prefix: '▶  '),
                    _previewRow(
                      'Prediksi Sisa',
                      '${prediksiSisa.toInt()} ${item.unit}',
                      prediksiSisa < 0 ? AppColors.danger : AppColors.success,
                      prefix: '▶  ',
                    ),
                    if (_isOverQty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Row(
                          children: [
                            const Icon(Icons.error_rounded, size: 14, color: AppColors.danger),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Qty realisasi melebihi sisa RAB sebesar ${(_qtyInput - item.qtySisa).toInt()} ${item.unit}.',
                                style: const TextStyle(fontSize: 11, color: AppColors.danger, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Inputs
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: widget.qtyCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: _onQtyChanged,
                    decoration: InputDecoration(
                      labelText: 'Qty Realisasi',
                      suffixText: item.unit,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: widget.hargaCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: _onHargaChanged,
                    decoration: InputDecoration(
                      labelText: 'Harga Realisasi',
                      prefixText: 'Rp ',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            if (_hargaInput > 0 && _hargaInput != item.hargaSatuan) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: hargaDiff > 0 ? AppColors.dangerLight : AppColors.successLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(hargaDiff > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                        color: hargaDiff > 0 ? AppColors.danger : AppColors.success, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      'Selisih harga: ${hargaDiff > 0 ? '+' : ''}Rp ${_fmt(hargaDiff.abs())} dari harga RAB',
                      style: TextStyle(fontSize: 11, color: hargaDiff > 0 ? AppColors.danger : AppColors.success, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            // Flow indicator
            Row(
              children: [
                _flowStep('Input', AppColors.primary, true),
                _arrow(),
                _flowStep('Validate', AppColors.info, _qtyInput > 0),
                _arrow(),
                _flowStep('Approval', AppColors.warning, false),
                _arrow(),
                _flowStep('CashBook', AppColors.success, false),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _qtyInput <= 0 ? null : () => widget.onConfirm(_qtyInput),
                icon: Icon(_isOverQty ? Icons.priority_high_rounded : Icons.send_rounded, size: 16),
                label: Text(_isOverQty ? 'Ajukan Approval Khusus (Over Qty)' : 'Kirim ke Approval'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isOverQty ? AppColors.danger : AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _previewRow(String label, String value, Color color, {String prefix = ''}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$prefix$label', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _flowStep(String label, Color color, bool active) {
    return Flexible(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: active ? 0.15 : 0.05),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: active ? 0.4 : 0.1)),
        ),
        child: Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: color.withValues(alpha: active ? 1 : 0.4)), textAlign: TextAlign.center),
      ),
    );
  }

  Widget _arrow() => const Padding(
      padding: EdgeInsets.symmetric(horizontal: 2),
      child: Icon(Icons.arrow_forward_ios_rounded, size: 9, color: AppColors.textMuted));

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

// ============================================================
//  TAB 2: REALISASI RAB
// ============================================================
class RealisasiRabTab extends StatefulWidget {
  const RealisasiRabTab({super.key});
  @override
  State<RealisasiRabTab> createState() => _RealisasiRabTabState();
}

class _RealisasiRabTabState extends State<RealisasiRabTab> {
  final List<_RealisasiEntry> _entries = [
    _RealisasiEntry('Besi Beton', 'DIV-001-ITM-001', 'Operasional', 10, 'batang', 850000, '12 Mei 2026', 'Approved', 85000, 85000),
    _RealisasiEntry('Semen', 'DIV-001-ITM-002', 'Operasional', 30, 'zak', 1860000, '12 Mei 2026', 'Pending', 62000, 65000),
    _RealisasiEntry('Kabel NYM', 'DIV-002-ITM-001', 'Produksi', 100, 'm', 1500000, '11 Mei 2026', 'Over Qty', 15000, 15000),
    _RealisasiEntry('Oli Mesin', 'DIV-003-ITM-001', 'Maintenance', 10, 'liter', 450000, '11 Mei 2026', 'Approved', 45000, 45000),
    _RealisasiEntry('Solar', 'DIV-004-ITM-001', 'Logistik', 200, 'liter', 1700000, '10 Mei 2026', 'Approved', 8500, 8500),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: _entries.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) => _buildCard(_entries[i]),
    );
  }

  Widget _buildCard(_RealisasiEntry e) {
    final statusColor = switch (e.approvalStatus) {
      'Approved' => AppColors.success,
      'Over Qty' => AppColors.danger,
      _ => AppColors.warning,
    };
    final hargaDiff = e.hargaRealisasi - e.hargaRab;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: e.approvalStatus == 'Over Qty' ? AppColors.danger.withValues(alpha: 0.3) : AppColors.border),
        boxShadow: [AppShadows.subtle],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                child: Text(e.itemCode, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.navy)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(e.itemName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: statusColor.withValues(alpha: 0.3))),
                child: Text(e.approvalStatus, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _infoCell('Divisi', e.division),
              _infoCell('Qty', '${e.qty} ${e.unit}'),
              _infoCell('Total', 'Rp ${_fmt(e.total)}'),
            ],
          ),
          if (hargaDiff != 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: hargaDiff > 0 ? AppColors.dangerLight : AppColors.successLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(hargaDiff > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                      color: hargaDiff > 0 ? AppColors.danger : AppColors.success, size: 14),
                  const SizedBox(width: 6),
                  Text(
                    'Selisih harga: ${hargaDiff > 0 ? '+' : ''}Rp ${_fmt(hargaDiff.abs())} dari harga RAB',
                    style: TextStyle(fontSize: 11, color: hargaDiff > 0 ? AppColors.danger : AppColors.success, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ],
          if (e.approvalStatus == 'Approved') ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.success.withValues(alpha: 0.2))),
              child: const Row(
                children: [
                  Icon(Icons.check_circle_rounded, size: 14, color: AppColors.success),
                  SizedBox(width: 6),
                  Text('Transaksi CashBook otomatis dibuat', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 6),
          Text(e.date, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _infoCell(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

// ============================================================
//  TAB 3: MONITORING
// ============================================================
class MonitoringTab extends StatelessWidget {
  const MonitoringTab({super.key});

  @override
  Widget build(BuildContext context) {
    final items = RabState.items;
    final overQty = items.where((i) => i.qtyStatus == RabQtyStatus.overQty).toList();
    final hampir = items.where((i) => i.qtyStatus == RabQtyStatus.hampirHabis).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // RAB Usage summary
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [AppColors.navy, AppColors.primary], begin: Alignment.topLeft, end: Alignment.bottomRight),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('RAB Live Dashboard', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 14),
              Row(
                children: [
                  _stat('Total Item', '${items.length}'),
                  _divider(),
                  _stat('Over Qty', '${overQty.length}'),
                  _divider(),
                  _stat('Hampir Habis', '${hampir.length}'),
                  _divider(),
                  _stat('Pending', '${items.where((i) => i.hasPendingApproval).length}'),
                ],
              ),
              const SizedBox(height: 16),
              Text('Total RAB: Rp ${_fmt(items.fold(0.0, (s, e) => s + e.totalRab))}',
                  style: const TextStyle(fontSize: 12, color: Color(0xBBFFFFFF))),
              const SizedBox(height: 2),
              Text('Total Realisasi: Rp ${_fmt(items.fold(0.0, (s, e) => s + e.totalRealisasi))}',
                  style: const TextStyle(fontSize: 12, color: Color(0xBBFFFFFF))),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (overQty.isNotEmpty) ...[
          _sectionTitle('Over Qty', AppColors.danger, Icons.error_rounded),
          ...overQty.map((i) => _alertCard(i, AppColors.danger,
              'Melebihi sisa RAB ${(i.qtyTerpakai - i.qtyAwal).toInt()} ${i.unit}')),
          const SizedBox(height: 16),
        ],
        if (hampir.isNotEmpty) ...[
          _sectionTitle('Hampir Habis', AppColors.warning, Icons.warning_rounded),
          ...hampir.map((i) => _alertCard(i, AppColors.warning,
              'Sisa ${i.qtySisa.toInt()} ${i.unit} (${(i.pctPemakaian * 100).toStringAsFixed(0)}% terpakai)')),
          const SizedBox(height: 16),
        ],
        _sectionTitle('Semua Item', AppColors.primary, Icons.list_rounded),
        ...items.map((i) => _monitorCard(i)),
      ],
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
          Text(label, style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.6)), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _divider() => Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.2), margin: const EdgeInsets.symmetric(horizontal: 4));

  Widget _sectionTitle(String title, Color color, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _alertCard(RabItemData item, Color color, String desc) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
            child: Icon(Icons.warning_rounded, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(4)), child: Text(item.itemCode, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.navy))),
                  const SizedBox(width: 6),
                  Text(item.itemName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                ]),
                Text(desc, style: TextStyle(fontSize: 11, color: color)),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, size: 18, color: color),
        ],
      ),
    );
  }

  Widget _monitorCard(RabItemData item) {
    final pct = item.pctPemakaian;
    final color = item.qtyStatus == RabQtyStatus.overQty ? AppColors.danger
        : item.qtyStatus == RabQtyStatus.hampirHabis ? AppColors.warning
        : AppColors.success;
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(4)), child: Text(item.divCode, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.primary))),
                    const SizedBox(width: 6),
                    Expanded(child: Text(item.itemName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
              Text('${(pct * 100).toStringAsFixed(1)}%', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: pct.clamp(0.0, 1.0).toDouble()),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (ctx, v, _) => LinearProgressIndicator(value: v, backgroundColor: color.withValues(alpha: 0.1), valueColor: AlwaysStoppedAnimation(color), minHeight: 6),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Sisa: ${item.qtySisa.toInt()} / ${item.qtyAwal.toInt()} ${item.unit}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
              Text('Terpakai: ${item.qtyTerpakai.toInt()} ${item.unit}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
            ],
          ),
        ],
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

// ============================================================
//  TAB 4: IMPORT EXCEL
// ============================================================
class ImportExcelTab extends StatefulWidget {
  const ImportExcelTab({super.key});
  @override
  State<ImportExcelTab> createState() => _ImportExcelTabState();
}

class _ImportExcelTabState extends State<ImportExcelTab> {
  int _step = 0;


  void _downloadTemplateExcel(BuildContext context) async {
    // Simulate brief loading
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(children: [
          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
          SizedBox(width: 12),
          Text('Menyiapkan template...'),
        ]),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.check_circle_rounded, color: AppColors.success),
          SizedBox(width: 10),
          Text('Template Siap', style: TextStyle(fontWeight: FontWeight.w800)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.success.withValues(alpha: 0.3))),
              child: const Row(children: [
                Icon(Icons.insert_drive_file_rounded, color: AppColors.success, size: 24),
                SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('template_rab_cashbook.xlsx', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.success)),
                  SizedBox(height: 2),
                  Text('Format: Nama Item, Kode Divisi, Qty, Harga Satuan, Unit', style: TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                ])),
              ]),
            ),
            const SizedBox(height: 12),
            const Text('Template Excel berhasil disiapkan. Isi kolom dan upload kembali untuk import.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _doImportConfirm() {
    // Generate auto codes and add to RabState.items
    final previewItems = [
      ('DIV-001', 'Besi Beton', 100.0, 'batang', 85000.0),
      ('DIV-001', 'Cat Kayu', 50.0, 'kg', 35000.0),
      ('DIV-005', 'Kabel NYM (Baru)', 200.0, 'm', 15000.0),
    ];
    final divCodeNew = 'DIV-${RabState.nextDivNum.toString().padLeft(3, '0')}';
    for (final p in previewItems) {
      final divCode = p.$1.isEmpty ? divCodeNew : p.$1;
      final itemCode = AppDummyState.generateNextItemCode(divCode);
      final existing = RabState.items.any((i) => i.itemName == p.$2);
      if (!existing) {
        RabState.items.add(RabItemData(
          divCode: divCode,
          divName: divCode == 'DIV-001' ? 'Operasional' : divCode == 'DIV-002' ? 'Produksi' : 'Baru',
          itemCode: itemCode,
          itemName: p.$2,
          category: 'Material',
          unit: p.$4,
          qtyAwal: p.$3,
          qtyTerpakai: 0,
          hargaSatuan: p.$5,
          generatedCode: itemCode,
        ));
      }
    }
    // Also add to AppDummyState.rabItems
    for (final item in RabState.items) {
      final exists = AppDummyState.rabItems.any((r) => r.itemCode == item.itemCode);
      if (!exists) {
        AppDummyState.rabItems.add(AppRabItem(
          divCode: item.divCode,
          divName: item.divName,
          itemCode: item.itemCode,
          itemName: item.itemName,
          category: item.category,
          unit: item.unit,
          qtyAwal: item.qtyAwal,
          qtyTerpakai: 0,
          hargaSatuan: item.hargaSatuan,
        ));
      }
    }
    setState(() => _step = 4);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
      children: [
        _buildStepper(),
        const SizedBox(height: 24),
        if (_step == 0) _buildUpload(),
        if (_step == 1) _buildPreview(),
        if (_step == 2) _buildValidate(),
        if (_step == 3) _buildConfirm(),
        if (_step == 4) _buildDone(),
      ],
    );
  }

  Widget _buildStepper() {
    const steps = ['Upload', 'Preview', 'Validasi', 'Confirm', 'Selesai'];
    return Row(
      children: steps.asMap().entries.map((e) {
        final idx = e.key;
        final isDone = idx < _step;
        final isCurrent = idx == _step;
        final isLast = idx == steps.length - 1;
        final color = isDone ? AppColors.success : isCurrent ? AppColors.primary : AppColors.divider;
        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 26, height: 26,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          child: Center(
                            child: isDone
                                ? const Icon(Icons.check_rounded, size: 14, color: Colors.white)
                                : Text('${idx + 1}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isCurrent ? Colors.white : AppColors.textMuted)),
                          ),
                        ),
                        if (!isLast) Expanded(child: Container(height: 2, color: isDone ? AppColors.success : AppColors.divider)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(e.value, style: TextStyle(fontSize: 9, fontWeight: isCurrent ? FontWeight.w700 : FontWeight.w400, color: isCurrent ? AppColors.primary : isDone ? AppColors.success : AppColors.textMuted), textAlign: TextAlign.center),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildUpload() => Column(
    children: [
      GestureDetector(
        onTap: () => setState(() => _step = 1),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 40),
          decoration: BoxDecoration(
            color: AppColors.primarySurface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
          ),
          child: Column(
            children: [
              Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), shape: BoxShape.circle), child: const Icon(Icons.upload_file_rounded, size: 36, color: AppColors.primary)),
              const SizedBox(height: 16),
              const Text('Upload File Excel RAB', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              const Text('Klik untuk browse file .xlsx/.xls', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
              const SizedBox(height: 12),
              Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(6)), child: const Text('Kode divisi & item kosong akan di-generate otomatis', style: TextStyle(fontSize: 10, color: AppColors.textMuted))),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () => _downloadTemplateExcel(context),
        icon: const Icon(Icons.download_rounded, size: 16),
        label: const Text('Download Template Excel'),
        style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 46), side: const BorderSide(color: AppColors.primary), foregroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    ],
  );

  Widget _buildPreview() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.success.withValues(alpha: 0.3))),
        child: const Row(
          children: [
            Icon(Icons.insert_drive_file_rounded, color: AppColors.success, size: 20),
            SizedBox(width: 10),
            Expanded(child: Text('rab_proyek_2026.xlsx — 12 baris, 3 divisi', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.success))),
          ],
        ),
      ),
      const SizedBox(height: 16),
      const Text('Preview Data', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      const SizedBox(height: 10),
      Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
        child: Column(
          children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), decoration: const BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.vertical(top: Radius.circular(12))),
              child: const Row(children: [
                Expanded(flex: 2, child: Text('Kode Divisi', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary))),
                Expanded(flex: 3, child: Text('Nama Item', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary))),
                Expanded(flex: 2, child: Text('Qty', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary))),
                Expanded(flex: 2, child: Text('Kode Item', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary))),
              ]),
            ),
            ...[
              ('DIV-001', 'Besi Beton', '100 batang', 'AUTO'),
              ('DIV-001', 'Cat Kayu', '50 kg', 'AUTO'),
              ('', 'Kabel NYM', '200 m', 'AUTO'),
            ].map((r) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider))),
              child: Row(
                children: [
                  Expanded(flex: 2, child: Text(r.$1.isEmpty ? '—' : r.$1, style: TextStyle(fontSize: 11, color: r.$1.isEmpty ? AppColors.warning : AppColors.textPrimary))),
                  Expanded(flex: 3, child: Text(r.$2, style: const TextStyle(fontSize: 11))),
                  Expanded(flex: 2, child: Text(r.$3, style: const TextStyle(fontSize: 11))),
                  Expanded(flex: 2, child: Container(padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2), decoration: BoxDecoration(color: AppColors.warning.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)), child: const Text('AUTO', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.warning)))),
                ],
              ),
            )),
          ],
        ),
      ),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: () => setState(() => _step = 2), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Lanjut — Validasi & Generate Kode')),
    ],
  );

  Widget _buildValidate() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Validasi & Auto Code Generator', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
      const SizedBox(height: 12),
      _vItem('Kolom Nama Item', true, null),
      _vItem('Kolom Qty', true, null),
      _vItem('Kolom Harga Satuan', true, null),
      _vItem('Kode Divisi Kosong', false, '1 baris tidak ada kode divisi → akan di-generate: DIV-005'),
      _vItem('Kode Item Kosong', false, '3 baris kode item kosong → auto-generate: DIV-001-ITM-003, DIV-005-ITM-001...'),
      _vItem('Duplikat Kode', false, '0 duplikat ditemukan'),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              Icon(Icons.auto_awesome_rounded, size: 16, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Kode yang akan di-generate otomatis', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
            ]),
            const SizedBox(height: 8),
            ...['DIV-005 — Divisi Baru', 'DIV-001-ITM-003', 'DIV-005-ITM-001'].map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  const Icon(Icons.auto_fix_high_rounded, size: 12, color: AppColors.info),
                  const SizedBox(width: 6),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: AppColors.navy.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(4)), child: Text(c, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.navy))),
                ],
              ),
            )),
          ],
        ),
      ),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: () => setState(() => _step = 3), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Lanjut — Konfirmasi Import')),
    ],
  );

  Widget _vItem(String label, bool ok, String? note) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(width: 22, height: 22, decoration: BoxDecoration(color: ok ? AppColors.successLight : AppColors.warningLight, shape: BoxShape.circle), child: Icon(ok ? Icons.check_rounded : Icons.warning_amber_rounded, size: 13, color: ok ? AppColors.success : AppColors.warning)),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          if (note != null) Text(note, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ])),
      ],
    ),
  );

  Widget _buildConfirm() => Column(
    children: [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
        child: Column(children: [
          _confRow('Total baris', '12 baris'),
          const Divider(height: 16),
          _confRow('Kode baru di-generate', '4 kode'),
          const Divider(height: 16),
          _confRow('Duplikat (dilewati)', '0 baris'),
          const Divider(height: 16),
          _confRow('Qty Awal', 'Sesuai Excel'),
          const Divider(height: 16),
          _confRow('Qty Terpakai (awal)', '0 semua'),
          const Divider(height: 16),
          _confRow('Progress (awal)', '0% semua — Status: Aman'),
        ]),
      ),
      const SizedBox(height: 16),
      ElevatedButton.icon(
        onPressed: () => _doImportConfirm(),
        icon: const Icon(Icons.check_rounded, size: 16),
        label: const Text('Import 12 Item RAB'),
        style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: AppColors.success, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
      const SizedBox(height: 10),
      OutlinedButton(onPressed: () => setState(() => _step = 0), style: OutlinedButton.styleFrom(minimumSize: const Size(double.infinity, 46), side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Batal', style: TextStyle(color: AppColors.textSecondary))),
    ],
  );

  Widget _confRow(String label, String value) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
      Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
    ],
  );

  Widget _buildDone() => Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.success.withValues(alpha: 0.3))),
        child: Column(
          children: [
            Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle), child: const Icon(Icons.check_rounded, color: Colors.white, size: 32)),
            const SizedBox(height: 16),
            const Text('Import Berhasil!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.success)),
            const SizedBox(height: 8),
            const Text('12 item RAB dengan kode otomatis berhasil diimport', style: TextStyle(fontSize: 13, color: AppColors.textSecondary), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.success.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(10)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Summary Import', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.success)),
                  const SizedBox(height: 6),
                  ...['Qty Terpakai: 0 semua item', 'Status: Aman semua item', 'Progress: 0%', '4 kode auto-generated'].map((s) => Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Row(children: [
                      const Icon(Icons.check_circle_rounded, size: 12, color: AppColors.success),
                      const SizedBox(width: 6),
                      Text(s, style: const TextStyle(fontSize: 11, color: AppColors.success)),
                    ]),
                  )),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      ElevatedButton(onPressed: () => setState(() => _step = 0), style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('Import File Lagi')),
    ],
  );
}

// Data model for realisasi entries
class _RealisasiEntry {
  final String itemName, itemCode, division, unit, approvalStatus, date;
  final int qty;
  final double total, hargaRab, hargaRealisasi;
  const _RealisasiEntry(this.itemName, this.itemCode, this.division, this.qty, this.unit, this.total, this.date, this.approvalStatus, this.hargaRab, this.hargaRealisasi);
}
