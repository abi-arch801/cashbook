// lib/data/app_dummy_state.dart
// Single Source of Truth for all dummy state in the app.

class AppApprovalItem {
  final String approvalId;
  final String namaItem;
  final String kodeItem;
  final String divisi;
  final String kodeDivisi;
  final String qtyUnit;
  final double qtyDiajukan;
  final double qtySisaSaatIni;
  final double hargaRAB;
  final double hargaRealisasi;
  final bool hasAttachment;
  String catatan;
  final String createdBy;
  final String submittedBy;
  final String submittedAvatar;

  String priority;
  String status;
  String rejectReason;
  int currentStep;
  List<String> extraStatuses;
  String tanggal;

  AppApprovalItem({
    required this.approvalId,
    required this.namaItem,
    required this.kodeItem,
    required this.divisi,
    required this.kodeDivisi,
    required this.qtyUnit,
    required this.qtyDiajukan,
    required this.qtySisaSaatIni,
    required this.hargaRAB,
    required this.hargaRealisasi,
    this.hasAttachment = false,
    this.catatan = '',
    this.createdBy = 'Admin User',
    this.submittedBy = 'Admin User',
    this.submittedAvatar = 'A',
    required this.priority,
    required this.status,
    this.rejectReason = '',
    this.currentStep = 0,
    this.extraStatuses = const [],
    required this.tanggal,
  });

  double get totalRealisasi => qtyDiajukan * hargaRealisasi;
  double get totalRAB => qtyDiajukan * hargaRAB;
  double get selisih => totalRealisasi - totalRAB;
  double get qtySetelahApprove => qtySisaSaatIni - qtyDiajukan;
  bool get isOverQty => qtyDiajukan > qtySisaSaatIni;
  bool get isNonRab => kodeItem.isEmpty;
  bool get isHargaLebih => hargaRealisasi > hargaRAB && hargaRAB > 0;

  List<String> get allStatuses {
    final s = <String>[status];
    s.addAll(extraStatuses);
    return s;
  }
}

class AppCashBookEntry {
  final String id;
  final String name;
  final String description;
  final String category;
  final double amount;
  final bool isIncome;
  final String date;
  final String? rabItemCode;
  final String? badge;

  const AppCashBookEntry({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.date,
    this.rabItemCode,
    this.badge,
  });
}

class AppHistoryEntry {
  final String id;
  final String tanggal;
  final String kodeItem;
  final String namaItem;
  final double qty;
  final String qtyUnit;
  final double hargaRealisasi;
  final double total;
  final String status;
  final String? approvedBy;
  final String? rejectedBy;
  final String? alasanReject;
  // approvalId digunakan untuk deduplikasi — kalau sudah ada, tidak ditambah lagi
  final String? approvalId;

  const AppHistoryEntry({
    required this.id,
    required this.tanggal,
    required this.kodeItem,
    required this.namaItem,
    required this.qty,
    required this.qtyUnit,
    required this.hargaRealisasi,
    required this.total,
    required this.status,
    this.approvedBy,
    this.rejectedBy,
    this.alasanReject,
    this.approvalId,
  });
}

class AppRabItem {
  final String divCode;
  final String divName;
  final String itemCode;
  String itemName;
  String category;
  String unit;
  double qtyAwal;
  double qtyTerpakai;
  double hargaSatuan;
  String? generatedCode;
  String? akun;
  String? jenispengeluaran;
  String? catatan;

  AppRabItem({
    required this.divCode,
    required this.divName,
    required this.itemCode,
    required this.itemName,
    required this.category,
    required this.unit,
    required this.qtyAwal,
    this.qtyTerpakai = 0,
    required this.hargaSatuan,
    this.generatedCode,
    this.akun,
    this.jenispengeluaran,
    this.catatan,
  });

  double get qtySisa => qtyAwal - qtyTerpakai;
  // Fix: clamp pakai .toDouble() agar tidak ada num/double error
  double get pctPemakaian =>
      qtyAwal > 0 ? (qtyTerpakai / qtyAwal).clamp(0.0, 1.2).toDouble() : 0.0;
  double get totalRab => qtyAwal * hargaSatuan;

