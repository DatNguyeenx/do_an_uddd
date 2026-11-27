import 'package:flutter/material.dart';

import '../../models/comment.dart';
import '../../theme/app_theme.dart';
import '../../widgets/user_avatar.dart';

/// Một bình luận trong sheet: bong bóng chữ, thời gian, "Trả lời", nút thích.
/// Các trả lời vẽ lùi vào bên dưới bình luận cha.
class CommentTile extends StatelessWidget {
  const CommentTile({
    super.key,
    required this.comment,
    required this.onReply,
    required this.onLike,
    this.isReply = false,
  });

  final Comment comment;
  final ValueChanged<Comment> onReply;
  final ValueChanged<Comment> onLike;
  final bool isReply;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final likeColor = comment.isLiked ? palette.danger : palette.textMuted;
    return Padding(
      padding: EdgeInsets.only(left: isReply ? AppSpace.xxl + AppSpace.xs : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.xs),
                child: UserAvatar(
                  name: comment.author,
                  size: isReply ? 28 : 32,
                ),
              ),
              const Gap(AppSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: palette.surfaceMuted,
                        borderRadius: AppRadius.mdAll,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.md,
                          vertical: AppSpace.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(comment.author, style: text.labelLarge),
                            const Gap(2),
                            Text(comment.content, style: text.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: AppSpace.xs),
                          child: Text(
                            comment.timeLabel(),
                            style: text.labelSmall!.copyWith(
                              color: palette.textMuted,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => onReply(comment),
                          style: TextButton.styleFrom(
                            foregroundColor: palette.textSecondary,
                          ),
                          child: const Text('Trả lời'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Tooltip(
                message: comment.isLiked
                    ? 'Bỏ thích bình luận'
                    : 'Thích bình luận',
                child: TextButton.icon(
                  onPressed: () => onLike(comment),
                  style: TextButton.styleFrom(
                    foregroundColor: likeColor,
                    minimumSize: const Size(
                      AppSize.tapTarget,
                      AppSize.tapTarget,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpace.sm,
                    ),
                  ),
                  icon: Icon(
                    comment.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    size: 18,
                  ),
                  label: Text(
                    comment.likeCount > 0 ? '${comment.likeCount}' : '',
                  ),
                ),
              ),
            ],
          ),
          for (final reply in comment.replies)
            CommentTile(
              comment: reply,
              onReply: onReply,
              onLike: onLike,
              isReply: true,
            ),
        ],
      ),
    );
  }
}
