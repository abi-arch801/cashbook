import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class InfoTile extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const InfoTile({super.key, required this.label, required this.value, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: valueColor ?? AppTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
