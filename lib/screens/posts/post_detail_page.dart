import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/post.dart';
import '../../provider/comment_provider.dart';
import '../../provider/post_provider.dart';
import '../../services/community_share_service.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_network_image.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/post_tile.dart';
import '../../widgets/user_avatar.dart';
import 'comments_sheet.dart';

/// Đọc trọn một bài cẩm nang hoặc bài cộng đồng, kèm thích, lưu, bình luận.
class PostDetailPage extends StatelessWidget {
  const PostDetailPage({super.key, required this.postId});

  final String postId;

  void _requireLogin(BuildContext context, String action, VoidCallback run) {
    if (SessionService.requireLogin(context, action: action)) run();
  }

  @override
  Widget build(BuildContext context) {
    final posts = context.watch<PostProvider>();
    final post = posts.byId(postId);
    if (post == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Padding(
          padding: EdgeInsets.all(AppSpace.lg),
          child: Align(
            alignment: Alignment.topCenter,
            child: EmptyState(
              icon: Icons.article_outlined,
              title: 'Bài viết không còn tồn tại.',
              message: 'Bài có thể đã bị tác giả xoá hoặc bị ẩn.',
            ),
          ),
        ),
      );
    }

    final palette = context.palette;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: post.isBookmarked ? 'Bỏ lưu' : 'Lưu bài',
            isSelected: post.isBookmarked,
            color: post.isBookmarked ? palette.primary : null,
            icon: const Icon(Icons.bookmark_border_rounded),
            selectedIcon: const Icon(Icons.bookmark_rounded),
            onPressed: () => _requireLogin(
              context,
              'lưu bài viết',
              () => posts.toggleBookmark(post.id),
            ),
          ),
          IconButton(
            tooltip: 'Chia sẻ',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => CommunityShareService.sharePost(
              context: context,
              title: post.title,
              content: post.isCommunity ? post.content : post.summary,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.xl,
        ),
        children: [_PostBody(post: post)],
      ),
      bottomNavigationBar: _PostActionBar(
        post: post,
        onLike: () => _requireLogin(
          context,
          'thích bài viết',
          () => posts.toggleLike(post.id),
        ),
      ),
    );
  }
}

class _PostBody extends StatelessWidget {
  const _PostBody({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final image = post.imageUrl;
    final showSummary = !post.isCommunity && post.summary.trim().isNotEmpty;
    final meta = post.isCommunity
        ? 'Đăng ngày ${post.createdLabel}'
        : 'Cập nhật ngày ${post.updatedLabel} · '
              '${PostTile.readingMinutes(post.content)} phút đọc';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (image != null && image.isNotEmpty) ...[
          AspectRatio(
            aspectRatio: 16 / 9,
            child: AppNetworkImage(
              image,
              icon: Icons.article_outlined,
              borderRadius: AppRadius.lgAll,
            ),
          ),
          const Gap(AppSpace.lg),
        ],
        if (post.categories.isNotEmpty) ...[
          Wrap(
            spacing: AppSpace.xs + 2,
            runSpacing: AppSpace.xs,
            children: [
              for (final category in post.categories) _CategoryTag(category),
            ],
          ),
          const Gap(AppSpace.md),
        ],
        Text(post.title, style: text.headlineSmall),
        const Gap(AppSpace.lg),
        Row(
          children: [
            UserAvatar(name: post.author),
            const Gap(AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.author, style: text.titleSmall),
                  Text(
                    meta,
                    style: text.labelSmall!.copyWith(color: palette.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        const Gap(AppSpace.lg),
        const Divider(),
        const Gap(AppSpace.lg),
        if (showSummary) ...[
          DecoratedBox(
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              borderRadius: AppRadius.mdAll,
              border: Border(
                left: BorderSide(color: palette.primary, width: AppSpace.xs),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Text(
                post.summary,
                style: text.bodyLarge!.copyWith(
                  fontStyle: FontStyle.italic,
                  color: palette.textSecondary,
                ),
              ),
            ),
          ),
          const Gap(AppSpace.lg),
        ],
        Text(post.content, style: text.bodyLarge!.copyWith(height: 1.7)),
      ],
    );
  }
}

class _CategoryTag extends StatelessWidget {
  const _CategoryTag(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.primaryContainer,
        borderRadius: AppRadius.smAll,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.sm,
          vertical: 2,
        ),
        child: Text(
          label,
          style: context.text.labelSmall!.copyWith(
            color: palette.onPrimaryContainer,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class _PostActionBar extends StatelessWidget {
  const _PostActionBar({required this.post, required this.onLike});

  final Post post;
  final VoidCallback onLike;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final comments = context.watch<CommentProvider>().getCommentCount(post.id);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.sm,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: AppSpace.xs,
            children: [
              Tooltip(
                message: post.isLiked ? 'Bỏ thích' : 'Thích',
                child: TextButton.icon(
                  onPressed: onLike,
                  style: TextButton.styleFrom(
                    foregroundColor: post.isLiked
                        ? palette.danger
                        : palette.textSecondary,
                  ),
                  icon: Icon(
                    post.isLiked
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                  ),
                  label: Text('${post.likeCount} lượt thích'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.sm),
                child: FilledButton.icon(
                  onPressed: () => showCommentsSheet(context, post.id),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: Text(
                    comments > 0 ? 'Bình luận ($comments)' : 'Bình luận',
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
