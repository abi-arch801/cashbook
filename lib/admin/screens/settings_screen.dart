import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifOverbudget = true;
  bool _notifNonRab = true;
  bool _notifApproval = true;
  bool _notifBackup = false;
  bool _autoBackup = true;
  bool _darkMode = false;
  bool _faceId = true;
  bool _twoFactor = false;
  String _currency = 'IDR (Rp)';
  String _language = 'Bahasa Indonesia';
  String _dateFormat = 'DD/MM/YYYY';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildAppBar(),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverToBoxAdapter(child: _buildProfileCard()),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _buildSection('Preferensi Aplikasi', [
                _buildDropdownTile(Icons.attach_money_rounded, 'Mata Uang', _currency, AppColors.success, ['IDR (Rp)', 'USD (\$)', 'SGD (S\$)'], (v) => setState(() => _currency = v!)),
                _buildDropdownTile(Icons.language_rounded, 'Bahasa', _language, AppColors.info, ['Bahasa Indonesia', 'English', '日本語'], (v) => setState(() => _language = v!)),
                _buildDropdownTile(Icons.date_range_rounded, 'Format Tanggal', _dateFormat, AppColors.purple, ['DD/MM/YYYY', 'MM/DD/YYYY', 'YYYY-MM-DD'], (v) => setState(() => _dateFormat = v!)),
                _buildSwitchTile(Icons.dark_mode_outlined, 'Mode Gelap', 'Tampilan tema gelap', AppColors.navy, _darkMode, (v) => setState(() => _darkMode = v)),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _buildSection('Notifikasi', [
                _buildSwitchTile(Icons.warning_amber_rounded, 'Alert Overbudget', 'Notifikasi saat melebihi anggaran', AppColors.danger, _notifOverbudget, (v) => setState(() => _notifOverbudget = v)),
                _buildSwitchTile(Icons.report_rounded, 'Non-RAB Alert', 'Notifikasi transaksi di luar RAB', AppColors.warning, _notifNonRab, (v) => setState(() => _notifNonRab = v)),
                _buildSwitchTile(Icons.approval_rounded, 'Approval Pending', 'Notifikasi menunggu persetujuan', AppColors.primary, _notifApproval, (v) => setState(() => _notifApproval = v)),
                _buildSwitchTile(Icons.backup_rounded, 'Backup Reminder', 'Pengingat backup data harian', AppColors.info, _notifBackup, (v) => setState(() => _notifBackup = v)),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _buildSection('Keamanan', [
                _buildSwitchTile(Icons.fingerprint_rounded, 'Face ID / Fingerprint', 'Login menggunakan biometrik', AppColors.success, _faceId, (v) => setState(() => _faceId = v)),
                _buildSwitchTile(Icons.security_rounded, 'Two-Factor Auth', 'Keamanan 2 langkah via OTP', AppColors.purple, _twoFactor, (v) => setState(() => _twoFactor = v)),
                _buildNavTile(Icons.lock_outline_rounded, 'Ganti Password', 'Ubah password akun Anda', AppColors.primary, () => _showChangePasswordSheet()),
                _buildNavTile(Icons.devices_rounded, 'Perangkat Login', 'Kelola sesi perangkat aktif', AppColors.info, () => _showSessionsSheet()),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _buildSection('Data & Backup', [
                _buildSwitchTile(Icons.cloud_sync_rounded, 'Auto Backup', 'Backup otomatis data setiap hari', AppColors.info, _autoBackup, (v) => setState(() => _autoBackup = v)),
                _buildNavTile(Icons.cloud_upload_outlined, 'Backup Sekarang', 'Simpan data ke cloud storage', AppColors.success, () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Backup berhasil disimpan'), backgroundColor: AppColors.success),
                  );
                }),
                _buildNavTile(Icons.file_download_outlined, 'Export Data', 'Download semua data ke Excel/PDF', AppColors.primary, _showExportSheet),
                _buildNavTile(Icons.restore_rounded, 'Restore Data', 'Pulihkan data dari backup', AppColors.warning, () => _showRestoreDialog()),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _buildSection('Informasi', [
                _buildInfoTile(Icons.info_outline_rounded, 'Versi Aplikasi', 'v1.0.0 (Build 100)'),
                _buildInfoTile(Icons.business_rounded, 'Perusahaan', 'PT Karya Manunggal'),
                _buildNavTile(Icons.description_outlined, 'Kebijakan Privasi', 'Baca ketentuan penggunaan', AppColors.info, () => _showPrivacySheet()),
                _buildNavTile(Icons.help_outline_rounded, 'Bantuan & Dukungan', 'Hubungi tim support', AppColors.success, () => _showSupportSheet()),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
            sliver: SliverToBoxAdapter(child: _buildLogoutButton()),
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      pinned: true,
      floating: false,
      expandedHeight: 0,
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: AppColors.border,
      title: const Text(
        'Pengaturan',
        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 16, offset: const Offset(0, 6)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
            ),
            child: const Center(
              child: Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 24)),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Admin User',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                const Text('admin@cashbook.id',
                    style: TextStyle(fontSize: 12, color: Colors.white70)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
                  ),
                  child: const Text('Super Admin',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white)),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => _showEditProfileSheet(),
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(11),
              ),
              child: const Icon(Icons.edit_outlined, color: Colors.white, size: 18),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, List<Widget> tiles) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            title.toUpperCase(),
            style: const TextStyle(
                fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textMuted, letterSpacing: 1),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
            boxShadow: [AppShadows.subtle],
          ),
          child: Column(
            children: tiles.asMap().entries.map((e) {
              final isLast = e.key == tiles.length - 1;
              return Column(
                children: [
                  e.value,
                  if (!isLast) const Divider(height: 1, indent: 56),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSwitchTile(IconData icon, String title, String subtitle, Color color, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                Text(subtitle,
                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged, activeColor: color),
        ],
      ),
    );
  }

  Widget _buildNavTile(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
                  Text(subtitle,
                      style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownTile(IconData icon, String title, String value, Color color, List<String> options, ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
          DropdownButton<String>(
            value: value,
            underline: const SizedBox(),
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary, fontWeight: FontWeight.w500),
            items: options.map((o) => DropdownMenuItem(value: o, child: Text(o, style: const TextStyle(fontSize: 11)))).toList(),
            onChanged: onChanged,
            icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: AppColors.textMuted),
            alignment: Alignment.centerRight,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: AppColors.surfaceVariant, borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.textMuted, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(title,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          ),
          Text(value, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: _showLogoutDialog,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.dangerLight,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.danger.withValues(alpha: 0.2)),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout_rounded, color: AppColors.danger, size: 20),
            SizedBox(width: 10),
            Text('Keluar dari Akun',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.danger)),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.w800)),
        content: const Text('Yakin ingin keluar dari aplikasi? Semua sesi akan diakhiri.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordSheet() {
    final oldCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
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
              const Text('Ganti Password', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              TextField(controller: oldCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password Lama')),
              const SizedBox(height: 12),
              TextField(controller: newCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Password Baru', hintText: 'Min. 8 karakter')),
              const SizedBox(height: 12),
              TextField(controller: confirmCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'Konfirmasi Password Baru')),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    if (newCtrl.text != confirmCtrl.text) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Password tidak cocok'), backgroundColor: AppColors.danger),
                      );
                      return;
                    }
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Password berhasil diubah'), backgroundColor: AppColors.success),
                    );
                  },
                  child: const Text('Simpan Password', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfileSheet() {
    final nameCtrl = TextEditingController(text: 'Admin User');
    final emailCtrl = TextEditingController(text: 'admin@cashbook.id');
    final positionCtrl = TextEditingController(text: 'Super Admin');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: Container(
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
              const Text('Edit Profil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nama Lengkap')),
              const SizedBox(height: 12),
              TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              TextField(controller: positionCtrl, decoration: const InputDecoration(labelText: 'Jabatan')),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Profil berhasil diperbarui'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating),
                    );
                  },
                  child: const Text('Simpan Perubahan', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSessionsSheet() {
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
            const Text('Perangkat Login', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Sesi aktif pada perangkat Anda', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 16),
            ...[
              ('iPhone 14 Pro', 'iOS 17 • Jakarta', Icons.phone_iphone_rounded, true),
              ('MacBook Pro', 'macOS Sonoma • Jakarta', Icons.laptop_mac_rounded, true),
              ('Chrome Windows', 'Browser • Surabaya', Icons.computer_rounded, false),
            ].map((s) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: s.$4 ? AppColors.primarySurface : AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: s.$4 ? AppColors.primary.withValues(alpha: 0.3) : AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(s.$3, color: s.$4 ? AppColors.primary : AppColors.textMuted, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Text(s.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                          if (s.$4) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(5)),
                              child: const Text('Aktif', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Colors.white)),
                            ),
                          ],
                        ]),
                        Text(s.$2, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  if (!s.$4)
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Sesi perangkat diakhiri'), behavior: SnackBarBehavior.floating),
                        );
                      },
                      child: const Text('Hapus', style: TextStyle(color: AppColors.danger, fontSize: 12)),
                    ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }

  void _showRestoreDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Restore Data', style: TextStyle(fontWeight: FontWeight.w800)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pilih sumber backup:'),
            const SizedBox(height: 16),
            ...[
              ('Backup 23 Mei 2026 — 08:00', Icons.cloud_rounded, AppColors.primary),
              ('Backup 22 Mei 2026 — 18:30', Icons.cloud_rounded, AppColors.info),
              ('Backup 21 Mei 2026 — 07:45', Icons.cloud_rounded, AppColors.info),
            ].map((b) => GestureDetector(
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Restore dari "${b.$1}" berhasil'), backgroundColor: AppColors.success, behavior: SnackBarBehavior.floating),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: b.$3.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: b.$3.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(b.$2, color: b.$3, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(b.$1, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600))),
                    const Icon(Icons.restore_rounded, color: AppColors.textMuted, size: 16),
                  ],
                ),
              ),
            )),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        ],
      ),
    );
  }

  void _showPrivacySheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.6,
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
                padding: EdgeInsets.all(20),
                child: Text('Kebijakan Privasi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  controller: ctrl,
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 40),
                  children: const [
                    Text('1. Pengumpulan Data', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text('Aplikasi CashBook RAB mengumpulkan data keuangan perusahaan yang Anda masukkan. Data ini disimpan secara terenkripsi dan tidak dibagikan kepada pihak ketiga tanpa persetujuan Anda.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
                    SizedBox(height: 16),
                    Text('2. Keamanan Data', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text('Seluruh data dienkripsi menggunakan AES-256. Backup otomatis dilakukan setiap hari ke server cloud terenkripsi. Akses data dibatasi hanya untuk pengguna yang terotorisasi.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
                    SizedBox(height: 16),
                    Text('3. Hak Pengguna', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text('Anda berhak meminta penghapusan data, ekspor data dalam format standar, dan mengetahui bagaimana data Anda digunakan. Hubungi admin@cashbook.id untuk permintaan terkait data.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
                    SizedBox(height: 16),
                    Text('4. Kontak', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    SizedBox(height: 6),
                    Text('PT Karya Manunggal\nadmin@cashbook.id\n+62 21 1234 5678', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.6)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSupportSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 20),
            const Text('Bantuan & Dukungan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('Tim support kami siap membantu Anda', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
            const SizedBox(height: 20),
            ...[
              ('WhatsApp Support', Icons.chat_rounded, AppColors.success, '+62 811 2345 678'),
              ('Email Dukungan', Icons.email_rounded, AppColors.info, 'support@cashbook.id'),
              ('FAQ & Dokumentasi', Icons.help_center_rounded, AppColors.purple, 'docs.cashbook.id'),
              ('Laporkan Bug', Icons.bug_report_rounded, AppColors.danger, 'Kirim laporan masalah'),
            ].map((s) => GestureDetector(
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Membuka ${s.$1}...'), behavior: SnackBarBehavior.floating),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: s.$3.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: s.$3.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Container(width: 40, height: 40, decoration: BoxDecoration(color: s.$3.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)), child: Icon(s.$2, color: s.$3, size: 20)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(s.$1, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                        Text(s.$4, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                      ]),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.textMuted),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }

  void _showExportSheet() {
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
            const Text('Export Data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            ...[
              ('Cash Book', Icons.account_balance_wallet_rounded, AppColors.primary),
              ('Master RAB', Icons.assignment_rounded, AppColors.success),
              ('Realisasi', Icons.receipt_long_rounded, AppColors.info),
              ('Laporan Lengkap', Icons.bar_chart_rounded, AppColors.purple),
            ].map((item) => GestureDetector(
              onTap: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${item.$1} sedang diekspor...'),
                    backgroundColor: AppColors.success,
                  ),
                );
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: item.$3.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: item.$3.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(item.$2, color: item.$3, size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(item.$1,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: item.$3)),
                    ),
                    Icon(Icons.download_rounded, color: item.$3, size: 18),
                  ],
                ),
              ),
            )),
          ],
        ),
      ),
    );
  }
}
