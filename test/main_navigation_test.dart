import 'package:do_an/main.dart';
import 'package:do_an/screens/places_pages.dart';
import 'package:do_an/screens/posts/community_feed_page.dart';
import 'package:do_an/screens/posts/posts_page.dart';
import 'package:do_an/screens/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/app_navigation.dart';

Future<void> _enterAsGuest(WidgetTester tester) async {
  tester.view.physicalSize = const Size(720, 1280);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exception is NetworkImageLoadException) return;
    original?.call(details);
  };
  addTearDown(() => FlutterError.onError = original);
  await tester.pumpWidget(const MyApp());
  await tester.ensureVisible(find.text('Xem với tư cách khách'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Xem với tư cách khách'));
  await tester.pumpAndSettle();
}

Finder _navLabel(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

void main() {
  testWidgets('thanh điều hướng có đúng 4 tab theo thứ tự', (tester) async {
    await _enterAsGuest(tester);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(bar.destinations.map((d) => (d as NavigationDestination).label), [
      'Khám phá',
      'Bài viết',
      'Đã lưu',
      'Cá nhân',
    ]);
    expect(bar.labelBehavior, NavigationDestinationLabelBehavior.alwaysShow);
  });

  testWidgets(
    'mỗi tab mở đúng màn, Bài viết chuyển được Cẩm nang và Cộng đồng',
    (tester) async {
      await _enterAsGuest(tester);
      expect(find.byType(ExplorePage), findsOneWidget);

      await openTab(tester, 'Bài viết');
      expect(find.byType(PostsPage), findsOneWidget);
      expect(find.byType(CommunityFeedPage), findsNothing);

      await openCommunity(tester);
      expect(find.byType(CommunityFeedPage), findsOneWidget);
      expect(find.byType(PostsPage), findsNothing);

      await openTab(tester, 'Đã lưu');
      expect(find.byType(FavoritesPage), findsOneWidget);

      await openTab(tester, 'Cá nhân');
      expect(find.byType(ProfilePage), findsOneWidget);

      await openTab(tester, 'Bài viết');
      expect(
        find.byType(CommunityFeedPage),
        findsOneWidget,
        reason: 'quay lại tab vẫn giữ mục Cộng đồng đang chọn',
      );
    },
  );

  testWidgets('chữ x2: chỉ hiện nhãn tab đang chọn và không tràn', (
    tester,
  ) async {
    await _enterAsGuest(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      bar.labelBehavior,
      NavigationDestinationLabelBehavior.onlyShowSelected,
    );
    await tester.tap(find.byIcon(Icons.article_outlined));
    await tester.pumpAndSettle();
    expect(_navLabel('Bài viết').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
