import 'package:do_an/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _start(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MyApp());
}

Future<void> _fillLogin(
  WidgetTester tester,
  String email,
  String password,
) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), email);
  await tester.enterText(fields.at(1), password);
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('sai mật khẩu và tài khoản bị khoá không vào được', (tester) async {
    await _start(tester);

    await _fillLogin(tester, 'demo@vietdi.vn', 'saimatkhau');
    expect(find.text('Email hoặc mật khẩu không đúng.'), findsOneWidget);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);

    await _fillLogin(tester, 'thanhvien4@example.com', '123456');
    expect(find.textContaining('Tài khoản đã bị khóa'), findsOneWidget);
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
  });

  testWidgets('khách xem được địa danh nhưng phải đăng nhập để yêu thích',
      (tester) async {
    await _start(tester);
    await tester.tap(find.text('Xem với tư cách khách'));
    await tester.pumpAndSettle();

    expect(find.text('15 địa danh'), findsOneWidget);
    await tester.tap(find.byTooltip('Lưu yêu thích').first);
    await tester.pumpAndSettle();
    expect(find.text('Cần đăng nhập'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Chào mừng trở lại'), findsOneWidget);
  });

  testWidgets('khách thấy tab Cá nhân dạng mời đăng nhập', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Xem với tư cách khách'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cá nhân'));
    await tester.pumpAndSettle();
    expect(find.text('Bạn đang xem với tư cách khách'), findsOneWidget);
  });

  testWidgets('đăng ký tài khoản mới rồi vào thẳng trang chủ', (tester) async {
    await _start(tester);
    await tester.tap(find.text('Đăng ký'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Lan Anh');
    await tester.enterText(fields.at(1), 'lananh@vietdi.vn');
    await tester.enterText(fields.at(2), 'matkhau1');
    await tester.enterText(fields.at(3), 'matkhau1');
    final button = find.widgetWithText(ElevatedButton, 'Đăng ký');
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.text('15 địa danh'), findsOneWidget);
    await tester.tap(find.text('Cá nhân'));
    await tester.pumpAndSettle();
    expect(find.text('Lan Anh'), findsWidgets);
    expect(find.text('lananh@vietdi.vn'), findsWidgets);
  });

  testWidgets('thành viên mở /admin bị chặn', (tester) async {
    await _start(tester);
    await _fillLogin(tester, 'demo@vietdi.vn', '123456');
    final context = tester.element(find.text('15 địa danh'));
    Navigator.of(context).pushNamed('/admin');
    await tester.pumpAndSettle();
    expect(find.text('Trang này chỉ dành cho quản trị viên.'), findsOneWidget);
  });
}
