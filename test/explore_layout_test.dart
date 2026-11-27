import 'package:do_an/main.dart';
import 'package:do_an/models/place.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/screens/explore/explore_header.dart';
import 'package:do_an/screens/places_pages.dart';
import 'package:do_an/widgets/app_filter_chip.dart';
import 'package:do_an/widgets/featured_place_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

const _trangAn = 'Quần thể danh thắng Tràng An';

/// Màn 360dp; [textScale] 2 là cỡ chữ lớn nhất cần hỗ trợ.
Future<void> _start(
  WidgetTester tester, {
  bool login = true,
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  await tester.pumpWidget(const MyApp());
  if (login) {
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'demo@vietdi.vn');
    await tester.enterText(fields.at(1), '123456');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Đăng nhập'),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(ElevatedButton, 'Đăng nhập').hitTestable().first,
      warnIfMissed: false,
    );
  } else {
    await tester.ensureVisible(find.text('Xem với tư cách khách'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem với tư cách khách'));
  }
  await tester.pumpAndSettle();
  // Đặt cỡ chữ sau khi vào app: màn đăng nhập thuộc khu vực khác.
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    await tester.pumpAndSettle();
  }
}

Future<void> _openTrangAn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'trang an');
  await tester.pumpAndSettle();
  // Bấm vào gợi ý: màn 360dp thấp, thẻ trong danh sách có thể nằm dưới mép.
  await tester.tap(find.text(_trangAn).first);
  await tester.pumpAndSettle();
}

Finder _semantics(String label) => find.byWidgetPredicate(
  (w) => w is Semantics && w.properties.label == label,
);

Finder get _detailScroll => find
    .descendant(
      of: find.byType(PlaceDetailPage),
      matching: find.byType(Scrollable),
    )
    .first;

