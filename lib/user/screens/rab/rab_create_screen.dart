import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../data/models/rab_model.dart';
import '../../data/repositories/rab_repository.dart';
import '../../providers/rab_provider.dart';
import '../../core/theme/app_theme.dart';

class RabCreateScreen extends ConsumerStatefulWidget {
  const RabCreateScreen({super.key});

  @override
  ConsumerState<RabCreateScreen> createState() => _RabCreateScreenState();
}

class _RabCreateScreenState extends ConsumerState<RabCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String? _project;
  bool _isSaving = false;
  final List<Map<String, dynamic>> _items = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        title: const Text('Buat RAB Baru'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
        actions: [
          TextButton(
            onPressed: _isSaving ? null : () => _save(isDraft: true),
            child: const Text('Draft', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Card(
                title: 'Informasi Dasar',
                child: Column(
                  children: [
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(labelText: 'Judul RAB *'),
                      validator: (v) => v?.isEmpty == true ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(labelText: 'Deskripsi'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _project,
                      decoration: const InputDecoration(labelText: 'Proyek *'),
                      hint: const Text('Pilih Proyek'),
                      items: const [
                        DropdownMenuItem(value: 'proj_001', child: Text('Digital Transformation Phase 1')),
                        DropdownMenuItem(value: 'proj_002', child: Text('Office Renovation Project')),
                        DropdownMenuItem(value: 'proj_003', child: Text('Marketing Campaign Q2')),
                        DropdownMenuItem(value: 'proj_004', child: Text('ERP Implementation')),
                      ],
                      onChanged: (v) => setState(() => _project = v),
                      validator: (v) => v == null ? 'Wajib dipilih' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              _Card(
                title: 'Rincian Item',
                trailing: TextButton.icon(
                  onPressed: _addItem,
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Tambah'),
                ),
                child: _items.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: Text('Belum ada item. Klik tombol Tambah.', style: TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
                      )
                    : Column(
                        children: [
                          ..._items.asMap().entries.map((e) => _ItemTile(
                            index: e.key,
                            onRemove: () => setState(() => _items.removeAt(e.key)),
                          )),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              Text('Total: Rp ${_total.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primaryBlue)),
                            ],
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : () => _save(isDraft: false),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      : const Text('Submit untuk Approval'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  double get _total => _items.fold(0.0, (s, item) {
    final qty = double.tryParse(item['quantity']?.toString() ?? '0') ?? 0;
    final price = double.tryParse(item['unitPrice']?.toString() ?? '0') ?? 0;
    return s + (qty * price);
  });

  void _addItem() => setState(() => _items.add({'description': '', 'unit': 'Unit', 'quantity': 1, 'unitPrice': 0.0}));

  Future<void> _save({required bool isDraft}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final user = ref.read(authStateProvider).value!;
    final rab = RabModel(
      id: 'rab_${DateTime.now().millisecondsSinceEpoch}',
      code: 'RAB-${DateTime.now().year}-${(DateTime.now().millisecondsSinceEpoch % 1000).toString().padLeft(3, '0')}',
      title: _titleCtrl.text.trim(), description: _descCtrl.text.trim(),
      projectId: _project ?? 'proj_001', projectName: 'Proyek Dipilih',
      departmentId: user.department, departmentName: user.department,
      createdBy: user.id, createdByName: user.name,
      totalBudget: _total, approvedBudget: 0, realizedAmount: 0,
      status: isDraft ? 'draft' : 'pending',
      approvalLevel: isDraft ? 0 : 1, maxApprovalLevel: 3,
      createdAt: DateTime.now(), submittedAt: isDraft ? null : DateTime.now(),
    );
    await ref.read(rabRepositoryProvider).create(rab);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(isDraft ? 'Draft RAB tersimpan' : 'RAB berhasil disubmit'),
        backgroundColor: AppTheme.success,
      ));
      context.pop();
    }
  }

  @override
  void dispose() { _titleCtrl.dispose(); _descCtrl.dispose(); super.dispose(); }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget? trailing;
  final Widget child;
  const _Card({required this.title, required this.child, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              if (trailing != null) ...[const Spacer(), trailing!],
            ],
          ),
          const Divider(height: 16),
          child,
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  final int index;
  final VoidCallback onRemove;
  const _ItemTile({required this.index, required this.onRemove});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: AppTheme.bgLight, borderRadius: BorderRadius.circular(10)),
    child: Row(
      children: [
        Container(
          width: 22, height: 22,
          decoration: BoxDecoration(color: AppTheme.primaryBlue, borderRadius: BorderRadius.circular(4)),
          child: Center(child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700))),
        ),
        const SizedBox(width: 10),
        const Expanded(child: Text('Item baru', style: TextStyle(fontSize: 12))),
        IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.error, size: 20), onPressed: onRemove, padding: EdgeInsets.zero, constraints: const BoxConstraints()),
      ],
    ),
  );
}
