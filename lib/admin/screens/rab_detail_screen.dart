import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../data/app_dummy_state.dart';
import 'rab_screen.dart' show RabItemData, RabQtyStatus, RabState;

class RabDetailScreen extends StatefulWidget {
  final RabItemData item;
  final VoidCallback? onUpdate;
  const RabDetailScreen({super.key, required this.item, this.onUpdate});
  @override
  State<RabDetailScreen> createState() => _RabDetailScreenState();
}

class _RabDetailScreenState extends State<RabDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  RabItemData get item => widget.item;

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
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildHeaderCard(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(item: item),
                _RealisasiDetailTab(item: item),
                _ApprovalDetailTab(item: item, onUpdate: () { setState(() {}); widget.onUpdate?.call(); }),
                _HistoryTab(item: item),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showRealisasiSheet(),
        backgroundColor: item.qtyStatus == RabQtyStatus.overQty ? AppColors.danger : AppColors.primary,
        icon: const Icon(Icons.receipt_long_rounded, size: 16, color: Colors.white),
        label: const Text('Input Realisasi', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 13)),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(item.itemName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          Text(item.generatedCode ?? item.itemCode, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textSecondary),
      ),
      actions: [
        IconButton(
          onPressed: () {
            Clipboard.setData(ClipboardData(text: item.itemCode));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Kode ${item.itemCode} disalin'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
            );
          },
          icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.textSecondary),
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert_rounded, color: AppColors.textSecondary),
          onSelected: (v) {
            if (v == 'regen') {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Regenerate Kode?'),
                  content: const Text('Perubahan kode bisa mempengaruhi mapping data RAB dan realisasi. Lanjutkan?', style: TextStyle(fontSize: 13)),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                        final divCode = item.divCode;
                        final num = RabState.items
                            .where((i) => i.divCode == divCode)
                            .length
                            .toString()
                            .padLeft(3, '0');
                        final newCode = '$divCode-ITM-$num';
                        setState(() {
                          item.generatedCode = newCode;
                        });
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('Kode baru di-generate: $newCode'),
                          backgroundColor: AppColors.warning,
                          behavior: SnackBarBehavior.floating,
                        ));
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
                      child: const Text('Regenerate'),
                    ),
                  ],
                ),
              );
            }
          },
          itemBuilder: (_) => [
            const PopupMenuItem(value: 'regen', child: Row(children: [Icon(Icons.refresh_rounded, size: 16, color: AppColors.warning), SizedBox(width: 8), Text('Regenerate Kode')])),
            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_rounded, size: 16, color: AppColors.primary), SizedBox(width: 8), Text('Edit Item')])),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderCard() {
    final pct = item.pctPemakaian;
    final statusColor = _qtyStatusColor(item.qtyStatus);
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _codeBadge(item.divCode, AppColors.primary),
              const SizedBox(width: 8),
              _codeBadge(item.itemCode, AppColors.navy),
              const Spacer(),
              _qtyStatusBadge(item.qtyStatus),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _qtyCell('Qty Awal', '${item.qtyAwal.toInt()}', AppColors.textPrimary)),
              Container(width: 1, height: 30, color: AppColors.divider),
              Expanded(child: _qtyCell('Terpakai', '${item.qtyTerpakai.toInt()}', statusColor)),
              Container(width: 1, height: 30, color: AppColors.divider),
              Expanded(child: _qtyCell('Sisa', '${item.qtySisa.toInt()}', item.qtySisa < 0 ? AppColors.danger : AppColors.success)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Pemakaian ${item.unit}', style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                        Text('${(pct * 100).toStringAsFixed(1)}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: statusColor)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.0, end: pct.clamp(0.0, 1.0).toDouble()),
                        duration: const Duration(milliseconds: 800),
                        curve: Curves.easeOutCubic,
                        builder: (ctx, v, _) => LinearProgressIndicator(value: v, backgroundColor: statusColor.withValues(alpha: 0.1), valueColor: AlwaysStoppedAnimation(statusColor), minHeight: 8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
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
        labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        tabs: const [Tab(text: 'Overview'), Tab(text: 'Realisasi'), Tab(text: 'Approval'), Tab(text: 'History')],
      ),
    );
  }

  Widget _codeBadge(String code, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.qr_code_rounded, size: 10, color: color),
          const SizedBox(width: 3),
          Text(code, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }

  Widget _qtyStatusBadge(RabQtyStatus status) {
    final label = _qtyStatusLabel(status);
    final color = _qtyStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(7), border: Border.all(color: color.withValues(alpha: 0.3))),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }

  Widget _qtyCell(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
          Text(value, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: color)),
          Text(item.unit, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
        ],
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

  void _showRealisasiSheet() {
    final qtyCtrl = TextEditingController();
    final hargaCtrl = TextEditingController(text: item.hargaSatuan.toStringAsFixed(0));
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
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
                approvalId: 'APR-\${DateTime.now().millisecondsSinceEpoch}',
                namaItem: 'Realisasi \${item.itemName}',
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
            widget.onUpdate?.call();
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Realisasi ${qty.toInt()} ${item.unit} menunggu approval — Qty Sisa belum berubah'),
              backgroundColor: AppColors.warning,
              behavior: SnackBarBehavior.floating,
            ));
          },
        ),
      ),
    );
  }
}