Finder get _exploreScroll => find
    .descendant(of: find.byType(ExplorePage), matching: find.byType(Scrollable))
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
  group('Khám phá', () {
    testWidgets('hàng 3 ô có nhãn, mục Nổi bật, chip không có Tỉnh/thành', (
      tester,
    ) async {
      await _start(tester, login: false);

      for (final label in ['Gần tôi', 'Bản đồ', 'Check-in']) {
        expect(find.widgetWithText(QuickActionTile, label), findsOneWidget);
      }
      expect(find.text('Hôm nay mình đi đâu?'), findsOneWidget);
      expect(find.text('Nổi bật'), findsOneWidget);
      expect(find.byType(FeaturedPlaceCard), findsWidgets);
      expect(find.text('Tỉnh/thành'), findsNothing);
      expect(find.widgetWithText(AppFilterChip, 'Tất cả'), findsOneWidget);
      expect(find.textContaining('demo'), findsNothing);
    });

    testWidgets('chọn tỉnh bằng nút lọc thì chip tỉnh đứng đầu, bấm x để bỏ', (
      tester,
    ) async {
      await _start(tester, login: false);
      await tester.tap(find.byTooltip('Lọc theo tỉnh/thành'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Tìm tỉnh/thành'),
        'ninh binh',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ninh Bình'));
      await tester.pumpAndSettle();

      final chips = tester
          .widgetList<AppFilterChip>(find.byType(AppFilterChip))
          .toList();
      expect(chips.first.label, 'Ninh Bình');
      expect(chips[1].label, 'Tất cả');
      expect(find.text('Nổi bật'), findsNothing);
      expect(find.text('4 địa danh'), findsOneWidget);

      await tester.tap(find.byTooltip('Bỏ lọc Ninh Bình'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppFilterChip, 'Ninh Bình'), findsNothing);
      expect(find.text('Nổi bật'), findsOneWidget);
    });

    testWidgets('gợi ý tìm kiếm có dấu, gõ không dấu vẫn ra gợi ý', (
      tester,
    ) async {
      await _start(tester, login: false);
      expect(find.text('Tìm địa danh, tỉnh thành…'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, 'trang an');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(ListTile),
          matching: find.text(_trangAn),
        ),
        findsOneWidget,
      );
    });

    testWidgets('chữ ×2 trên màn 360dp không tràn', (tester) async {
      await _start(tester, login: false, textScale: 2);
      expect(tester.takeException(), isNull);
      await _scrollToEnd(tester, _exploreScroll);
    });
  });

  group('Chi tiết địa danh', () {
    testWidgets('hai nút chính, danh sách lưu trú dọc, ghi nguồn ảnh', (
      tester,
    ) async {
      await _start(tester);
      final places = tester
          .element(find.byType(ExplorePage))
          .read<PlaceProvider>();
      final place = places.search(query: 'trang an').first;
      places.savePlace(
        place.copyWith(
          imageCredits: [
            ImageCredit(
              url: place.imageUrl,
              author: 'Nguyễn Văn A',
              license: 'CC BY-SA 4.0',
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
      await _openTrangAn(tester);

      expect(find.text('Ảnh: Nguyễn Văn A · CC BY-SA 4.0'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Chỉ đường'), findsOneWidget);
      expect(find.widgetWithText(FilledButton, 'Check-in'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Đặt phòng'),
        200,
        scrollable: _detailScroll,
      );
      for (final title in [
        'Khách sạn gần đây',
        'Quán ăn gần đây',
        'Đặt phòng',
      ]) {
        expect(find.widgetWithText(ListTile, title), findsOneWidget);
      }
    });

    testWidgets('đánh giá có điểm tổng và 5 thanh phân bố số sao', (
      tester,
    ) async {
      await _start(tester);
      final places = tester
          .element(find.byType(ExplorePage))
          .read<PlaceProvider>();
      final placeId = places.search(query: 'trang an').first.id;
      for (final (i, stars) in [5, 5, 4].indexed) {
        places.addReview(
          placeId: placeId,
          author: 'Khách $i',
          authorId: 'u$i',
          stars: stars,
          content: 'Cảnh đẹp, nên đi một lần',
        );
      }
      await _openTrangAn(tester);
      await tester.scrollUntilVisible(
        _semantics('5 sao: 2 đánh giá'),
        200,
        scrollable: _detailScroll,
      );
      expect(find.byType(LinearProgressIndicator), findsNWidgets(5));
      expect(_semantics('4 sao: 1 đánh giá'), findsOneWidget);
      expect(_semantics('1 sao: 0 đánh giá'), findsOneWidget);
    });

    testWidgets('đóng sheet đánh giá khi chưa gửi thì giữ bản nháp', (
      tester,
    ) async {
      await _start(tester);
      await _openTrangAn(tester);
      await tester.scrollUntilVisible(
        find.text('Viết đánh giá'),
        200,
        scrollable: _detailScroll,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Viết đánh giá'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('4 sao'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Nhận xét của bạn'),
        'Đang viết dở',
      );
      await tester.pump();

      await tester.tapAt(const Offset(180, 40));
      await tester.pumpAndSettle();
      expect(find.text('Gửi đánh giá'), findsNothing);

      await tester.tap(find.text('Viết đánh giá'));
      await tester.pumpAndSettle();
      expect(find.text('Đang viết dở'), findsOneWidget);
      expect(find.byIcon(Icons.star_rounded), findsWidgets);
    });

    testWidgets('chữ ×2 trên màn 360dp không tràn', (tester) async {
      await _start(tester, textScale: 2);
      await _openTrangAn(tester);
      expect(tester.takeException(), isNull);
      // Chữ to thì hai nút chính xếp chồng.
      final directions = tester.getRect(
        find.widgetWithText(FilledButton, 'Chỉ đường'),
      );
      final checkIn = tester.getRect(
        find.widgetWithText(FilledButton, 'Check-in'),
      );
      expect(checkIn.top, greaterThan(directions.bottom));
      await _scrollToEnd(tester, _detailScroll);
    });
  });
}
