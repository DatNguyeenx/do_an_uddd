import 'package:flutter/services.dart';

/// Định dạng số điện thoại khi gõ: `0936 363 636`.
class PhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i == 4 || i == 7) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final text = buffer.toString();
    if (text.length > 12) return oldValue;
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

/// Kiểm tra các ô ở màn Sửa hồ sơ; trả về câu lỗi hoặc `null` nếu hợp lệ.
abstract final class ProfileFormRules {
  static String? name(String? value) =>
      (value ?? '').trim().isEmpty ? 'Vui lòng nhập họ và tên' : null;

  static String? username(String? value) {
    final clean = (value ?? '').trim().replaceAll('@', '');
    if (clean.isEmpty) return 'Vui lòng nhập tên tài khoản';
    if (!RegExp(r'^[a-zA-Z0-9_.]+$').hasMatch(clean)) {
      return 'Không được chứa khoảng trắng hoặc ký tự đặc biệt';
    }
    if (clean.length < 3) return 'Tên tài khoản phải từ 3 ký tự trở lên';
    if (clean.length > 20) return 'Tên tài khoản không được vượt quá 20 ký tự';
    return null;
  }

  static String? email(String? value) {
    final email = (value ?? '').trim();
    if (email.isEmpty) return 'Vui lòng nhập email';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(email)) {
      return 'Định dạng email không hợp lệ';
    }
    return null;
  }

  static String? phone(String? value) {
    final phone = (value ?? '').replaceAll(RegExp(r'\s+'), '');
    if (phone.isEmpty) return 'Vui lòng nhập số điện thoại';
    if (!RegExp(r'^\d+$').hasMatch(phone)) {
      return 'Số điện thoại chỉ được chứa chữ số';
    }
    if (phone.length < 10) return 'Số điện thoại quá ngắn (phải đủ 10 số)';
    if (phone.length > 10) return 'Số điện thoại quá dài (chỉ được đúng 10 số)';
    if (!RegExp(r'^(03|05|07|08|09)').hasMatch(phone)) {
      return 'Đầu số điện thoại không hợp lệ';
    }
    return null;
  }
}
