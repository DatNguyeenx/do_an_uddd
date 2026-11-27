import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../provider/account_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/error_banner.dart';
import 'auth_header.dart';
import 'forgot_password_dialog.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _emailError;
  String? _passwordError;
  String? _error;

  @override
  void initState() {
    super.initState();
    // Firebase còn giữ phiên đăng nhập cũ thì vào thẳng app.
    context.read<AccountProvider>().ready.then((_) {
      if (mounted) SessionService.resume(context);
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _clearErrors() {
    if (_emailError == null && _passwordError == null && _error == null) {
      return;
    }
    setState(() => _emailError = _passwordError = _error = null);
  }

  Future<void> _login() async {
    final emailError = _email.text.trim().contains('@')
        ? null
        : 'Nhập email hợp lệ.';
    final passwordError = _password.text.isEmpty ? 'Nhập mật khẩu.' : null;
    if (emailError != null || passwordError != null) {
      setState(() {
        _emailError = emailError;
        _passwordError = passwordError;
        _error = null;
      });
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _emailError = _passwordError = _error = null;
    });
    final result = await SessionService.signIn(
      context,
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    // Lỗi hiện ngay trên màn thay vì SnackBar: SnackBar dễ bị bàn phím che
    // và tự tắt sau vài giây nên người dùng hay không kịp thấy.
    setState(() {
      _busy = false;
      switch (result) {
        case SignInResult.success:
          break;
        case SignInResult.wrongCredentials:
          _passwordError = 'Email hoặc mật khẩu không đúng.';
        case SignInResult.locked:
          _error = 'Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.';
        case SignInResult.tooManyRequests:
          _error = 'Bạn thử sai quá nhiều lần. Vui lòng thử lại sau ít phút.';
        case SignInResult.network:
          _error = 'Không có kết nối mạng. Vui lòng thử lại.';
        case SignInResult.error:
          _error = 'Đăng nhập không thành công. Vui lòng thử lại.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final error = _error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.lg,
              vertical: AppSpace.xl,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AuthHeader(
                      title: 'Chào mừng trở lại',
                      subtitle: 'Đăng nhập để lưu địa danh yêu thích, đánh giá và chia sẻ trải nghiệm.',
                    ),
                    const Gap(AppSpace.xl),
                    AppTextField(
                      label: 'Email',
                      controller: _email,
                      hint: 'Nhập email của bạn',
                      icon: Icons.mail_outline_rounded,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      errorText: _emailError,
                      onChanged: (_) => _clearErrors(),
                    ),
                    const Gap(AppSpace.lg),
                    AppTextField(
                      label: 'Mật khẩu',
                      controller: _password,
                      hint: 'Nhập mật khẩu',
                      icon: Icons.lock_outline_rounded,
                      obscure: true,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      errorText: _passwordError,
                      onChanged: (_) => _clearErrors(),
                      onSubmitted: (_) => _login(),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: () => showForgotPasswordDialog(
                          context,
                          initialEmail: _email.text,
                        ),
                        child: const Text('Quên mật khẩu?'),
                      ),
                    ),
                    if (error != null) ...[
                      ErrorBanner(message: error),
                      const Gap(AppSpace.md),
                    ],
                    AppButton(
                      label: 'Đăng nhập',
                      onPressed: _login,
                      loading: _busy,
                      expand: true,
                    ),
                    const Gap(AppSpace.lg),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          'Chưa có tài khoản?',
                          style: context.text.bodyLarge!.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => const RegisterPage(),
                            ),
                          ),
                          child: const Text('Đăng ký'),
                        ),
                      ],
                    ),
                    Center(
                      child: TextButton.icon(
                        onPressed: () =>
                            SessionService.continueAsGuest(context),
                        icon: const Icon(Icons.travel_explore_rounded),
                        label: const Text('Xem với tư cách khách'),
                      ),
                    ),
                    if (!SessionService.usesFirebase(context)) ...[
                      const Gap(AppSpace.lg),
                      const _DemoAccountsHint(),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gợi ý tài khoản demo (dữ liệu mẫu trong `sample_accounts.dart`).
class _DemoAccountsHint extends StatelessWidget {
  const _DemoAccountsHint();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.palette.surfaceMuted,
      borderRadius: AppRadius.mdAll,
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppSpace.md),
      child: Text(
        'Tài khoản demo\n'
        'Thành viên: demo@vietdi.vn / 123456\n'
        'Quản trị: admin@vietdi.vn / admin123',
        style: context.text.bodySmall,
      ),
    ),
  );
}
