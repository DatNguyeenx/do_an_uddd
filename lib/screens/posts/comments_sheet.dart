import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/comment.dart';
import '../../provider/comment_provider.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import 'comment_tile.dart';

/// Mở sheet bình luận của một bài (dùng cho cả cẩm nang và cộng đồng).
Future<void> showCommentsSheet(BuildContext context, String postId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => CommentsBottomSheet(postId: postId),
    );

class CommentsBottomSheet extends StatefulWidget {
  const CommentsBottomSheet({super.key, required this.postId});

  final String postId;

  @override
  State<CommentsBottomSheet> createState() => _CommentsBottomSheetState();
}

class _CommentsBottomSheetState extends State<CommentsBottomSheet> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  Comment? _replyingTo;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit(CommentProvider provider) {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    if (!SessionService.requireLogin(context, action: 'bình luận')) return;
    provider.addComment(
      postId: widget.postId,
      content: text,
      parentId: _replyingTo?.id,
    );
    _controller.clear();
    _focusNode.unfocus();
    setState(() => _replyingTo = null);
  }

  void _reply(Comment comment) {
    setState(() => _replyingTo = comment);
    _focusNode.requestFocus();
  }

  void _like(CommentProvider provider, Comment comment) {
    if (SessionService.requireLogin(context, action: 'thích bình luận')) {
      provider.toggleLikeComment(comment.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final text = context.text;
    final provider = context.watch<CommentProvider>();
    final comments = provider.getCommentsByPostId(widget.postId);
    final replyingTo = _replyingTo;

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.75,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.xs,
              AppSpace.xs,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      'Bình luận (${provider.getCommentCount(widget.postId)})',
                      style: text.titleMedium,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Đóng',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: comments.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(AppSpace.lg),
                    children: const [
                      EmptyState(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Chưa có bình luận nào',
                        message: 'Hãy là người đầu tiên chia sẻ cảm nghĩ.',
                      ),
                    ],
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      AppSpace.md,
                      AppSpace.xs,
                      AppSpace.md,
                    ),
                    itemCount: comments.length,
                    separatorBuilder: (_, _) => const Gap(AppSpace.sm),
                    itemBuilder: (context, index) => CommentTile(
                      comment: comments[index],
                      onReply: _reply,
                      onLike: (c) => _like(provider, c),
                    ),
                  ),
          ),
          if (replyingTo != null)
            ColoredBox(
              color: palette.surfaceMuted,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpace.lg),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Đang trả lời ${replyingTo.author}',
                        style: text.labelLarge!.copyWith(
                          color: palette.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Huỷ trả lời',
                      onPressed: () => setState(() => _replyingTo = null),
                      icon: const Icon(Icons.close_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ),
          const Divider(),
          Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              AppSpace.sm,
              MediaQuery.viewInsetsOf(context).bottom + AppSpace.sm,
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focusNode,
                    minLines: 1,
                    maxLines: 4,
                    maxLength: 2000,
                    style: text.bodyLarge,
                    decoration: InputDecoration(
                      hintText: replyingTo == null
                          ? 'Viết bình luận…'
                          : 'Trả lời ${replyingTo.author}…',
                      counterText: '',
                    ),
                  ),
                ),
                const Gap(AppSpace.xs),
                IconButton(
                  tooltip: 'Gửi bình luận',
                  color: palette.primary,
                  onPressed: () => _submit(provider),
                  icon: const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
