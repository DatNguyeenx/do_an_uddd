import 'dart:async';
import 'dart:typed_data';

import 'package:do_an/main.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/provider/profile_provider.dart';
import 'package:do_an/services/image_upload_service.dart';
import 'package:do_an/widgets/review_photos.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _FakeUploader implements ImageUploader {
  final calls = <String>[];
  Completer<void>? gate;
  bool fail = false;

  @override
  Future<String> upload(
    Uint8List bytes, {
    required String fileName,
    String folder = '',
  }) async {
    calls.add('$folder/$fileName');
    await gate?.future;
    if (fail) throw const ImageUploadException('Tải ảnh thất bại (500).');
    return 'https://res.cloudinary.com/demo/image/upload/$fileName';
  }
}

const _place = 'Quần thể danh thắng Tràng An';

Future<_FakeUploader> _openPlace(WidgetTester tester, {double textScale = 1}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final uploader = _FakeUploader();
  var n = 0;
  await tester.pumpWidget(MyApp(
    images: ImageService(
      uploader: uploader,
      pick: (_) async => PickedImage(Uint8List(4), 'anh${++n}.jpg'),
    ),
  ));
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'demo@vietdi.vn');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.widgetWithText(ElevatedButton, 'Đăng nhập').hitTestable().first,
      warnIfMissed: false);
  await tester.pumpAndSettle();

  await tester.enterText(find.byType(TextField).first, 'trang an');
  await tester.pumpAndSettle();
  await tester.tap(find.text(_place).last);
  await tester.pumpAndSettle();
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    await tester.pumpAndSettle();
  }
  return uploader;
}

Future<void> _addPhoto(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Thêm ảnh'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Chọn từ thư viện'));
  await tester.pumpAndSettle();
}

String _placeId(WidgetTester tester) => tester
    .element(find.byType(Scaffold).last)
    .read<PlaceProvider>()
    .places
    .firstWhere((p) => p.name == _place)
    .id;

