import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_utils.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).value;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: AppTheme.primaryDark,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                    colors: [AppTheme.primaryDark, AppTheme.primaryMid],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        child: Text(user.name[0], style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(height: 12),
                      Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                      Text(user.position, style: const TextStyle(color: Color(0xFF90B4CE), fontSize: 12)),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _Chip(user.role.label),
                          const SizedBox(width: 8),
                          _Chip(user.scope.label),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Info
                  _Section(
                    title: 'Informasi Akun',
                    children: [
                      _ProfileItem(Icons.email_outlined, 'Email', user.email),
                      _ProfileItem(Icons.phone_outlined, 'Telepon', user.phone),
                      _ProfileItem(Icons.business_outlined, 'Departemen', user.department),
                      _ProfileItem(Icons.work_outline, 'Jabatan', user.position),
                      _ProfileItem(Icons.calendar_today_outlined, 'Bergabung', AppDateUtils.formatDate(user.createdAt)),
                      if (user.lastLogin != null)
                        _ProfileItem(Icons.login, 'Login Terakhir', AppDateUtils.formatDateTime(user.lastLogin!)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _Section(
                    title: 'Keamanan & Pengaturan',
                    children: [
                      _MenuTile(Icons.lock_outline, 'Ubah Password', AppTheme.primaryBlue, () => _showChangePass(context)),
                      _MenuTile(Icons.security, 'Autentikasi Dua Faktor', AppTheme.primaryBlue, () => context.go('/settings')),
                      _MenuTile(Icons.settings_outlined, 'Pengaturan Aplikasi', AppTheme.primaryBlue, () => context.go('/settings')),
                      _MenuTile(Icons.history, 'Audit Log', AppTheme.primaryBlue, () => context.go('/audit-log')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Permissions
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Hak Akses', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        const Divider(height: 16),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: user.role.permissions.take(12).map((p) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: AppTheme.infoLight, borderRadius: BorderRadius.circular(6)),
                            child: Text('${p.module}:${p.action}', style: const TextStyle(fontSize: 9, color: AppTheme.primaryBlue, fontWeight: FontWeight.w500)),
                          )).toList(),
                        ),
                        if (user.role.permissions.length > 12) ...[
                          const SizedBox(height: 8),
                          Text('+${user.role.permissions.length - 12} izin lainnya', style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Logout
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => _logout(context, ref),
                      icon: const Icon(Icons.logout, color: AppTheme.error),
                      label: const Text('Keluar dari Akun', style: TextStyle(color: AppTheme.error, fontWeight: FontWeight.w700)),
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error)),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showChangePass(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2)))),
              const SizedBox(height: 16),
              const Text('Ubah Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password Lama')),
              const SizedBox(height: 12),
              const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Password Baru')),
              const SizedBox(height: 12),
              const TextField(obscureText: true, decoration: InputDecoration(labelText: 'Konfirmasi Password')),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Simpan Password'),
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar?', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(authStateProvider.notifier).logout();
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

class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700))),
        const Divider(height: 16),
        ...children,
        const SizedBox(height: 8),
      ],
    ),
  );
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileItem(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 10),
        SizedBox(width: 90, child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
      ],
    ),
  );
}

class _MenuTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _MenuTile(this.icon, this.label, this.color, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
    dense: true,
    leading: Container(
      width: 32, height: 32,
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, color: color, size: 16),
    ),
    title: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
    trailing: const Icon(Icons.chevron_right, size: 18, color: AppTheme.textSecondary),
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
  );
}
