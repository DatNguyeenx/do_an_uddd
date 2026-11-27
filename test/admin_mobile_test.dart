import 'package:do_an/main.dart';
import 'package:do_an/provider/admin_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Trang quản trị trên khổ điện thoại (432 x 960 điểm). Mọi lỗi tràn giao diện
/// (RenderFlex overflowed) đều làm test thất bại.
Future<void> _loginAdminOnPhone(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(const MyApp());
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'admin@vietdi.vn');
  await tester.enterText(fields.at(1), 'admin123');
  final login = find.widgetWithText(ElevatedButton, 'Đăng nhập');
  await tester.ensureVisible(login);
  await tester.tap(login);
  await tester.pumpAndSettle();
}

Future<void> _openSection(WidgetTester tester, String section) async {
  await tester.tap(find.byTooltip('Menu quản trị'));
  await tester.pumpAndSettle();
  await tester.tap(
    find.descendant(of: find.byType(Drawer), matching: find.text(section)),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('tổng quan hiển thị gọn, menu tự đóng khi chọn mục', (
    tester,
  ) async {
    await _loginAdminOnPhone(tester);
    expect(find.text('Không gian quản trị'), findsOneWidget);
    expect(find.text('90'), findsOneWidget, reason: 'thẻ số địa danh');

    await _openSection(tester, 'Địa danh');
    expect(find.byType(Drawer), findsNothing, reason: 'menu phải tự đóng');
    expect(find.text('Quản lý Địa danh'), findsOneWidget);
    expect(find.byType(DataTable), findsNothing, reason: 'điện thoại dùng thẻ');
    expect(find.text('Vịnh Hạ Long'), findsOneWidget);

    // Hai bộ lọc nằm trên cùng một hàng.
    final province = tester.getTopLeft(find.text('Tỉnh/thành').first);
    final category = tester.getTopLeft(find.text('Loại hình').first);
    expect(province.dy, category.dy);
  });

  testWidgets('nút thao tác nằm trong màn hình và ẩn được địa danh', (
    tester,
  ) async {
    await _loginAdminOnPhone(tester);
    await _openSection(tester, 'Địa danh');

    final menu = find.byTooltip('Thao tác').first;
    expect(
      menu.hitTestable(),
      findsOneWidget,
      reason: 'không cần kéo ngang mới thấy',
    );
    await tester.tap(menu);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ẩn / hiển thị'));
    await tester.pumpAndSettle();
    expect(find.text('Đã ẩn'), findsOneWidget);
  });

  testWidgets('thêm tỉnh/thành bằng form toàn màn hình', (tester) async {
    await _loginAdminOnPhone(tester);
    await _openSection(tester, 'Tỉnh/thành');

    await tester.tap(find.byTooltip('Thêm tỉnh/thành'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm Tỉnh/thành'), findsOneWidget);

    // Bấm Lưu khi trống thì báo lỗi, không đóng form.
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Vui lòng nhập Tên'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tên'),
      'Tỉnh thử nghiệm',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Mô tả'),
      'Đảo Lý Sơn, biển Mỹ Khê',
    );
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Thêm Tỉnh/thành'), findsNothing);
    await tester.enterText(find.byType(TextField).first, 'Tỉnh thử nghiệm');
    await tester.pumpAndSettle();
    expect(find.text('Tỉnh thử nghiệm'), findsWidgets);
  });

  testWidgets('cỡ chữ hệ thống lớn không làm tràn giao diện', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _loginAdminOnPhone(tester);
    expect(find.text('90'), findsOneWidget);

    for (final section in ['Tỉnh/thành', 'Tài khoản', 'Địa danh']) {
      await _openSection(tester, section);
      expect(find.text('Quản lý $section'), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Thao tác').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chỉnh sửa'));
    await tester.pumpAndSettle();
  });

  testWidgets('các mục khác hiển thị dạng thẻ không tràn', (tester) async {
    await _loginAdminOnPhone(tester);
    for (final section in [
      'Loại hình',
      'Bài viết',
      'Cộng đồng',
      'Đánh giá',
      'Tài khoản',
    ]) {
      await _openSection(tester, section);
      expect(find.text('Quản lý $section'), findsOneWidget);
      expect(find.byTooltip('Thao tác'), findsWidgets);
    }
  });

  testWidgets('khoá tài khoản phải xác nhận trước', (tester) async {
    await _loginAdminOnPhone(tester);
    await _openSection(tester, 'Tài khoản');
    final admin = tester
        .element(find.text('Quản lý Tài khoản'))
        .read<AdminProvider>();
    String status() => admin
        .of('Tài khoản')
        .firstWhere((r) => r.title == 'Nguyễn Văn X')
        .status;
    expect(status(), 'Hoạt động');

    Future<void> openToggle() async {
      await tester.tap(find.byTooltip('Thao tác').at(1));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Khóa / mở khóa'));
      await tester.pumpAndSettle();
    }

    await openToggle();
    expect(find.text('Khóa tài khoản?'), findsOneWidget);
    await tester.tap(find.text('Hủy'));
    await tester.pumpAndSettle();
    expect(status(), 'Hoạt động');

    await openToggle();
    await tester.tap(find.widgetWithText(FilledButton, 'Khóa'));
    await tester.pumpAndSettle();
    expect(status(), 'Đã khóa');
  });
}
