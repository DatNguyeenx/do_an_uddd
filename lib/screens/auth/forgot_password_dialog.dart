import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/account_provider.dart';
import '../../widgets/app_text_field.dart';

/// Hỏi email rồi gửi thư đặt lại mật khẩu, báo kết quả bằng SnackBar.
Future<void> showForgotPasswordDialog(
  BuildContext context, {
  String initialEmail = '',
}) async {
  final controller = TextEditingController(text: initialEmail.trim());
  final email = await showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Quên mật khẩu'),
      content: SingleChildScrollView(
        child: AppTextField(
          label: 'Email đã đăng ký',
          controller: controller,
          icon: Icons.mail_outline_rounded,
          keyboardType: TextInputType.emailAddress,
          onSubmitted: (value) => Navigator.pop(dialogContext, value),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text),
          child: const Text('Gửi email'),
        ),
      ],
    ),
  );
  controller.dispose();
  if (email == null || !context.mounted) return;
  final messenger = ScaffoldMessenger.of(context);
  void show(String message) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  if (!email.trim().contains('@')) {
    show('Nhập email hợp lệ.');
    return;
  }
  final result = await context.read<AccountProvider>().sendPasswordReset(
    email,
  );
  show(switch (result) {
    ResetResult.sent =>
      'Nếu email đã đăng ký, bạn sẽ nhận được thư đặt lại mật khẩu (kiểm tra cả thư rác).',
    ResetResult.invalidEmail => 'Email không hợp lệ.',
    ResetResult.unsupported => 'Bản demo không gửi được email đặt lại mật khẩu.',
    ResetResult.network => 'Không có kết nối mạng. Vui lòng thử lại.',
    ResetResult.error => 'Không gửi được email. Vui lòng thử lại.',
  });
}
