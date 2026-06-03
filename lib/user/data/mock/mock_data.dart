import '../models/permission_model.dart';
import '../models/role_model.dart';
import '../models/scope_model.dart';
import '../models/user_model.dart';
import '../models/rab_model.dart';
import '../models/approval_model.dart';
import '../models/cash_book_model.dart';
import '../models/notification_model.dart';
import '../models/audit_log_model.dart';
import '../models/realization_model.dart';

class MockData {
  // ─── Scopes ────────────────────────────────────────────────────────────────
  static const ScopeModel scopeOwn        = ScopeModel(name: 'own',        label: 'Data Sendiri');
  static const ScopeModel scopeTeam       = ScopeModel(name: 'team',       label: 'Tim');
  static const ScopeModel scopeDept       = ScopeModel(name: 'department', label: 'Departemen');
  static const ScopeModel scopeCompany    = ScopeModel(name: 'company',    label: 'Seluruh Perusahaan');

  // ─── Helper to build full permission set ───────────────────────────────────
  static List<PermissionModel> _allPerms() {
    const modules = ['dashboard','rab','approval','cash_book','realization','reports',
                     'notifications','audit_log','settings','role_permission','master_data'];
    const actions = ['canView','canCreate','canEdit','canDelete','canSubmit',
                     'canApprove','canReject','canRevise','canExport'];
    return [for (final m in modules) for (final a in actions) PermissionModel(module: m, action: a)];
  }

  static List<PermissionModel> _viewOnlyPerms() {
    const modules = ['dashboard','rab','approval','cash_book','realization','reports','notifications'];
    return [for (final m in modules) PermissionModel(module: m, action: 'canView')];
  }

  static List<PermissionModel> _userPerms() => [
    ..._permsForModules(['dashboard','rab','cash_book','realization','notifications'],
        ['canView','canCreate','canEdit','canSubmit']),
    ..._permsForModules(['approval','reports'], ['canView']),
  ];

  static List<PermissionModel> _managerPerms() => [
    ..._permsForModules(['dashboard','rab','approval','cash_book','realization','reports','notifications'],
        ['canView','canCreate','canEdit','canSubmit','canApprove','canReject','canRevise','canExport']),
    ..._permsForModules(['audit_log'], ['canView']),
  ];

  static List<PermissionModel> _adminPerms() => [
    ..._allPerms().where((p) => p.action != 'canDelete').toList(),
  ];

  static List<PermissionModel> _permsForModules(List<String> modules, List<String> actions) =>
      [for (final m in modules) for (final a in actions) PermissionModel(module: m, action: a)];

  // ─── Roles ─────────────────────────────────────────────────────────────────
  static final RoleModel superAdminRole = RoleModel(name: 'superadmin', label: 'Super Admin', description: 'Akses penuh ke seluruh sistem', permissions: _allPerms());
  static final RoleModel adminRole      = RoleModel(name: 'admin',      label: 'Admin',       description: 'Akses manajemen tanpa hapus data', permissions: _adminPerms());
  static final RoleModel managerRole    = RoleModel(name: 'manager',    label: 'Manager',     description: 'Akses persetujuan & laporan', permissions: _managerPerms());
  static final RoleModel userRole       = RoleModel(name: 'user',       label: 'User',        description: 'Input & submit data operasional', permissions: _userPerms());
  static final RoleModel viewerRole     = RoleModel(name: 'viewer',     label: 'Viewer',      description: 'Hanya bisa melihat data', permissions: _viewOnlyPerms());