// ============================================================
//  REALISASI SHEET (reused locally)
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
            const Text('Input Realisasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${item.itemName} — ${item.itemCode}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 16),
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
                  _pRow('Qty Awal', '${item.qtyAwal.toInt()} ${item.unit}', AppColors.textPrimary),
                  _pRow('Terpakai', '${item.qtyTerpakai.toInt()} ${item.unit}', AppColors.info),
                  _pRow('Sisa Saat Ini', '${item.qtySisa.toInt()} ${item.unit}', item.qtySisa < 0 ? AppColors.danger : AppColors.success),
                  if (_qtyInput > 0) ...[
                    const Divider(height: 12),
                    _pRow('Qty Dipakai', '${_qtyInput.toInt()} ${item.unit}', AppColors.warning, prefix: '▶ '),
                    _pRow('Sisa Setelah Transaksi', '${prediksiSisa.toInt()} ${item.unit}',
                        prediksiSisa < 0 ? AppColors.danger : AppColors.success, prefix: '▶ '),
                    if (_isOverQty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            children: [
                              const Icon(Icons.error_rounded, size: 14, color: AppColors.danger),
                              const SizedBox(width: 6),
                              Expanded(child: Text(
                                'Qty melebihi sisa RAB sebesar ${(_qtyInput - item.qtySisa).toInt()} ${item.unit}. Perlu approval khusus.',
                                style: const TextStyle(fontSize: 11, color: AppColors.danger, fontWeight: FontWeight.w600),
                              )),
                            ],
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.qtyCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: _onQtyChanged,
                    decoration: InputDecoration(labelText: 'Qty Realisasi', suffixText: item.unit, border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: widget.hargaCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (v) => setState(() => _hargaInput = double.tryParse(v) ?? 0),
                    decoration: InputDecoration(labelText: 'Harga Realisasi', prefixText: 'Rp ', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  ),
                ),
              ],
            ),
            if (_hargaInput > 0 && hargaDiff.abs() > 0) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: hargaDiff > 0 ? AppColors.dangerLight : AppColors.successLight, borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    Icon(hargaDiff > 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded, color: hargaDiff > 0 ? AppColors.danger : AppColors.success, size: 14),
                    const SizedBox(width: 6),
                    Text('Selisih harga Rp ${_fmt(hargaDiff.abs())} dari harga RAB', style: TextStyle(fontSize: 11, color: hargaDiff > 0 ? AppColors.danger : AppColors.success, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ],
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
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(10)),
              child: const Row(
                children: [
                  Icon(Icons.info_rounded, color: AppColors.success, size: 14),
                  SizedBox(width: 6),
                  Expanded(child: Text('Transaksi ini akan otomatis tercatat di CashBook setelah disetujui.', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pRow(String label, String value, Color color, {String prefix = ''}) {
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

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

// ============================================================
//  TAB: OVERVIEW
// ============================================================
class _OverviewTab extends StatelessWidget {
  final RabItemData item;
  const _OverviewTab({required this.item});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _section('Identitas Item'),
          _infoRow('Kode Divisi', item.divCode),
          _infoRow('Nama Divisi', item.divName),
          _infoRow('Kode Item', item.itemCode),
          _infoRow('Nama Item', item.itemName),
          _infoRow('Kategori', item.category),
          _infoRow('Satuan', item.unit),
          const SizedBox(height: 20),
          _section('Qty Tracking'),
          _infoRow('Qty Awal', '${item.qtyAwal.toInt()} ${item.unit}'),
          _infoRow('Qty Terpakai', '${item.qtyTerpakai.toInt()} ${item.unit}', color: item.qtyTerpakai > 0 ? AppColors.warning : null),
          _infoRow('Qty Sisa', '${item.qtySisa.toInt()} ${item.unit}', color: item.qtySisa < 0 ? AppColors.danger : AppColors.success),
          _infoRow('Persentase Pemakaian', '${(item.pctPemakaian * 100).toStringAsFixed(1)}%'),
          const SizedBox(height: 20),
          _section('Budget Tracking'),
          _infoRow('Harga Satuan RAB', 'Rp ${_fmt(item.hargaSatuan)}'),
          _infoRow('Total RAB', 'Rp ${_fmt(item.totalRab)}'),
          _infoRow('Total Realisasi', 'Rp ${_fmt(item.totalRealisasi)}', color: AppColors.warning),
          _infoRow('Sisa Budget', 'Rp ${_fmt(item.sisaBudget.abs())}', color: item.sisaBudget < 0 ? AppColors.danger : AppColors.success),
          const SizedBox(height: 20),
          _section('Progress Pemakaian Budget'),
          const SizedBox(height: 8),
          _progressBar('Budget', item.totalRab > 0 ? (item.totalRealisasi / item.totalRab).clamp(0.0, 1.2).toDouble() : 0, AppColors.info),
          const SizedBox(height: 6),
          _progressBar('Qty', item.pctPemakaian.clamp(0.0, 1.0).toDouble(), item.qtyStatus == RabQtyStatus.overQty ? AppColors.danger : item.qtyStatus == RabQtyStatus.hampirHabis ? AppColors.warning : AppColors.success),
          const SizedBox(height: 20),
          _statusChipRow(),
        ],
      ),
    );
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Container(
  width: 3,
  height: 16,
  decoration: BoxDecoration(
    color: AppColors.primary,
    borderRadius: BorderRadius.circular(2),
  ),
),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          ],
        ),
      );

  Widget _infoRow(String label, String value, {Color? color}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
            Flexible(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color ?? AppColors.textPrimary), textAlign: TextAlign.end)),
          ],
        ),
      );

  Widget _progressBar(String label, double value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          Text('${(value * 100).toStringAsFixed(1)}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: color)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(value: value.clamp(0.0, 1.0).toDouble(), backgroundColor: color.withValues(alpha: 0.1), valueColor: AlwaysStoppedAnimation(color), minHeight: 8),
        ),
      ],
    );
  }

  Widget _statusChipRow() {
    final chips = [
      ('RAB', 'Aktif', AppColors.success),
      if (item.hasPendingApproval) ('Approval', 'Pending', AppColors.warning),
      ('Qty', item.qtyStatus == RabQtyStatus.overQty ? 'Over Qty' : item.qtyStatus == RabQtyStatus.hampirHabis ? 'Hampir Habis' : 'Aman',
          item.qtyStatus == RabQtyStatus.overQty ? AppColors.danger : item.qtyStatus == RabQtyStatus.hampirHabis ? AppColors.warning : AppColors.success),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips.map((c) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: c.$3.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: c.$3.withValues(alpha: 0.3))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(c.$1, style: TextStyle(fontSize: 10, color: c.$3.withValues(alpha: 0.7))),
          const SizedBox(width: 4),
          Text(c.$2, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: c.$3)),
        ]),
      )).toList(),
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
//  TAB: REALISASI DETAIL
// ============================================================
class _RealisasiDetailTab extends StatelessWidget {
  final RabItemData item;
  const _RealisasiDetailTab({required this.item});

