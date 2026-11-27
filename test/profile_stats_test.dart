import 'package:do_an/data/sample_accounts.dart';
import 'package:do_an/main.dart';
import 'package:do_an/provider/checkin_provider.dart';
import 'package:do_an/provider/notification_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/provider/profile_provider.dart';
import 'package:do_an/screens/posts/community_feed_page.dart';
import 'package:do_an/screens/posts/featured_post_card.dart';
import 'package:do_an/screens/posts/post_detail_page.dart';
import 'package:do_an/screens/posts/posts_hub_page.dart';
import 'package:do_an/screens/posts/posts_page.dart';
import 'package:do_an/screens/profile/profile_page.dart';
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

Future<void> _login(WidgetTester tester) async {
  _ignoreImageErrors();
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MyApp());
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'demo@vietdi.vn');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

String _stat(WidgetTester tester, String label) {
  final column = find
      .ancestor(of: find.text(label), matching: find.byType(Column))
      .first;
  final texts = tester.widgetList<Text>(
    find.descendant(of: column, matching: find.byType(Text)),
  );
  return texts.first.data!;
}

/// Số đếm bên phải một dòng menu (Bài đã thích, Bài đã lưu).
String _count(WidgetTester tester, String label) {
  final tile = find.ancestor(
    of: find.text(label),
    matching: find.byType(ListTile),
  );
  return tester
      .widgetList<Text>(find.descendant(of: tile, matching: find.byType(Text)))
      .last
      .data!;
}

Future<void> _tapIn(WidgetTester tester, Type page, IconData icon) async {
  final target = find
      .descendant(of: find.byType(page), matching: find.byIcon(icon))
      .first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> _openFeatured(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(PostsPage),
      matching: find.byType(FeaturedPostCard),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('thích và lưu bài viết được tính ngay ở trang Cá nhân', (
    tester,
  ) async {
    await _login(tester);

    await openTab(tester, 'Cá nhân');
    expect(_count(tester, 'Bài đã thích'), '0');
    expect(_count(tester, 'Bài đã lưu'), '0');
    expect(_stat(tester, 'Yêu thích'), '0');

    await openTab(tester, 'Bài viết');
    await _openFeatured(tester);
    await _tapIn(tester, PostDetailPage, Icons.favorite_border_rounded);
    await _tapIn(tester, PostDetailPage, Icons.bookmark_border_rounded);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openCommunity(tester);
    await _tapIn(tester, CommunityFeedPage, Icons.favorite_border_rounded);
    await _tapIn(tester, CommunityFeedPage, Icons.bookmark_border_rounded);

    await openTab(tester, 'Cá nhân');
    expect(_count(tester, 'Bài đã thích'), '2');
    expect(_count(tester, 'Bài đã lưu'), '2');
    expect(
      _stat(tester, 'Yêu thích'),
      '0',
      reason: 'thích bài viết không phải yêu thích địa danh',
    );

    await openGuides(tester);
    await _openFeatured(tester);
    await _tapIn(tester, PostDetailPage, Icons.bookmark_rounded);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await openTab(tester, 'Cá nhân');
    expect(_count(tester, 'Bài đã lưu'), '1');
  });

  testWidgets('thẻ số liệu không tràn khi cỡ chữ lớn', (tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final posts = PostProvider()..toggleLike('1');
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => PlaceProvider()),
          ChangeNotifierProvider.value(value: posts),
          ChangeNotifierProvider(create: (_) => CheckInProvider()),
          ChangeNotifierProvider(create: (_) => NotificationProvider()),
          ChangeNotifierProvider(
            create: (_) => ProfileProvider()..loadAccount(sampleAccounts.first),
          ),
        ],
        child: const MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(2)),
          child: MaterialApp(home: ProfilePage()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bài đã thích'), findsOneWidget);
    expect(find.text('Bài đã lưu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tiêu đề tab Bài viết không bị cắt khi chữ x2', (tester) async {
    await _login(tester);
    await openTab(tester, 'Bài viết');
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    final title = find.descendant(
      of: find.byType(PostsHubPage),
      matching: find.text('Bài viết'),
    );
    expect(title.hitTestable(), findsOneWidget);
    expect(tester.getRect(title).top, greaterThanOrEqualTo(0));
    expect(tester.takeException(), isNull);
  });

  testWidgets('bấm icon máy ảnh ở trang Cá nhân mở chọn ảnh đại diện', (
    tester,
  ) async {
    await _login(tester);
    await openTab(tester, 'Cá nhân');
    await tester.tap(find.byIcon(Icons.photo_camera_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Sửa hồ sơ'), findsOneWidget);
    expect(find.text('Thay đổi ảnh đại diện'), findsOneWidget);
  });
}
