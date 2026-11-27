import 'package:flutter/material.dart';

/// Toàn bộ màu của app theo design tokens trong `docs/quy-uoc.md` mục 7.
///
/// Màn hình đọc qua `context.palette`; các màu có sẵn trong [ColorScheme]
/// (primary, surface…) cũng lấy được qua `context.colors`.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.star,
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
  });

  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color star;
  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;

  /// Chữ và icon đặt trên ảnh: luôn trắng ở cả hai chế độ.
  static const Color onImage = Color(0xFFFFFFFF);

  /// Nền nút tròn và nhãn nổi trên ảnh (trắng 94%).
  static const Color onImageSurface = Color(0xF0FFFFFF);

  /// Chữ trên [onImageSurface]; nền nút luôn trắng nên chữ luôn tối.
  static const Color onImageSurfaceText = Color(0xFF13201E);

  /// Nền nút nhỏ đặt trên ảnh thu nhỏ (nút xoá ảnh, số ảnh còn lại).
  static const Color imageOverlay = Color(0x99000000);

  /// Lớp mờ dưới ảnh để chữ trắng đọc được trên mọi ảnh.
  static const LinearGradient imageScrim = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00050F0D), Color(0xC7050F0D)],
  );

  static const light = AppPalette(
    primary: Color(0xFF0F766E),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD3EEE9),
    onPrimaryContainer: Color(0xFF0A4B45),
    background: Color(0xFFF5F7F6),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEDF2F0),
    border: Color(0xFFDCE4E1),
    textPrimary: Color(0xFF13201E),
    textSecondary: Color(0xFF4B5B57),
    textMuted: Color(0xFF82918D),
    star: Color(0xFFE59A0B),
    success: Color(0xFF1E7F4F),
    successContainer: Color(0xFFDDF2E6),
    warning: Color(0xFFA85C05),
    warningContainer: Color(0xFFFCEBD3),
    danger: Color(0xFFC0352B),
    dangerContainer: Color(0xFFFBE1DE),
  );

  /// Khai báo sẵn cho chế độ tối, app chưa bật (quyết định 27/11).
  static const dark = AppPalette(
    primary: Color(0xFF5CC6B8),
    onPrimary: Color(0xFF00302B),
    primaryContainer: Color(0xFF1D3D39),
    onPrimaryContainer: Color(0xFFB6EDE4),
    background: Color(0xFF0E1513),
    surface: Color(0xFF161F1D),
    surfaceMuted: Color(0xFF1E2926),
    border: Color(0xFF2B3734),
    textPrimary: Color(0xFFE4ECE9),
    textSecondary: Color(0xFFA3B2AE),
    textMuted: Color(0xFF74837F),
    star: Color(0xFFF2B544),
    success: Color(0xFF6FCF97),
    successContainer: Color(0xFF163828),
    warning: Color(0xFFF0B35B),
    warningContainer: Color(0xFF3A2A12),
    danger: Color(0xFFF08A80),
    dangerContainer: Color(0xFF3D1C19),
  );

  @override
  AppPalette copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? star,
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
  }) => AppPalette(
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryContainer: primaryContainer ?? this.primaryContainer,
    onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
    background: background ?? this.background,
    surface: surface ?? this.surface,
    surfaceMuted: surfaceMuted ?? this.surfaceMuted,
    border: border ?? this.border,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    textMuted: textMuted ?? this.textMuted,
    star: star ?? this.star,
    success: success ?? this.success,
    successContainer: successContainer ?? this.successContainer,
    warning: warning ?? this.warning,
    warningContainer: warningContainer ?? this.warningContainer,
    danger: danger ?? this.danger,
    dangerContainer: dangerContainer ?? this.dangerContainer,
  );

  @override
  AppPalette lerp(AppPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppPalette(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryContainer: mix(primaryContainer, other.primaryContainer),
      onPrimaryContainer: mix(onPrimaryContainer, other.onPrimaryContainer),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      surfaceMuted: mix(surfaceMuted, other.surfaceMuted),
      border: mix(border, other.border),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textMuted: mix(textMuted, other.textMuted),
      star: mix(star, other.star),
      success: mix(success, other.success),
      successContainer: mix(successContainer, other.successContainer),
      warning: mix(warning, other.warning),
      warningContainer: mix(warningContainer, other.warningContainer),
      danger: mix(danger, other.danger),
      dangerContainer: mix(dangerContainer, other.dangerContainer),
    );
  }
}
