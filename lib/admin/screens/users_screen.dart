import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/stat_card.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});
  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedRole = 'Semua';
  String _searchText = '';
  final _searchCtrl = TextEditingController();

  final List<_User> _users = [
    _User('Ahmad Fauzi', 'af@company.com', 'Staff Project', 'Divisi Project', 'Admin', true, '12 Mei 2026 11:30', ['input_realisasi', 'view_rab', 'view_cashbook']),
    _User('Budi Santoso', 'bs@company.com', 'Kepala Divisi', 'Divisi Operational', 'Manager', true, '12 Mei 2026 09:00', ['input_realisasi', 'view_rab', 'view_cashbook', 'approve_level1', 'view_reports']),
    _User('Sari Dewi', 'sd@company.com', 'Finance Staff', 'Keuangan', 'Finance', true, '11 Mei 2026 16:45', ['view_cashbook', 'input_cashbook', 'view_rab', 'view_reports', 'export_reports']),
    _User('Doni Pratama', 'dp@company.com', 'Manajer Proyek', 'Divisi Project', 'Manager', false, '10 Mei 2026 14:20', ['input_realisasi', 'view_rab', 'approve_level1', 'view_reports']),
    _User('Rina Hasanah', 'rh@company.com', 'Direktur Keuangan', 'Management', 'Super Admin', true, '12 Mei 2026 08:00', ['input_realisasi', 'view_rab', 'view_cashbook', 'input_cashbook', 'approve_level1', 'approve_level2', 'view_reports', 'export_reports', 'manage_users', 'manage_rab']),
    _User('Teguh W.', 'tw@company.com', 'Staff Logistik', 'Divisi Logistik', 'Staff', true, '09 Mei 2026 13:15', ['input_realisasi', 'view_rab']),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  List<_User> get _filtered {
    var list = _users;
    if (_selectedRole != 'Semua') {
      list = list.where((u) => u.role == _selectedRole).toList();
    }
    if (_searchText.isNotEmpty) {
      final q = _searchText.toLowerCase();
      list = list.where((u) =>
          u.name.toLowerCase().contains(q) ||
          u.email.toLowerCase().contains(q) ||
          u.division.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildStats(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildUserListTab(),
                _buildPermissionMatrix(),
                _buildActivityLog(),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddUserSheet(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add_rounded, size: 18, color: Colors.white),
        label: const Text('Tambah User',
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Colors.white,
                fontSize: 13)),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      scrolledUnderElevation: 1,
      shadowColor: AppColors.border,
      title: const Text('Manajemen User',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary)),
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: const Icon(Icons.arrow_back_rounded,
            color: AppColors.textSecondary),
      ),
    );
  }

  Widget _buildStats() {
    final data = [
      ('Total', '${_users.length}', AppColors.primary, Icons.people_rounded),
      ('Aktif', '${_users.where((u) => u.isActive).length}', AppColors.success, Icons.check_circle_rounded),
      ('Nonaktif', '${_users.where((u) => !u.isActive).length}', AppColors.warning, Icons.pause_circle_rounded),
      ('Role', '5', AppColors.info, Icons.shield_rounded),
    ];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: data.asMap().entries.map((e) {
          final d = e.value;
          return Expanded(
            child: Container(
              margin: EdgeInsets.only(right: e.key < 3 ? 8 : 0),
              padding:
                  const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: d.$3.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: d.$3.withValues(alpha: 0.15)),
              ),
              child: Column(
                children: [
                  Icon(d.$4, color: d.$3, size: 18),
                  const SizedBox(height: 4),
                  Text(d.$2,
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: d.$3)),
                  Text(d.$1,
                      style: const TextStyle(
                          fontSize: 9, color: AppColors.textMuted)),
                ],
              ),
            ),
          );
        }).toList(),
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
        indicatorWeight: 2,
        labelStyle:
            const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 13),
        tabs: const [
          Tab(text: 'Pengguna'),
          Tab(text: 'Hak Akses'),
          Tab(text: 'Log Aktivitas'),
        ],
      ),
    );
  }

  Widget _buildUserListTab() {
    return Column(
      children: [
        _buildSearchFilter(),
        Expanded(child: _buildUserList()),
      ],
    );
  }

  Widget _buildSearchFilter() {
    const roles = ['Semua', 'Super Admin', 'Admin', 'Manager', 'Finance', 'Staff'];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Column(
        children: [
          TextField(
            controller: _searchCtrl,
            onChanged: (v) => setState(() => _searchText = v),
            decoration: InputDecoration(
              hintText: 'Cari user...',
              prefixIcon: const Icon(Icons.search_rounded,
                  color: AppColors.textMuted, size: 18),
              suffixIcon: _searchText.isNotEmpty
                  ? IconButton(
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _searchText = '');
                      },
                      icon: const Icon(Icons.close_rounded,
                          size: 18, color: AppColors.textMuted))
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 10),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 32,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: roles.map((r) {
                final isSelected = _selectedRole == r;
                return GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedRole = r);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border),
                    ),
                    child: Text(r,
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: isSelected
                                ? Colors.white
                                : AppColors.textSecondary)),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserList() {
    final users = _filtered;
    if (users.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_outline_rounded,
                size: 64, color: AppColors.textMuted.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            const Text('Tidak ada user ditemukan',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _showAddUserSheet(),
              icon: const Icon(Icons.person_add_rounded, size: 16),
              label: const Text('Tambah User'),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: users.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) => _buildUserCard(users[i]),
    );
  }

  Widget _buildUserCard(_User user) {
    final roleColor = _roleColor(user.role);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: user.isActive
                ? AppColors.border
                : AppColors.border.withValues(alpha: 0.4)),
        boxShadow: [AppShadows.subtle],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                            colors: [
                              roleColor.withValues(alpha: 0.7),
                              roleColor
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Center(
                        child: Text(
                          user.name.isNotEmpty
                              ? user.name[0].toUpperCase()
                              : '?',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: Colors.white),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: user.isActive
                              ? AppColors.success
                              : AppColors.textMuted,
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(user.name,
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: user.isActive
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted),
                                overflow: TextOverflow.ellipsis),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: roleColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(7),
                              border: Border.all(
                                  color: roleColor.withValues(alpha: 0.3)),
                            ),
                            child: Text(user.role,
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: roleColor)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(user.position,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                      const SizedBox(height: 1),
                      Row(
                        children: [
                          const Icon(Icons.business_rounded,
                              size: 11, color: AppColors.textMuted),
                          const SizedBox(width: 3),
                          Text(user.division,
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Row(
                              children: [
                                const Icon(Icons.email_outlined,
                                    size: 11, color: AppColors.textMuted),
                                const SizedBox(width: 3),
                                Expanded(
                                    child: Text(user.email,
                                        style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.textMuted),
                                        overflow: TextOverflow.ellipsis)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(height: 1),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    ...user.permissions.take(4).map((p) => Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(_permLabel(p),
                              style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary)),
                        )),
                    if (user.permissions.length > 4)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                            '+${user.permissions.length - 4} lagi',
                            style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted)),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showEditUserSheet(user),
                        icon: const Icon(Icons.edit_outlined, size: 13),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 8),
                          side:
                              const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _toggleUserStatus(user),
                        icon: Icon(
                            user.isActive
                                ? Icons.pause_circle_rounded
                                : Icons.play_circle_rounded,
                            size: 13),
                        label: Text(
                            user.isActive ? 'Nonaktif' : 'Aktifkan'),
                        style: ElevatedButton.styleFrom(
                          padding:
                              const EdgeInsets.symmetric(vertical: 8),
                          backgroundColor: user.isActive
                              ? AppColors.warning
                              : AppColors.success,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionMatrix() {
    const roles = [
      'Super Admin', 'Admin', 'Manager', 'Finance', 'Staff'
    ];
    const perms = [
      ('View Dashboard', 'view_dashboard'),
      ('Input Realisasi', 'input_realisasi'),
      ('View RAB', 'view_rab'),
      ('Manage RAB', 'manage_rab'),
      ('View CashBook', 'view_cashbook'),
      ('Input CashBook', 'input_cashbook'),
      ('Approve Level 1', 'approve_level1'),
      ('Approve Level 2', 'approve_level2'),
      ('View Reports', 'view_reports'),
      ('Export Reports', 'export_reports'),
      ('Manage Users', 'manage_users'),
    ];

    final matrix = {
      'Super Admin': {
        'view_dashboard', 'input_realisasi', 'view_rab', 'manage_rab',
        'view_cashbook', 'input_cashbook', 'approve_level1', 'approve_level2',
        'view_reports', 'export_reports', 'manage_users'
      },
      'Admin': {
        'view_dashboard', 'input_realisasi', 'view_rab', 'view_cashbook',
        'input_cashbook', 'approve_level1', 'view_reports', 'export_reports'
      },
      'Manager': {
        'view_dashboard', 'input_realisasi', 'view_rab', 'view_cashbook',
        'approve_level1', 'view_reports'
      },
      'Finance': {
        'view_dashboard', 'view_rab', 'view_cashbook', 'input_cashbook',
        'view_reports', 'export_reports'
      },
      'Staff': {'view_dashboard', 'input_realisasi', 'view_rab'},
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Role Permission Matrix',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 4),
          const Text(
              'Kelola hak akses berdasarkan role pengguna',
              style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
              boxShadow: [AppShadows.subtle],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 12),
                  decoration: const BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(16)),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                          flex: 3,
                          child: Text('Permission',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primary))),
                      ...roles.map((r) => Expanded(
                            child: Text(
                              r.replaceAll(' ', '\n'),
                              style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: _roleColor(r)),
                              textAlign: TextAlign.center,
                            ),
                          )),
                    ],
                  ),
                ),
                ...perms.asMap().entries.map((e) {
                  final perm = e.value;
                  final isLast = e.key == perms.length - 1;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 11),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Text(perm.$1,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textPrimary)),
                            ),
                            ...roles.map((r) {
                              final hasAccess =
                                  matrix[r]?.contains(perm.$2) ??
                                      false;
                              return Expanded(
                                child: Center(
                                  child: GestureDetector(
                                    onTap: () => _showSnack(
                                        'Edit permission: $r — $perm'),
                                    child: Icon(
                                      hasAccess
                                          ? Icons.check_circle_rounded
                                          : Icons
                                              .remove_circle_outline_rounded,
                                      size: 18,
                                      color: hasAccess
                                          ? AppColors.success
                                          : AppColors.divider,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                      if (!isLast)
                        const Divider(
                            height: 1, indent: 14, endIndent: 14),
                    ],
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text('Ringkasan Role',
              style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 12),
          ...roles.map((r) {
            final count = _users.where((u) => u.role == r).length;
            final permCount = matrix[r]?.length ?? 0;
            final color = _roleColor(r);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withValues(alpha: 0.2)),
                  boxShadow: [AppShadows.subtle],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12)),
                      child: Center(
                          child: Text(r[0],
                              style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: color))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary)),
                          Text(
                              '$count pengguna • $permCount permission',
                              style: const TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('$permCount akses',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: color)),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildActivityLog() {
    final logs = [
      ('Ahmad Fauzi', 'Input Realisasi', 'Pembelian Besi Beton — Rp 10 jt', '12 Mei 2026 11:30', AppColors.primary),
      ('Rina Hasanah', 'Approve', 'Upah Tukang Besi — Rp 12 jt DISETUJUI', '11 Mei 2026 15:00', AppColors.success),
      ('Budi Santoso', 'Tolak', 'Pembelian Kayu — Non-RAB request', '11 Mei 2026 14:30', AppColors.danger),
      ('Sari Dewi', 'Export Report', 'Laporan RAB Mei 2026 — PDF', '11 Mei 2026 10:00', AppColors.info),
      ('Doni Pratama', 'Login', 'Masuk dari Android (192.168.1.5)', '10 Mei 2026 13:00', AppColors.textMuted),
      ('Teguh W.', 'Input Realisasi', 'Biaya Transportasi — Rp 800 rb', '09 Mei 2026 13:15', AppColors.primary),
      ('Ahmad Fauzi', 'Edit RAB', 'Update harga Pekerjaan Beton', '09 Mei 2026 09:00', AppColors.warning),
    ];

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: logs.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (ctx, i) {
        final log = logs[i];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: [AppShadows.subtle],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: log.$5.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    log.$1.isNotEmpty ? log.$1[0].toUpperCase() : '?',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: log.$5),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(log.$1,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary)),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: log.$5.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(log.$2,
                              style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: log.$5)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(log.$3,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary)),
                    const SizedBox(height: 2),
                    Text(log.$4,
                        style: const TextStyle(
                            fontSize: 10, color: AppColors.textMuted)),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleUserStatus(_User user) {
    final idx = _users.indexOf(user);
    if (idx == -1) return;
    setState(() {
      _users[idx] = user.copyWith(isActive: !user.isActive);
    });
    _showSnack(
        'User ${user.name} ${user.isActive ? 'dinonaktifkan' : 'diaktifkan'}');
  }

  void _showAddUserSheet() {
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    String selectedRole = 'Staff';
    String selectedDivisi = 'Divisi Project';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(24)),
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
                const Text('Tambah User Baru',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 20),
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Nama Lengkap')),
                const SizedBox(height: 12),
                TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration:
                        const InputDecoration(labelText: 'Email')),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Role',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: AppColors.border),
                                borderRadius:
                                    BorderRadius.circular(10)),
                            child: DropdownButton<String>(
                              value: selectedRole,
                              isExpanded: true,
                              underline: const SizedBox(),
                              items: ['Super Admin', 'Admin', 'Manager', 'Finance', 'Staff']
                                  .map((r) => DropdownMenuItem(
                                      value: r,
                                      child: Text(r,
                                          style: const TextStyle(
                                              fontSize: 13))))
                                  .toList(),
                              onChanged: (v) => setSheetState(
                                  () => selectedRole = v!),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Divisi',
                              style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted)),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                                border: Border.all(
                                    color: AppColors.border),
                                borderRadius:
                                    BorderRadius.circular(10)),
                            child: DropdownButton<String>(
                              value: selectedDivisi,
                              isExpanded: true,
                              underline: const SizedBox(),
                              items: ['Divisi Project', 'Divisi Operational', 'Divisi Maintenance', 'Divisi Logistik', 'Keuangan', 'Management']
                                  .map((d) => DropdownMenuItem(
                                      value: d,
                                      child: Text(d,
                                          style: const TextStyle(
                                              fontSize: 13),
                                          overflow: TextOverflow
                                              .ellipsis)))
                                  .toList(),
                              onChanged: (v) => setSheetState(
                                  () => selectedDivisi = v!),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      if (nameCtrl.text.isNotEmpty) {
                        setState(() {
                          _users.add(_User(
                              nameCtrl.text,
                              emailCtrl.text,
                              'Staff',
                              selectedDivisi,
                              selectedRole,
                              true,
                              'Baru',
                              []));
                        });
                        _showSnack(
                            'User ${nameCtrl.text} berhasil ditambahkan');
                      }
                    },
                    child: const Text('Simpan User'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditUserSheet(_User user) {
    _showSnack('Edit user: ${user.name}');
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Color _roleColor(String role) => switch (role) {
        'Super Admin' => AppColors.danger,
        'Admin' => AppColors.primary,
        'Manager' => AppColors.success,
        'Finance' => AppColors.info,
        _ => AppColors.textSecondary,
      };

  String _permLabel(String p) => switch (p) {
        'input_realisasi' => 'Input Realisasi',
        'view_rab' => 'View RAB',
        'manage_rab' => 'Manage RAB',
        'view_cashbook' => 'View CashBook',
        'input_cashbook' => 'Input CashBook',
        'approve_level1' => 'Approve L1',
        'approve_level2' => 'Approve L2',
        'view_reports' => 'View Report',
        'export_reports' => 'Export',
        'manage_users' => 'Manage User',
        _ => p,
      };
}

class _User {
  final String name, email, position, division, role, lastActivity;
  final bool isActive;
  final List<String> permissions;

  const _User(this.name, this.email, this.position, this.division,
      this.role, this.isActive, this.lastActivity, this.permissions);

  _User copyWith({bool? isActive}) {
    return _User(name, email, position, division, role,
        isActive ?? this.isActive, lastActivity, permissions);
  }
}
