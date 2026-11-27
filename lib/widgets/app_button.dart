import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum AppButtonVariant { primary, tonal, outlined, text, danger }

/// Nút chuẩn của app. Kiểu dáng lấy từ theme; widget này chỉ thêm trạng thái
/// đang xử lý, cỡ nhỏ và tuỳ chọn giãn hết chiều ngang.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.loading = false,
    this.small = false,
    this.expand = false,
  });

  const AppButton.tonal({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.small = false,
    this.expand = false,
  }) : variant = AppButtonVariant.tonal;

  const AppButton.outlined({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.small = false,
    this.expand = false,
  }) : variant = AppButtonVariant.outlined;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;

  /// Đang xử lý: khoá nút và thay icon bằng vòng xoay.
  final bool loading;
  final bool small;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final height = small ? AppSize.buttonSmall : AppSize.button;
    final size = Size(expand ? double.infinity : 64, height);
    final action = loading ? null : onPressed;
    final iconData = icon;
    final Widget? leading = loading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : iconData == null
        ? null
        : Icon(iconData, size: 20);
    final child = Text(label);

    switch (variant) {
      case AppButtonVariant.primary:
        final style = FilledButton.styleFrom(minimumSize: size);
        return leading == null
            ? FilledButton(onPressed: action, style: style, child: child)
            : FilledButton.icon(
                onPressed: action,
                style: style,
                icon: leading,
                label: child,
              );
      case AppButtonVariant.tonal:
        final style = FilledButton.styleFrom(
          minimumSize: size,
          backgroundColor: palette.primaryContainer,
          foregroundColor: palette.onPrimaryContainer,
        );
        return leading == null
            ? FilledButton.tonal(onPressed: action, style: style, child: child)
            : FilledButton.tonalIcon(
                onPressed: action,
                style: style,
                icon: leading,
                label: child,
              );
      case AppButtonVariant.outlined:
        final style = OutlinedButton.styleFrom(minimumSize: size);
        return leading == null
            ? OutlinedButton(onPressed: action, style: style, child: child)
            : OutlinedButton.icon(
                onPressed: action,
                style: style,
                icon: leading,
                label: child,
              );
      case AppButtonVariant.text:
      case AppButtonVariant.danger:
        final style = TextButton.styleFrom(
          minimumSize: size,
          foregroundColor: variant == AppButtonVariant.danger
              ? palette.danger
              : null,
        );
        return leading == null
            ? TextButton(onPressed: action, style: style, child: child)
            : TextButton.icon(
                onPressed: action,
                style: style,
                icon: leading,
                label: child,
              );
    }
  }
}
