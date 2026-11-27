import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Nút tròn nền trắng đặt trên ảnh (quay lại, chia sẻ, yêu thích).
class ImageIconButton extends StatelessWidget {
  const ImageIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  /// Màu icon; mặc định chữ tối trên nền trắng.
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
    color: AppPalette.onImageSurface,
    shape: const CircleBorder(),
    elevation: 1,
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 22),
      color: color ?? AppPalette.onImageSurfaceText,
    ),
  );
}

/// Nút trái tim trên ảnh, dùng chung cho thẻ địa danh và trang chi tiết.
class FavoriteImageButton extends StatelessWidget {
  const FavoriteImageButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ImageIconButton(
    icon: isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
    tooltip: isFavorite ? 'Bỏ yêu thích' : 'Yêu thích',
    color: isFavorite ? context.palette.danger : null,
    onPressed: onPressed,
  );
}
