import 'package:do_an/main.dart';
import 'package:do_an/screens/auth/login_page.dart';
import 'package:do_an/screens/auth/register_page.dart';
import 'package:do_an/screens/profile/edit_profile_page.dart';
import 'package:do_an/screens/profile/profile_card.dart';
import 'package:do_an/screens/profile/profile_page.dart';
import 'package:do_an/screens/profile/profile_stats.dart';
import 'package:do_an/widgets/app_text_field.dart';
import 'package:do_an/widgets/error_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Màn 360dp; [textScale] 2 là cỡ chữ lớn nhất cần hỗ trợ.
Future<void> _start(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

Future<void> _fillLogin(
  WidgetTester tester,
  String email,
  String password,
) async {
  await tester.enterText(find.widgetWithText(AppTextField, 'Email'), email);
  await tester.enterText(
    find.widgetWithText(AppTextField, 'Mật khẩu'),
    password,
  );
  final button = find.widgetWithText(FilledButton, 'Đăng nhập');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> _openProfile(WidgetTester tester) async {
  await _fillLogin(tester, 'demo@vietdi.vn', '123456');
  // Chữ to thì thanh điều hướng ẩn nhãn tab chưa chọn, bấm theo icon.
  await tester.tap(find.byIcon(Icons.person_outline_rounded));
  await tester.pumpAndSettle();
}

Finder _scrollOf(Type page) => find
    .descendant(of: find.byType(page), matching: find.byType(Scrollable))
    .first;

/// Cuộn hết trang theo từng bước, mỗi bước kiểm tra không có lỗi tràn.
Future<void> _scrollToEnd(WidgetTester tester, Finder scrollable) async {
  final position = tester.state<ScrollableState>(scrollable).position;
  while (position.pixels < position.maxScrollExtent) {
    await tester.drag(scrollable, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }
}

void main() {
  group('Đăng nhập', () {
    testWidgets(
      'sai mật khẩu thì báo ngay dưới ô mật khẩu, không dùng SnackBar',
      (tester) async {
        await _start(tester);
        await _fillLogin(tester, 'demo@vietdi.vn', 'saimatkhau');

        expect(
          find.descendant(
            of: find.widgetWithText(AppTextField, 'Mật khẩu'),
            matching: find.text('Email hoặc mật khẩu không đúng.'),
          ),
          findsOneWidget,
        );
        expect(find.byType(SnackBar), findsNothing);

        // Gõ lại thì lỗi cũ biến mất.
        await tester.enterText(
          find.widgetWithText(AppTextField, 'Mật khẩu'),
          '1234',
        );
        await tester.pump();
        expect(find.text('Email hoặc mật khẩu không đúng.'), findsNothing);
      },
    );

    testWidgets('bỏ trống thì báo lỗi từng ô', (tester) async {
      await _start(tester);
      await _fillLogin(tester, 'demo', '');
      expect(find.text('Nhập email hợp lệ.'), findsOneWidget);
      expect(find.text('Nhập mật khẩu.'), findsOneWidget);
      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('tài khoản bị khoá hiện khung báo lỗi', (tester) async {
      await _start(tester);
      await _fillLogin(tester, 'thanhvien4@example.com', '123456');
      expect(
        find.descendant(
          of: find.byType(ErrorBanner),
          matching: find.textContaining('Tài khoản đã bị khóa'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('chữ ×2 trên màn 360dp không tràn, kể cả khi có lỗi', (
      tester,
    ) async {
      await _start(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await _scrollToEnd(tester, _scrollOf(LoginPage));
      await _fillLogin(tester, 'thanhvien4@example.com', 'saimatkhau');
      expect(tester.takeException(), isNull);
      await _scrollToEnd(tester, _scrollOf(LoginPage));
    });
  });

  group('Đăng ký', () {
    Future<void> openRegister(WidgetTester tester) async {
      final link = find.widgetWithText(TextButton, 'Đăng ký');
      await tester.ensureVisible(link);
      await tester.pumpAndSettle();
      await tester.tap(link);
      await tester.pumpAndSettle();
    }

    testWidgets('kiểm tra từng ô trước khi gửi', (tester) async {
      await _start(tester);
      await openRegister(tester);
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Mật khẩu'),
        '123',
      );
      final button = find.widgetWithText(FilledButton, 'Đăng ký');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(find.text('Nhập họ và tên.'), findsOneWidget);
      expect(find.text('Nhập email hợp lệ.'), findsOneWidget);
      expect(find.text('Mật khẩu cần ít nhất 6 ký tự.'), findsOneWidget);
      expect(find.text('Mật khẩu xác nhận chưa khớp.'), findsOneWidget);
      expect(find.byType(RegisterPage), findsOneWidget);
    });

    testWidgets('email đã dùng thì báo dưới ô email', (tester) async {
      await _start(tester);
      await openRegister(tester);
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Họ và tên'),
        'Lan',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Email'),
        'demo@vietdi.vn',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Mật khẩu'),
        '123456',
      );
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Xác nhận mật khẩu'),
        '123456',
      );
      final button = find.widgetWithText(FilledButton, 'Đăng ký');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: find.widgetWithText(AppTextField, 'Email'),
          matching: find.text('Email này đã được sử dụng. Hãy đăng nhập.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('chữ ×2 trên màn 360dp không tràn', (tester) async {
      await _start(tester, textScale: 2);
      await openRegister(tester);
      expect(tester.takeException(), isNull);
      await _scrollToEnd(tester, _scrollOf(RegisterPage));
    });
  });

  group('Cá nhân', () {
    testWidgets('thẻ hồ sơ, 3 số liệu một hàng, không lặp khung thông tin', (
      tester,
    ) async {
      await _start(tester);
      await _openProfile(tester);

      expect(find.byType(ProfileCard), findsOneWidget);
      expect(find.text('Sửa hồ sơ'), findsOneWidget);
      final stats = tester.widget<ProfileStats>(find.byType(ProfileStats));
      expect(stats.items.map((e) => e.$2), [
        'Yêu thích',
        'Check-in',
        'Đánh giá',
      ]);
      expect(find.text('Họ và tên'), findsNothing);
      expect(find.text('Số điện thoại'), findsNothing);
      expect(find.text('Hoạt động của tôi'), findsOneWidget);
    });

    testWidgets('email dài xuống dòng ở @ và dấu chấm', (tester) async {
      expect(
        ProfileCard.breakableEmail('test.vietdi@example.com'),
        'test​.vietdi​@example​.com',
      );
    });

    testWidgets('Lịch sử check-in mở thẳng tab Lịch sử', (tester) async {
      await _start(tester);
      await _openProfile(tester);
      await tester.tap(find.text('Lịch sử check-in'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Lịch sử check-in'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('chữ ×2 trên màn 360dp không tràn', (tester) async {
      await _start(tester, textScale: 2);
      await _openProfile(tester);
      expect(tester.takeException(), isNull);
      await _scrollToEnd(tester, _scrollOf(ProfilePage));
    });
  });

  group('Sửa hồ sơ', () {
    Future<void> openEdit(WidgetTester tester) async {
      await _openProfile(tester);
      await tester.tap(find.text('Sửa hồ sơ'));
      await tester.pumpAndSettle();
    }

    testWidgets('không còn số liệu và mục Cài đặt ứng dụng', (tester) async {
      await _start(tester);
      await openEdit(tester);
      expect(find.byType(EditProfilePage), findsOneWidget);
      expect(find.text('Bình Luận'), findsNothing);
      expect(find.text('Cài đặt ứng dụng'), findsNothing);
      expect(find.widgetWithText(TextButton, 'Lưu'), findsOneWidget);
    });

    testWidgets('bỏ trống họ tên thì báo lỗi, không đóng màn', (tester) async {
      await _start(tester);
      await openEdit(tester);
      await tester.enterText(
        find.widgetWithText(AppTextField, 'Họ và tên'),
        '',
      );
      await tester.tap(find.widgetWithText(TextButton, 'Lưu'));
      await tester.pumpAndSettle();
      expect(find.text('Vui lòng nhập họ và tên'), findsOneWidget);
      expect(find.byType(EditProfilePage), findsOneWidget);
    });

    testWidgets('chữ ×2 trên màn 360dp không tràn', (tester) async {
      await _start(tester, textScale: 2);
      await openEdit(tester);
      expect(tester.takeException(), isNull);
      await _scrollToEnd(tester, _scrollOf(EditProfilePage));
    });
  });
}
