import 'package:do_an/data/posts_data.dart';
import 'package:do_an/main.dart';
import 'package:do_an/models/post.dart';
import 'package:do_an/provider/comment_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/screens/admin/statistics_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

final _now = DateTime(2026, 9, 10, 15);

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

Future<void> _pumpTab(WidgetTester tester) async {
  _phone(tester);
  final community = Post(
    id: 'cd-1',
    title: 'Săn mây Tà Xùa',
    author: 'Hà',
    authorId: 'u-ha',
    summary: '',
    content: '',
    categories: const ['Kinh nghiệm'],
    isCommunity: true,
    likeCount: 99,
    createdAt: DateTime(2026, 9, 10, 8),
  );
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PlaceProvider()),
        ChangeNotifierProvider(
          create: (_) => PostProvider(
            posts: [...samplePosts, community],
            seedCommunity: false,
          ),
        ),
        ChangeNotifierProvider(create: (_) => CommentProvider()),
      ],
      child: MaterialApp(
        home: Scaffold(body: StatisticsTab(clock: () => _now)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

String _kpi(WidgetTester tester, String label) =>
    tester.widget<Text>(find.byKey(ValueKey('kpi-$label'))).data!;

void main() {
  testWidgets('hiện đúng số và đổi bộ lọc phân hệ', (tester) async {
    await _pumpTab(tester);
    final guideLikes = samplePosts.fold(0, (s, p) => s + p.likeCount);

    expect(_kpi(tester, 'Bài viết'), '${samplePosts.length + 1}');
    expect(_kpi(tester, 'Lượt thích'), '${guideLikes + 99}');
    expect(find.text('Bài viết theo phân hệ'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Cộng đồng'));
    await tester.pumpAndSettle();
    expect(_kpi(tester, 'Bài viết'), '1');
    expect(_kpi(tester, 'Bình luận'), '0');
    expect(_kpi(tester, 'Lượt thích'), '99');
    expect(find.text('Bài cộng đồng theo trạng thái'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Săn mây Tà Xùa'), 200);
    expect(find.text('99 ♥'), findsOneWidget);

    final guide = find.widgetWithText(ChoiceChip, 'Cẩm nang');
    await tester.scrollUntilVisible(guide, -200);
    await tester.tap(guide);
    await tester.pumpAndSettle();
    expect(find.text('Săn mây Tà Xùa'), findsNothing);
  });

  testWidgets('chạm lát biểu đồ tròn hiện phần trăm', (tester) async {
    await _pumpTab(tester);
    final total = samplePosts.length + 1;
    final donut = find.byKey(const ValueKey('donut-Bài viết theo phân hệ'));
    expect(find.text('$total'), findsWidgets);

    // Lát "Cộng đồng" là lát thứ hai, nằm ngay bên trái điểm 12 giờ.
    final box = tester.getRect(donut);
    await tester.tapAt(Offset(box.center.dx - 6, box.top + 12));
    await tester.pumpAndSettle();
    final pct = (100 / total).toStringAsFixed(1);
    expect(find.text('$pct%'), findsOneWidget);
    expect(find.text('Cộng đồng (1)'), findsOneWidget);

    // Chạm chú thích "Cẩm nang".
    await tester.tap(find.text('Cẩm nang · ${samplePosts.length}'));
    await tester.pumpAndSettle();
    expect(find.text('Cẩm nang (${samplePosts.length})'), findsOneWidget);
  });

  testWidgets('đổi 7/30 ngày và sao chép báo cáo', (tester) async {
    await _pumpTab(tester);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );

    expect(find.text('Bài mới 7 ngày'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.widgetWithText(ChoiceChip, '30 ngày'),
      200,
    );
    await tester.tap(find.widgetWithText(ChoiceChip, '30 ngày'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Sao chép báo cáo'), -200);
    expect(find.text('Bài mới 30 ngày'), findsOneWidget);

    await tester.tap(find.text('Sao chép báo cáo'));
    await tester.pumpAndSettle();
    expect(copied, contains('Phân hệ: Tất cả'));
    expect(copied, contains('30 ngày qua'));
    expect(copied, contains('1. Săn mây Tà Xùa — 99 lượt thích'));
    expect(find.text('Đã sao chép báo cáo vào bộ nhớ tạm'), findsOneWidget);
  });

  testWidgets(
    'trang admin: mục Thống kê, cỡ chữ ×2 trên điện thoại không tràn',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      _phone(tester);

      await tester.pumpWidget(const MyApp());
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'admin@vietdi.vn');
      await tester.enterText(fields.at(1), 'admin123');
      final login = find.widgetWithText(ElevatedButton, 'Đăng nhập');
      await tester.ensureVisible(login);
      await tester.tap(login);
      await tester.pumpAndSettle();
      expect(find.textContaining('Chào buổi'), findsOneWidget);

      await tester.tap(find.byTooltip('Menu quản trị'));
      await tester.pumpAndSettle();
      final items = find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Text),
      );
      final labels = tester.widgetList<Text>(items).map((t) => t.data).toList();
      expect(
        labels.indexOf('Thống kê'),
        labels.indexOf('Tổng quan') + 1,
        reason: 'Thống kê nằm ngay sau Tổng quan',
      );
      await tester.tap(
        find.descendant(
          of: find.byType(Drawer),
          matching: find.text('Thống kê'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Thống kê nội dung'), findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Cộng đồng'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Địa danh đánh giá cao'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -5000));
      await tester.pumpAndSettle();
      expect(find.textContaining('★'), findsWidgets);
    },
  );
}
