import 'package:flutter/material.dart';

import '../../models/post.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/post_tile.dart';

/// Bài cẩm nang nổi bật ở đầu danh sách: ảnh lớn, tiêu đề in trên lớp mờ.
class FeaturedPostCard extends StatelessWidget {
  const FeaturedPostCard({
    super.key,
    required this.post,
    required this.onTap,
    this.kicker = 'Nổi bật trong tuần',
  });

  final Post post;
  final VoidCallback onTap;
  final String kicker;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final onImage = text.bodySmall!.copyWith(color: AppPalette.onImage);
    // Không đặt chiều cao cứng: khi chữ to, khung cao thêm thay vì cắt tiêu đề.
    return Card(
      elevation: 1,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.lg + 2)),
      ),
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 200),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              Positioned.fill(
                child: AppNetworkImage(
                  post.imageUrl,
                  icon: Icons.article_outlined,
                ),
              ),
              Positioned(
                top: AppSpace.md,
                left: AppSpace.md,
                child: DecoratedBox(
                  decoration: const BoxDecoration(
                    color: AppPalette.onImageSurface,
                    borderRadius: AppRadius.smAll,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.sm,
                      vertical: 2,
                    ),
                    child: Text(
                      kicker,
                      style: text.labelSmall!.copyWith(
                        color: AppPalette.onImageSurfaceText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: double.infinity,
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: AppPalette.imageScrim,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpace.md,
                        AppSpace.xxl * 3,
                        AppSpace.md,
                        AppSpace.md,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            post.title,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium!.copyWith(
                              color: AppPalette.onImage,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const Gap(AppSpace.xs),
                          Text(
                            '${post.author} · ${post.createdLabel} · '
                            '${PostTile.readingMinutes(post.content)} phút đọc',
                            style: onImage,
                          ),
                        ],
                      ),
                    ),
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
