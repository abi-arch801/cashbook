import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers/notification_provider.dart';
import '../providers/auth_provider.dart';
import '../core/theme/app_theme.dart';
import '../core/constants/permission_constants.dart';

class HomeScreen extends ConsumerWidget {
  final Widget child;
  final String location;

  const HomeScreen({super.key, required this.child, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    final unread = ref.watch(unreadCountProvider).value ?? 0;

    final canViewApproval = user?.role.hasPermission(PermissionConstants.moduleApproval, PermissionConstants.canView) ?? false;

    final tabs = [
      _NavTab(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home', path: '/'),
      _NavTab(icon: Icons.description_outlined, activeIcon: Icons.description, label: 'RAB', path: '/rab'),
      if (canViewApproval)
        _NavTab(icon: Icons.approval_outlined, activeIcon: Icons.approval, label: 'Approval', path: '/approval'),
      _NavTab(icon: Icons.account_balance_wallet_outlined, activeIcon: Icons.account_balance_wallet, label: 'Kas', path: '/cash-book'),
      _NavTab(icon: Icons.person_outline, activeIcon: Icons.person, label: 'Profil', path: '/profile'),
    ];

    int currentIdx = 0;
    for (int i = 0; i < tabs.length; i++) {
      if (location.startsWith(tabs[i].path) && (tabs[i].path != '/' || location == '/')) {
        currentIdx = i;
      }
    }

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppTheme.divider)),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2))],
        ),
        child: BottomNavigationBar(
          currentIndex: currentIdx,
          onTap: (i) => context.go(tabs[i].path),
          items: tabs.map((tab) => BottomNavigationBarItem(
            icon: tab.path == '/approval' && unread > 0
                ? Badge(label: Text('$unread', style: const TextStyle(fontSize: 9)), child: Icon(tab.icon))
                : tab.path == '/notifications' && unread > 0
                  ? Badge(label: Text('$unread', style: const TextStyle(fontSize: 9)), child: Icon(tab.icon))
                  : Icon(tab.icon),
            activeIcon: Icon(tab.activeIcon),
            label: tab.label,
          )).toList(),
        ),
      ),
    );
  }
}

class _NavTab {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String path;
  const _NavTab({required this.icon, required this.activeIcon, required this.label, required this.path});
}
