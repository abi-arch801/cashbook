import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({super.key});

  @override
  ConsumerState<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  String _type = 'expense';
  final _descCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String? _category;
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        title: const Text('Tambah Transaksi'),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Type selector
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Jenis Transaksi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    const Divider(height: 16),
                    Row(
                      children: [
                        Expanded(child: _TypeBtn(label: 'Pemasukan', icon: Icons.arrow_downward_rounded, color: AppTheme.success, isSelected: _type == 'income', onTap: () => setState(() => _type = 'income'))),
                        const SizedBox(width: 10),
                        Expanded(child: _TypeBtn(label: 'Pengeluaran', icon: Icons.arrow_upward_rounded, color: AppTheme.error, isSelected: _type == 'expense', onTap: () => setState(() => _type = 'expense'))),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Detail Transaksi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    const Divider(height: 16),
                    TextFormField(
                      controller: _descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Keterangan *'),
                      validator: (v) => v?.isEmpty == true ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _amountCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Jumlah (Rp) *', prefixText: 'Rp '),
                      validator: (v) => v?.isEmpty == true ? 'Wajib diisi' : null,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(labelText: 'Kategori *'),
                      hint: const Text('Pilih Kategori'),
                      items: ['Hardware & Equipment', 'Software License', 'Professional Services',
                              'Office Supplies', 'Training & Development', 'Travel & Transportation',
                              'Project Fund Disbursement', 'Construction']
                          .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) => setState(() => _category = v),
                      validator: (v) => v == null ? 'Wajib dipilih' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.bgCard, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Bukti Transaksi', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    const Divider(height: 16),
                    OutlinedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: const Text('Ambil Foto / Upload'),
                    ),
                    const SizedBox(height: 6),
                    const Text('Foto kwitansi, invoice, atau nota', style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                      : const Text('Simpan Transaksi'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Transaksi berhasil disimpan'), backgroundColor: AppTheme.success));
      context.pop();
    }
  }

  @override
  void dispose() { _descCtrl.dispose(); _amountCtrl.dispose(); super.dispose(); }
}

class _TypeBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;
  const _TypeBtn({required this.label, required this.icon, required this.color, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: isSelected ? color.withValues(alpha: 0.1) : AppTheme.bgLight,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isSelected ? color : AppTheme.divider, width: isSelected ? 2 : 1),
      ),
      child: Column(
        children: [
          Icon(icon, color: isSelected ? color : AppTheme.textSecondary, size: 24),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isSelected ? color : AppTheme.textSecondary)),
        ],
      ),
    ),
  );
}
