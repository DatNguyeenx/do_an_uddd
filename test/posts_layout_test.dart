import 'package:do_an/main.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/screens/posts/comments_sheet.dart';
import 'package:do_an/screens/posts/community_feed_page.dart';
import 'package:do_an/screens/posts/create_community_post_page.dart';
import 'package:do_an/screens/posts/featured_post_card.dart';
import 'package:do_an/screens/posts/post_detail_page.dart';
import 'package:do_an/screens/posts/posts_hub_page.dart';
import 'package:do_an/screens/posts/posts_page.dart';
import 'package:do_an/widgets/community_post_card.dart';
import 'package:do_an/widgets/post_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/app_navigation.dart';

void _ignoreImageErrors() {
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exception is NetworkImageLoadException) return;
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
}

/// Màn 360×760dp, cỡ máy ảo Pixel_Nhe.
void _smallPhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(720, 1520);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

Future<void> _login(WidgetTester tester) async {
  _ignoreImageErrors();
  await tester.pumpWidget(const MyApp());
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'demo@vietdi.vn');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

void _largeText(WidgetTester tester) {
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Finder _inHub(Finder finder) =>
    find.descendant(of: find.byType(PostsHubPage), matching: finder);

Finder _inSheet(Finder finder) =>
    find.descendant(of: find.byType(CommentsBottomSheet), matching: finder);

final _commentButton = find.ancestor(
  of: find.textContaining('Bình luận'),
  matching: find.byType(FilledButton),
);

void main() {
  testWidgets('Cẩm nang: tiêu đề và nút chuyển chung một thanh, chữ viết hoa '
      'đầu câu, phút đọc tính theo bài', (tester) async {
    _smallPhone(tester);
    await _login(tester);
    await openTab(tester, 'Bài viết');

    final title = _inHub(find.text('Bài viết'));
    final segmented = find.byType(SegmentedButton<PostsSection>);
    expect(title, findsOneWidget);
    expect(
      tester.getRect(segmented).top - tester.getRect(title).bottom,
      lessThan(24),
      reason: 'nút chuyển nằm ngay dưới tiêu đề, không phải dải riêng',
    );
    expect(_inHub(find.byTooltip('Tìm bài viết')), findsOneWidget);
    expect(_inHub(find.byTooltip('Thông báo')), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    expect(find.text('Nổi bật trong tuần'), findsOneWidget);
    expect(find.text('Mới cập nhật'), findsOneWidget);
    expect(find.textContaining('Khám Phá'), findsNothing);
    expect(find.textContaining('🔥'), findsNothing);

    final featured = context(tester).read<PostProvider>().articles.first;
    final minutes = PostTile.readingMinutes(featured.content);
    expect(
      find.descendant(
        of: find.byType(FeaturedPostCard),
        matching: find.textContaining('$minutes phút đọc'),
      ),
      findsOneWidget,
    );
    expect(find.byType(PostTile), findsWidgets);
  });

  testWidgets('nút tìm mở ô tìm, đóng lại thì bỏ lọc', (tester) async {
    _smallPhone(tester);
    await _login(tester);
    await openTab(tester, 'Bài viết');
    final tilesBefore = tester.widgetList(find.byType(PostTile)).length;

    await tester.tap(find.byTooltip('Tìm bài viết'));
    await tester.pumpAndSettle();
    final field = find.descendant(
      of: find.byType(PostsPage),
      matching: find.byType(TextField),
    );
    expect(field, findsOneWidget);

    await tester.enterText(field, 'không có bài nào như vầy');
    await tester.pumpAndSettle();
    expect(find.text('Không tìm thấy bài viết nào'), findsOneWidget);
    expect(find.byType(FeaturedPostCard), findsNothing);

    await tester.tap(find.byTooltip('Đóng tìm kiếm'));
    await tester.pumpAndSettle();
    expect(field, findsNothing);
    expect(find.byType(FeaturedPostCard), findsOneWidget);
    expect(tester.widgetList(find.byType(PostTile)).length, tilesBefore);
  });

  testWidgets(
    'Cộng đồng: ô "Chia sẻ chuyến đi…" thay nút nổi, mở màn đăng bài',
    (tester) async {
      _smallPhone(tester);
      await _login(tester);
      await openCommunity(tester);

      expect(find.byType(FloatingActionButton), findsNothing);
      expect(find.byType(CommunityPostCard), findsWidgets);
      final composer = find.text('Chia sẻ chuyến đi của bạn…');
      expect(
        tester.getRect(composer).top,
        lessThan(tester.getRect(find.byType(CommunityPostCard).first).top),
        reason: 'ô chia sẻ nằm trên bài đầu tiên',
      );

      await tester.tap(composer);
      await tester.pumpAndSettle();
      expect(find.byType(CreateCommunityPostPage), findsOneWidget);
      expect(find.text('Thêm ảnh'), findsNothing);
    },
  );

  testWidgets('Cộng đồng: khách bấm ô chia sẻ thì được nhắc đăng nhập', (
    tester,
  ) async {
    _smallPhone(tester);
    _ignoreImageErrors();
    await tester.pumpWidget(const MyApp());
    await tester.ensureVisible(find.text('Xem với tư cách khách'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem với tư cách khách'));
    await tester.pumpAndSettle();
    await openCommunity(tester);

    await tester.tap(find.text('Chia sẻ chuyến đi của bạn…'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateCommunityPostPage), findsNothing);
  });

  testWidgets('nút dấu trang chỉ hiện bài cộng đồng đã lưu', (tester) async {
    _smallPhone(tester);
    await _login(tester);
    await openCommunity(tester);

    await tester.tap(_inHub(find.byTooltip('Bài đã lưu')));
    await tester.pumpAndSettle();
    expect(find.byType(CommunityPostCard), findsNothing);
    expect(find.text('Chưa lưu bài cộng đồng nào'), findsOneWidget);

    await tester.tap(_inHub(find.byTooltip('Xem tất cả bài viết')));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Lưu bài').first);
    await tester.pumpAndSettle();
    await tester.tap(_inHub(find.byTooltip('Bài đã lưu')));
    await tester.pumpAndSettle();
    expect(find.byType(CommunityPostCard), findsOneWidget);
  });

  testWidgets('bấm bài cộng đồng mở chi tiết, trả lời được bình luận', (
    tester,
  ) async {
    _smallPhone(tester);
    await _login(tester);
    await openCommunity(tester);

    final first = context(tester).read<PostProvider>().communityPosts.first;
    await tester.tap(find.text(first.title));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailPage), findsOneWidget);
    expect(find.text(first.content), findsOneWidget);
    expect(find.textContaining('phút đọc'), findsNothing);

    await tester.tap(_commentButton);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Tháng 3 là đẹp nhất');
    await tester.tap(find.byTooltip('Gửi bình luận'));
    await tester.pumpAndSettle();
    expect(find.text('Tháng 3 là đẹp nhất'), findsOneWidget);
    expect(_inSheet(find.text('Bình luận (1)')), findsOneWidget);

    await tester.tap(find.text('Trả lời'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Đang trả lời'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Cảm ơn bạn');
    await tester.tap(find.byTooltip('Gửi bình luận'));
    await tester.pumpAndSettle();
    expect(find.text('Cảm ơn bạn'), findsOneWidget);
    expect(_inSheet(find.text('Bình luận (2)')), findsOneWidget);
    expect(find.textContaining('Đang trả lời'), findsNothing);
  });

  testWidgets('chữ x2 trên màn 360dp: Cẩm nang, Cộng đồng, chi tiết và '
      'bình luận không tràn', (tester) async {
    _smallPhone(tester);
    await _login(tester);
    _largeText(tester);
    await openTab(tester, 'Bài viết');
    expect(tester.takeException(), isNull);
    final segmented = tester.getRect(
      find.byType(SegmentedButton<PostsSection>),
    );
    for (final label in ['Cẩm nang', 'Cộng đồng']) {
      final box = tester.getRect(_inHub(find.text(label)));
      expect(box.top, greaterThanOrEqualTo(segmented.top), reason: label);
      expect(box.bottom, lessThanOrEqualTo(segmented.bottom), reason: label);
    }
    await tester.drag(find.byType(PostsPage), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.drag(find.byType(PostsPage), const Offset(0, 1200));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FeaturedPostCard));
    await tester.pumpAndSettle();
    expect(find.byType(PostDetailPage), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(_commentButton);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openCommunity(tester);
    expect(tester.takeException(), isNull);
    await tester.drag(find.byType(CommunityFeedPage), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Bình luận').first);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

BuildContext context(WidgetTester tester) =>
    tester.element(find.byType(NavigationBar));
