import 'package:do_an/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _login(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const MyApp());
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'demo@vietdi.vn');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập').hitTestable().first,
      warnIfMissed: false);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lọc theo tỉnh/thành ở trang Khám phá', (tester) async {
    await _login(tester);
    expect(find.text('90 địa danh'), findsOneWidget);

    await tester.tap(find.byTooltip('Lọc theo tỉnh/thành'));
    await tester.pumpAndSettle();
    // Tìm nhanh không dấu trong danh sách tỉnh/thành.
    await tester.enterText(
      find.widgetWithText(TextField, 'Tìm tỉnh/thành'),
      'ninh binh',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ninh Bình'));
    await tester.pumpAndSettle();

    expect(find.text('4 địa danh'), findsOneWidget);
    expect(find.text('Quần thể danh thắng Tràng An'), findsOneWidget);

    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    expect(find.text('90 địa danh'), findsOneWidget);
  });

  testWidgets('gửi đánh giá từ trang chi tiết địa danh', (tester) async {
    await _login(tester);

    await tester.enterText(find.byType(TextField).first, 'trang an');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quần thể danh thắng Tràng An').last);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Quay lại'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Viết đánh giá'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viết đánh giá'));
    await tester.pumpAndSettle();

    // Gửi khi chưa chọn sao và nhận xét quá ngắn → báo lỗi.
    await tester.tap(find.text('Gửi đánh giá'));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng chọn số sao'), findsOneWidget);
    expect(find.text('Nhận xét cần ít nhất 10 ký tự'), findsOneWidget);

    await tester.tap(find.byTooltip('5 sao'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nhận xét của bạn'),
      'Cảnh đẹp, đi thuyền rất thư giãn',
    );
    await tester.tap(find.text('Gửi đánh giá'));
    await tester.pumpAndSettle();

    expect(find.text('Cảm ơn bạn đã đánh giá!'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Cảnh đẹp, đi thuyền rất thư giãn'),
      200,
    );
    expect(find.textContaining('(bạn)'), findsOneWidget);

    // Đã đánh giá rồi thì chỉ còn nút sửa, không viết thêm được.
    expect(find.text('Viết đánh giá'), findsNothing);
    await tester.scrollUntilVisible(find.text('Sửa đánh giá'), -200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sửa đánh giá'));
    await tester.pumpAndSettle();
    expect(find.text('Lưu thay đổi'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nhận xét của bạn'),
      'Quay lại lần hai vẫn thấy tuyệt vời',
    );
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();

    expect(find.text('Đã cập nhật đánh giá của bạn'), findsOneWidget);
    expect(find.text('Quay lại lần hai vẫn thấy tuyệt vời'), findsOneWidget);
    expect(find.text('Cảnh đẹp, đi thuyền rất thư giãn'), findsNothing);
  });
}
