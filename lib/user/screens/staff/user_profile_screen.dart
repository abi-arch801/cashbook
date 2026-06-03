import 'package:flutter/material.dart';
import '../../../admin/theme/app_theme.dart';
import '../../../admin/data/app_dummy_state.dart';
import '../../user_app_shell.dart';
import '../../widgets/user_ui_widgets.dart';
import '../../../login_screen.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  int _count(String status) => AppDummyState.approvals
      .where((a) => a.submittedBy == StaffCurrentUser.name && a.status == status)
      .length;

  int get _total => AppDummyState.approvals
      .where((a) => a.submittedBy == StaffCurrentUser.name)
      .length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(automaticallyImplyLeading: false, title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 110),
        children: [
          UserCard(
            child: Column(
              children: const [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.primary,
                  child: Text('AF', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white)),
                ),
                SizedBox(height: 12),
                Text(StaffCurrentUser.name, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                SizedBox(height: 3),
                Text(StaffCurrentUser.email, style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                SizedBox(height: 10),
                UserStatusPill(text: '${StaffCurrentUser.role} • ${StaffCurrentUser.divisionCode}'),
              ],
            ),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            childAspectRatio: 1.2,
            children: [
              _stat('Total', '$_total', AppColors.primary),
              _stat('Approved', '${_count('Approved')}', AppColors.success),
              _stat('Rejected', '${_count('Rejected')}', AppColors.danger),
            ],
          ),
          const SizedBox(height: 14),
          _menu(context, Icons.edit_rounded, 'Edit Profile', 'Dummy action'),
          _menu(context, Icons.help_outline_rounded, 'Bantuan', 'Panduan singkat penggunaan'),
          _menu(context, Icons.logout_rounded, 'Logout', 'Keluar dari akun', danger: true),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return UserCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color)),
          const SizedBox(height: 3),
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, IconData icon, String title, String subtitle, {bool danger = false}) {
    final color = danger ? AppColors.danger : AppColors.textPrimary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: UserCard(
        onTap: () {
          if (danger) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (_) => const LoginScreen()),
              (route) => false,
            );
            return;
          }
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title ditekan')),
          );
        },
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: color)),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}

class UserStatusPill extends StatelessWidget {
  final String text;
  const UserStatusPill({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primarySurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.primary)),
    );
  }
}