  @override
  Widget build(BuildContext context) {
    final entries = [
      (10, 850000.0, '12 Mei 2026', 'Approved'),
      (5, 850000.0, '10 Mei 2026', 'Approved'),
      (3, 90000.0, '05 Mei 2026', 'Approved'),
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [AppColors.primary.withValues(alpha: 0.08), AppColors.primary.withValues(alpha: 0.02)]),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _miniStat('Total Realisasi', '${item.qtyTerpakai.toInt()} ${item.unit}', AppColors.primary),
                  _miniStat('Transaksi', '${entries.length}x', AppColors.info),
                  _miniStat('Terakhir', '12 Mei 2026', AppColors.textMuted),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...entries.asMap().entries.map((e) {
          final idx = e.key;
          final r = e.value;
          final color = r.$4 == 'Approved' ? AppColors.success : AppColors.warning;
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border), boxShadow: [AppShadows.subtle]),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 30, height: 30, decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8)), child: Center(child: Text('#${idx + 1}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)))),
                    const SizedBox(width: 10),
                    Expanded(child: Text('Realisasi ${r.$1} ${item.unit} — Rp ${_fmt(r.$1 * r.$2)}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.textPrimary))),
                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)), child: Text(r.$4, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color))),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _detailChip('Qty', '${r.$1} ${item.unit}'),
                    _detailChip('Harga', 'Rp ${_fmt(r.$2)}'),
                    _detailChip('Tanggal', r.$3),
                  ],
                ),
                if (r.$4 == 'Approved') ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(8)),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_rounded, size: 12, color: AppColors.success),
                        SizedBox(width: 6),
                        Text('CashBook Expense otomatis dibuat', style: TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w600)),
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

  Widget _miniStat(String label, String value, Color color) => Column(
    children: [
      Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
      Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
    ],
  );

  Widget _detailChip(String label, String value) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
        Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
      ],
    ),
  );

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

