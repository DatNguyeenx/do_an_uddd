import 'dart:typed_data';

import 'package:do_an/models/account.dart';
import 'package:do_an/provider/account_provider.dart';
import 'package:do_an/provider/comment_provider.dart';
import 'package:do_an/provider/notification_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/post_provider.dart';
import 'package:do_an/provider/profile_provider.dart';
import 'package:do_an/screens/edit_profile_page.dart';
import 'package:do_an/services/image_upload_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

final _me = Account(
  id: 'u-test',
  name: 'Kiểm Thử',
  email: 'test.vietdi+11271000@example.com',
  password: '',
  phone: '0912 345 678',
  joinedAt: DateTime(2026, 11, 27),
);

/// Giống bản Firebase: không đổi được email; [fail] giả lập Firestore từ chối.
class _FirebaseLikeAccounts extends AccountProvider {
  _FirebaseLikeAccounts() : super(accounts: [_me]);

  bool fail = false;
  int saves = 0;

  @override
  bool get canChangeEmail => false;

  @override
  Future<bool> updateInfo(
    String id, {
    required String name,
    required String email,
    required String phone,
    String? avatarUrl,
  }) async {
    if (fail) {
      throw FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied');
    }
    saves++;
    return super.updateInfo(id,
        name: name, email: email, phone: phone, avatarUrl: avatarUrl);
  }
}

class _FakeUploader implements ImageUploader {
  @override
  Future<String> upload(Uint8List bytes,
          {required String fileName, String folder = ''}) async =>
      'https://res.cloudinary.com/demo/image/upload/$fileName';
}

Future<(_FirebaseLikeAccounts, ProfileProvider)> _pump(
  WidgetTester tester, {
  CommentProvider? comments,
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  final originalOnError = FlutterError.onError;
  FlutterError.onError = (details) {
    if (details.exception is NetworkImageLoadException) return;
    originalOnError?.call(details);
  };
  addTearDown(() => FlutterError.onError = originalOnError);

  final accounts = _FirebaseLikeAccounts();
  final profile = ProfileProvider()..loadAccount(_me);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider(
          create: (_) => ImageService(
            uploader: _FakeUploader(),
            pick: (_) async => PickedImage(Uint8List(4), 'me.jpg'),
          ),
        ),
        ChangeNotifierProvider<AccountProvider>.value(value: accounts),
        ChangeNotifierProvider.value(value: profile),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => PlaceProvider()),
        ChangeNotifierProvider(create: (_) => PostProvider()),
        ChangeNotifierProvider(create: (_) => comments ?? CommentProvider()),
      ],
      child: MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfilePage()),
                ),
                child: const Text('Mở'),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  return (accounts, profile);
}

Future<void> _save(WidgetTester tester) async {
  final button = find.text('Lưu Thay Đổi');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  test('tên tài khoản tự điền từ email bỏ ký tự không hợp lệ', () {
    expect(
      ProfileProvider.usernameFromEmail('test.vietdi+11271000@example.com'),
      'test.vietdi_11271000',
    );
    expect(ProfileProvider.usernameFromEmail('lan@vietdi.vn'), 'lan');
  });

  testWidgets('email có + và tên tài khoản có . vẫn lưu được', (tester) async {
    final (accounts, profile) = await _pump(tester);
    expect(find.text('@test.vietdi_11271000'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tên tài khoản (Username)'),
      'test.vietdi',
    );
    await _save(tester);

    expect(find.text('Định dạng email không hợp lệ'), findsNothing);
    expect(accounts.saves, 1);
    expect(profile.username, 'test.vietdi');
    expect(find.text('Lưu thông tin thành công!'), findsOneWidget);
  });

  testWidgets('lưu hỏng thì báo lỗi và giữ ảnh đại diện vừa chọn', (
    tester,
  ) async {
    final (accounts, profile) = await _pump(tester);
    accounts.fail = true;

    await tester.tap(find.byIcon(Icons.camera_alt).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ thư viện'));
    await tester.pumpAndSettle();
    await _save(tester);

    expect(
      find.text('Máy chủ từ chối thao tác này, thay đổi chưa được lưu.'),
      findsOneWidget,
    );
    expect(find.byType(EditProfilePage), findsOneWidget);
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar).first);
    expect(
      (avatar.backgroundImage! as NetworkImage).url,
      'https://res.cloudinary.com/demo/image/upload/me.jpg',
    );

    accounts.fail = false;
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await _save(tester);
    expect(profile.avatarUrl,
        'https://res.cloudinary.com/demo/image/upload/me.jpg');
  });

  testWidgets('ô Bình luận đếm theo tài khoản, không theo tên đang gõ', (
    tester,
  ) async {
    final comments = CommentProvider()
      ..setCurrentAuthor(_me.name, authorId: _me.id)
      ..addComment(postId: '1', content: 'Hay quá');
    await _pump(tester, comments: comments);

    String count() {
      final column = find
          .ancestor(of: find.text('Bình Luận'), matching: find.byType(Column))
          .first;
      return tester
          .widgetList<Text>(
              find.descendant(of: column, matching: find.byType(Text)))
          .first
          .data!;
    }

    expect(count(), '1');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Họ và tên'),
      'Minh Tuấn',
    );
    await tester.pump();
    expect(count(), '1', reason: 'Minh Tuấn là tác giả bình luận mẫu khác');
  });
}
