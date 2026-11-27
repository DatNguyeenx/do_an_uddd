import 'package:do_an/main.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/screens/checkin_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/app_navigation.dart';
import 'support/fake_location.dart';

void _phoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
}

Future<void> _login(WidgetTester tester, {FakeLocation? location}) async {
  _phoneSize(tester);
  await tester.pumpWidget(MyApp(location: location));
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'demo@vietdi.vn');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

/// Mở màn Check-in và đứng ngay tại địa danh đầu danh sách.
Future<void> _openCheckIn(WidgetTester tester, FakeLocation location) async {
  await tester.tap(find.text('Check-in'));
  await tester.pumpAndSettle();
  final first = tester
      .element(find.byType(CheckInPage))
      .read<PlaceProvider>()
      .search()
      .first;
  location.standNear(first);
}

void main() {
  testWidgets('Cộng đồng: chỉ bài của mình mới có nút xóa', (tester) async {
    await _login(tester);
    await openCommunity(tester);

    // Ba bài mẫu của người khác: không có menu xóa.
    expect(find.byTooltip('Tùy chọn bài viết'), findsNothing);

    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text('Chia sẻ chuyến đi của bạn…'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tiêu đề'),
      'Kinh nghiệm đi Sa Pa mùa lúa chín',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nội dung'),
      'Nên đi vào tháng 9, thuê xe máy để chủ động lịch trình.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng bài'));
    await tester.pumpAndSettle();

    expect(find.text('Kinh nghiệm đi Sa Pa mùa lúa chín'), findsOneWidget);
    expect(find.byTooltip('Tùy chọn bài viết'), findsOneWidget);

    await tester.tap(find.byTooltip('Tùy chọn bài viết'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xóa bài viết'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Xóa'));
    await tester.pumpAndSettle();

    expect(find.text('Kinh nghiệm đi Sa Pa mùa lúa chín'), findsNothing);
  });

  testWidgets('Cộng đồng: gửi bình luận rồi đóng khung không lỗi', (
    tester,
  ) async {
    await _login(tester);
    await openCommunity(tester);
    await tester.tap(find.byTooltip('Bình luận').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'Viết bình luận…'),
      'Mình cũng muốn đi',
    );
    await tester.tap(find.byTooltip('Gửi bình luận'));
    await tester.pump();
    expect(find.text('Mình cũng muốn đi'), findsOneWidget);

    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Viết bình luận…'), findsNothing);
  });

  testWidgets('Check-in một địa danh và xem lịch sử', (tester) async {
    final location = FakeLocation();
    await _login(tester, location: location);
    await _openCheckIn(tester, location);

    await tester.tap(find.text('Xem và check-in').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xác nhận check-in'));
    await tester.pumpAndSettle();

    expect(find.text('Lịch sử check-in'), findsOneWidget);
    expect(find.text('1 lần check-in · 1 địa điểm'), findsOneWidget);
  });

  testWidgets('Check-in kèm ghi chú: sheet đóng hết hiệu ứng không lỗi', (
    tester,
  ) async {
    final location = FakeLocation();
    await _login(tester, location: location);
    await _openCheckIn(tester, location);

    await tester.tap(find.text('Xem và check-in').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Ghi chú hành trình (không bắt buộc)'),
      'Đi cùng gia đình',
    );
    await tester.pump();
    await tester.tap(find.text('Xác nhận check-in'));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.textContaining('Đi cùng gia đình'), findsOneWidget);

    // Đóng sheet bằng cách chạm ra ngoài khi đang gõ.
    await tester.tap(find.text('Địa điểm'));
    await tester.pumpAndSettle();
    // Thẻ đầu đã check-in nên đổi nhãn; cuộn tới thẻ kế tiếp.
    await tester.scrollUntilVisible(
      find.text('Xem và check-in'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem và check-in').first);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Ghi chú hành trình (không bắt buộc)'),
      'Bỏ dở',
    );
    await tester.tapAt(const Offset(200, 40));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Admin thêm tỉnh/thành và ẩn bài cộng đồng', (tester) async {
    tester.view.physicalSize = const Size(2800, 1800);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MyApp());
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'admin@vietdi.vn');
    await tester.enterText(fields.at(1), 'admin123');
    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    // Tài khoản admin được chuyển thẳng vào trang quản trị.
    expect(find.text('Không gian quản trị'), findsOneWidget);

    await tester.tap(find.text('Tỉnh/thành').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Thêm tỉnh/thành'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tên'),
      'Tỉnh thử nghiệm',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mô tả'),
      'Đảo Lý Sơn, biển Mỹ Khê',
    );
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Tỉnh thử nghiệm'), findsOneWidget);

    await tester.tap(find.text('Cộng đồng').first);
    await tester.pumpAndSettle();
    expect(find.text('Đã ẩn'), findsNothing);

    // Bảng cuộn ngang: kéo cột "Thao tác" vào khung nhìn trước khi bấm.
    await tester.ensureVisible(find.byTooltip('Thao tác').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Thao tác').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn / hiển thị'));
    await tester.pumpAndSettle();
    expect(find.text('Đã ẩn'), findsOneWidget);
  });
}