// ============================================================
//  TAB: APPROVAL DETAIL (StatefulWidget — reads from AppDummyState)
// ============================================================
class _ApprovalDetailTab extends StatefulWidget {
  final RabItemData item;
  final VoidCallback? onUpdate;
  const _ApprovalDetailTab({required this.item, this.onUpdate});
  @override
  State<_ApprovalDetailTab> createState() => _ApprovalDetailTabState();
}

class _ApprovalDetailTabState extends State<_ApprovalDetailTab> {
  RabItemData get item => widget.item;

  List<AppApprovalItem> get _pendingApprovals =>
      AppDummyState.approvals.where((a) => a.kodeItem == item.itemCode && a.status == 'Pending').toList();
  List<AppApprovalItem> get _allApprovals =>
      AppDummyState.approvals.where((a) => a.kodeItem == item.itemCode).toList();

  @override
  Widget build(BuildContext context) {
    final pendingList = _pendingApprovals;
    final historyList = _allApprovals.where((a) => a.status != 'Pending').toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        if (pendingList.isNotEmpty) ...[
          ...pendingList.map((approval) => _buildPendingCard(approval)),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.primary.withValues(alpha: 0.2))),
            child: const Row(children: [
              Icon(Icons.check_circle_outline_rounded, color: AppColors.primary, size: 18),
              SizedBox(width: 10),
              Text('Tidak ada approval pending untuk item ini', style: TextStyle(fontSize: 13, color: AppColors.primary)),
            ]),
          ),
          const SizedBox(height: 16),
        ],
        const Text('Riwayat Approval', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        if (historyList.isEmpty && AppDummyState.historyForItem(item.itemCode).isEmpty)
          const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('Belum ada riwayat approval', style: TextStyle(color: AppColors.textMuted)))),
        // History from AppDummyState.history
        ...AppDummyState.historyForItem(item.itemCode).map((h) {
          final color = h.status == 'Approved' ? AppColors.success : AppColors.danger;
          final desc = h.status == 'Approved'
              ? 'Realisasi ${h.qty.toInt()} ${h.qtyUnit} — Rp ${_fmt(h.total)}'
              : 'Ditolak: ${h.alasanReject ?? '-'}';
          final who = h.status == 'Approved' ? (h.approvedBy ?? 'Admin') : (h.rejectedBy ?? 'Admin');
          return _buildHistoryCard(h.status, who, h.tanggal, desc, color);
        }),
        // Non-pending approvals
        ...historyList.map((a) {
          final color = a.status == 'Approved' ? AppColors.success : a.status == 'Rejected' ? AppColors.danger : AppColors.warning;
          final desc = a.status == 'Approved'
              ? 'Disetujui — ${a.qtyDiajukan.toInt()} ${a.qtyUnit} — Rp ${_fmt(a.totalRealisasi)}'
              : a.status == 'Rejected'
                  ? 'Ditolak — ${a.rejectReason.isNotEmpty ? a.rejectReason : '-'}'
                  : 'Revisi diminta — ${a.catatan}';
          return _buildHistoryCard(a.status, a.submittedBy, a.tanggal, desc, color);
        }),
      ],
    );
  }

  Widget _buildPendingCard(AppApprovalItem approval) {
    final qtySetelah = approval.qtySisaSaatIni - approval.qtyDiajukan;
    final hargaDiff = approval.hargaRealisasi - approval.hargaRAB;
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.pending_rounded, color: AppColors.warning, size: 16),
            const SizedBox(width: 8),
            Expanded(child: Text('${approval.approvalId} — Menunggu Approval', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.warning))),
            if (approval.extraStatuses.isNotEmpty) ...approval.extraStatuses.map((s) => Container(
              margin: const EdgeInsets.only(left: 4),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(5), border: Border.all(color: AppColors.danger.withValues(alpha: 0.3))),
              child: Text(s, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.danger)),
            )),
          ]),
          const SizedBox(height: 6),
          Text('Diajukan oleh ${approval.submittedBy} • ${approval.tanggal}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          const SizedBox(height: 10),
          _approvalRow('Kode Item', approval.kodeItem.isEmpty ? 'Non-RAB' : approval.kodeItem),
          _approvalRow('Qty Sisa Saat Ini', '${approval.qtySisaSaatIni.toInt()} ${approval.qtyUnit}'),
          _approvalRow('Qty Diajukan', '${approval.qtyDiajukan.toInt()} ${approval.qtyUnit}', color: AppColors.warning),
          _approvalRow('Qty Setelah Approve', '${qtySetelah.toInt()} ${approval.qtyUnit}',
              color: qtySetelah < 0 ? AppColors.danger : AppColors.success),
          _approvalRow('Harga RAB', approval.hargaRAB > 0 ? 'Rp ${_fmt(approval.hargaRAB)}' : '-'),
          _approvalRow('Harga Realisasi', 'Rp ${_fmt(approval.hargaRealisasi)}', color: hargaDiff > 0 ? AppColors.danger : AppColors.textPrimary),
          _approvalRow('Selisih Harga', hargaDiff == 0 ? 'Rp 0' : '${hargaDiff > 0 ? '+' : ''}Rp ${_fmt(hargaDiff.abs())}',
              color: hargaDiff > 0 ? AppColors.danger : AppColors.success),
          if (approval.catatan.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                const Icon(Icons.notes_rounded, size: 12, color: AppColors.primary),
                const SizedBox(width: 6),
                Expanded(child: Text(approval.catatan, style: const TextStyle(fontSize: 11, color: AppColors.primary))),
              ])),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showTolakDialog(approval),
                  icon: const Icon(Icons.close_rounded, size: 14, color: AppColors.danger),
                  label: const Text('Tolak', style: TextStyle(color: AppColors.danger)),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _handleSetujui(approval),
                  icon: const Icon(Icons.check_rounded, size: 14),
                  label: const Text('Setujui'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.success, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(String status, String who, String tanggal, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border), boxShadow: [AppShadows.subtle]),
      child: Row(
        children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Center(child: Icon(status == 'Approved' ? Icons.check_rounded : Icons.close_rounded, color: color, size: 16))),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(desc, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            Text('$who — $tanggal', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)), child: Text(status, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color))),
        ],
      ),
    );
  }

  void _handleSetujui(AppApprovalItem approval) {
    AppDummyState.approveItem(approval);
    setState(() {
      item.qtyTerpakai = item.qtyTerpakai; // trigger rebuild
      item.updateStatus();
    });
    widget.onUpdate?.call();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.check_circle_rounded, color: AppColors.success),
          SizedBox(width: 10),
          Text('Approval Disetujui', style: TextStyle(fontWeight: FontWeight.w800)),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(approval.namaItem, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            const SizedBox(height: 10),
            _approvalRow('Qty Disetujui', '${approval.qtyDiajukan.toInt()} ${approval.qtyUnit}', color: AppColors.success),
            _approvalRow('Total Realisasi', 'Rp ${_fmt(approval.totalRealisasi)}', color: AppColors.primary),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(10)),
              child: const Row(children: [
                Icon(Icons.account_balance_wallet_rounded, size: 16, color: AppColors.success),
                SizedBox(width: 8),
                Expanded(child: Text('Approval disetujui dan transaksi otomatis masuk CashBook.', style: TextStyle(fontSize: 12, color: AppColors.success))),
              ]),
            ),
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

  void _showTolakDialog(AppApprovalItem approval) {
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
              Text('${approval.namaItem} — ${approval.approvalId}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              const Text('Alasan Penolakan *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: reasonCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'Jelaskan alasan penolakan...',
                  errorText: errorText,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
                onChanged: (_) { if (errorText != null) setDialog(() => errorText = null); },
              ),
              if (errorText != null) ...[
                const SizedBox(height: 4),
                Text(errorText!, style: const TextStyle(fontSize: 12, color: AppColors.danger)),
              ],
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
                AppDummyState.rejectItem(approval, reasonCtrl.text.trim());
                setState(() { item.updateStatus(); });
                widget.onUpdate?.call();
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

  Widget _approvalRow(String label, String value, {Color? color}) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color ?? AppColors.textPrimary))),
      ],
    ),
  );

  String _fmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}

