import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../data/app_dummy_state.dart';
import 'rab_screen.dart' show RabState, RabItemData, RabQtyStatus;
import 'rab_detail_screen.dart';
import 'division_rab_detail_screen.dart';

class FullRabScreen extends StatefulWidget {
  const FullRabScreen({super.key});
  @override
  State<FullRabScreen> createState() => _FullRabScreenState();
}

class _FullRabScreenState extends State<FullRabScreen>
    with SingleTickerProviderStateMixin {
  final _searchCtrl = TextEditingController();
  String _searchQuery = '';
  String _filterDivisi = 'Semua';
  String _filterStatus = 'Semua';
  bool _groupByDivisi = true;
  String _sortBy = 'Kode';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<RabItemData> get _allItems => RabState.items;

  List<String> get _divisiOptions {
    final divs = _allItems.map((i) => i.divCode).toSet().toList()..sort();
    return ['Semua', ...divs];
  }

  List<RabItemData> get _filtered {
    var list = List<RabItemData>.from(_allItems);
    if (_filterDivisi != 'Semua') list = list.where((i) => i.divCode == _filterDivisi).toList();
    if (_filterStatus != 'Semua') {
      list = list.where((i) {
        switch (_filterStatus) {
          case 'Over Qty': return i.qtyStatus == RabQtyStatus.overQty;
          case 'Hampir Habis': return i.qtyStatus == RabQtyStatus.hampirHabis;
          case 'Aman': return i.qtyStatus == RabQtyStatus.aman;
          case 'Pending': return i.hasPendingApproval;
          default: return true;
        }
      }).toList();
    }
    final q = _searchQuery.toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((i) =>
          i.itemName.toLowerCase().contains(q) ||
          i.itemCode.toLowerCase().contains(q) ||
          i.divCode.toLowerCase().contains(q) ||
          i.divName.toLowerCase().contains(q)).toList();
    }
    if (_sortBy == 'Nama') list.sort((a, b) => a.itemName.compareTo(b.itemName));
    else if (_sortBy == 'Kode') list.sort((a, b) => a.itemCode.compareTo(b.itemCode));
    else if (_sortBy == 'Sisa%') list.sort((a, b) => a.pctPemakaian.compareTo(b.pctPemakaian));
    else if (_sortBy == 'Total RAB') list.sort((a, b) => b.totalRab.compareTo(a.totalRab));
    return list;
  }

  Map<String, List<RabItemData>> get _groupedItems {
    final grouped = <String, List<RabItemData>>{};
    for (final item in _filtered) {
      grouped.putIfAbsent('${item.divCode} — ${item.divName}', () => []).add(item);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildAppBar(),
          _buildSearchBar(),
          _buildFilterRow(),
          Expanded(
            child: _filtered.isEmpty
                ? _buildEmpty()
                : CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(child: _buildSummaryCards()),
                      SliverToBoxAdapter(child: _buildViewToggle()),
                      if (_groupByDivisi)
                        ..._groupedItems.entries.map((e) =>
                            SliverToBoxAdapter(child: _buildDivisionSection(e.key, e.value)))
                      else
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) => _buildItemCard(_filtered[i]),
                            childCount: _filtered.length,
                          ),
                        ),
                      const SliverToBoxAdapter(child: SizedBox(height: 80)),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      color: AppColors.surface,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
          child: Row(
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
              ),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Full RAB Data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                    Text('Semua item RAB dari seluruh divisi', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _showExportDialog(),
                icon: const Icon(Icons.file_download_outlined, color: AppColors.primary, size: 22),
                tooltip: 'Export',
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddItemSheet(),
                icon: const Icon(Icons.add_rounded, size: 14),
                label: const Text('Tambah', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: 'Cari nama item, kode divisi, kode item...',
          prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.textMuted),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () { _searchCtrl.clear(); setState(() => _searchQuery = ''); },
                  icon: const Icon(Icons.close_rounded, size: 16, color: AppColors.textMuted))
              : null,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
          filled: true,
          fillColor: AppColors.surface,
        ),
      ),
    );
  }

  Widget _buildFilterRow() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          _filterChip('Divisi', _filterDivisi, () => _showDivisiFilter()),
          const SizedBox(width: 8),
          _filterChip('Status', _filterStatus, () => _showStatusFilter()),
          const SizedBox(width: 8),
          _filterChip('Urut: $_sortBy', _sortBy, () => _showSortSheet()),
        ],
      ),
    );
  }

  Widget _filterChip(String label, String value, VoidCallback onTap) {
    final isActive = value != 'Semua' && !label.startsWith('Urut');
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isActive ? AppColors.primary : AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: isActive ? Colors.white : AppColors.textSecondary)),
            const SizedBox(width: 4),
            Icon(Icons.keyboard_arrow_down_rounded, size: 14, color: isActive ? Colors.white : AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCards() {
    final items = _filtered;
    final totalRab = items.fold(0.0, (s, i) => s + i.totalRab);
    final totalReal = items.fold(0.0, (s, i) => s + i.totalRealisasi);
    final totalSisa = totalRab - totalReal;
    final totalQtyAwal = items.fold(0.0, (s, i) => s + i.qtyAwal);
    final totalQtyTerpakai = items.fold(0.0, (s, i) => s + i.qtyTerpakai);
    final overQty = items.where((i) => i.qtyStatus == RabQtyStatus.overQty).length;
    final hampir = items.where((i) => i.qtyStatus == RabQtyStatus.hampirHabis).length;
    final pending = items.where((i) => i.hasPendingApproval).length;
    final divCount = items.map((i) => i.divCode).toSet().length;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.navy, AppColors.primary], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.summarize_rounded, color: Colors.white, size: 14),
              const SizedBox(width: 6),
              Text('${_searchQuery.isNotEmpty || _filterDivisi != 'Semua' || _filterStatus != 'Semua' ? 'Filtered' : 'Total'} • ${items.length} item dari $divCount divisi',
                  style: const TextStyle(fontSize: 11, color: Color(0xCCFFFFFF), fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _summaryCell('Total RAB', _fmtMoney(totalRab), Colors.white),
              _summaryDivider(),
              _summaryCell('Total Realisasi', _fmtMoney(totalReal), const Color(0xFFFBD07C)),
              _summaryDivider(),
              _summaryCell('Sisa Budget', _fmtMoney(totalSisa.abs()),
                  totalSisa < 0 ? const Color(0xFFFF8A8A) : const Color(0xFF86EFAC)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _summaryCell('Qty Awal', _fmtNum(totalQtyAwal), Colors.white),
              _summaryDivider(),
              _summaryCell('Terpakai', _fmtNum(totalQtyTerpakai), const Color(0xFFFBD07C)),
              _summaryDivider(),
              _summaryCell('Sisa Qty', _fmtNum(totalQtyAwal - totalQtyTerpakai),
                  (totalQtyAwal - totalQtyTerpakai) < 0 ? const Color(0xFFFF8A8A) : const Color(0xFF86EFAC)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _warnBadge('Over Qty', '$overQty', const Color(0xFFFF8A8A)),
              const SizedBox(width: 6),
              _warnBadge('Hampir Habis', '$hampir', const Color(0xFFFBD07C)),
              const SizedBox(width: 6),
              _warnBadge('Pending', '$pending', const Color(0xFF93C5FD)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCell(String label, String value, Color color) => Expanded(
    child: Column(
      children: [
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 9, color: Colors.white.withValues(alpha: 0.6)), textAlign: TextAlign.center),
      ],
    ),
  );

  Widget _summaryDivider() => Container(width: 1, height: 30, color: Colors.white.withValues(alpha: 0.2), margin: const EdgeInsets.symmetric(horizontal: 4));

  Widget _warnBadge(String label, String count, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8), border: Border.all(color: color.withValues(alpha: 0.4))),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Text(count, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
      const SizedBox(width: 4),
      Text(label, style: TextStyle(fontSize: 9, color: color.withValues(alpha: 0.8))),
    ]),
  );

  Widget _buildViewToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text('${_filtered.length} item', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                if (_searchQuery.isNotEmpty || _filterDivisi != 'Semua' || _filterStatus != 'Semua')
                  Container(
                    margin: const EdgeInsets.only(left: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                    child: const Text('Filtered', style: TextStyle(fontSize: 9, color: AppColors.primary, fontWeight: FontWeight.w700)),
                  ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
            child: Row(
              children: [
                _toggleBtn('Grup Divisi', Icons.view_agenda_rounded, _groupByDivisi, () => setState(() => _groupByDivisi = true)),
                _toggleBtn('Semua Item', Icons.list_rounded, !_groupByDivisi, () => setState(() => _groupByDivisi = false)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toggleBtn(String label, IconData icon, bool active, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: active ? Colors.white : AppColors.textMuted),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.textMuted)),
      ]),
    ),
  );

  Widget _buildDivisionSection(String divLabel, List<RabItemData> items) {
    final divCode = divLabel.split(' — ').first;
    final divName = divLabel.contains(' — ') ? divLabel.split(' — ').last : divLabel;
    final totalRab = items.fold(0.0, (s, i) => s + i.totalRab);
    final totalReal = items.fold(0.0, (s, i) => s + i.totalRealisasi);
    final sisa = totalRab - totalReal;
    final pct = totalRab > 0 ? (totalReal / totalRab).clamp(0.0, 1.0).toDouble() : 0.0;
    final overCount = items.where((i) => i.qtyStatus == RabQtyStatus.overQty).length;
    final pendingCount = items.where((i) => i.hasPendingApproval).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => DivisionRabDetailScreen(divCode: divCode, divName: divName))),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AppColors.navy.withValues(alpha: 0.9), AppColors.primary.withValues(alpha: 0.85)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
                        child: Text(divCode, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(divName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white))),
                      if (overCount > 0) Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.red.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(5)),
                        child: Text('$overCount Over', style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700)),
                      ),
                      if (pendingCount > 0) ...[
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(5)),
                          child: Text('$pendingCount Pending', style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w700)),
                        ),
                      ],
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Colors.white54),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _divStat('${items.length} item', Icons.inventory_2_outlined),
                      _divStat('Rp ${_fmtMoney(totalRab)}', Icons.account_balance_wallet_outlined),
                      _divStat('Real: ${_fmtMoney(totalReal)}', Icons.receipt_long_outlined),
                      _divStat(sisa < 0 ? '-${_fmtMoney(sisa.abs())}' : _fmtMoney(sisa),
                          sisa < 0 ? Icons.trending_up_rounded : Icons.savings_outlined),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct.toDouble(),
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(pct > 0.9 ? Colors.red : pct > 0.7 ? Colors.orange : Colors.greenAccent),
                      minHeight: 5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${(pct * 100).toStringAsFixed(1)}% budget terpakai', style: const TextStyle(fontSize: 9, color: Colors.white60)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          ...items.map((item) => _buildItemCard(item, compact: true)),
        ],
      ),
    );
  }

  Widget _divStat(String value, IconData icon) => Expanded(
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 10, color: Colors.white60),
      const SizedBox(width: 3),
      Flexible(child: Text(value, style: const TextStyle(fontSize: 9, color: Colors.white, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
    ]),
  );

  Widget _buildItemCard(RabItemData item, {bool compact = false}) {
    final pct = item.pctPemakaian;
    final statusColor = switch (item.qtyStatus) {
      RabQtyStatus.overQty => AppColors.danger,
      RabQtyStatus.hampirHabis => AppColors.warning,
      RabQtyStatus.pendingApproval => AppColors.orange,
      _ => AppColors.success,
    };
    final statusLabel = switch (item.qtyStatus) {
      RabQtyStatus.overQty => 'Over Qty',
      RabQtyStatus.hampirHabis => 'Hampir Habis',
      RabQtyStatus.pendingApproval => 'Pending',
      _ => 'Aman',
    };

    return GestureDetector(
      onTap: () => _showQuickDetailModal(item),
      child: Container(
        margin: EdgeInsets.only(bottom: compact ? 6 : 8, left: compact ? 0 : 16, right: compact ? 0 : 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: item.qtyStatus == RabQtyStatus.overQty ? AppColors.danger.withValues(alpha: 0.3) : AppColors.border),
          boxShadow: [AppShadows.subtle],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () { Clipboard.setData(ClipboardData(text: item.itemCode)); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kode ${item.itemCode} disalin'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2))); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(6), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.qr_code_rounded, size: 9, color: AppColors.primary),
                      const SizedBox(width: 3),
                      Text(item.itemCode, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(item.itemName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis)),
                // Multi-status chips
                if (item.hasPendingApproval) ...[
                  _statusChip('Pending', AppColors.orange),
                  const SizedBox(width: 4),
                ],
                _statusChip(statusLabel, statusColor),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _dataCell('Qty Awal', '${item.qtyAwal.toInt()} ${item.unit}', AppColors.textPrimary),
                _dataCell('Terpakai', '${item.qtyTerpakai.toInt()} ${item.unit}', AppColors.warning),
                _dataCell('Sisa', '${item.qtySisa.toInt()} ${item.unit}', item.qtySisa < 0 ? AppColors.danger : AppColors.success),
                _dataCell('Progress', '${(pct * 100).toStringAsFixed(0)}%', statusColor),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _dataCell('Total RAB', 'Rp ${_fmtMoney(item.totalRab)}', AppColors.textPrimary),
                _dataCell('Realisasi', 'Rp ${_fmtMoney(item.totalRealisasi)}', AppColors.primary),
                _dataCell('Sisa Budget', 'Rp ${_fmtMoney(item.sisaBudget.abs())}', item.sisaBudget < 0 ? AppColors.danger : AppColors.success),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: pct.clamp(0.0, 1.0).toDouble(),
                backgroundColor: statusColor.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation(statusColor),
                minHeight: 5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
    child: Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: color)),
  );

  Widget _dataCell(String label, String value, Color color) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
        Text(value, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color), overflow: TextOverflow.ellipsis),
      ],
    ),
  );

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: AppColors.textMuted.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            const Text('Tidak Ada Data', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text('Tidak ada item RAB yang sesuai dengan filter: "$_searchQuery"', style: const TextStyle(fontSize: 13, color: AppColors.textMuted), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () { _searchCtrl.clear(); setState(() { _searchQuery = ''; _filterDivisi = 'Semua'; _filterStatus = 'Semua'; }); },
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Reset Filter'),
            ),
          ],
        ),
      ),
    );
  }

  // ── DIALOGS & SHEETS ─────────────────────────────────────────

  void _showQuickDetailModal(RabItemData item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            Row(children: [
              GestureDetector(
                onTap: () { Clipboard.setData(ClipboardData(text: item.itemCode)); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.primary.withValues(alpha: 0.3))),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.copy_rounded, size: 11, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(item.itemCode, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary)),
                  ]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(item.itemName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary))),
            ]),
            const SizedBox(height: 6),
            Text('${item.divCode} • ${item.divName} • ${item.category}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
              child: Column(children: [
                _modalRow('Qty Awal', '${item.qtyAwal.toInt()} ${item.unit}', AppColors.textPrimary),
                _modalRow('Qty Terpakai', '${item.qtyTerpakai.toInt()} ${item.unit}', AppColors.warning),
                _modalRow('Qty Sisa', '${item.qtySisa.toInt()} ${item.unit}', item.qtySisa < 0 ? AppColors.danger : AppColors.success),
                const Divider(height: 16),
                _modalRow('Harga Satuan RAB', 'Rp ${_fmtMoney(item.hargaSatuan)}', AppColors.textPrimary),
                _modalRow('Total RAB', 'Rp ${_fmtMoney(item.totalRab)}', AppColors.primary),
                _modalRow('Total Realisasi', 'Rp ${_fmtMoney(item.totalRealisasi)}', AppColors.warning),
                _modalRow('Sisa Budget', 'Rp ${_fmtMoney(item.sisaBudget.abs())}', item.sisaBudget < 0 ? AppColors.danger : AppColors.success),
                const Divider(height: 16),
                _modalRow('Pending Approval', item.hasPendingApproval ? '${item.pendingCount} item' : 'Tidak ada', item.hasPendingApproval ? AppColors.orange : AppColors.success),
              ]),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => DivisionRabDetailScreen(divCode: item.divCode, divName: item.divName))); },
                  icon: const Icon(Icons.business_rounded, size: 14),
                  label: Text('Divisi ${item.divCode}'),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.primary), foregroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () { Navigator.pop(context); Navigator.push(context, MaterialPageRoute(builder: (_) => RabDetailScreen(item: item, onUpdate: () => setState(() {})))); },
                  icon: const Icon(Icons.open_in_new_rounded, size: 14),
                  label: const Text('Buka Detail Lengkap'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }

  Widget _modalRow(String label, String value, Color color) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
      Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color)),
    ]),
  );

  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.file_download_outlined, color: AppColors.primary),
          SizedBox(width: 10),
          Text('Export Full RAB', style: TextStyle(fontWeight: FontWeight.w800)),
        ]),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Pilih format export:'),
          const SizedBox(height: 16),
          _exportOption(Icons.table_chart_rounded, 'Excel (.xlsx)', 'full_rab_data_2025.xlsx', Colors.green),
          const SizedBox(height: 8),
          _exportOption(Icons.picture_as_pdf_rounded, 'PDF (.pdf)', 'full_rab_data_2025.pdf', Colors.red),
        ]),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal'))],
      ),
    );
  }

  Widget _exportOption(IconData icon, String label, String filename, Color color) {
    return GestureDetector(
      onTap: () async {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(children: [
            const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)),
            const SizedBox(width: 12),
            Text('Menyiapkan $filename...'),
          ]),
          duration: const Duration(seconds: 1),
          behavior: SnackBarBehavior.floating,
        ));
        await Future.delayed(const Duration(milliseconds: 1300));
        if (!mounted) return;
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: Row(children: [
              Icon(Icons.check_circle_rounded, color: color),
              const SizedBox(width: 10),
              const Text('Export Berhasil', style: TextStyle(fontWeight: FontWeight.w800)),
            ]),
            content: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.2))),
                child: Row(children: [
                  Icon(icon, color: color, size: 24),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(filename, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
                    const SizedBox(height: 2),
                    Text('${_filtered.length} item RAB dari ${_filtered.map((i) => i.divCode).toSet().length} divisi', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                  ])),
                ]),
              ),
            ]),
            actions: [ElevatedButton(onPressed: () => Navigator.pop(context), style: ElevatedButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text('OK'))],
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.2))),
        child: Row(children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
            Text(filename, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ])),
          Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color.withValues(alpha: 0.5)),
        ]),
      ),
    );
  }

  void _showDivisiFilter() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Filter Divisi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: _divisiOptions.map((d) {
                final active = _filterDivisi == d;
                return GestureDetector(
                  onTap: () { Navigator.pop(context); setState(() => _filterDivisi = d); },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(color: active ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: active ? AppColors.primary : AppColors.border)),
                    child: Text(d, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.textSecondary)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showStatusFilter() {
    const opts = ['Semua', 'Over Qty', 'Hampir Habis', 'Aman', 'Pending'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Filter Status', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: opts.map((o) {
              final active = _filterStatus == o;
              return GestureDetector(
                onTap: () { Navigator.pop(context); setState(() => _filterStatus = o); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: active ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: active ? AppColors.primary : AppColors.border)),
                  child: Text(o, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.textSecondary)),
                ),
              );
            }).toList(),
          ),
        ]),
      ),
    );
  }

  void _showSortSheet() {
    const opts = ['Kode', 'Nama', 'Sisa%', 'Total RAB'];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 36),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Urutkan Berdasarkan', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: opts.map((o) {
              final active = _sortBy == o;
              return GestureDetector(
                onTap: () { Navigator.pop(context); setState(() => _sortBy = o); },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: active ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: active ? AppColors.primary : AppColors.border)),
                  child: Text(o, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: active ? Colors.white : AppColors.textSecondary)),
                ),
              );
            }).toList(),
          ),
        ]),
      ),
    );
  }

  void _showAddItemSheet() {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
      content: Text('Buka RAB Screen → Tambah Item untuk menambah item RAB baru'),
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.primary,
    ));
  }

  String _fmtMoney(double v) {
    if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }

  String _fmtNum(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}
