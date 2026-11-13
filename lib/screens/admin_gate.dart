import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/account_provider.dart';

/// Chỉ cho tài khoản admin đang đăng nhập vào trang quản trị.
class AdminGate extends StatelessWidget {
  const AdminGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.watch<AccountProvider>().isAdmin) return child;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.admin_panel_settings_outlined, size: 56),
              const SizedBox(height: 12),
              const Text(
                'Trang này chỉ dành cho quản trị viên.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => Navigator.of(context)
                    .pushNamedAndRemoveUntil('/login', (_) => false),
                child: const Text('Đăng nhập tài khoản admin'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
