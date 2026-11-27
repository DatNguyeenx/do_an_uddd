import 'package:flutter/material.dart';

/// Bản hằng số của `AppPalette.light` cho các màn chưa làm lại (cần `const`).
/// Màn mới đọc màu qua `context.palette` để sau này bật được chế độ tối.
abstract final class AppColors {
  static const Color primary = Color(0xFF0F766E);
  static const Color background = Color(0xFFF5F7F6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFEDF2F0);
  static const Color border = Color(0xFFDCE4E1);
  static const Color textPrimary = Color(0xFF13201E);
  static const Color textSecondary = Color(0xFF4B5B57);
  static const Color textMuted = Color(0xFF82918D);
  static const Color accent = Color(0xFFD3EEE9);
  static const Color onAccent = Color(0xFF0A4B45);
  static const Color star = Color(0xFFE59A0B);
  static const Color success = Color(0xFF1E7F4F);
  static const Color successContainer = Color(0xFFDDF2E6);
  static const Color warning = Color(0xFFA85C05);
  static const Color warningContainer = Color(0xFFFCEBD3);
  static const Color danger = Color(0xFFC0352B);
  static const Color dangerContainer = Color(0xFFFBE1DE);
}
