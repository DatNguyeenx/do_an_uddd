import 'package:do_an/main.dart';
import 'package:do_an/provider/notification_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/screens/notifications_page.dart';
import 'package:do_an/screens/posts_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

Future<void> _login(WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'demo@vietdi.vn');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

/// Đăng bài của demo rồi để `member1` thích bài và trả lời bình luận.
String _seedNotifications(WidgetTester tester) {
  final context = tester.element(find.byType(NavigationBar));
  final notifications = context.read<NotificationProvider>();
  final posts = context.read<PostProvider>();
  final post = posts.addCommunityPost(
    author: 'Nguyễn Văn X',
    authorId: 'demo',
    title: 'Săn mây Tà Xùa',
    content: 'Đi tháng 11 là đẹp nhất',
    category: 'Kinh nghiệm',
  );
  notifications.bindUser('member1', name: 'Trần Bình');
  posts.toggleLike(post.id);
  posts.toggleLike(post.id);
  posts.toggleLike(post.id);
  notifications.bindUser('demo', name: 'Nguyễn Văn X');
  return post.id;
}

void main() {
  testWidgets('Khách không thấy chuông thông báo', (tester) async {
    _phoneSize(tester);
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.text('Xem với tư cách khách'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cộng đồng').last);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Thông báo'), findsNothing);
    await tester.tap(find.text('Khám phá').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Thông báo'), findsNothing);
  });

  testWidgets('Tab Khám phá có chuông khi đã đăng nhập', (tester) async {
    _phoneSize(tester);
    await _login(tester);
    expect(find.byTooltip('Thông báo'), findsOneWidget);
  });

  testWidgets('Chuông hiện số chưa đọc, bấm thông báo mở đúng bài viết',
      (tester) async {
    _phoneSize(tester);
    await _login(tester);
    await tester.tap(find.text('Cộng đồng').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Thông báo'), findsOneWidget);

    final postId = _seedNotifications(tester);
    await tester.pumpAndSettle();
    final badge = find.descendant(
      of: find.byTooltip('Thông báo'),
      matching: find.byType(Badge),
    );
    expect(tester.widget<Badge>(badge).isLabelVisible, isTrue);
    expect(find.descendant(of: badge, matching: find.text('1')), findsOneWidget);

    await tester.tap(find.byTooltip('Thông báo'));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsPage), findsOneWidget);
    expect(find.text('Trần Bình đã thích bài viết của bạn'), findsOneWidget);

    await tester.tap(find.text('Trần Bình đã thích bài viết của bạn'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<PostDetailPage>(find.byType(PostDetailPage)).postId,
      postId,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.widget<Badge>(badge).isLabelVisible, isFalse);
  });

  testWidgets('Đánh dấu đã đọc tất cả và xoá, không tràn khi chữ lớn',
      (tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
    final notifications = NotificationProvider()..bindUser('demo');
    final posts = PostProvider(notifications: notifications);
    final post = posts.addCommunityPost(
      author: 'Nguyễn Văn X',
      authorId: 'demo',
      title: 'Một tiêu đề bài viết khá dài để thử xuống dòng khi chữ lớn',
      content: 'Nội dung',
      category: 'Kinh nghiệm',
    );
    for (final name in ['Trần Bình', 'Lê Chi Có Tên Rất Dài Để Thử']) {
      notifications.bindUser(name, name: name);
      posts.toggleLike(post.id);
      posts.toggleLike(post.id);
    }
    notifications.bindUser('demo');
    expect(notifications.unreadCount, 2);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: notifications,
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const NotificationsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Đánh dấu đã đọc tất cả'));
    await tester.pumpAndSettle();
    expect(notifications.unreadCount, 0);

    await tester.tap(find.byTooltip('Xoá thông báo').first);
    await tester.pumpAndSettle();
    expect(notifications.items, hasLength(1));
    await tester.tap(find.byTooltip('Xoá thông báo'));
    await tester.pumpAndSettle();
    expect(find.text('Chưa có thông báo nào'), findsOneWidget);
  });

  test('timeAgo', () {
    final now = DateTime(2026, 11, 25, 12);
    expect(timeAgo(now, now: now), 'Vừa xong');
    expect(timeAgo(now.subtract(const Duration(minutes: 5)), now: now),
        '5 phút trước');
    expect(timeAgo(now.subtract(const Duration(hours: 3)), now: now),
        '3 giờ trước');
    expect(timeAgo(DateTime(2026, 11, 1), now: now), '01/11/2026');
  });
}
