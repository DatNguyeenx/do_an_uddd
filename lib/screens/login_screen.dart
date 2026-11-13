import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../provider/account_provider.dart';
import '../services/session_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _login() {
    if (!_email.text.trim().contains('@') || _password.text.isEmpty) {
      _showError('Nhập email hợp lệ và mật khẩu.');
      return;
    }
    final result = SessionService.signIn(
      context,
      email: _email.text,
      password: _password.text,
    );
    switch (result) {
      case SignInResult.wrongCredentials:
        _showError('Email hoặc mật khẩu không đúng.');
      case SignInResult.locked:
        _showError('Tài khoản đã bị khóa. Vui lòng liên hệ quản trị viên.');
      case SignInResult.success:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 28),

              // Logo / tên ứng dụng
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Việt Đi',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textPrimary,
                    ),
                  ),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: lightTeal,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.explore_outlined,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 70),

              // Tiêu đề
              const Center(
                child: Column(
                  children: [
                    Text(
                      'Chào mừng trở lại',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Đăng nhập để lưu địa danh yêu thích, đánh giá và chia sẻ trải nghiệm',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // Email
              const Text(
                'Email',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: inputDecoration(
                  hint: 'Nhập email của bạn',
                  icon: Icons.email_outlined,
                ),
              ),

              const SizedBox(height: 20),

              // Mật khẩu
              const Text(
                'Mật khẩu',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textPrimary,
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: _password,
                obscureText: _obscure,
                onSubmitted: (_) => _login(),
                decoration: inputDecoration(
                  hint: 'Nhập mật khẩu',
                  icon: Icons.lock_outline,
                ).copyWith(
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: textSecondary,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text(
                              'Chưa kết nối chức năng khôi phục mật khẩu.'))),
                  child: const Text(
                    'Quên mật khẩu?',
                    style: TextStyle(
                      fontSize: 14,
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Đăng nhập
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _login,
                  child: const Text(
                    'Đăng nhập',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Đăng ký
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  const Text(
                    'Chưa có tài khoản? ',
                    style: TextStyle(
                      fontSize: 14,
                      color: textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Đăng ký',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Center(
                child: TextButton.icon(
                  onPressed: () => SessionService.continueAsGuest(context),
                  icon: const Icon(Icons.travel_explore, size: 18),
                  label: const Text('Xem với tư cách khách'),
                  style: TextButton.styleFrom(foregroundColor: primaryColor),
                ),
              ),
              const SizedBox(height: 16),
              const _DemoAccountsHint(),
              const SizedBox(height: 24),
            ],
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
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: lightTeal.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'Tài khoản demo\n'
          'Thành viên: demo@vietdi.vn / 123456\n'
          'Quản trị: admin@vietdi.vn / admin123',
          style: TextStyle(fontSize: 13, color: textSecondary, height: 1.5),
        ),
      );
}

// Style dùng cho các ô nhập
InputDecoration inputDecoration({
  required String hint,
  required IconData icon,
  IconData? suffixIcon,
}) {
  return InputDecoration(
    hintText: hint,
    hintStyle: const TextStyle(
      fontSize: 14,
      color: textSecondary,
    ),
    prefixIcon: Icon(
      icon,
      color: primaryColor,
    ),
    suffixIcon: suffixIcon != null
        ? Icon(
            suffixIcon,
            color: textSecondary,
          )
        : null,
    filled: true,
    fillColor: cardColor,
    contentPadding: const EdgeInsets.symmetric(
      vertical: 18,
      horizontal: 16,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: Color(0xFFE2E8F0),
      ),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(
        color: primaryColor,
        width: 1.5,
      ),
    ),
  );
}