  /// Total realisasi dihitung dari history approved (qty x hargaRealisasi aktual)
  double get totalRealisasi {
  return AppDummyState.history
      .where((h) => h.kodeItem == itemCode && h.status == 'Approved')
      .fold<double>(0.0, (s, h) => s + h.total);
}

double get sisaBudget => totalRab - totalRealisasi;

  bool get hasPendingApproval => AppDummyState.approvals
      .any((a) => a.kodeItem == itemCode && a.status == 'Pending');

  int get pendingCount => AppDummyState.approvals
      .where((a) => a.kodeItem == itemCode && a.status == 'Pending')
      .length;
}

class AppDummyState {
  // ——— RAB Items — SATU SUMBER DATA (single source of truth)
  static final List<AppRabItem> rabItems = [
    AppRabItem(divCode: 'DIV-001', divName: 'Operasional', itemCode: 'DIV-001-ITM-001', itemName: 'Besi Beton', category: 'Material', unit: 'batang', qtyAwal: 90, qtyTerpakai: 10, hargaSatuan: 85000, akun: '5.1.01', jenispengeluaran: 'Material'),
    AppRabItem(divCode: 'DIV-001', divName: 'Operasional', itemCode: 'DIV-001-ITM-002', itemName: 'Semen', category: 'Material', unit: 'zak', qtyAwal: 200, qtyTerpakai: 165, hargaSatuan: 62000, akun: '5.1.02', jenispengeluaran: 'Material'),
    AppRabItem(divCode: 'DIV-002', divName: 'Produksi', itemCode: 'DIV-002-ITM-001', itemName: 'Kabel NYM', category: 'Material', unit: 'm', qtyAwal: 500, qtyTerpakai: 510, hargaSatuan: 15000, akun: '5.2.01', jenispengeluaran: 'Material'),
    AppRabItem(divCode: 'DIV-002', divName: 'Produksi', itemCode: 'DIV-002-ITM-002', itemName: 'Cat Tembok', category: 'Material', unit: 'kg', qtyAwal: 120, qtyTerpakai: 40, hargaSatuan: 35000, akun: '5.2.02', jenispengeluaran: 'Material'),
    AppRabItem(divCode: 'DIV-003', divName: 'Maintenance', itemCode: 'DIV-003-ITM-001', itemName: 'Oli Mesin', category: 'Operasional', unit: 'liter', qtyAwal: 50, qtyTerpakai: 42, hargaSatuan: 45000, akun: '5.3.01', jenispengeluaran: 'Operasional'),
    AppRabItem(divCode: 'DIV-003', divName: 'Maintenance', itemCode: 'DIV-003-ITM-002', itemName: 'Filter Udara', category: 'Spare Part', unit: 'pcs', qtyAwal: 20, qtyTerpakai: 5, hargaSatuan: 250000, akun: '5.3.02', jenispengeluaran: 'Spare Part'),
    AppRabItem(divCode: 'DIV-004', divName: 'Logistik', itemCode: 'DIV-004-ITM-001', itemName: 'Solar', category: 'BBM', unit: 'liter', qtyAwal: 1000, qtyTerpakai: 380, hargaSatuan: 8500, akun: '5.4.01', jenispengeluaran: 'BBM'),
  ];

