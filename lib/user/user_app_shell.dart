import 'package:flutter/material.dart';
import '../admin/theme/app_theme.dart';
import 'screens/staff/user_home_screen.dart';
import 'screens/staff/user_realisasi_screen.dart';
import 'screens/staff/user_history_screen.dart';
import 'screens/staff/user_profile_screen.dart';

class StaffCurrentUser {
  static const String name = 'Ahmad Fauzi';
  static const String email = 'ahmad@cashbook.id';
  static const String divisionCode = 'DIV-001';
  static const String divisionName = 'Operasional';
  static const String role = 'Staff';
  static const String avatar = 'AF';
}

class UserAppShell extends StatefulWidget {
  const UserAppShell({super.key});

  @override
  State<UserAppShell> createState() => _UserAppShellState();
}

class _UserAppShellState extends State<UserAppShell> {
  int _index = 0;

  late final List<Widget> _screens = [
    UserHomeScreen(onCreateRealisasi: () => _goTo(1)),
    UserRealisasiScreen(onGoHome: () => _goTo(0)),
    const UserHistoryScreen(),
    const UserProfileScreen(),
  ];

  void _goTo(int index) {
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    final items = <_UserNavItem>[
      const _UserNavItem(Icons.home_rounded, 'Home'),
      const _UserNavItem(Icons.add_circle_rounded, 'Realisasi'),
      const _UserNavItem(Icons.history_rounded, 'Riwayat'),
      const _UserNavItem(Icons.person_rounded, 'Profile'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
        boxShadow: [AppShadows.subtle],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: items.asMap().entries.map((entry) {
              final idx = entry.key;
              final item = entry.value;
              final selected = idx == _index;
              return Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _goTo(idx),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primarySurface : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.icon,
                          size: 23,
                          color: selected ? AppColors.primary : AppColors.textMuted,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                            color: selected ? AppColors.primary : AppColors.textMuted,
                          ),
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
}

class _UserNavItem {
  final IconData icon;
  final String label;
  const _UserNavItem(this.icon, this.label);
}