  // ─── Users ─────────────────────────────────────────────────────────────────
  static final List<UserModel> users = [
    UserModel(
      id: 'usr_001', name: 'Ahmad Fauzi', email: 'ahmad.fauzi@enterprise.co.id',
      phone: '081234567890', position: 'Direktur Teknologi', department: 'IT & Digital',
      role: superAdminRole, scope: scopeCompany, isActive: true,
      createdAt: DateTime(2023, 1, 10), lastLogin: DateTime.now().subtract(const Duration(hours: 2)),
    ),
    UserModel(
      id: 'usr_002', name: 'Budi Santoso', email: 'budi.santoso@enterprise.co.id',
      phone: '081234567891', position: 'Manajer Proyek Senior', department: 'Engineering',
      role: managerRole, scope: scopeDept, isActive: true,
      createdAt: DateTime(2023, 2, 15), lastLogin: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    UserModel(
      id: 'usr_003', name: 'Citra Dewi', email: 'citra.dewi@enterprise.co.id',
      phone: '081234567892', position: 'Staf Keuangan', department: 'Finance & Accounting',
      role: userRole, scope: scopeTeam, isActive: true,
      createdAt: DateTime(2023, 3, 20), lastLogin: DateTime.now().subtract(const Duration(days: 1)),
    ),
    UserModel(
      id: 'usr_004', name: 'Dian Pratiwi', email: 'dian.pratiwi@enterprise.co.id',
      phone: '081234567893', position: 'Admin Sistem', department: 'IT & Digital',
      role: adminRole, scope: scopeCompany, isActive: true,
      createdAt: DateTime(2023, 4, 5), lastLogin: DateTime.now().subtract(const Duration(minutes: 30)),
    ),
  ];

  // ─── RABs ──────────────────────────────────────────────────────────────────
  static final List<RabModel> rabs = [
    RabModel(
      id: 'rab_001', code: 'RAB-2024-001', title: 'Pengadaan Server & Infrastruktur IT',
      description: 'Pengadaan server, switch, dan perangkat jaringan untuk kantor pusat',
      projectId: 'proj_001', projectName: 'Digital Transformation Phase 1',
      departmentId: 'dept_001', departmentName: 'IT & Digital',
      createdBy: 'usr_001', createdByName: 'Ahmad Fauzi',
      totalBudget: 450000000, approvedBudget: 450000000, realizedAmount: 320000000,
      status: 'approved', approvalLevel: 3, maxApprovalLevel: 3,
      items: [
        const RabItemModel(id: 'item_001', description: 'Server Dell PowerEdge R740', costCategory: 'Hardware & Equipment', unit: 'Unit', quantity: 2, unitPrice: 125000000),
        const RabItemModel(id: 'item_002', description: 'Cisco Network Switch 48-port', costCategory: 'Hardware & Equipment', unit: 'Unit', quantity: 4, unitPrice: 25000000),
        const RabItemModel(id: 'item_003', description: 'UPS APC 3000VA', costCategory: 'Hardware & Equipment', unit: 'Unit', quantity: 4, unitPrice: 25000000),
      ],
      createdAt: DateTime(2024, 1, 10), submittedAt: DateTime(2024, 1, 12), approvedAt: DateTime(2024, 1, 20),
    ),
    RabModel(
      id: 'rab_002', code: 'RAB-2024-002', title: 'Renovasi Ruang Kerja Open Space',
      description: 'Renovasi area kerja lantai 3 dengan konsep open space modern',
      projectId: 'proj_002', projectName: 'Office Renovation Project',
      departmentId: 'dept_002', departmentName: 'General Affairs',
      createdBy: 'usr_003', createdByName: 'Citra Dewi',
      totalBudget: 280000000, approvedBudget: 0, realizedAmount: 0,
      status: 'pending', approvalLevel: 1, maxApprovalLevel: 3,
      items: [
        const RabItemModel(id: 'item_004', description: 'Workstation Meja + Kursi Ergonomis', costCategory: 'Office Supplies', unit: 'Set', quantity: 40, unitPrice: 4500000),
        const RabItemModel(id: 'item_005', description: 'Partisi & Dekorasi', costCategory: 'Office Supplies', unit: 'Paket', quantity: 1, unitPrice: 100000000),
      ],
      createdAt: DateTime(2024, 2, 5), submittedAt: DateTime(2024, 2, 8),
      revisionNotes: 'Detail spesifikasi kursi ergonomis perlu dilampirkan',
    ),
    RabModel(
      id: 'rab_003', code: 'RAB-2024-003', title: 'Lisensi Software ERP & Implementasi',
      description: 'Pembelian lisensi dan biaya implementasi sistem ERP perusahaan',
      projectId: 'proj_004', projectName: 'ERP Implementation',
      departmentId: 'dept_001', departmentName: 'IT & Digital',
      createdBy: 'usr_001', createdByName: 'Ahmad Fauzi',
      totalBudget: 800000000, approvedBudget: 0, realizedAmount: 0,
      status: 'draft', approvalLevel: 0, maxApprovalLevel: 3,
      createdAt: DateTime(2024, 3, 1),
    ),
    RabModel(
      id: 'rab_004', code: 'RAB-2024-004', title: 'Training & Sertifikasi Tim Engineering',
      description: 'Program pelatihan dan sertifikasi teknis untuk tim engineering',
      projectId: 'proj_001', projectName: 'Digital Transformation Phase 1',
      departmentId: 'dept_003', departmentName: 'Engineering',
      createdBy: 'usr_002', createdByName: 'Budi Santoso',
      totalBudget: 120000000, approvedBudget: 0, realizedAmount: 0,
      status: 'revision', approvalLevel: 1, maxApprovalLevel: 3,
      createdAt: DateTime(2024, 3, 10), submittedAt: DateTime(2024, 3, 12),
      revisionNotes: 'Lengkapi daftar peserta training dan jadwal pelaksanaan',
    ),
    RabModel(
      id: 'rab_005', code: 'RAB-2024-005', title: 'Kampanye Marketing Digital Q2',
      description: 'Anggaran untuk kampanye digital marketing kuartal 2 2024',
      projectId: 'proj_003', projectName: 'Marketing Campaign Q2',
      departmentId: 'dept_004', departmentName: 'Marketing',
      createdBy: 'usr_003', createdByName: 'Citra Dewi',
      totalBudget: 175000000, approvedBudget: 175000000, realizedAmount: 0,
      status: 'approved', approvalLevel: 3, maxApprovalLevel: 3,
      createdAt: DateTime(2024, 3, 20), submittedAt: DateTime(2024, 3, 22), approvedAt: DateTime(2024, 3, 28),
    ),
  ];

  // ─── Approvals ─────────────────────────────────────────────────────────────
  static final List<ApprovalModel> approvals = [
    ApprovalModel(
      id: 'appr_001', referenceId: 'rab_002', referenceCode: 'RAB-2024-002',
      referenceTitle: 'Renovasi Ruang Kerja Open Space', referenceType: 'rab',
      requestedById: 'usr_003', requestedByName: 'Citra Dewi',
      department: 'General Affairs', amount: 280000000,
      status: 'pending', currentLevel: 1, totalLevels: 3,
      steps: [
        ApprovalStepModel(level: 1, approverId: 'usr_002', approverName: 'Budi Santoso', approverRole: 'Manager', status: 'pending'),
        const ApprovalStepModel(level: 2, approverId: 'usr_004', approverName: 'Dian Pratiwi', approverRole: 'Admin', status: 'waiting'),
        const ApprovalStepModel(level: 3, approverId: 'usr_001', approverName: 'Ahmad Fauzi', approverRole: 'Super Admin', status: 'waiting'),
      ],
      createdAt: DateTime(2024, 2, 8),
    ),
    ApprovalModel(
      id: 'appr_002', referenceId: 'rab_001', referenceCode: 'RAB-2024-001',
      referenceTitle: 'Pengadaan Server & Infrastruktur IT', referenceType: 'rab',
      requestedById: 'usr_001', requestedByName: 'Ahmad Fauzi',
      department: 'IT & Digital', amount: 450000000,
      status: 'approved', currentLevel: 3, totalLevels: 3,
      steps: [
        ApprovalStepModel(level: 1, approverId: 'usr_002', approverName: 'Budi Santoso', approverRole: 'Manager', status: 'approved', comment: 'Setuju, spesifikasi sudah sesuai kebutuhan', actionAt: DateTime(2024, 1, 14)),
        ApprovalStepModel(level: 2, approverId: 'usr_004', approverName: 'Dian Pratiwi', approverRole: 'Admin', status: 'approved', comment: 'Disetujui', actionAt: DateTime(2024, 1, 17)),
        ApprovalStepModel(level: 3, approverId: 'usr_001', approverName: 'Ahmad Fauzi', approverRole: 'Super Admin', status: 'approved', comment: 'Final approval disetujui', actionAt: DateTime(2024, 1, 20)),
      ],
      finalComment: 'RAB disetujui penuh untuk dilaksanakan',
      createdAt: DateTime(2024, 1, 12), completedAt: DateTime(2024, 1, 20),
    ),
    ApprovalModel(
      id: 'appr_003', referenceId: 'rab_004', referenceCode: 'RAB-2024-004',
      referenceTitle: 'Training & Sertifikasi Tim Engineering', referenceType: 'rab',
      requestedById: 'usr_002', requestedByName: 'Budi Santoso',
      department: 'Engineering', amount: 120000000,
      status: 'revision', currentLevel: 1, totalLevels: 3,
      steps: [
        ApprovalStepModel(level: 1, approverId: 'usr_004', approverName: 'Dian Pratiwi', approverRole: 'Admin', status: 'revision', comment: 'Lengkapi daftar peserta training dan jadwal pelaksanaan', actionAt: DateTime(2024, 3, 14)),
        const ApprovalStepModel(level: 2, approverId: 'usr_001', approverName: 'Ahmad Fauzi', approverRole: 'Super Admin', status: 'waiting'),
      ],
      createdAt: DateTime(2024, 3, 12),
    ),
  ];

  // ─── Cash Book ─────────────────────────────────────────────────────────────
  static final List<CashBookModel> cashBook = [
    CashBookModel(id: 'kas_001', code: 'KAS-2024-001', description: 'Dana Awal Proyek Digital Transformation', type: 'income', category: 'Project Fund Disbursement', amount: 900000000, runningBalance: 900000000, projectId: 'proj_001', createdByName: 'Ahmad Fauzi', transactionDate: DateTime(2024, 1, 5), createdAt: DateTime(2024, 1, 5)),
    CashBookModel(id: 'kas_002', code: 'KAS-2024-002', description: 'Pembayaran Server Dell PowerEdge R740 (2 unit)', type: 'expense', category: 'Hardware & Equipment', amount: 250000000, runningBalance: 650000000, projectId: 'proj_001', createdByName: 'Ahmad Fauzi', transactionDate: DateTime(2024, 1, 25), createdAt: DateTime(2024, 1, 25)),
    CashBookModel(id: 'kas_003', code: 'KAS-2024-003', description: 'Pembayaran Cisco Network Switch (4 unit)', type: 'expense', category: 'Hardware & Equipment', amount: 100000000, runningBalance: 550000000, projectId: 'proj_001', createdByName: 'Citra Dewi', transactionDate: DateTime(2024, 2, 3), createdAt: DateTime(2024, 2, 3)),
    CashBookModel(id: 'kas_004', code: 'KAS-2024-004', description: 'Dana Renovasi Office Q1', type: 'income', category: 'Project Fund Disbursement', amount: 400000000, runningBalance: 950000000, projectId: 'proj_002', createdByName: 'Citra Dewi', transactionDate: DateTime(2024, 2, 10), createdAt: DateTime(2024, 2, 10)),
    CashBookModel(id: 'kas_005', code: 'KAS-2024-005', description: 'Biaya Instalasi UPS & Kabel', type: 'expense', category: 'Professional Services', amount: 45000000, runningBalance: 905000000, projectId: 'proj_001', createdByName: 'Budi Santoso', transactionDate: DateTime(2024, 2, 15), createdAt: DateTime(2024, 2, 15)),
    CashBookModel(id: 'kas_006', code: 'KAS-2024-006', description: 'Pembelian ATK & Perlengkapan Kantor', type: 'expense', category: 'Office Supplies', amount: 15000000, runningBalance: 890000000, createdByName: 'Dian Pratiwi', transactionDate: DateTime(2024, 2, 20), createdAt: DateTime(2024, 2, 20)),
    CashBookModel(id: 'kas_007', code: 'KAS-2024-007', description: 'Dana Marketing Campaign Q2', type: 'income', category: 'Project Fund Disbursement', amount: 175000000, runningBalance: 1065000000, projectId: 'proj_003', createdByName: 'Citra Dewi', transactionDate: DateTime(2024, 3, 5), createdAt: DateTime(2024, 3, 5)),
  ];

  // ─── Notifications ─────────────────────────────────────────────────────────
  static final List<NotificationModel> notifications = [
    NotificationModel(id: 'notif_001', title: 'Persetujuan Diperlukan', message: 'RAB-2024-002 "Renovasi Ruang Kerja Open Space" menunggu persetujuan Anda', type: 'approval_alert', priority: 'high', isRead: false, referenceId: 'appr_001', referenceType: 'approval', createdAt: DateTime.now().subtract(const Duration(hours: 2))),
    NotificationModel(id: 'notif_002', title: 'RAB Disetujui', message: 'RAB-2024-001 "Pengadaan Server & Infrastruktur IT" telah disetujui penuh', type: 'approval_success', priority: 'medium', isRead: false, referenceId: 'appr_002', referenceType: 'approval', createdAt: DateTime.now().subtract(const Duration(hours: 8))),
    NotificationModel(id: 'notif_003', title: 'Diminta Revisi', message: 'RAB-2024-004 "Training & Sertifikasi Tim Engineering" memerlukan revisi', type: 'revision_alert', priority: 'high', isRead: true, referenceId: 'appr_003', referenceType: 'approval', createdAt: DateTime.now().subtract(const Duration(days: 2))),
    NotificationModel(id: 'notif_004', title: 'Anggaran Hampir Habis', message: 'RAB-2024-001 telah mencapai 71% penyerapan anggaran', type: 'budget_limit', priority: 'medium', isRead: true, referenceId: 'rab_001', referenceType: 'rab', createdAt: DateTime.now().subtract(const Duration(days: 3))),
    NotificationModel(id: 'notif_005', title: 'Laporan Siap Diunduh', message: 'Laporan Keuangan Bulan Maret 2024 sudah dapat diunduh', type: 'report_ready', priority: 'low', isRead: true, createdAt: DateTime.now().subtract(const Duration(days: 5))),
  ];

  // ─── Audit Logs ────────────────────────────────────────────────────────────
  static final List<AuditLogModel> auditLogs = [
    AuditLogModel(id: 'log_001', userId: 'usr_001', userName: 'Ahmad Fauzi', module: 'auth', action: 'login', description: 'Login berhasil dari mobile app', ipAddress: '192.168.1.10', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(hours: 2))),
    AuditLogModel(id: 'log_002', userId: 'usr_002', userName: 'Budi Santoso', module: 'rab', action: 'create', description: 'Membuat RAB-2024-004 "Training & Sertifikasi"', ipAddress: '192.168.1.11', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(hours: 5))),
    AuditLogModel(id: 'log_003', userId: 'usr_004', userName: 'Dian Pratiwi', module: 'approval', action: 'reject', description: 'Meminta revisi RAB-2024-004 level 1', ipAddress: '192.168.1.12', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(hours: 6))),
    AuditLogModel(id: 'log_004', userId: 'usr_003', userName: 'Citra Dewi', module: 'cash_book', action: 'create', description: 'Menambah transaksi KAS-2024-007', ipAddress: '10.0.0.5', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(days: 1))),
    AuditLogModel(id: 'log_005', userId: 'usr_001', userName: 'Ahmad Fauzi', module: 'rab', action: 'create', description: 'Membuat RAB-2024-003 "Lisensi Software ERP"', ipAddress: '192.168.1.10', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(days: 1, hours: 2))),
    AuditLogModel(id: 'log_006', userId: 'usr_001', userName: 'Ahmad Fauzi', module: 'approval', action: 'approve', description: 'Menyetujui RAB-2024-001 level 3 (final)', ipAddress: '192.168.1.10', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(days: 2))),
    AuditLogModel(id: 'log_007', userId: 'usr_003', userName: 'Citra Dewi', module: 'reports', action: 'export', description: 'Export laporan keuangan maret 2024 format PDF', ipAddress: '10.0.0.5', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(days: 3))),
    AuditLogModel(id: 'log_008', userId: 'usr_004', userName: 'Dian Pratiwi', module: 'auth', action: 'login', description: 'Login berhasil dari mobile app', ipAddress: '192.168.1.12', isSuccess: true, timestamp: DateTime.now().subtract(const Duration(minutes: 30))),
  ];

  // ─── Realizations ──────────────────────────────────────────────────────────
  static final List<RealizationModel> realizations = [
    RealizationModel(id: 'rel_001', code: 'REL-2024-001', rabId: 'rab_001', rabTitle: 'Pengadaan Server & Infrastruktur IT', projectId: 'proj_001', projectName: 'Digital Transformation Phase 1', totalBudget: 450000000, totalActual: 320000000, status: 'completed', createdByName: 'Ahmad Fauzi', realizationDate: DateTime(2024, 2, 28), createdAt: DateTime(2024, 2, 28)),
    RealizationModel(id: 'rel_002', code: 'REL-2024-002', rabId: 'rab_005', rabTitle: 'Kampanye Marketing Digital Q2', projectId: 'proj_003', projectName: 'Marketing Campaign Q2', totalBudget: 175000000, totalActual: 0, status: 'pending', createdByName: 'Citra Dewi', realizationDate: DateTime(2024, 4, 1), createdAt: DateTime(2024, 4, 1)),
  ];
}
