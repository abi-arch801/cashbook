import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool small;
  const StatusBadge({super.key, required this.status, this.small = false});

  @override
  Widget build(BuildContext context) {
    final cfg = _config(status);
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 6 : 8, vertical: small ? 2 : 4),
      decoration: BoxDecoration(
        color: cfg.$2,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        cfg.$1,
        style: TextStyle(
          fontSize: small ? 9 : 10,
          fontWeight: FontWeight.w700,
          color: cfg.$3,
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  static (String, Color, Color) _config(String status) {
    switch (status.toLowerCase()) {
      case 'draft':    return ('DRAFT', const Color(0xFFEEEFF2), AppTheme.textSecondary);
      case 'pending':  return ('MENUNGGU', AppTheme.warningLight, AppTheme.warning);
      case 'approved': return ('DISETUJUI', AppTheme.successLight, AppTheme.success);
      case 'rejected': return ('DITOLAK', AppTheme.errorLight, AppTheme.error);
      case 'revision': return ('REVISI', AppTheme.infoLight, AppTheme.accentBlue);
      case 'active':   return ('AKTIF', AppTheme.successLight, AppTheme.success);
      case 'inactive': return ('NONAKTIF', AppTheme.errorLight, AppTheme.error);
      case 'completed':return ('SELESAI', AppTheme.successLight, AppTheme.success);
      case 'income':   return ('MASUK', AppTheme.successLight, AppTheme.success);
      case 'expense':  return ('KELUAR', AppTheme.errorLight, AppTheme.error);
      default:         return (status.toUpperCase(), const Color(0xFFEEEFF2), AppTheme.textSecondary);
    }
  }
}
