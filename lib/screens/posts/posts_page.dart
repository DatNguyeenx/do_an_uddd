import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/post.dart';
import '../../provider/post_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_filter_chip.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_banner.dart';
import '../../widgets/post_tile.dart';
import '../../widgets/section_header.dart';
import 'featured_post_card.dart';
import 'post_detail_page.dart';
import 'post_search_field.dart';
import 'post_skeletons.dart';

/// Mục Cẩm nang trong tab Bài viết: một bài nổi bật ảnh lớn, còn lại là
/// danh sách bài mới cập nhật.
class PostsPage extends StatefulWidget {
  const PostsPage({super.key, this.showSearch = false});

  /// Thanh tiêu đề của tab bật/tắt ô tìm; tắt thì xoá chữ đang tìm.
  final bool showSearch;

  @override
  State<PostsPage> createState() => _PostsPageState();
}

class _PostsPageState extends State<PostsPage> {
  static const _all = 'Tất cả';
  static const _categories = [_all, 'Kinh nghiệm', 'Ẩm thực', 'Địa điểm'];

  final Set<String> _selected = {_all};
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(PostsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.showSearch && !widget.showSearch) _search.clear();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toggleCategory(String category, bool selected) => setState(() {
    if (category == _all) {
      _selected
        ..clear()
        ..add(_all);
      return;
    }
    _selected.remove(_all);
    selected ? _selected.add(category) : _selected.remove(category);
    if (_selected.isEmpty) _selected.add(_all);
  });

  bool _matches(Post post, String query) {
    final inCategory =
        _selected.contains(_all) || post.categories.any(_selected.contains);
    final inSearch =
        query.isEmpty ||
        post.title.toLowerCase().contains(query) ||
        post.summary.toLowerCase().contains(query);
    return inCategory && inSearch;
  }

  void _open(Post post) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => PostDetailPage(postId: post.id)),
  );

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PostProvider>();
    final articles = provider.articles;
    final query = _search.text.trim().toLowerCase();
    final browsing = query.isEmpty && _selected.contains(_all);
    final featured = browsing && articles.isNotEmpty ? articles.first : null;
    final visible = articles
        .where((p) => p != featured && _matches(p, query))
        .toList();

    return CustomScrollView(
      slivers: [
        if (widget.showSearch)
          SliverToBoxAdapter(
            child: PostSearchField(
              controller: _search,
              hint: 'Tìm bài viết, chủ đề…',
            ),
          ),
        SliverToBoxAdapter(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.md,
              AppSpace.lg,
              0,
            ),
            child: Row(
              children: [
                for (final category in _categories) ...[
                  AppFilterChip(
                    label: category,
                    selected: _selected.contains(category),
                    onSelected: (value) => _toggleCategory(category, value),
                  ),
                  const Gap(AppSpace.sm),
                ],
              ],
            ),
          ),
        ),
        if (provider.lastError != null && articles.isEmpty)
          const SliverPadding(
            padding: EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: ErrorBanner(
                icon: Icons.wifi_off_rounded,
                message: 'Không tải được bài viết. Kiểm tra mạng rồi mở lại ứng dụng.',
              ),
            ),
          ),
        if (featured != null) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: FeaturedPostCard(
                post: featured,
                onTap: () => _open(featured),
              ),
            ),
          ),
          if (visible.isNotEmpty)
            const SliverPadding(
              padding: EdgeInsets.only(top: AppSpace.xl),
              sliver: SliverToBoxAdapter(
                child: SectionHeader(title: 'Mới cập nhật'),
              ),
            ),
        ],
        if (provider.isLoading)
          SliverPadding(
            padding: AppSpace.screen,
            sliver: SliverList.list(
              children: const [
                PostTileSkeleton(),
                PostTileSkeleton(),
                PostTileSkeleton(),
              ],
            ),
          )
        else if (visible.isEmpty && featured == null)
          const SliverPadding(
            padding: EdgeInsets.all(AppSpace.lg),
            sliver: SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.article_outlined,
                title: 'Không tìm thấy bài viết nào',
                message: 'Thử từ khoá khác hoặc bỏ bớt bộ lọc.',
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.xs,
              AppSpace.lg,
              AppSpace.xl,
            ),
            sliver: SliverList.separated(
              itemCount: visible.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) => PostTile(
                post: visible[index],
                onTap: () => _open(visible[index]),
              ),
            ),
          ),
      ],
    );
  }
}
