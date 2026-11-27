import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/notification_bell.dart';
import 'community_feed_page.dart';
import 'posts_page.dart';

enum PostsSection { guides, community }

/// Tab "Bài viết": tiêu đề, nút tìm, chuông và nút chuyển Cẩm nang / Cộng đồng
/// nằm chung một thanh trên nền màn.
///
/// Hai trang con giữ trạng thái (bộ lọc, vị trí cuộn) khi chuyển qua lại.
class PostsHubPage extends StatefulWidget {
  const PostsHubPage({super.key, this.initial = PostsSection.guides});

  final PostsSection initial;

  @override
  State<PostsHubPage> createState() => _PostsHubPageState();
}

class _PostsHubPageState extends State<PostsHubPage> {
  late PostsSection _section = widget.initial;
  final Set<PostsSection> _searching = {};
  bool _savedOnly = false;

  bool get _isSearching => _searching.contains(_section);

  void _toggleSearch() => setState(() {
    if (!_searching.remove(_section)) _searching.add(_section);
  });

  @override
  Widget build(BuildContext context) {
    final community = _section == PostsSection.community;
    return ColoredBox(
      color: context.palette.background,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.xs,
              AppSpace.xs,
              0,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text('Bài viết', style: context.text.headlineSmall),
                  ),
                ),
                IconButton(
                  tooltip: _isSearching ? 'Đóng tìm kiếm' : 'Tìm bài viết',
                  onPressed: _toggleSearch,
                  icon: Icon(
                    _isSearching ? Icons.close_rounded : Icons.search_rounded,
                  ),
                ),
                if (community)
                  IconButton(
                    tooltip: _savedOnly ? 'Xem tất cả bài viết' : 'Bài đã lưu',
                    isSelected: _savedOnly,
                    onPressed: () => setState(() => _savedOnly = !_savedOnly),
                    icon: const Icon(Icons.bookmark_border_rounded),
                    selectedIcon: const Icon(Icons.bookmark_rounded),
                  ),
                const NotificationBell(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.xs,
              AppSpace.lg,
              0,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<PostsSection>(
                showSelectedIcon: false,
                style: SegmentedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                ),
                segments: const [
                  ButtonSegment(
                    value: PostsSection.guides,
                    label: _SegmentLabel('Cẩm nang'),
                  ),
                  ButtonSegment(
                    value: PostsSection.community,
                    label: _SegmentLabel('Cộng đồng'),
                  ),
                ],
                selected: {_section},
                onSelectionChanged: (value) =>
                    setState(() => _section = value.first),
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _section.index,
              children: [
                PostsPage(showSearch: _searching.contains(PostsSection.guides)),
                CommunityFeedPage(
                  showSearch: _searching.contains(PostsSection.community),
                  savedOnly: _savedOnly,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Nhãn nút chuyển luôn một dòng: nút cao cố định nên chữ xuống dòng sẽ bị cắt,
/// chữ quá to thì thu nhỏ vừa ô.
class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(label, maxLines: 1, softWrap: false),
  );
}
