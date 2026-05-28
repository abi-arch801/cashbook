import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../data/app_dummy_state.dart';
import '../screens/dashboard_screen.dart';
import '../screens/cash_book_screen.dart';
import '../screens/rab_screen.dart';
import '../screens/approval_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/users_screen.dart';
import '../screens/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  List<_NavItem> get _navItems => [
        const _NavItem(Icons.dashboard_rounded, 'Dashboard', null),
        const _NavItem(Icons.account_balance_wallet_rounded, 'CashBook', null),
        const _NavItem(Icons.assignment_rounded, 'RAB', null),
        _NavItem(Icons.approval_rounded, 'Approval',
            AppDummyState.pendingCount > 0
                ? '${AppDummyState.pendingCount}'
                : null),
        const _NavItem(Icons.bar_chart_rounded, 'Reports', null),
      ];

  final List<Widget> _screens = const [
    DashboardScreen(),
    CashBookScreen(),
    RabScreen(),
    ApprovalScreen(),
    ReportsScreen(),
  ];

  void _onItemTap(int index) {
    HapticFeedback.lightImpact();
    setState(() => _selectedIndex = index);
  }

  final GlobalKey<ScaffoldState> _scaffoldKey =
    GlobalKey<ScaffoldState>();

@override
Widget build(BuildContext context) {
  return Scaffold(
    key: _scaffoldKey,
      backgroundColor: AppColors.background,
      body: Stack(
  children: [
    IndexedStack(
      index: _selectedIndex,
      children: _screens,
    ),

    Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      left: 8,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            _scaffoldKey.currentState?.openDrawer();
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.menu_rounded,
              size: 22,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    ),
  ],
),
      bottomNavigationBar: _buildBottomNav(),
      drawer: _buildDrawer(),
      floatingActionButton: _buildFAB(),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: _showQuickActionSheet,
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      elevation: 3,
      child: const Icon(Icons.add_rounded, size: 26),
    );
  }

  void _showQuickActionSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2))),
            ),
            const Padding(
              padding: EdgeInsets.only(bottom: 16),
              child: Text('Quick Action',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            ),
            _quickItem(Icons.add_card_rounded, 'Tambah Transaksi',
                'Buat transaksi kas masuk/keluar', AppColors.primary, () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 1);
              Future.delayed(const Duration(milliseconds: 300), () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content:
                        Text('Tap tombol Tambah di CashBook untuk input transaksi'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              });
            }),
            _quickItem(Icons.receipt_long_rounded, 'Input Realisasi',
                'Ajukan pengeluaran dari RAB', AppColors.info, () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 2);
            }),
            _quickItem(Icons.upload_file_rounded, 'Import RAB',
                'Upload file Excel Master RAB', AppColors.success, () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 2);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Buka tab Import Excel di RAB'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }),
            _quickItem(Icons.approval_rounded, 'Approval Pending',
                '${AppDummyState.pendingCount} item menunggu review',
                AppColors.warning, () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 3);
            }),
            _quickItem(Icons.download_rounded, 'Export Report',
                'Export PDF / Excel laporan', AppColors.purple, () {
              Navigator.pop(context);
              setState(() => _selectedIndex = 4);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Buka Export di Reports'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _quickItem(IconData icon, String title, String subtitle, Color color,
      VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.15)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w700)),
                  Text(subtitle,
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

  Widget _buildBottomNav() {
    final items = _navItems;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        boxShadow: [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            children: items.asMap().entries.map((e) {
              final index = e.key;
              final item = e.value;
              final isSelected = _selectedIndex == index;
              return Expanded(
                child: GestureDetector(
                  onTap: () => _onItemTap(index),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        vertical: 8, horizontal: 2),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withOpacity(0.08)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                item.icon,
                                key: ValueKey(isSelected),
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textMuted,
                                size: 22,
                              ),
                            ),
                            if (item.badge != null)
                              Positioned(
                                right: -6,
                                top: -4,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 5, vertical: 1),
                                  decoration: BoxDecoration(
                                    color: AppColors.danger,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.white, width: 1.5),
                                  ),
                                  child: Text(
                                    item.badge!,
                                    style: const TextStyle(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textMuted,
                          ),
                          child: Text(item.label,
                              overflow: TextOverflow.ellipsis),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: AppColors.sidebarBg,
      child: SafeArea(
        child: Column(
          children: [
            _buildDrawerHeader(),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                children: [
                  _buildDrawerSectionLabel('MENU UTAMA'),
                  ...[0, 1, 2, 3, 4].map((i) => _buildDrawerItem(i)),
                  const SizedBox(height: 12),
                  _buildDrawerSectionLabel('ADMINISTRASI'),
                  _buildDrawerExtItem(Icons.people_rounded, 'Manajemen User',
                      () => _openPage(context, const UsersScreen())),
                  _buildDrawerExtItem(Icons.settings_rounded, 'Pengaturan',
                      () => _openPage(context, const SettingsScreen())),
                ],
              ),
            ),
            _buildDrawerFooter(),
          ],
        ),
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Widget _buildDrawerHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0x20FFFFFF))),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.sidebarActive,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.account_balance_wallet_rounded,
                color: Colors.white, size: 22),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                          text: 'CashBook ',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Colors.white)),
                      TextSpan(
                          text: 'RAB',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF90CAF9))),
                    ],
                  ),
                ),
                const Text('Finance Command Center',
                    style:
                        TextStyle(fontSize: 11, color: Color(0x80FFFFFF))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Text(label,
          style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: Color(0x60FFFFFF),
              letterSpacing: 1)),
    );
  }

  Widget _buildDrawerItem(int index) {
    final items = _navItems;
    final item = items[index];
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        _onItemTap(index);
        Navigator.pop(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.sidebarActive.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? AppColors.sidebarActive.withOpacity(0.3)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.sidebarActive
                    : Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(item.icon,
                  color: isSelected ? Colors.white : AppColors.sidebarText,
                  size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(item.label,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                          ? Colors.white
                          : AppColors.sidebarText)),
            ),
            if (item.badge != null)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(item.badge!,
                    style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: Colors.white)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerExtItem(
      IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.sidebarText, size: 16),
            ),
            const SizedBox(width: 10),
            Text(label,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.sidebarText)),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerFooter() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0x20FFFFFF))),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: AppColors.sidebarActive,
            child: const Text('A',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 16)),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Admin User',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white)),
                Text('Super Admin',
                    style:
                        TextStyle(fontSize: 11, color: Color(0x60FFFFFF))),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logout berhasil'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.logout_rounded,
                color: Color(0x80FFFFFF), size: 20),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(maxWidth: 36, maxHeight: 36),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  final String? badge;
  const _NavItem(this.icon, this.label, this.badge);
}
