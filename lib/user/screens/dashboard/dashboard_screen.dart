import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/rab_provider.dart';
import '../../providers/approval_provider.dart';
import '../../providers/cash_book_provider.dart';
import '../../providers/notification_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/kpi_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/utils/currency_utils.dart';
import '../../core/utils/date_utils.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final rabSummary   = ref.watch(rabSummaryProvider);
    final pendingCount = ref.watch(pendingApprovalCountProvider);
    final cashSummary  = ref.watch(cashBookSummaryProvider);
    final unread       = ref.watch(unreadCountProvider);
    final recentRabs   = ref.watch(rabListProvider('all'));

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: CustomScrollView(
        slivers: [
          // ─── App bar ───────────────────────────────────────────────────────
          SliverAppBar(
            pinned: true,
            expandedHeight: 140,
            backgroundColor: AppTheme.primaryDark,
            foregroundColor: Colors.white,
            elevation: 0,
            actions: [
              Stack(
                alignment: Alignment.topRight,
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications_outlined),
                    onPressed: () => context.push('/notifications'),
                  ),
                  if ((unread.value ?? 0) > 0)
                    Positioned(
                      top: 8, right: 8,
                      child: Container(
                        width: 16, height: 16,
                        decoration: const BoxDecoration(color: AppTheme.error, shape: BoxShape.circle),
                        child: Center(child: Text('${unread.value}', style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800))),
                      ),
                    ),
                ],
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryDark, AppTheme.primaryMid],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${user?.name.split(' ').first ?? ''}!',
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${user?.position} · ${user?.department}',
                      style: const TextStyle(color: Color(0xFF90B4CE), fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Role chip ───────────────────────────────────────────────
              Container(
                color: AppTheme.primaryDark,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Row(
                  children: [
                    _Chip(user?.role.label ?? ''),
                    const SizedBox(width: 8),
                    _Chip(user?.scope.label ?? ''),
                  ],
                ),
              ),

              // ─── KPI Cards ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.3,
                  children: [
                    KpiCard(
                      title: 'Total Anggaran',
                      value: rabSummary.when(data: (d) => CurrencyUtils.formatIDR(d['totalBudget'] ?? 0, compact: true), loading: () => '...', error: (_,__) => '-'),
                      icon: Icons.description_outlined,
                      iconColor: AppTheme.primaryBlue,
                      iconBg: AppTheme.infoLight,
                      onTap: () => context.go('/rab'),
                    ),
                    KpiCard(
                      title: 'Perlu Persetujuan',
                      value: pendingCount.when(data: (c) => '$c item', loading: () => '...', error: (_,__) => '-'),
                      icon: Icons.pending_actions_outlined,
                      iconColor: AppTheme.warning,
                      iconBg: AppTheme.warningLight,
                      onTap: () => context.go('/approval'),
                    ),
                    KpiCard(
                      title: 'Saldo Kas',
                      value: cashSummary.when(data: (d) => CurrencyUtils.formatIDR(d['balance'] ?? 0, compact: true), loading: () => '...', error: (_,__) => '-'),
                      icon: Icons.account_balance_wallet_outlined,
                      iconColor: AppTheme.success,
                      iconBg: AppTheme.successLight,
                      onTap: () => context.go('/cash-book'),
                    ),
                    KpiCard(
                      title: 'Notifikasi',
                      value: unread.when(data: (c) => '$c belum dibaca', loading: () => '...', error: (_,__) => '-'),
                      icon: Icons.notifications_outlined,
                      iconColor: AppTheme.error,
                      iconBg: AppTheme.errorLight,
                      onTap: () => context.push('/notifications'),
                    ),
                  ],
                ),
              ),

              // ─── Budget bar ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: rabSummary.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_,__) => const SizedBox.shrink(),
                  data: (d) {
                    final total = (d['totalBudget'] as double? ?? 1);
                    final realized = (d['totalRealized'] as double? ?? 0);
                    final rate = total > 0 ? (realized / total).clamp(0.0, 1.0) : 0.0;
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.divider),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Text('Realisasi Anggaran', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                              const Spacer(),
                              Text('${(rate * 100).toStringAsFixed(1)}%', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: rate.toDouble(),
                              backgroundColor: AppTheme.infoLight,
                              color: rate > 0.9 ? AppTheme.error : rate > 0.7 ? AppTheme.warning : AppTheme.success,
                              minHeight: 10,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Aktual: ${CurrencyUtils.formatIDR(realized, compact: true)}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              Text('Total: ${CurrencyUtils.formatIDR(total, compact: true)}', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // ─── Quick menu ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
                child: SectionHeader(title: 'Menu', actionLabel: null),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.85,
                  children: [
                    _MenuIcon(Icons.description_outlined, 'RAB', () => context.go('/rab')),
                    _MenuIcon(Icons.approval_outlined, 'Approval', () => context.go('/approval')),
                    _MenuIcon(Icons.receipt_long_outlined, 'Realisasi', () => context.go('/realization')),
                    _MenuIcon(Icons.bar_chart_outlined, 'Laporan', () => context.go('/reports')),
                    _MenuIcon(Icons.book_outlined, 'Buku Kas', () => context.go('/cash-book')),
                    _MenuIcon(Icons.history, 'Audit Log', () => context.go('/audit-log')),
                    _MenuIcon(Icons.settings_outlined, 'Pengaturan', () => context.go('/settings')),
                    _MenuIcon(Icons.grid_view_outlined, 'Lainnya', () {}),
                  ],
                ),
              ),

              // ─── Recent RABs ─────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: SectionHeader(title: 'Aktivitas Terbaru', actionLabel: 'Lihat Semua', onAction: () => context.go('/rab')),
              ),
              recentRabs.when(
                loading: () => const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
                error: (e, _) => Padding(padding: const EdgeInsets.all(16), child: Text('$e')),
                data: (rabs) => ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: rabs.take(4).length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final rab = rabs[i];
                    return GestureDetector(
                      onTap: () => context.push('/rab/${rab.id}'),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(color: AppTheme.infoLight, borderRadius: BorderRadius.circular(10)),
                              child: const Icon(Icons.description_outlined, color: AppTheme.primaryBlue, size: 22),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(rab.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text(rab.code, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                StatusBadge(status: rab.status, small: true),
                                const SizedBox(height: 4),
                                Text(AppDateUtils.timeAgo(rab.createdAt), style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary)),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
            ],
          )),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  const _Chip(this.label);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20)),
    child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
  );
}

class _MenuIcon extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _MenuIcon(this.icon, this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52, height: 52,
            decoration: BoxDecoration(
              color: AppTheme.bgCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppTheme.divider),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 6, offset: const Offset(0, 2))],
            ),
            child: Icon(icon, color: AppTheme.primaryBlue, size: 24),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500, color: AppTheme.textPrimary), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
