import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Ảnh tải từ mạng, có khung chờ khi đang tải và ảnh thay thế khi lỗi
/// hoặc khi [url] rỗng.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.icon = Icons.landscape_outlined,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.accent,
      alignment: Alignment.center,
      child: Icon(icon, color: AppColors.primary, size: 36),
    );
    final src = url;
    if (src == null || src.isEmpty) return placeholder;
    return Image.network(
      src,
      width: width,
      height: height,
      fit: fit,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Container(
              width: width,
              height: height,
              color: AppColors.surfaceMuted,
            ),
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
