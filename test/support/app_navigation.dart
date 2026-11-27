import 'package:do_an/screens/posts/posts_hub_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bấm một tab trên thanh điều hướng dưới cùng.
Future<void> openTab(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label)),
  );
  await tester.pumpAndSettle();
}

/// Cẩm nang và Cộng đồng nằm trong tab Bài viết, chọn bằng nút chuyển ở trên.
Future<void> openPostsSection(WidgetTester tester, String label) async {
  await openTab(tester, 'Bài viết');
  await tester.tap(
    find.descendant(
      of: find.byType(SegmentedButton<PostsSection>),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> openCommunity(WidgetTester tester) =>
    openPostsSection(tester, 'Cộng đồng');

Future<void> openGuides(WidgetTester tester) =>
    openPostsSection(tester, 'Cẩm nang');
