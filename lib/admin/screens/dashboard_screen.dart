import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';
import '../data/app_dummy_state.dart';
import 'full_rab_screen.dart';
import 'division_rab_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onOpenDrawer;

  const DashboardScreen({super.key, this.onOpenDrawer});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _chartFilter = 0;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  String _selectedPeriode = 'Bulan Ini';
  String _selectedDivisi = 'Semua';

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim =
        CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: FadeTransition(
        opacity: _fadeAnim,
        child: CustomScrollView(
          slivers: [
            _buildSliverAppBar(),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildGlobalFilter()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildCriticalAlert()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildTopSummary()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildBudgetSummary()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildRabUsage()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildChartCard()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              sliver: SliverToBoxAdapter(child: _buildQuickActions()),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
              sliver: SliverToBoxAdapter(child: _buildRecentActivity()),
            ),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      pinned: true,
      floating: false,
      expandedHeight: 0,
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: AppColors.border,
      leading: IconButton(
        onPressed: widget.onOpenDrawer,
        icon: const Icon(
          Icons.menu_rounded,
          color: AppColors.textSecondary,
          size: 22,
        ),
      ),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Dashboard',
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
          Text('23 Mei 2026',
              style: const TextStyle(
                  fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
      actions: [
        Stack(
          alignment: Alignment.center,
          children: [
            IconButton(
              onPressed: () => _showNotificationSheet(),
              icon: const Icon(Icons.notifications_outlined,
                  color: AppColors.textSecondary, size: 22),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                    color: AppColors.danger, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: GestureDetector(
            onTap: () => _showProfileQuickSheet(),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                    colors: [AppColors.navy, AppColors.primary]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Text('A',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 14)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGlobalFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _filterChip('Periode', _selectedPeriode, Icons.calendar_today_rounded,
              () => _showPeriodeSheet()),
          const SizedBox(width: 8),
          _filterChip('Divisi', _selectedDivisi, Icons.business_rounded,
              () => _showDivisiSheet()),
          const SizedBox(width: 8),
          _filterChip('Semua Status', 'Semua', Icons.filter_list_rounded,
              () => _showStatusFilterSheet()),
        ],
      ),
    );
  }

  Widget _filterChip(
      String label, String value, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.border),
          boxShadow: [AppShadows.subtle],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: AppColors.primary),
            const SizedBox(width: 6),
            Text('$label: ',
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textMuted)),
            Text(value,
                style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(width: 4),
            const Icon(Icons.keyboard_arrow_down_rounded,
                size: 14, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildCriticalAlert() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.danger.withValues(alpha: 0.95),
            AppColors.danger.withValues(alpha: 0.75),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: AppColors.danger.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.warning_amber_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CRITICAL ALERT',
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1)),
                const SizedBox(height: 2),
                Text(
                  '2 item overbudget • 3 transaksi Non-RAB • 1 emergency',
                  style: TextStyle(
                      fontSize: 12, color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showCriticalItemsSheet(),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('Lihat',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger)),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTopSummary() {
    final items = [
      _SummaryData('Saldo', 'Rp 850 jt', Icons.account_balance_rounded,
          AppColors.primary, '+5.2%', true),
      _SummaryData('Pemasukan', 'Rp 620 jt', Icons.arrow_downward_rounded,
          AppColors.success, '+8.1%', true),
      _SummaryData('Pengeluaran', 'Rp 380 jt', Icons.arrow_upward_rounded,
          AppColors.danger, '+12.1%', false),
    ];
    return Row(
      children: items.asMap().entries.map((e) {
        final s = e.value;
        return Expanded(
          child: Container(
            margin: EdgeInsets.only(right: e.key < 2 ? 8 : 0),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
              boxShadow: [AppShadows.subtle],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: s.color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(s.icon, color: s.color, size: 16),
                ),
                const SizedBox(height: 10),
                Text(s.value,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(s.label,
                    style: const TextStyle(
                        fontSize: 10, color: AppColors.textSecondary),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 5, vertical: 2),
                  decoration: BoxDecoration(
                    color: s.trendUp
                        ? AppColors.successLight
                        : AppColors.dangerLight,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        s.trendUp
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 9,
                        color:
                            s.trendUp ? AppColors.success : AppColors.danger,
                      ),
                      const SizedBox(width: 2),
                      Text(s.trend,
                          style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: s.trendUp
                                  ? AppColors.success
                                  : AppColors.danger)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildBudgetSummary() {
    const totalRab = 2500000000.0;
    const realisasi = 1350000000.0;
    const sisa = totalRab - realisasi;
    final pct = realisasi / totalRab;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Budget Summary',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('Mei 2026',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _budgetItem('Total RAB', 'Rp 2,5 M'),
              _budgetDivider(),
              _budgetItem('Realisasi', 'Rp 1,35 M'),
              _budgetDivider(),
              _budgetItem('Sisa', 'Rp 1,15 M'),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 8,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: pct,
              child: Container(
                decoration: BoxDecoration(
                  color: pct > 0.9
                      ? AppColors.danger
                      : const Color(0xFF90CAF9),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Budget terpakai: ${(pct * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: 0.7))),
              Row(
                children: [
                  _buildBannerChip(Icons.check_circle_outline, 'Sesuai RAB'),
                  const SizedBox(width: 6),
                  _buildBannerChip(Icons.warning_amber_outlined, '3 Over'),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _budgetItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 10, color: Colors.white.withValues(alpha: 0.6))),
          const SizedBox(height: 2),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white)),
        ],
      ),
    );
  }

  Widget _budgetDivider() {
    return Container(
        width: 1, height: 30, color: Colors.white.withValues(alpha: 0.2),
        margin: const EdgeInsets.symmetric(horizontal: 8));
  }

  Widget _buildBannerChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: Colors.white),
          const SizedBox(width: 3),
          Text(label,
              style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildRabUsage() {
    final items = AppDummyState.rabItems;
    bool isOverQty(AppRabItem i) => i.qtySisa < 0;
    bool isAlmostEmpty(AppRabItem i) => i.qtySisa >= 0 && i.qtySisa <= i.qtyAwal * 0.15;
    final overQty = items.where(isOverQty).toList();
    final hampir = items.where(isAlmostEmpty).toList();
    final pending = items.where((i) => i.hasPendingApproval).toList();
    final totalRab = items.fold<double>(0.0, (s, i) => s + i.totalRab);
    final totalReal = items.fold<double>(0.0, (s, i) => s + i.totalRealisasi);
    final double usagePct = totalRab > 0 ? (totalReal / totalRab).clamp(0.0, 1.0).toDouble() : 0.0;

    String _fmt(double v) {
      if (v >= 1000000000) return '${(v / 1000000000).toStringAsFixed(1)}M';
      if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}jt';
      if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}rb';
      return v.toStringAsFixed(0);
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppShadows.subtle],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppColors.navy, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                const Icon(Icons.monitor_heart_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text('RAB Usage',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
                GestureDetector(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FullRabScreen())),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
                    child: const Row(children: [
                      Text('Lihat Semua', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                      SizedBox(width: 3),
                      Icon(Icons.open_in_new_rounded, size: 11, color: Colors.white),
                    ]),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF4ADE80), shape: BoxShape.circle)),
                      const SizedBox(width: 4),
                      const Text('LIVE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white, letterSpacing: 1)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Warnings
          if (overQty.isNotEmpty || hampir.isNotEmpty || pending.isNotEmpty)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              color: AppColors.danger.withValues(alpha: 0.05),
              child: Column(
                children: [
                  if (overQty.isNotEmpty)
                    _rabAlertRow(Icons.error_rounded, '${overQty.length} item melewati qty RAB', AppColors.danger),
                  if (hampir.isNotEmpty)
                    _rabAlertRow(Icons.warning_rounded, '${hampir.length} item hampir habis (sisa < 15%)', AppColors.warning),
                  if (pending.isNotEmpty)
                    _rabAlertRow(Icons.pending_rounded, '${pending.length} realisasi menunggu approval', AppColors.orange),
                ],
              ),
            ),
          // Stats row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                _rabStat('Total Item', '${items.length}', AppColors.primary),
                _rabDivider(),
                _rabStat('Total RAB', 'Rp ${_fmt(totalRab)}', AppColors.textPrimary),
                _rabDivider(),
                _rabStat('Realisasi', 'Rp ${_fmt(totalReal)}', AppColors.warning),
                _rabDivider(),
                _rabStat('Sisa Budget', 'Rp ${_fmt((totalRab - totalReal).abs())}',
                    totalReal > totalRab ? AppColors.danger : AppColors.success),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Progress bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('RAB Usage Progress', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    Text('${(usagePct * 100).toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
                            color: usagePct > 0.9 ? AppColors.danger : usagePct > 0.7 ? AppColors.warning : AppColors.success)),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: usagePct),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutCubic,
                    builder: (ctx, v, _) => LinearProgressIndicator(
                      value: v,
                      minHeight: 10,
                      backgroundColor: AppColors.primarySurface,
                      valueColor: AlwaysStoppedAnimation(
                          v > 0.9 ? AppColors.danger : v > 0.7 ? AppColors.warning : AppColors.success),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Per-item usage grid (top 4 items by usage%)
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Item Status', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                ...() {
                  final sorted = items.toList()
                    ..sort((a, b) => b.pctPemakaian.compareTo(a.pctPemakaian));
                  return sorted.take(4).map((item) {
                    final pct = item.pctPemakaian;
                    final barColor = item.qtySisa < 0
                        ? AppColors.danger
                        : item.qtySisa <= item.qtyAwal * 0.15
                            ? AppColors.warning
                            : AppColors.success;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(item.divCode, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w700, color: AppColors.primary)),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            flex: 3,
                            child: Text(item.itemName, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 4,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: pct.clamp(0.0, 1.0).toDouble(),
                                minHeight: 5,
                                backgroundColor: barColor.withValues(alpha: 0.1),
                                valueColor: AlwaysStoppedAnimation(barColor),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text('${(pct * 100).toStringAsFixed(0)}%',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: barColor)),
                        ],
                      ),
                    );
                  }).toList();
                }(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rabAlertRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 6),
          Text(text, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _rabStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: color), overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
          Text(label, style: const TextStyle(fontSize: 9, color: AppColors.textMuted), textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _rabDivider() => Container(width: 1, height: 24, color: AppColors.divider, margin: const EdgeInsets.symmetric(horizontal: 4));

  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppShadows.subtle],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tren Pengeluaran',
                        style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary)),
                    Text('6 Bulan Terakhir',
                        style: TextStyle(
                            fontSize: 11, color: AppColors.textMuted)),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: ['Semua', 'Div A', 'Div B']
                      .asMap()
                      .entries
                      .map((e) => GestureDetector(
                            onTap: () =>
                                setState(() => _chartFilter = e.key),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: _chartFilter == e.key
                                    ? AppColors.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(7),
                              ),
                              child: Text(
                                e.value,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: _chartFilter == e.key
                                        ? Colors.white
                                        : AppColors.textMuted),
                              ),
                            ),
                          ))
                      .toList(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 500,
                  getDrawingHorizontalLine: (value) => const FlLine(
                      color: AppColors.divider,
                      strokeWidth: 1,
                      dashArray: [4, 4]),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      interval: 500,
                      getTitlesWidget: (v, _) => Text(
                        '${(v / 1000).toStringAsFixed(0)}rb',
                        style: const TextStyle(
                            fontSize: 9, color: AppColors.textMuted),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, _) {
                        const months = [
                          'Des', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei'
                        ];
                        final idx = value.toInt();
                        if (idx < 0 || idx >= months.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(months[idx],
                              style: const TextStyle(
                                  fontSize: 10, color: AppColors.textMuted)),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 600),
                      FlSpot(1, 800),
                      FlSpot(2, 700),
                      FlSpot(3, 900),
                      FlSpot(4, 1100),
                      FlSpot(5, 1350),
                    ],
                    isCurved: true,
                    color: AppColors.primary,
                    barWidth: 2.5,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) =>
                          FlDotCirclePainter(
                        radius: 3.5,
                        color: Colors.white,
                        strokeColor: AppColors.primary,
                        strokeWidth: 2,
                      ),
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.primary.withValues(alpha: 0.15),
                          AppColors.primary.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 500),
                      FlSpot(1, 650),
                      FlSpot(2, 580),
                      FlSpot(3, 800),
                      FlSpot(4, 950),
                      FlSpot(5, 1100),
                    ],
                    isCurved: true,
                    color: AppColors.success,
                    barWidth: 1.5,
                    dashArray: [5, 5],
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _legendDot('Realisasi', AppColors.primary),
              const SizedBox(width: 16),
              _legendDot('Anggaran RAB', AppColors.success, dashed: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(String label, Color color, {bool dashed = false}) {
    return Row(
      children: [
        Container(
          width: 20,
          height: 2.5,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary)),
      ],
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      _QuickAction(Icons.add_card_rounded, 'Tambah Transaksi', AppColors.primary),
      _QuickAction(Icons.upload_file_rounded, 'Import RAB', AppColors.success),
      _QuickAction(Icons.receipt_long_rounded, 'Input Realisasi', AppColors.info),
      _QuickAction(Icons.approval_rounded, 'Approve', AppColors.warning),
      _QuickAction(Icons.download_rounded, 'Export', AppColors.purple),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Action',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: actions.asMap().entries.map((entry) {
            final a = entry.value;
            final idx = entry.key;
            return GestureDetector(
              onTap: () {
                switch (idx) {
                  case 0: _showSnack('Buka Cash Book untuk tambah transaksi'); break;
                  case 1: _showSnack('Buka RAB → Tab Import Excel untuk import'); break;
                  case 2: _showSnack('Buka Realisasi untuk input pengeluaran baru'); break;
                  case 3: _showSnack('Buka Approval untuk review pending item'); break;
                  case 4: _showSnack('Fitur export tersedia di laporan'); break;
                }
              },
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: a.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: a.color.withValues(alpha: 0.2)),
                    ),
                    child: Icon(a.icon, color: a.color, size: 22),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: 60,
                    child: Text(a.label,
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildRecentActivity() {
    final activities = [
      _Activity('Pembelian Besi Beton', 'Divisi Project', '-Rp 10 jt', false,
          '12 Mei', StatusType.sesuai),
      _Activity('Transfer Dana Proyek', 'Kas Project B', '+Rp 150 jt', true,
          '12 Mei', null),
      _Activity('Sewa Excavator', 'Divisi Project', '-Rp 5 jt', false,
          '11 Mei', StatusType.pending),
      _Activity('Pembelian Cat Tembok', 'Divisi Maintenance', '-Rp 2,5 jt',
          false, '11 Mei', StatusType.nonRab),
      _Activity('Penerimaan Invoice', 'Kas Utama', '+Rp 200 jt', true,
          '10 Mei', null),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [AppShadows.subtle],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Aktivitas Terkini',
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                GestureDetector(
                  onTap: () => _showAllActivitiesSheet(activities),
                  child: const Text('Lihat Semua',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary)),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ...activities.asMap().entries.map((e) {
            final a = e.value;
            final isLast = e.key == activities.length - 1;
            return Column(
              children: [
                ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: (a.isIncome ? AppColors.success : AppColors.danger)
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      a.isIncome
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded,
                      color: a.isIncome ? AppColors.success : AppColors.danger,
                      size: 18,
                    ),
                  ),
                  title: Text(a.name,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis),
                  subtitle: Row(
                    children: [
                      Text(a.source,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textMuted)),
                      if (a.status != null) ...[
                        const SizedBox(width: 6),
                        StatusBadge(
                            label: _statusLabel(a.status!), type: a.status!),
                      ],
                    ],
                  ),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(a.amount,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: a.isIncome
                                  ? AppColors.success
                                  : AppColors.danger)),
                      Text(a.date,
                          style: const TextStyle(
                              fontSize: 10, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16),
              ],
            );
          }),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  String _statusLabel(StatusType t) => switch (t) {
        StatusType.sesuai => 'Sesuai',
        StatusType.nonRab => 'Non RAB',
        StatusType.overbudget => 'Overbudget',
        StatusType.pending => 'Pending',
        _ => '',
      };

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showAllActivitiesSheet(List<_Activity> activities) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Row(
                  children: [
                    Expanded(child: Text('Semua Aktivitas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  controller: ctrl,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: activities.length,
                  separatorBuilder: (_, __) => const Divider(height: 1, indent: 16, endIndent: 16),
                  itemBuilder: (_, i) {
                    final a = activities[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: (a.isIncome ? AppColors.success : AppColors.danger).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          a.isIncome ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded,
                          color: a.isIncome ? AppColors.success : AppColors.danger,
                          size: 18,
                        ),
                      ),
                      title: Text(a.name, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                      subtitle: Row(
                        children: [
                          Text(a.source, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          if (a.status != null) ...[
                            const SizedBox(width: 6),
                            StatusBadge(label: _statusLabel(a.status!), type: a.status!),
                          ],
                        ],
                      ),
                      trailing: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(a.amount,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: a.isIncome ? AppColors.success : AppColors.danger)),
                          Text(a.date, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showNotificationSheet() {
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
            const Text('Notifikasi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            _notifItem(Icons.warning_rounded, 'Overbudget: Pekerjaan Struktur',
                'Melebihi anggaran 15%', AppColors.danger),
            _notifItem(Icons.pending_rounded, '3 Approval menunggu',
                'Ahmad Fauzi, Budi S, Doni P', AppColors.warning),
            _notifItem(Icons.check_circle_rounded,
                'Realisasi disetujui → CashBook dibuat', 'Upah Tukang Besi',
                AppColors.success),
          ],
        ),
      ),
    );
  }

  Widget _notifItem(
      IconData icon, String title, String subtitle, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary)),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPeriodeSheet() {
    final periods = [
      'Hari Ini', 'Minggu Ini', 'Bulan Ini', 'Bulan Lalu', 'Tahun Ini'
    ];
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
            const Text('Pilih Periode',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: periods
                  .map((p) => GestureDetector(
                        onTap: () {
                          setState(() => _selectedPeriode = p);
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedPeriode == p
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: _selectedPeriode == p
                                    ? AppColors.primary
                                    : AppColors.border),
                          ),
                          child: Text(p,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedPeriode == p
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

  void _showCriticalItemsSheet() {
    final criticalApprovals = AppDummyState.approvals
        .where((a) => a.priority == 'critical' || a.extraStatuses.isNotEmpty)
        .toList();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
              Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber_rounded, color: AppColors.danger, size: 22),
                    const SizedBox(width: 10),
                    const Expanded(child: Text('Critical & Alert Items', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(8)),
                      child: Text('${criticalApprovals.length}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: criticalApprovals.isEmpty
                    ? const Center(child: Text('Tidak ada item kritis', style: TextStyle(color: AppColors.textMuted)))
                    : ListView.separated(
                        controller: ctrl,
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                        itemCount: criticalApprovals.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final item = criticalApprovals[i];
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.dangerLight,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 38, height: 38,
                                  decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(10)),
                                  child: const Icon(Icons.priority_high_rounded, color: Colors.white, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.namaItem, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                                      Text('${item.divisi} • ${item.status}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                                      if (item.extraStatuses.isNotEmpty)
                                        Wrap(spacing: 4, children: item.extraStatuses.map((s) => Container(
                                          margin: const EdgeInsets.only(top: 4),
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(5)),
                                          child: Text(s, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: AppColors.danger)),
                                        )).toList()),
                                    ],
                                  ),
                                ),
                                Text('Rp ${_fmtAmt(item.totalRealisasi)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.danger)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStatusFilterSheet() {
    final statuses = ['Semua', 'Approved', 'Pending', 'Rejected', 'Revision', 'Overbudget', 'Non-RAB'];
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
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('Filter Status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: statuses.map((s) => GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(s, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showProfileQuickSheet() {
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
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            CircleAvatar(radius: 30, backgroundColor: AppColors.primary, child: const Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22))),
            const SizedBox(height: 12),
            const Text('Admin User', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const Text('admin@cashbook.id', style: TextStyle(fontSize: 13, color: AppColors.textMuted)),
            const SizedBox(height: 6),
            Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5), decoration: BoxDecoration(color: AppColors.primarySurface, borderRadius: BorderRadius.circular(8)), child: const Text('Super Admin', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary))),
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: OutlinedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.settings_rounded, size: 16),
                  label: const Text('Pengaturan'),
                  style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.border), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                )),
                const SizedBox(width: 12),
                Expanded(child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Logout berhasil'), behavior: SnackBarBehavior.floating));
                  },
                  icon: const Icon(Icons.logout_rounded, size: 16),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 12)),
                )),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _fmtAmt(double v) {
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(0)} jt';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)} rb';
    return v.toStringAsFixed(0);
  }

  void _showDivisiSheet() {
    const divisis = ['Semua', 'Div Project', 'Div Operational', 'Div Maintenance', 'Div Logistik'];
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
            const Text('Pilih Divisi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: divisis
                  .map((d) => GestureDetector(
                        onTap: () {
                          setState(() => _selectedDivisi = d);
                          Navigator.pop(context);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedDivisi == d
                                ? AppColors.primary
                                : AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: _selectedDivisi == d
                                    ? AppColors.primary
                                    : AppColors.border),
                          ),
                          child: Text(d,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedDivisi == d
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
}

class _SummaryData {
  final String label, value, trend;
  final IconData icon;
  final Color color;
  final bool trendUp;
  const _SummaryData(
      this.label, this.value, this.icon, this.color, this.trend, this.trendUp);
}

class _QuickAction {
  final IconData icon;
  final String label;
  final Color color;
  const _QuickAction(this.icon, this.label, this.color);
}

class _Activity {
  final String name, source, amount, date;
  final bool isIncome;
  final StatusType? status;
  const _Activity(
      this.name, this.source, this.amount, this.isIncome, this.date, this.status);
}

class _StatData {
  final String label, value;
  final IconData icon;
  final Color color;
  final String? trend;
  final bool? trendUp;
  const _StatData(
      this.label, this.value, this.icon, this.color, this.trend, this.trendUp);
}
