import 'dart:convert';
import 'dart:typed_data';

import 'package:do_an/main.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/services/image_upload_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

class _FakeUploader implements ImageUploader {
  final calls = <String>[];

  @override
  Future<String> upload(
    Uint8List bytes, {
    required String fileName,
    String folder = '',
  }) async {
    calls.add('$folder/$fileName');
    return 'https://res.cloudinary.com/demo/image/upload/$fileName';
  }
}

void main() {
  group('CloudinaryUploader', () {
    final bytes = Uint8List.fromList([1, 2, 3]);

    test('gửi preset, thư mục và trả link đã tối ưu', () async {
      late http.MultipartRequest sent;
      final client = MockClient.streaming((request, body) async {
        sent = request as http.MultipartRequest;
        return http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode({
            'secure_url':
                'https://res.cloudinary.com/cloud/image/upload/v1/viet_di/places/abc.jpg',
          }))),
          200,
        );
      });
      final uploader = CloudinaryUploader(
        client: client,
        cloudName: 'cloud',
        uploadPreset: 'preset',
      );

      final url = await uploader.upload(bytes, fileName: 'a.jpg', folder: 'places');

      expect(sent.url.path, '/v1_1/cloud/image/upload');
      expect(sent.fields['upload_preset'], 'preset');
      expect(sent.fields['folder'], 'viet_di/places');
      expect(sent.files.single.filename, 'a.jpg');
      expect(
        url,
        'https://res.cloudinary.com/cloud/image/upload/'
        'f_auto,q_auto,c_limit,w_1600/v1/viet_di/places/abc.jpg',
      );
    });

    test('báo lỗi tiếng Việt khi Cloudinary từ chối', () async {
      final client = MockClient(
        (_) async => http.Response(
          jsonEncode({
            'error': {'message': 'Upload preset not found'},
          }),
          400,
        ),
      );
      final uploader = CloudinaryUploader(
        client: client,
        cloudName: 'cloud',
        uploadPreset: 'sai',
      );
      expect(
        () => uploader.upload(bytes, fileName: 'a.jpg'),
        throwsA(
          isA<ImageUploadException>().having(
            (e) => e.message,
            'message',
            contains('Upload preset not found'),
          ),
        ),
      );
    });

    test('mất mạng hoặc chưa cấu hình thì báo lỗi rõ ràng', () async {
      final offline = CloudinaryUploader(
        client: MockClient((_) => throw http.ClientException('offline')),
        cloudName: 'cloud',
        uploadPreset: 'preset',
      );
      await expectLater(
        offline.upload(bytes, fileName: 'a.jpg'),
        throwsA(isA<ImageUploadException>()),
      );
      final missing = CloudinaryUploader(cloudName: '', uploadPreset: '');
      await expectLater(
        missing.upload(bytes, fileName: 'a.jpg'),
        throwsA(isA<ImageUploadException>()),
      );
    });

    test('không chèn biến đổi hai lần', () {
      const url = 'https://res.cloudinary.com/c/image/upload/f_auto,q_auto/v1/a.jpg';
      expect(CloudinaryUploader.optimizedUrl(url), url);
      expect(
        CloudinaryUploader.optimizedUrl('https://example.com/a.jpg'),
        'https://example.com/a.jpg',
      );
    });
  });

  testWidgets('admin chọn ảnh từ máy cho địa danh rồi lưu', (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final uploader = _FakeUploader();
    await tester.pumpWidget(MyApp(
      images: ImageService(
        uploader: uploader,
        pick: (source) async => PickedImage(Uint8List(4), 'halong.jpg'),
      ),
    ));
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'admin@vietdi.vn');
    await tester.enterText(fields.at(1), 'admin123');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menu quản trị'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(
      of: find.byType(Drawer),
      matching: find.text('Địa danh'),
    ));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Thao tác').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chỉnh sửa'));
    await tester.pumpAndSettle();

    final change = find.text('Đổi ảnh');
    await tester.ensureVisible(change);
    await tester.pumpAndSettle();
    await tester.tap(change);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ thư viện'));
    await tester.pumpAndSettle();

    expect(uploader.calls, ['places/halong.jpg']);
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Quản lý Địa danh'));
    expect(
      context.read<PlaceProvider>().byId('1')!.imageUrl,
      'https://res.cloudinary.com/demo/image/upload/halong.jpg',
    );
  });
}
