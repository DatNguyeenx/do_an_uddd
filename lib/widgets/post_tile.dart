import 'package:flutter/material.dart';

import '../models/post.dart';
import '../theme/app_theme.dart';
import 'app_network_image.dart';

/// Một dòng bài cẩm nang: loại bài, tiêu đề, tác giả · ngày · phút đọc, ảnh vuông bên phải.
class PostTile extends StatelessWidget {
  const PostTile({super.key, required this.post, required this.onTap});

  final Post post;
  final VoidCallback onTap;

  static const double _imageSize = 92;

  /// Ước lượng theo tốc độ đọc khoảng 200 từ mỗi phút, ít nhất 1 phút.
  static int readingMinutes(String content) {
    final words = content
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .length;
    return (words / 200).ceil().clamp(1, 60);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final category = post.categories.isEmpty ? null : post.categories.first;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (category != null)
                    Text(
                      category,
                      style: text.labelMedium!.copyWith(
                        color: palette.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  const Gap(AppSpace.xs),
                  Text(
                    post.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall,
                  ),
                  const Gap(AppSpace.xs),
                  Text(
                    '${post.author} · ${post.createdLabel} · '
                    '${readingMinutes(post.content)} phút đọc',
                    style: text.labelSmall!.copyWith(color: palette.textMuted),
                  ),
                ],
              ),
            ),
            const Gap(AppSpace.md),
            AppNetworkImage(
              post.imageUrl,
              width: _imageSize,
              height: _imageSize,
              icon: Icons.article_outlined,
              borderRadius: AppRadius.mdAll,
            ),
          ],
        ),
      ),
    );
  }
}