void main() {
  testWidgets('gửi đánh giá kèm tối đa 3 ảnh, bỏ ảnh, rồi sửa thêm ảnh',
      (tester) async {
    final uploader = await _openPlace(tester);
    final placeId = _placeId(tester);

    await tester.scrollUntilVisible(find.text('Viết đánh giá'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viết đánh giá'));
    await tester.pumpAndSettle();
    expect(find.text('Ảnh (0/3)'), findsOneWidget);

    uploader.gate = Completer();
    await tester.tap(find.byTooltip('Thêm ảnh'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chọn từ thư viện'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Đang tải ảnh lên...'), findsNWidgets(2));
    final submit = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Đang tải ảnh lên...'),
    );
    expect(submit.onPressed, isNull);
    uploader.gate!.complete();
    uploader.gate = null;
    await tester.pumpAndSettle();

    await _addPhoto(tester);
    await _addPhoto(tester);
    expect(find.text('Ảnh (3/3)'), findsOneWidget);
    expect(find.byTooltip('Thêm ảnh'), findsNothing);
    expect(uploader.calls, ['reviews/anh1.jpg', 'reviews/anh2.jpg', 'reviews/anh3.jpg']);

    await tester.tap(find.byTooltip('Bỏ ảnh 2'));
    await tester.pumpAndSettle();
    expect(find.text('Ảnh (2/3)'), findsOneWidget);

    await tester.tap(find.byTooltip('5 sao'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nhận xét của bạn'),
      'Cảnh đẹp, đi thuyền rất thư giãn',
    );
    await tester.tap(find.text('Gửi đánh giá'));
    await tester.pumpAndSettle();

    final places = tester.element(find.byType(Scaffold).last).read<PlaceProvider>();
    final uid = tester.element(find.byType(Scaffold).last).read<ProfileProvider>().userId!;
    expect(places.reviewBy(placeId: placeId, authorId: uid)!.photos, [
      'https://res.cloudinary.com/demo/image/upload/anh1.jpg',
      'https://res.cloudinary.com/demo/image/upload/anh3.jpg',
    ]);
    expect(find.text('Ảnh du khách'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Sửa đánh giá'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sửa đánh giá'));
    await tester.pumpAndSettle();
    expect(find.text('Ảnh (2/3)'), findsOneWidget);
    await _addPhoto(tester);
    await tester.tap(find.byTooltip('Bỏ ảnh 1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Lưu thay đổi'));
    await tester.pumpAndSettle();

    expect(places.reviewBy(placeId: placeId, authorId: uid)!.photos, [
      'https://res.cloudinary.com/demo/image/upload/anh3.jpg',
      'https://res.cloudinary.com/demo/image/upload/anh4.jpg',
    ]);
  });

  testWidgets('tải ảnh lỗi thì báo và vẫn gửi được đánh giá không ảnh',
      (tester) async {
    (await _openPlace(tester)).fail = true;
    final placeId = _placeId(tester);

    await tester.scrollUntilVisible(find.text('Viết đánh giá'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viết đánh giá'));
    await tester.pumpAndSettle();
    await _addPhoto(tester);

    expect(find.textContaining('Tải ảnh thất bại (500).'), findsOneWidget);
    expect(find.text('Ảnh (0/3)'), findsOneWidget);

    await tester.tap(find.byTooltip('4 sao'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nhận xét của bạn'),
      'Không gửi được ảnh nhưng vẫn rất đẹp',
    );
    await tester.tap(find.text('Gửi đánh giá'));
    await tester.pumpAndSettle();

    expect(find.text('Cảm ơn bạn đã đánh giá!'), findsOneWidget);
    final context = tester.element(find.byType(Scaffold).last);
    final review = context.read<PlaceProvider>().reviewBy(
          placeId: placeId,
          authorId: context.read<ProfileProvider>().userId!,
        )!;
    expect(review.photos, isEmpty);
    expect(find.text('Ảnh du khách'), findsNothing);
  });

  testWidgets('mục Ảnh từ du khách bỏ qua đánh giá bị ẩn và mở trang xem ảnh',
      (tester) async {
    await _openPlace(tester);
    final placeId = _placeId(tester);
    final places = tester.element(find.byType(Scaffold).last).read<PlaceProvider>();
    expect(find.text('Ảnh du khách'), findsNothing);

    final hidden = places.addReview(
      placeId: placeId,
      author: 'Ẩn',
      authorId: 'u-an',
      stars: 1,
      content: 'Nội dung không phù hợp',
      photos: const ['https://x/an1.jpg', 'https://x/an2.jpg'],
    );
    places.addReview(
      placeId: placeId,
      author: 'Lan',
      authorId: 'u-lan',
      stars: 5,
      content: 'Đẹp như tranh vẽ',
      photos: const ['https://x/1.jpg', 'https://x/2.jpg', 'https://x/3.jpg'],
    );
    places.addReview(
      placeId: placeId,
      author: 'Bình',
      authorId: 'u-binh',
      stars: 4,
      content: 'Nên đi buổi sáng',
      photos: const ['https://x/4.jpg', 'https://x/5.jpg', 'https://x/6.jpg'],
    );
    places.setReviewHidden(hidden.id, true);
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Ảnh du khách'), 200);
    expect(find.text('Xem tất cả (6)'), findsOneWidget);
    expect(find.textContaining('+'), findsNothing);

    places.setReviewHidden(hidden.id, false);
    await tester.pumpAndSettle();
    expect(find.text('Xem tất cả (8)'), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    places.setReviewHidden(hidden.id, true);
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Ảnh du khách 2/6'));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewerPage), findsOneWidget);
    expect(find.text('2/6'), findsOneWidget);
    expect(tester.widget<Text>(find.text('2/6')).style?.color, Colors.white);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('3/6'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem tất cả (6)'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitorPhotosPage), findsOneWidget);
    expect(find.byType(PhotoThumbnail), findsNWidgets(6));
  });

  testWidgets('ảnh trong đánh giá mở được toàn màn hình, không tràn khi chữ to',
      (tester) async {
    await _openPlace(tester, textScale: 2);
    final placeId = _placeId(tester);
    tester.element(find.byType(Scaffold).last).read<PlaceProvider>().addReview(
          placeId: placeId,
          author: 'Lan',
          authorId: 'u-lan',
          stars: 5,
          content: 'Đẹp như tranh vẽ',
          photos: const ['https://x/1.jpg', 'https://x/2.jpg'],
        );
    await tester.pumpAndSettle();

    final strip = find.byType(ReviewPhotoStrip);
    await tester.scrollUntilVisible(strip, 200);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.descendant(of: strip, matching: find.byType(PhotoThumbnail)).at(1));
    await tester.pumpAndSettle();
    expect(find.text('2/2'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Viết đánh giá'), 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Viết đánh giá'));
    await tester.pumpAndSettle();
    await _addPhoto(tester);
    await _addPhoto(tester);
    expect(find.text('Ảnh (2/3)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