  // ——— Approvals
  static final List<AppApprovalItem> approvals = [
    AppApprovalItem(approvalId: 'APR-001', namaItem: 'Realisasi Besi Beton', kodeItem: 'DIV-001-ITM-001', divisi: 'Divisi Operasional', kodeDivisi: 'DIV-001', qtyUnit: 'batang', qtyDiajukan: 10, qtySisaSaatIni: 80, hargaRAB: 85000, hargaRealisasi: 85000, hasAttachment: true, submittedBy: 'Ahmad Fauzi', submittedAvatar: 'AF', priority: 'high', status: 'Pending', currentStep: 1, extraStatuses: [], tanggal: '12 Mei 2026, 11:30'),
    AppApprovalItem(approvalId: 'APR-002', namaItem: 'Realisasi Semen', kodeItem: 'DIV-001-ITM-002', divisi: 'Divisi Operasional', kodeDivisi: 'DIV-001', qtyUnit: 'zak', qtyDiajukan: 30, qtySisaSaatIni: 35, hargaRAB: 62000, hargaRealisasi: 65000, submittedBy: 'Budi Santoso', submittedAvatar: 'BS', priority: 'low', status: 'Pending', currentStep: 0, extraStatuses: ['Harga Lebih Mahal'], tanggal: '12 Mei 2026, 10:15'),
    AppApprovalItem(approvalId: 'APR-003', namaItem: 'Realisasi Kabel NYM', kodeItem: 'DIV-002-ITM-001', divisi: 'Divisi Produksi', kodeDivisi: 'DIV-002', qtyUnit: 'm', qtyDiajukan: 110, qtySisaSaatIni: 5, hargaRAB: 15000, hargaRealisasi: 15000, catatan: 'Qty melebihi sisa RAB — perlu persetujuan khusus', submittedBy: 'Ahmad Fauzi', submittedAvatar: 'AF', priority: 'critical', status: 'Pending', currentStep: 1, extraStatuses: ['Over Qty', 'Overbudget'], tanggal: '11 Mei 2026, 15:00'),
    AppApprovalItem(approvalId: 'APR-004', namaItem: 'Realisasi Oli Mesin', kodeItem: 'DIV-003-ITM-001', divisi: 'Divisi Maintenance', kodeDivisi: 'DIV-003', qtyUnit: 'liter', qtyDiajukan: 10, qtySisaSaatIni: 18, hargaRAB: 45000, hargaRealisasi: 45000, hasAttachment: true, catatan: 'Disetujui — CashBook expense dibuat otomatis', submittedBy: 'Sari Dewi', submittedAvatar: 'SD', priority: 'medium', status: 'Approved', currentStep: 3, extraStatuses: [], tanggal: '11 Mei 2026, 09:00'),
    AppApprovalItem(approvalId: 'APR-005', namaItem: 'Pembelian Kayu Meranti (Non-RAB)', kodeItem: '', divisi: 'Divisi Project', kodeDivisi: 'DIV-002', qtyUnit: '-', qtyDiajukan: 0, qtySisaSaatIni: 0, hargaRAB: 0, hargaRealisasi: 167500, submittedBy: 'Budi Santoso', submittedAvatar: 'BS', priority: 'low', status: 'Rejected', rejectReason: 'Item tidak ada di Master RAB. Ajukan Non-RAB request.', currentStep: 1, extraStatuses: ['Non-RAB'], tanggal: '10 Mei 2026, 14:30'),
    AppApprovalItem(approvalId: 'APR-006', namaItem: 'Realisasi Solar', kodeItem: 'DIV-004-ITM-001', divisi: 'Divisi Logistik', kodeDivisi: 'DIV-004', qtyUnit: 'liter', qtyDiajukan: 600, qtySisaSaatIni: 620, hargaRAB: 8500, hargaRealisasi: 8500, submittedBy: 'Doni Pratama', submittedAvatar: 'DP', priority: 'critical', status: 'Pending', currentStep: 0, extraStatuses: [], tanggal: '09 Mei 2026, 13:00'),
  ];

  // ——— CashBook Entries
  static final List<AppCashBookEntry> cashBookEntries = [
    const AppCashBookEntry(id: 'CB-001', name: 'Realisasi RAB - Oli Mesin', description: 'DIV-003-ITM-001 — Divisi Maintenance', category: 'Realisasi RAB', amount: 450000, isIncome: false, date: '11 Mei 2026', rabItemCode: 'DIV-003-ITM-001', badge: 'Auto-created from RAB Approval'),
  ];

  // ——— History
  // approvalId digunakan untuk deduplikasi — histori dengan approvalId yang sama tidak akan ditambah dua kali
  static final List<AppHistoryEntry> history = [
    const AppHistoryEntry(id: 'HST-001', tanggal: '11 Mei 2026', kodeItem: 'DIV-003-ITM-001', namaItem: 'Oli Mesin', qty: 10, qtyUnit: 'liter', hargaRealisasi: 45000, total: 450000, status: 'Approved', approvedBy: 'Admin User', approvalId: 'APR-004'),
    const AppHistoryEntry(id: 'HST-002', tanggal: '10 Mei 2026', kodeItem: '', namaItem: 'Pembelian Kayu Meranti (Non-RAB)', qty: 40, qtyUnit: 'batang', hargaRealisasi: 167500, total: 6700000, status: 'Rejected', rejectedBy: 'Admin User', alasanReject: 'Item tidak ada di Master RAB.', approvalId: 'APR-005'),
  ];

