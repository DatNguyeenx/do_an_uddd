import 'package:flutter/material.dart';

import '../models/post.dart';
import '../theme/app_theme.dart';
import 'app_network_image.dart';
import 'user_avatar.dart';

/// Thẻ bài cộng đồng: người đăng, tiêu đề, 3 dòng nội dung, ảnh nếu bài có,
/// hàng thao tác thích / bình luận / chia sẻ / lưu.
class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({
    super.key,
    required this.post,
    required this.commentCount,
    required this.onTap,
    required this.onLike,
    required this.onComment,
    required this.onBookmark,
    this.onShare,
    this.menu,
  });

  final Post post;
  final int commentCount;
  final VoidCallback onTap;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onBookmark;
  final VoidCallback? onShare;

  /// Nút ba chấm ở góc (vd. xoá bài của mình); `null` thì không hiện.
  final Widget? menu;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final image = post.imageUrl;
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
            AppSpace.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  UserAvatar(name: post.author),
                  const Gap(AppSpace.md - 2),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(post.author, style: text.titleSmall),
                        Text(
                          [
                            post.createdLabel,
                            ...post.categories.take(1),
                          ].join(' · '),
                          style: text.labelSmall!.copyWith(
                            color: palette.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  ?menu,
                ],
              ),
              const Gap(AppSpace.md - 2),
              if (post.title.isNotEmpty)
                Text(post.title, style: text.titleSmall),
              if (post.content.isNotEmpty)
                Text(
                  post.content,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodyLarge!.copyWith(color: palette.textSecondary),
                ),
              if (image != null && image.isNotEmpty) ...[
                const Gap(AppSpace.md - 2),
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: AppNetworkImage(image, borderRadius: AppRadius.mdAll),
                ),
              ],
              const Gap(AppSpace.sm),
              const Divider(),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  _PostAction(
                    icon: post.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    label: '${post.likeCount}',
                    tooltip: post.isLiked ? 'Bỏ thích' : 'Thích',
                    color: post.isLiked ? palette.danger : null,
                    onPressed: onLike,
                  ),
                  _PostAction(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: '$commentCount',
                    tooltip: 'Bình luận',
                    onPressed: onComment,
                  ),
                  if (onShare != null)
                    _PostAction(
                      icon: Icons.share_outlined,
                      tooltip: 'Chia sẻ',
                      onPressed: onShare!,
                    ),
                  _PostAction(
                    icon: post.isBookmarked
                        ? Icons.bookmark_rounded
                        : Icons.bookmark_border_rounded,
                    tooltip: post.isBookmarked ? 'Bỏ lưu' : 'Lưu bài',
                    color: post.isBookmarked ? palette.primary : null,
                    onPressed: onBookmark,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostAction extends StatelessWidget {
  const _PostAction({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.label,
    this.color,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final String? label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? context.palette.textSecondary;
    final text = label;
    if (text == null) {
      return IconButton(
        tooltip: tooltip,
        onPressed: onPressed,
        color: foreground,
        icon: Icon(icon, size: 20),
      );
    }
    return Tooltip(
      message: tooltip,
      child: TextButton.icon(
        onPressed: onPressed,
        style: TextButton.styleFrom(foregroundColor: foreground),
        icon: Icon(icon, size: 20),
        label: Text(text),
      ),
    );
  }
}
