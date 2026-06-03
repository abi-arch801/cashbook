import 'package:flutter/material.dart';
import '../../../admin/theme/app_theme.dart';
import '../../../admin/data/app_dummy_state.dart';
import '../../user_app_shell.dart';
import '../../widgets/user_ui_widgets.dart';
import 'user_submission_detail_screen.dart';

class UserRealisasiScreen extends StatefulWidget {
  final VoidCallback? onGoHome;
  const UserRealisasiScreen({super.key, this.onGoHome});

  @override
  State<UserRealisasiScreen> createState() => _UserRealisasiScreenState();
}

class _UserRealisasiScreenState extends State<UserRealisasiScreen> {
  final PageController _pageController = PageController();
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _qtyCtrl = TextEditingController();
  final TextEditingController _hargaCtrl = TextEditingController();
  final TextEditingController _catatanCtrl = TextEditingController();
  final TextEditingController _nonRabItemCtrl = TextEditingController();
  final TextEditingController _nonRabUnitCtrl = TextEditingController(text: 'pcs');

  int _step = 0;
  AppRabItem? _selectedItem;
  bool _isNonRabRequest = false;
  String? _attachmentName;

  double get _qty => double.tryParse(_qtyCtrl.text.replaceAll(',', '.')) ?? 0;
  double get _harga => double.tryParse(_hargaCtrl.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  double get _total => _qty * _harga;
  String get _activeUnit => _isNonRabRequest ? (_nonRabUnitCtrl.text.trim().isEmpty ? 'unit' : _nonRabUnitCtrl.text.trim()) : (_selectedItem?.unit ?? 'unit');
  String get _activeItemName => _isNonRabRequest ? _nonRabItemCtrl.text.trim() : (_selectedItem?.itemName ?? '');
  bool get _overQty => !_isNonRabRequest && _selectedItem != null && _qty > _selectedItem!.qtySisa;
  bool get _hargaLebih => !_isNonRabRequest && _selectedItem != null && _harga > _selectedItem!.hargaSatuan;

  @override
  void dispose() {
    _pageController.dispose();
    _searchCtrl.dispose();
    _qtyCtrl.dispose();
    _hargaCtrl.dispose();
    _catatanCtrl.dispose();
    _nonRabItemCtrl.dispose();
    _nonRabUnitCtrl.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() => _step = step);
    _pageController.animateToPage(step, duration: const Duration(milliseconds: 240), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Buat Realisasi'),
        actions: [
          TextButton(
            onPressed: _reset,
            child: const Text('Reset'),
          ),
        ],
      ),
      body: Column(
        children: [
          _stepIndicator(),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _stepDivision(),
                _stepItem(),
                _stepInput(),
                _stepPreview(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepIndicator() {
    final labels = ['Divisi', 'Item', 'Input', 'Preview'];
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
      child: Row(
        children: labels.asMap().entries.map((e) {
          final index = e.key;
          final active = index <= _step;
          return Expanded(
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primary : AppColors.surfaceVariant,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: active ? Colors.white : AppColors.textMuted),
                    ),
                  ),
                ),
                if (index < labels.length - 1)
                  Expanded(
                    child: Container(
                      height: 3,
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: index < _step ? AppColors.primary : AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _stepDivision() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        const Text('Step 1', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Divisi kamu', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        const Text('Staff hanya bisa mengajukan realisasi untuk divisinya sendiri.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 18),
        const UserCard(
          child: Row(
            children: [
              CircleAvatar(backgroundColor: AppColors.primarySurface, child: Icon(Icons.business_rounded, color: AppColors.primary)),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(StaffCurrentUser.divisionName, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                    SizedBox(height: 3),
                    Text(StaffCurrentUser.divisionCode, style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ],
                ),
              ),
              Icon(Icons.lock_rounded, color: AppColors.textMuted, size: 18),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          onPressed: () => _go(1),
          icon: const Icon(Icons.arrow_forward_rounded),
          label: const Text('Lanjut Pilih Item'),
        ),
      ],
    );
  }

  Widget _stepItem() {
    final query = _searchCtrl.text.trim().toLowerCase();
    final items = AppDummyState.rabItems
        .where((i) => i.divCode == StaffCurrentUser.divisionCode)
        .where((i) => query.isEmpty || i.itemName.toLowerCase().contains(query) || i.itemCode.toLowerCase().contains(query))
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        const Text('Step 2', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Pilih item atau request luar RAB', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
        const SizedBox(height: 8),
        const Text('Pilih item RAB yang tersedia, atau buat request barang baru jika item belum ada di RAB.', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        UserCard(
          onTap: () {
            setState(() {
              _isNonRabRequest = true;
              _selectedItem = null;
              _hargaCtrl.clear();
            });
            _go(2);
          },
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.orange.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.add_box_rounded, color: AppColors.orange),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Request Barang Luar RAB', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                    SizedBox(height: 4),
                    Text('Ajukan barang yang belum ada di master RAB. Admin akan review sebagai Non-RAB.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _searchCtrl,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            hintText: 'Cari nama item atau kode item',
            prefixIcon: Icon(Icons.search_rounded),
          ),
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          const UserEmptyState(
            icon: Icons.search_off_rounded,
            title: 'Item tidak ditemukan',
            message: 'Coba cari kode atau nama item lain.',
          )
        else
          ...items.map((item) {
            final selected = _selectedItem?.itemCode == item.itemCode;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: UserCard(
                onTap: () {
                  setState(() {
                    _isNonRabRequest = false;
                    _selectedItem = item;
                    _hargaCtrl.text = item.hargaSatuan.toStringAsFixed(0);
                  });
                  _go(2);
                },
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: selected ? AppColors.primary : AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(Icons.inventory_2_rounded, color: selected ? Colors.white : AppColors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.itemName, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                          const SizedBox(height: 3),
                          Text(item.itemCode, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          const SizedBox(height: 8),
                          Text('Sisa ${item.qtySisa.toInt()} ${item.unit} • ${userMoney(item.hargaSatuan)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _stepInput() {
    final item = _selectedItem;
    if (!_isNonRabRequest && item == null) return _blockedStep('Pilih item dulu', () => _go(1));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        const Text('Step 3', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(_isNonRabRequest ? 'Input request luar RAB' : 'Input realisasi', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
        const SizedBox(height: 14),
        if (_isNonRabRequest)
          UserCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Barang Luar RAB', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                SizedBox(height: 4),
                Text('Pengajuan ini akan masuk approval admin dengan status Non-RAB.', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          )
        else
          UserCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item!.itemName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
                const SizedBox(height: 4),
                Text('${item.itemCode} • Sisa ${item.qtySisa.toInt()} ${item.unit}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
              ],
            ),
          ),
        const SizedBox(height: 14),
        if (_isNonRabRequest) ...[
          TextField(
            controller: _nonRabItemCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Nama Barang',
              hintText: 'Contoh: Kayu Meranti / Baut Khusus',
              prefixIcon: Icon(Icons.inventory_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _nonRabUnitCtrl,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Satuan',
              hintText: 'pcs, batang, kg, liter',
              prefixIcon: Icon(Icons.straighten_rounded),
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: _qtyCtrl,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: 'Qty Realisasi / Request',
            suffixText: _activeUnit,
            prefixIcon: const Icon(Icons.numbers_rounded),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _hargaCtrl,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'Harga Realisasi',
            prefixText: 'Rp ',
            prefixIcon: Icon(Icons.payments_rounded),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _catatanCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: _isNonRabRequest ? 'Alasan Request' : 'Catatan',
            hintText: _isNonRabRequest ? 'Jelaskan kenapa barang ini dibutuhkan' : 'Contoh: kebutuhan pekerjaan hari ini',
            prefixIcon: const Icon(Icons.notes_rounded),
          ),
        ),
        const SizedBox(height: 14),
        UserCard(
          onTap: () => setState(() => _attachmentName = _isNonRabRequest
              ? 'bukti_request_non_rab_${DateTime.now().millisecondsSinceEpoch}.jpg'
              : 'nota_realisasi_${DateTime.now().millisecondsSinceEpoch}.jpg'),
          child: Row(
            children: [
              const Icon(Icons.attach_file_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _attachmentName ?? 'Upload Nota / Foto Bukti',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: _attachmentName == null ? AppColors.textSecondary : AppColors.textPrimary),
                ),
              ),
              if (_attachmentName != null)
                IconButton(
                  onPressed: () => setState(() => _attachmentName = null),
                  icon: const Icon(Icons.close_rounded, color: AppColors.danger),
                )
              else
                const Icon(Icons.upload_rounded, color: AppColors.textMuted),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _isNonRabRequest ? _nonRabPreview() : _livePreview(item!),
        const SizedBox(height: 22),
        ElevatedButton.icon(
          onPressed: _canPreview ? () => _go(3) : null,
          icon: const Icon(Icons.visibility_rounded),
          label: const Text('Lihat Preview'),
        ),
        TextButton(onPressed: () => _go(1), child: const Text('Ganti item / tipe request')),
      ],
    );
  }

  bool get _canPreview {
    if (_qty <= 0 || _harga <= 0) return false;
    if (_isNonRabRequest) return _nonRabItemCtrl.text.trim().isNotEmpty && _nonRabUnitCtrl.text.trim().isNotEmpty;
    return _selectedItem != null;
  }

  Widget _nonRabPreview() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.orange.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Status Non-RAB', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.orange)),
          const SizedBox(height: 8),
          _previewRow('Barang', _nonRabItemCtrl.text.trim().isEmpty ? '-' : _nonRabItemCtrl.text.trim()),
          _previewRow('Qty diajukan', '${_qty.toInt()} $_activeUnit'),
          _previewRow('Harga realisasi', userMoney(_harga)),
          _previewRow('Total request', userMoney(_total), color: AppColors.textPrimary),
          const SizedBox(height: 8),
          const Text('Item ini belum ada di RAB. Admin bisa approve sebagai Non-RAB, reject, atau minta dibuatkan master RAB baru.', style: TextStyle(fontSize: 11, color: AppColors.orange, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _livePreview(AppRabItem item) {
    final prediksi = item.qtySisa - _qty;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _overQty ? AppColors.dangerLight : AppColors.primarySurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _overQty ? AppColors.danger.withValues(alpha: 0.25) : AppColors.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_overQty ? 'Perlu Approval Khusus' : 'Status Aman', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: _overQty ? AppColors.danger : AppColors.primary)),
          const SizedBox(height: 8),
          _previewRow('Sisa saat ini', '${item.qtySisa.toInt()} ${item.unit}'),
          _previewRow('Qty diajukan', '${_qty.toInt()} ${item.unit}'),
          _previewRow('Sisa setelah approval', '${prediksi.toInt()} ${item.unit}', color: prediksi < 0 ? AppColors.danger : AppColors.success),
          _previewRow('Total realisasi', userMoney(_total), color: AppColors.textPrimary),
          if (_overQty) ...[
            const SizedBox(height: 8),
            Text('Qty melebihi sisa RAB sebesar ${(_qty - item.qtySisa).toInt()} ${item.unit}. Tetap bisa diajukan, tapi butuh approval khusus.', style: const TextStyle(fontSize: 11, color: AppColors.danger, fontWeight: FontWeight.w700)),
          ],
        ],
      ),
    );
  }

  Widget _stepPreview() {
    final item = _selectedItem;
    if (!_isNonRabRequest && item == null) return _blockedStep('Pilih item dulu', () => _go(1));
    final prediksi = item == null ? 0.0 : item.qtySisa - _qty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: [
        const Text('Step 4', style: TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text('Preview pengajuan', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
        const SizedBox(height: 14),
        UserCard(
          child: Column(
            children: [
              _previewRow('Tipe Pengajuan', _isNonRabRequest ? 'Request Barang Luar RAB' : 'Realisasi Item RAB', color: _isNonRabRequest ? AppColors.orange : AppColors.primary),
              _previewRow('Item', _isNonRabRequest ? _activeItemName : item!.itemName),
              _previewRow('Kode Item', _isNonRabRequest ? 'Non-RAB' : item!.itemCode),
              if (!_isNonRabRequest) ...[
                _previewRow('Qty Awal', '${item!.qtyAwal.toInt()} ${item.unit}'),
                _previewRow('Qty Terpakai', '${item.qtyTerpakai.toInt()} ${item.unit}'),
                _previewRow('Qty Sisa Saat Ini', '${item.qtySisa.toInt()} ${item.unit}'),
              ],
              const Divider(height: 20),
              _previewRow('Qty Diajukan', '${_qty.toInt()} $_activeUnit', color: AppColors.warning),
              if (!_isNonRabRequest)
                _previewRow('Prediksi Sisa', '${prediksi.toInt()} ${item!.unit}', color: prediksi < 0 ? AppColors.danger : AppColors.success),
              _previewRow('Harga RAB', _isNonRabRequest ? '-' : userMoney(item!.hargaSatuan)),
              _previewRow('Harga Realisasi', userMoney(_harga), color: _hargaLebih ? AppColors.danger : AppColors.textPrimary),
              _previewRow('Total Realisasi', userMoney(_total), color: AppColors.primary),
              _previewRow('Bukti', _attachmentName ?? 'Belum upload'),
              if (_catatanCtrl.text.trim().isNotEmpty) _previewRow(_isNonRabRequest ? 'Alasan' : 'Catatan', _catatanCtrl.text.trim()),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (_isNonRabRequest || _overQty || _hargaLebih)
          UserCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_isNonRabRequest ? 'Request Non-RAB' : 'Warning', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.danger)),
                const SizedBox(height: 8),
                if (_isNonRabRequest) const Text('• Barang belum ada di RAB dan butuh review admin.', style: TextStyle(fontSize: 12, color: AppColors.orange)),
                if (_overQty) const Text('• Qty melebihi sisa RAB dan akan masuk approval khusus.', style: TextStyle(fontSize: 12, color: AppColors.danger)),
                if (_hargaLebih) const Text('• Harga realisasi lebih mahal dari harga RAB.', style: TextStyle(fontSize: 12, color: AppColors.danger)),
              ],
            ),
          ),
        const SizedBox(height: 22),
        ElevatedButton.icon(
          onPressed: _submit,
          icon: Icon(_isNonRabRequest || _overQty ? Icons.priority_high_rounded : Icons.send_rounded),
          label: Text(_isNonRabRequest ? 'Ajukan Request Non-RAB' : _overQty ? 'Ajukan Approval Khusus' : 'Kirim ke Approval'),
          style: ElevatedButton.styleFrom(backgroundColor: _isNonRabRequest ? AppColors.orange : _overQty ? AppColors.danger : AppColors.primary),
        ),
        TextButton(onPressed: () => _go(2), child: const Text('Edit input')),
      ],
    );
  }

  Widget _previewRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: color ?? AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _blockedStep(String message, VoidCallback action) {
    return UserEmptyState(icon: Icons.lock_outline_rounded, title: message, message: 'Balik sedikit, jangan nyelonong kayak bug.', buttonLabel: 'Kembali', onPressed: action);
  }

  void _submit() {
    final item = _selectedItem;
    final statuses = <String>[];
    if (_isNonRabRequest) statuses.add('Non-RAB');
    if (_overQty) statuses.add('Over Qty');
    if (_hargaLebih) statuses.add('Harga Lebih Mahal');

    final approval = AppApprovalItem(
      approvalId: 'APR-${DateTime.now().millisecondsSinceEpoch}',
      namaItem: _isNonRabRequest ? 'Request Non-RAB $_activeItemName' : 'Realisasi ${item!.itemName}',
      kodeItem: _isNonRabRequest ? '' : item!.itemCode,
      divisi: _isNonRabRequest ? StaffCurrentUser.divisionName : item!.divName,
      kodeDivisi: _isNonRabRequest ? StaffCurrentUser.divisionCode : item!.divCode,
      qtyUnit: _activeUnit,
      qtyDiajukan: _qty,
      qtySisaSaatIni: _isNonRabRequest ? 0 : item!.qtySisa,
      hargaRAB: _isNonRabRequest ? 0 : item!.hargaSatuan,
      hargaRealisasi: _harga,
      hasAttachment: _attachmentName != null,
      catatan: _catatanCtrl.text.trim(),
      createdBy: StaffCurrentUser.name,
      submittedBy: StaffCurrentUser.name,
      submittedAvatar: 'AF',
      priority: _isNonRabRequest || _overQty ? 'critical' : 'medium',
      status: 'Pending',
      currentStep: 0,
      extraStatuses: statuses,
      tanggal: AppDummyState.nowLabel(),
    );

    setState(() {
      AppDummyState.approvals.insert(0, approval);
    });

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => _SuccessScreen(approval: approval, onAgain: _reset, onGoHome: widget.onGoHome)),
    );
  }

  void _reset() {
    setState(() {
      _selectedItem = null;
      _isNonRabRequest = false;
      _attachmentName = null;
      _searchCtrl.clear();
      _nonRabItemCtrl.clear();
      _nonRabUnitCtrl.text = 'pcs';
      _qtyCtrl.clear();
      _hargaCtrl.clear();
      _catatanCtrl.clear();
    });
    _go(0);
  }
}

class _SuccessScreen extends StatelessWidget {
  final AppApprovalItem approval;
  final VoidCallback onAgain;
  final VoidCallback? onGoHome;
  const _SuccessScreen({required this.approval, required this.onAgain, this.onGoHome});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(color: AppColors.successLight, borderRadius: BorderRadius.circular(30)),
                child: const Icon(Icons.check_circle_rounded, color: AppColors.success, size: 54),
              ),
              const SizedBox(height: 22),
              const Text('Pengajuan berhasil dikirim', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.textPrimary)),
              const SizedBox(height: 8),
              const Text('Status: Pending Approval', style: TextStyle(fontSize: 14, color: AppColors.warning, fontWeight: FontWeight.w800)),
              const SizedBox(height: 22),
              UserCard(
                child: Column(
                  children: [
                    _row('Nomor', approval.approvalId),
                    _row('Item', approval.namaItem),
                    _row('Qty', '${approval.qtyDiajukan.toInt()} ${approval.qtyUnit}'),
                    _row('Total', userMoney(approval.totalRealisasi)),
                    _row('Estimasi review', 'Hari ini'),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => UserSubmissionDetailScreen(approval: approval))), child: const Text('Lihat Detail')),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  onAgain();
                },
                child: const Text('Buat Pengajuan Lagi'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  onGoHome?.call();
                },
                child: const Text('Kembali ke Home'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          Expanded(child: Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textMuted))),
          Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.textPrimary))),
        ],
      ),
    );
  }
}
