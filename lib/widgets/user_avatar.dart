import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Ảnh đại diện tròn; không có ảnh thì hiện chữ cái đầu của tên cuối.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.size = 40,
  });

  final String name;
  final String? imageUrl;
  final double size;

  static String initialOf(String name) {
    final words = name.trim().split(RegExp(r'\s+'));
    final last = words.isEmpty ? '' : words.last;
    return last.isEmpty ? '?' : last.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final url = imageUrl;
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: palette.primaryContainer,
      foregroundImage: url == null || url.isEmpty ? null : NetworkImage(url),
      onForegroundImageError: url == null || url.isEmpty ? null : (_, _) {},
      child: Text(
        initialOf(name),
        style:
            (size >= 56 ? context.text.headlineSmall : context.text.labelLarge)!
                .copyWith(
                  fontWeight: FontWeight.w700,
                  color: palette.onPrimaryContainer,
                ),
      ),
    );
  }
}
