import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/settings_provider.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        title: const Text('Pengaturan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header('Notifikasi'),
          _Section(children: [
            _Toggle(Icons.notifications_outlined, 'Push Notification', 'Terima notifikasi real-time',
                settings.pushNotifications, () => ref.read(settingsProvider.notifier).toggle('push')),
            _Toggle(Icons.email_outlined, 'Email Notification', 'Ringkasan harian via email',
                settings.emailNotifications, () => ref.read(settingsProvider.notifier).toggle('email')),
          ]),
          const SizedBox(height: 16),
          _Header('Keamanan'),
          _Section(children: [
            _Toggle(Icons.security, 'Autentikasi 2 Faktor', 'Lapisan keamanan tambahan saat login',
                settings.twoFactorAuth, () => ref.read(settingsProvider.notifier).toggle('2fa')),
            _Toggle(Icons.fingerprint, 'Login Biometrik', 'Masuk dengan sidik jari / Face ID',
                settings.biometric, () => ref.read(settingsProvider.notifier).toggle('bio')),
          ]),
          const SizedBox(height: 16),
          _Header('Tentang'),
          _Section(children: [
            _Tile(Icons.info_outline, 'Versi Aplikasi', '1.0.0 (Build 1)', null),
            _Tile(Icons.help_outline, 'Bantuan & FAQ', null, () {}),
            _Tile(Icons.privacy_tip_outlined, 'Kebijakan Privasi', null, () {}),
            _Tile(Icons.description_outlined, 'Syarat & Ketentuan', null, () {}),
          ]),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  const _Header(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(title.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppTheme.textSecondary, letterSpacing: 0.8)),
  );
}

class _Section extends StatelessWidget {
  final List<Widget> children;
  const _Section({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
    child: Column(
      children: children.asMap().entries.map((e) => Column(
        children: [e.value, if (e.key < children.length - 1) const Divider(height: 1, indent: 52)],
      )).toList(),
    ),
  );
}

class _Toggle extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final VoidCallback onChanged;
  const _Toggle(this.icon, this.title, this.subtitle, this.value, this.onChanged);

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: AppTheme.infoLight, borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: AppTheme.primaryBlue, size: 18),
    ),
    title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
    trailing: Switch(value: value, onChanged: (_) => onChanged(), activeColor: AppTheme.primaryBlue),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  const _Tile(this.icon, this.title, this.value, this.onTap);

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Container(
      width: 36, height: 36,
      decoration: BoxDecoration(color: AppTheme.infoLight, borderRadius: BorderRadius.circular(10)),
      child: Icon(icon, color: AppTheme.primaryBlue, size: 18),
    ),
    title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
    trailing: value != null
        ? Text(value!, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary))
        : onTap != null ? const Icon(Icons.chevron_right, size: 18, color: AppTheme.textSecondary) : null,
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
  );
}
