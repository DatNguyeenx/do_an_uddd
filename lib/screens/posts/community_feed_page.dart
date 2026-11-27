import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/post.dart';
import '../../provider/comment_provider.dart';
import '../../provider/post_provider.dart';
import '../../provider/profile_provider.dart';
import '../../services/community_share_service.dart';
import '../../services/session_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/community_post_card.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/section_header.dart';
import 'comments_sheet.dart';
import 'community_composer.dart';
import 'create_community_post_page.dart';
import 'post_detail_page.dart';
import 'post_search_field.dart';
import 'post_skeletons.dart';

/// Mục Cộng đồng trong tab Bài viết: ô đăng bài ở đầu, rồi các bài người dùng chia sẻ.
class CommunityFeedPage extends StatefulWidget {
  const CommunityFeedPage({
    super.key,
    this.showSearch = false,
    this.savedOnly = false,
  });

  /// Thanh tiêu đề của tab bật/tắt ô tìm; tắt thì xoá chữ đang tìm.
  final bool showSearch;

  /// Chỉ hiện bài người dùng đã lưu (nút dấu trang trên thanh tiêu đề).
  final bool savedOnly;

  @override
  State<CommunityFeedPage> createState() => _CommunityFeedPageState();
}

class _CommunityFeedPageState extends State<CommunityFeedPage> {
  static const _all = 'Tất cả';
  static const _categories = [
    _all,
    'Kinh nghiệm',
    'Ẩm thực',
    'Địa điểm',
    'Hỏi đáp',
  ];

  final _search = TextEditingController();
  String _category = _all;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(CommunityFeedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSearch && !widget.showSearch) _search.clear();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _createPost() {
    if (!SessionService.requireLogin(context, action: 'đăng bài')) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CreateCommunityPostPage()),
    );
  }

  void _requireLogin(String action, VoidCallback run) {
    if (SessionService.requireLogin(context, action: action)) run();
  }

  Future<void> _deletePost(String postId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Xóa bài viết?'),
        content: const Text('Bài viết và các bình luận của bài sẽ bị xóa.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      context.read<PostProvider>().deleteCommunityPost(postId);
      context.read<CommentProvider>().removeCommentsForPost(postId);
    }
  }

  bool _matches(Post post, String query) =>
      '${post.title} ${post.summary} ${post.author}'.toLowerCase().contains(
        query,
      ) &&
      (_category == _all || post.categories.contains(_category)) &&
      (!widget.savedOnly || post.isBookmarked);

  Widget _card(Post post, PostProvider posts, String? myId) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.md),
    child: CommunityPostCard(
      post: post,
      commentCount: context.watch<CommentProvider>().getCommentCount(post.id),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => PostDetailPage(postId: post.id)),
      ),
      onLike: () =>
          _requireLogin('thích bài viết', () => posts.toggleLike(post.id)),
      onComment: () => showCommentsSheet(context, post.id),
      onBookmark: () =>
          _requireLogin('lưu bài viết', () => posts.toggleBookmark(post.id)),
      onShare: () => CommunityShareService.sharePost(
        context: context,
        title: post.title,
        content: post.content,
      ),
      menu: myId != null && post.authorId == myId
          ? PopupMenuButton<String>(
              tooltip: 'Tùy chọn bài viết',
              icon: const Icon(Icons.more_vert_rounded),
              onSelected: (value) {
                if (value == 'delete') _deletePost(post.id);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'delete', child: Text('Xóa bài viết')),
              ],
            )
          : null,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final posts = context.watch<PostProvider>();
    final profile = context.watch<ProfileProvider>();
    final query = _search.text.trim().toLowerCase();
    final all = posts.communityPosts;
    final visible = all.where((p) => _matches(p, query)).toList();

    return CustomScrollView(
      slivers: [
        if (widget.showSearch)
          SliverToBoxAdapter(
            child: PostSearchField(
              controller: _search,
              hint: 'Tìm bài viết hoặc tác giả',
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.lg,
            0,
          ),
          sliver: SliverToBoxAdapter(
            child: CommunityComposer(
              name: profile.isGuest ? null : profile.name,
              avatarUrl: profile.avatarUrl,
              onTap: _createPost,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.md,
              AppSpace.lg,
              AppSpace.md,
            ),
            child: Row(
              children: [
                for (final category in _categories) ...[
                  AppFilterChip(
                    label: category,
                    selected: _category == category,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                  const Gap(AppSpace.sm),
                ],
              ],
            ),
          ),
        ),
        if (widget.savedOnly)
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Bài đã lưu',
              caption: '${visible.length} bài',
            ),
          ),
        if (posts.lastError != null && all.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.lg,
              0,
              AppSpace.lg,
              AppSpace.md,
            ),
            sliver: SliverToBoxAdapter(
              child: ErrorBanner(
                icon: Icons.wifi_off_rounded,
                message: 'Không tải được bài cộng đồng. Kiểm tra mạng rồi mở lại ứng dụng.',
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.xl,
          ),
          sliver: posts.isLoading
              ? SliverList.list(
                  children: const [
                    CommunityPostSkeleton(),
                    Gap(AppSpace.md),
                    CommunityPostSkeleton(),
                  ],
                )
              : visible.isEmpty
              ? SliverToBoxAdapter(
                  child: widget.savedOnly
                      ? const EmptyState(
                          icon: Icons.bookmark_border_rounded,
                          title: 'Chưa lưu bài cộng đồng nào',
                          message: 'Bấm dấu trang dưới bài để đọc lại sau.',
                        )
                      : EmptyState(
                          icon: Icons.forum_outlined,
                          title: all.isEmpty
                              ? 'Chưa có bài cộng đồng'
                              : 'Không tìm thấy bài viết nào',
                          message: all.isEmpty
                              ? 'Hãy là người chia sẻ chuyến đi đầu tiên.'
                              : 'Thử từ khoá khác hoặc chọn mục Tất cả.',
                        ),
                )
              : SliverList.builder(
                  itemCount: visible.length,
                  itemBuilder: (context, index) =>
                      _card(visible[index], posts, profile.userId),
                ),
        ),
      ],
    );
  }
}
