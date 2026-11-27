import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Ảnh tải từ mạng: nền nhạt khi đang tải, icon thay thế khi lỗi hoặc [url] rỗng.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage(
    this.url, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.icon = Icons.landscape_outlined,
    this.borderRadius,
    this.semanticLabel,
  });

  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final IconData icon;
  final BorderRadius? borderRadius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final placeholder = Container(
      width: width,
      height: height,
      color: palette.primaryContainer,
      alignment: Alignment.center,
      child: Icon(icon, color: palette.primary, size: 36),
    );
    final src = url;
    final Widget image = src == null || src.isEmpty
        ? placeholder
        : Image.network(
            src,
            width: width,
            height: height,
            fit: fit,
            semanticLabel: semanticLabel,
            excludeFromSemantics: semanticLabel == null,
            loadingBuilder: (context, child, progress) => progress == null
                ? child
                : Container(
                    width: width,
                    height: height,
                    color: palette.surfaceMuted,
                  ),
            errorBuilder: (_, _, _) => placeholder,
          );
    final radius = borderRadius;
    return radius == null
        ? image
        : ClipRRect(borderRadius: radius, child: image);
  }
}
