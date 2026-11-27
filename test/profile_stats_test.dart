import 'package:do_an/data/sample_accounts.dart';
import 'package:do_an/main.dart';
import 'package:do_an/provider/checkin_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/provider/profile_provider.dart';
import 'package:do_an/screens/community_feed_page.dart';
import 'package:do_an/screens/posts_page.dart';
import 'package:do_an/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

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
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

Future<void> _openTab(WidgetTester tester, String label) async {
  await tester.tap(find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text(label),
  ));
  await tester.pumpAndSettle();
}

String _stat(WidgetTester tester, String label) {
  final column = find.ancestor(of: find.text(label), matching: find.byType(Column)).first;
  final texts = tester.widgetList<Text>(
    find.descendant(of: column, matching: find.byType(Text)),
  );
  return texts.first.data!;
}

Future<void> _tapIn(WidgetTester tester, Type page, IconData icon) async {
  final target = find.descendant(of: find.byType(page), matching: find.byIcon(icon)).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('thích và lưu bài viết được tính ngay ở trang Cá nhân', (tester) async {
    await _login(tester);

    await _openTab(tester, 'Cá nhân');
    expect(_stat(tester, 'Bài đã thích'), '0');
    expect(_stat(tester, 'Bài đã lưu'), '0');
    expect(_stat(tester, 'Địa danh yêu thích'), '0');

    await _openTab(tester, 'Bài viết');
    await _tapIn(tester, PostsPage, Icons.favorite_border_rounded);
    await _tapIn(tester, PostsPage, Icons.bookmark_border_rounded);

    await _openTab(tester, 'Cộng đồng');
    await _tapIn(tester, CommunityFeedPage, Icons.favorite_border);
    await _tapIn(tester, CommunityFeedPage, Icons.bookmark_border);

    await _openTab(tester, 'Cá nhân');
    expect(_stat(tester, 'Bài đã thích'), '2');
    expect(_stat(tester, 'Bài đã lưu'), '2');
    expect(_stat(tester, 'Địa danh yêu thích'), '0',
        reason: 'thích bài viết không phải yêu thích địa danh');

    await _openTab(tester, 'Bài viết');
    await _tapIn(tester, PostsPage, Icons.bookmark_rounded);
    await _openTab(tester, 'Cá nhân');
    expect(_stat(tester, 'Bài đã lưu'), '1');
  });

  testWidgets('thẻ số liệu không tràn khi cỡ chữ lớn', (tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final posts = PostProvider()..toggleLike('1');
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlaceProvider()),
        ChangeNotifierProvider.value(value: posts),
        ChangeNotifierProvider(create: (_) => CheckInProvider()),
        ChangeNotifierProvider(
          create: (_) => ProfileProvider()..loadAccount(sampleAccounts.first),
        ),
      ],
      child: const MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: MaterialApp(home: ProfileScreen()),
      ),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Bài đã thích'), findsOneWidget);
    expect(find.text('Bài đã lưu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tiêu đề tab Bài viết không bị cắt khi chữ x2', (tester) async {
    await _login(tester);
    await _openTab(tester, 'Bài viết');
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    final title = find.text('Khám Phá Bài Viết');
    final bar = find.ancestor(of: title, matching: find.byType(SliverAppBar));
    final titleBox = tester.getRect(title);
    final barBox = tester.getRect(
      find.descendant(of: bar, matching: find.byType(NavigationToolbar)),
    );
    expect(titleBox.top, greaterThanOrEqualTo(barBox.top));
    expect(titleBox.bottom, lessThanOrEqualTo(barBox.bottom));
  });

  testWidgets('bấm icon máy ảnh ở trang Cá nhân mở chọn ảnh đại diện', (
    tester,
  ) async {
    await _login(tester);
    await _openTab(tester, 'Cá nhân');
    await tester.tap(find.byIcon(Icons.camera_alt_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Chỉnh sửa thông tin'), findsOneWidget);
    expect(find.text('Thay đổi ảnh đại diện'), findsOneWidget);
  });
}
