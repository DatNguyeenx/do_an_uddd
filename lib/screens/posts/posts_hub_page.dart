import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'community_feed_page.dart';
import 'posts_page.dart';

enum PostsSection { guides, community }

/// Tab "Bài viết": nút chuyển giữa Cẩm nang và Cộng đồng ở trên cùng.
/// Hai trang con giữ trạng thái (ô tìm, bộ lọc, vị trí cuộn) khi chuyển qua lại.
class PostsHubPage extends StatefulWidget {
  const PostsHubPage({super.key, this.initial = PostsSection.guides});

  final PostsSection initial;

  @override
  State<PostsHubPage> createState() => _PostsHubPageState();
}

class _PostsHubPageState extends State<PostsHubPage> {
  late PostsSection _section = widget.initial;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.palette.background,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.sm,
            AppSpace.lg,
            0,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<PostsSection>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: PostsSection.guides,
                  label: Text('Cẩm nang'),
                ),
                ButtonSegment(
                  value: PostsSection.community,
                  label: Text('Cộng đồng'),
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
            children: const [PostsPage(), CommunityFeedPage()],
          ),
        ),
      ],
    ),
  );
}