  // ——— Getters
  static int get pendingCount => approvals.where((a) => a.status == 'Pending').length;
  static List<AppApprovalItem> get pendingApprovals => approvals.where((a) => a.status == 'Pending').toList();
  static List<AppHistoryEntry> historyForItem(String kodeItem) => history.where((h) => h.kodeItem == kodeItem).toList();
  static List<AppApprovalItem> approvalsForItem(String kodeItem) => approvals.where((a) => a.kodeItem == kodeItem).toList();

  // ——— Cek apakah approvalId sudah ada di history (deduplikasi)
  static bool historyHasApprovalId(String approvalId) =>
      history.any((h) => h.approvalId == approvalId);



  static List<AppRabItem> getItemsByDivision(String divCode) {
    return rabItems.where((i) => i.divCode == divCode).toList();
  }

  static AppRabItem? getRabItemByCode(String itemCode) {
    final matches = rabItems.where((i) => i.itemCode == itemCode).toList();
    return matches.isEmpty ? null : matches.first;
  }

  static double getActualTotalRealisasiByKodeItem(String itemCode) {
    return history
        .where((h) => h.kodeItem == itemCode && h.status == 'Approved')
        .fold<double>(0.0, (sum, h) => sum + h.total);
  }

  static double getActualTotalRealisasiByDivision(String divCode) {
    final codes = getItemsByDivision(divCode).map((i) => i.itemCode).toSet();
    return history
        .where((h) => codes.contains(h.kodeItem) && h.status == 'Approved')
        .fold<double>(0.0, (sum, h) => sum + h.total);
  }

  static List<String> getStatusFlagsByItem(AppRabItem item) {
    final flags = <String>[];
    if (item.hasPendingApproval) flags.add('Pending');
    if (item.qtySisa < 0) flags.add('Over Qty');
    if (item.qtySisa >= 0 && item.qtySisa <= item.qtyAwal * 0.15) {
      flags.add('Hampir Habis');
    }
    if (item.sisaBudget < 0) flags.add('Overbudget');
    if (flags.isEmpty) flags.add('Aman');
    return flags;
  }

  // ——— Auto Code Generator (no hardcoded values)
  static String generateNextDivCode() {
    if (rabItems.isEmpty) return 'DIV-001';
    final nums = rabItems.map((i) {
      final match = RegExp(r'DIV-(\d+)').firstMatch(i.divCode);
      return match != null ? int.tryParse(match.group(1)!) ?? 0 : 0;
    }).toList();
    final max = nums.fold(0, (a, b) => a > b ? a : b);
    return 'DIV-${(max + 1).toString().padLeft(3, '0')}';
  }

  static String generateNextItemCode(String divCode) {
    final divItems = rabItems.where((i) => i.divCode == divCode).toList();
    if (divItems.isEmpty) return '$divCode-ITM-001';
    final nums = divItems.map((i) {
      final match = RegExp(r'ITM-(\d+)$').firstMatch(i.itemCode);
      return match != null ? int.tryParse(match.group(1)!) ?? 0 : 0;
    }).toList();
    final max = nums.fold(0, (a, b) => a > b ? a : b);
    return '$divCode-ITM-${(max + 1).toString().padLeft(3, '0')}';
  }

