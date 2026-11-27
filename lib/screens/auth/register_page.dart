import 'package:flutter/material.dart';

import '../../provider/account_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_banner.dart';
import 'auth_header.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  String? _emailError;
  String? _passwordError;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _clearServerErrors() {
    if (_emailError == null && _passwordError == null && _error == null) {
      return;
    }
    setState(() => _emailError = _passwordError = _error = null);
  }

  Future<void> _register() async {
    _clearServerErrors();
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _busy = true);
    final result = await SessionService.register(
      context,
      name: _name.text,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      switch (result) {
        case RegisterResult.success:
          break;
        case RegisterResult.emailInUse:
          _emailError = 'Email này đã được sử dụng. Hãy đăng nhập.';
        case RegisterResult.invalidEmail:
          _emailError = 'Email không hợp lệ.';
        case RegisterResult.weakPassword:
          _passwordError = 'Mật khẩu quá yếu, hãy dùng ít nhất 6 ký tự.';
        case RegisterResult.network:
          _error = 'Không có kết nối mạng. Vui lòng thử lại.';
        case RegisterResult.error:
          _error = 'Đăng ký không thành công. Vui lòng thử lại.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.lg,
              AppSpace.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AuthHeader(
                        title: 'Tạo tài khoản',
                        subtitle: 'Bắt đầu hành trình khám phá của bạn.',
                        showBrand: false,
                      ),
                      const Gap(AppSpace.xl),
                      AppTextField(
                        label: 'Họ và tên',
                        controller: _name,
                        hint: 'Nhập họ và tên',
                        icon: Icons.person_outline_rounded,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.name],
                        validator: (value) =>
                            (value ?? '').trim().isEmpty
                            ? 'Nhập họ và tên.'
                            : null,
                      ),
                      const Gap(AppSpace.lg),
                      AppTextField(
                        label: 'Email',
                        controller: _email,
                        hint: 'Nhập email',
                        icon: Icons.mail_outline_rounded,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        errorText: _emailError,
                        onChanged: (_) => _clearServerErrors(),
                        validator: (value) =>
                            (value ?? '').trim().contains('@')
                            ? null
                            : 'Nhập email hợp lệ.',
                      ),
                      const Gap(AppSpace.lg),
                      AppTextField(
                        label: 'Mật khẩu',
                        controller: _password,
                        hint: 'Ít nhất 6 ký tự',
                        icon: Icons.lock_outline_rounded,
                        obscure: true,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.newPassword],
                        errorText: _passwordError,
                        onChanged: (_) => _clearServerErrors(),
                        validator: (value) => (value ?? '').length < 6
                            ? 'Mật khẩu cần ít nhất 6 ký tự.'
                            : null,
                      ),
                      const Gap(AppSpace.lg),
                      AppTextField(
                        label: 'Xác nhận mật khẩu',
                        controller: _confirm,
                        hint: 'Nhập lại mật khẩu',
                        icon: Icons.lock_reset_rounded,
                        obscure: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _register(),
                        validator: (value) => value != _password.text
                            ? 'Mật khẩu xác nhận chưa khớp.'
                            : null,
                      ),
                      const Gap(AppSpace.xl),
                      if (error != null) ...[
                        ErrorBanner(message: error),
                        const Gap(AppSpace.md),
                      ],
                      AppButton(
                        label: 'Đăng ký',
                        onPressed: _register,
                        loading: _busy,
                        expand: true,
                      ),
                      const Gap(AppSpace.lg),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Đã có tài khoản?',
                            style: context.text.bodyLarge!.copyWith(
                              color: context.palette.textSecondary,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Đăng nhập'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