// ============================================================
//  TAB: HISTORY
// ============================================================
class _HistoryTab extends StatelessWidget {
  final RabItemData item;
  const _HistoryTab({required this.item});

  @override
  Widget build(BuildContext context) {
    // Dynamic history from shared state (approvals + cashbook)
    final dynamicEntries = AppDummyState.historyForItem(item.itemCode).map((h) {
      final color = h.status == 'Approved' ? AppColors.success : AppColors.danger;
      final who = h.status == 'Approved' ? (h.approvedBy ?? 'Admin') : (h.rejectedBy ?? 'Admin');
      final desc = h.status == 'Approved'
          ? 'Disetujui — Realisasi ${h.qty.toInt()} ${h.qtyUnit} — Rp ${_fmtH(h.total)}'
          : 'Ditolak — ${h.alasanReject ?? ''}';
      return (h.status, who, h.tanggal, desc, color);
    }).toList();

    // Static seed history entries
    final seedHistories = [
      ('Input Realisasi', 'Ahmad Fauzi', '12 Mei 2026 11:30', 'Realisasi 10 batang — Rp 850.000', AppColors.primary),
      ('Approval', 'Budi Santoso', '12 Mei 2026 14:00', 'Disetujui — Qty terpakai update 10 → 20 batang', AppColors.success),
      ('CashBook', 'Sistem', '12 Mei 2026 14:01', 'Expense Rp 850.000 otomatis dibuat di CashBook', AppColors.info),
      ('Edit RAB', 'Rina Hasanah', '10 Mei 2026 09:00', 'Harga satuan diperbarui Rp 80.000 → Rp 85.000', AppColors.warning),
      ('Input Realisasi', 'Teguh W.', '05 Mei 2026 13:15', 'Realisasi 3 batang — Rp 255.000', AppColors.primary),
      ('Create', 'Admin', '01 Mei 2026 08:00', 'Item ${item.itemCode} dibuat, Qty Awal ${item.qtyAwal.toInt()} ${item.unit}', AppColors.navy),
    ];

    final histories = [...dynamicEntries, ...seedHistories];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        if (dynamicEntries.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text('Riwayat Terbaru (dari Approval)',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
          ),
        ],
        ...histories.asMap().entries.map((e) {
          final h = e.value;
          final isLast = e.key == histories.length - 1;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 36,
                  child: Column(
                    children: [
                      Container(width: 28, height: 28, decoration: BoxDecoration(color: h.$5.withValues(alpha: 0.1), shape: BoxShape.circle, border: Border.all(color: h.$5.withValues(alpha: 0.3))),
                          child: Center(child: Icon(Icons.circle, size: 8, color: h.$5))),
                      if (!isLast) Expanded(child: Container(width: 2, color: AppColors.divider, margin: const EdgeInsets.symmetric(vertical: 2))),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2), decoration: BoxDecoration(color: h.$5.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(5)), child: Text(h.$1, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: h.$5))),
                            const Spacer(),
                            Text(h.$3, style: const TextStyle(fontSize: 9, color: AppColors.textMuted)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(h.$4, style: const TextStyle(fontSize: 12, color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text(h.$2, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  static String _fmtH(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
    return v.toStringAsFixed(0);
  }
}
