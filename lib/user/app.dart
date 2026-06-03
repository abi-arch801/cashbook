import 'package:flutter/material.dart';
import '../admin/theme/app_theme.dart';
import 'user_app_shell.dart';

class UserApp extends StatelessWidget {
  const UserApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashBook RAB Staff',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const UserAppShell(),
    );
  }
}

class EnterpriseApp extends StatelessWidget {
  const EnterpriseApp({super.key});

  @override
  Widget build(BuildContext context) => const UserApp();
}