  // ——— Approve action — GUARD: hanya Pending yang bisa di-approve
  static bool approveItem(AppApprovalItem item) {
    final idx = approvals.indexOf(item);
    if (idx == -1) return false;

    // Guard: jangan approve ulang jika sudah bukan Pending
    if (approvals[idx].status != 'Pending') return false;

    // Guard: jangan tambah history dobel (cek approvalId)
    if (historyHasApprovalId(item.approvalId)) return false;

    approvals[idx].status = 'Approved';
    approvals[idx].currentStep = (item.currentStep + 1).clamp(0, 3).toInt();

    // Update RAB qty — qtyTerpakai bertambah
    if (item.kodeItem.isNotEmpty) {
      final rabIdx = rabItems.indexWhere((i) => i.itemCode == item.kodeItem);
      if (rabIdx != -1) {
        rabItems[rabIdx].qtyTerpakai += item.qtyDiajukan;
      }
    }

    // Auto-create CashBook entry
    cashBookEntries.insert(0, AppCashBookEntry(
      id: 'CB-AUTO-${item.approvalId}',
      name: 'Realisasi RAB - ${item.namaItem}',
      description: '${item.kodeItem.isNotEmpty ? '${item.kodeItem} — ' : ''}${item.divisi}',
      category: 'Realisasi RAB',
      amount: item.totalRealisasi,
      isIncome: false,
      date: todayLabel(),
      rabItemCode: item.kodeItem,
      badge: 'Auto-created from RAB Approval',
    ));

    // Create history entry (dengan approvalId untuk deduplikasi)
    history.insert(0, AppHistoryEntry(
      id: 'HST-AUTO-${item.approvalId}',
      tanggal: nowLabel(),
      kodeItem: item.kodeItem,
      namaItem: item.namaItem,
      qty: item.qtyDiajukan,
      qtyUnit: item.qtyUnit,
      hargaRealisasi: item.hargaRealisasi,
      total: item.totalRealisasi,
      status: 'Approved',
      approvedBy: 'Admin User',
      approvalId: item.approvalId,
    ));

    return true;
  }

  // ——— Reject action — GUARD: hanya Pending yang bisa di-reject; qty RAB tidak berubah
  static bool rejectItem(AppApprovalItem item, String alasan) {
    final idx = approvals.indexOf(item);
    if (idx == -1) return false;

    // Guard: jangan reject ulang jika sudah bukan Pending
    if (approvals[idx].status != 'Pending') return false;

    // Guard: jangan tambah history dobel (cek approvalId)
    if (historyHasApprovalId(item.approvalId)) return false;

    approvals[idx].status = 'Rejected';
    approvals[idx].rejectReason = alasan;

    // CashBook TIDAK bertambah saat reject
    // History rejected masuk (dengan approvalId)
    history.insert(0, AppHistoryEntry(
      id: 'HST-REJ-${item.approvalId}',
      tanggal: nowLabel(),
      kodeItem: item.kodeItem,
      namaItem: item.namaItem,
      qty: item.qtyDiajukan,
      qtyUnit: item.qtyUnit,
      hargaRealisasi: item.hargaRealisasi,
      total: item.totalRealisasi,
      status: 'Rejected',
      rejectedBy: 'Admin User',
      alasanReject: alasan,
      approvalId: item.approvalId,
    ));

    return true;
  }

  // ——— Tambah Item RAB ke daftar (dari form Tambah Item RAB)
  static String addRabItem({
    required String divCode,
    required String divName,
    required String itemName,
    required String category,
    required String unit,
    required double qtyAwal,
    required double hargaSatuan,
    String? akun,
    String? jenispengeluaran,
    String? catatan,
  }) {
    final itemCode = generateNextItemCode(divCode);
    rabItems.add(AppRabItem(
      divCode: divCode,
      divName: divName,
      itemCode: itemCode,
      itemName: itemName,
      category: category,
      unit: unit,
      qtyAwal: qtyAwal,
      qtyTerpakai: 0,
      hargaSatuan: hargaSatuan,
      akun: akun,
      jenispengeluaran: jenispengeluaran,
      catatan: catatan,
    ));
    return itemCode;
  }

  static String todayLabel() {
    final now = DateTime.now();
    return '${now.day} ${_months[now.month - 1]} ${now.year}';
  }

  static String nowLabel() {
    final now = DateTime.now();
    final h = now.hour.toString().padLeft(2, '0');
    final m = now.minute.toString().padLeft(2, '0');
    return '${now.day} ${_months[now.month - 1]} ${now.year}, $h:$m';
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  // Nama divisi dari kode
  static String divNameFromCode(String divCode) {
    final item = rabItems.firstWhere((i) => i.divCode == divCode, orElse: () => AppRabItem(divCode: divCode, divName: divCode, itemCode: '', itemName: '', category: '', unit: '', qtyAwal: 0, hargaSatuan: 0));
    return item.divName;
  }

  // Daftar kode divisi unik
  static List<String> get divCodes =>
      rabItems.map((i) => i.divCode).toSet().toList()..sort();
      
}
