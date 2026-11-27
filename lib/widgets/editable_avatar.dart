import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'user_avatar.dart';

/// Ảnh đại diện có nút máy ảnh nhỏ ở góc; bấm vào cả khối để đổi ảnh.
class EditableAvatar extends StatelessWidget {
  const EditableAvatar({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.onTap,
    this.size = 72,
    this.loading = false,
  });

  final String name;
  final String? imageUrl;
  final VoidCallback? onTap;
  final double size;

  /// Đang tải ảnh lên: phủ vòng xoay lên ảnh và khoá nút.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      button: true,
      label: 'Đổi ảnh đại diện',
      child: InkResponse(
        onTap: loading ? null : onTap,
        radius: size / 2,
        child: SizedBox.square(
          dimension: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              UserAvatar(name: name, imageUrl: imageUrl, size: size),
              if (loading)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: palette.surface.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
              Positioned(
                right: -2,
                bottom: -2,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: palette.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: palette.surface, width: 3),
                  ),
                  child: Icon(
                    Icons.photo_camera_rounded,
                    size: 14,
                    color: palette.onPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
