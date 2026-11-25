import 'package:do_an/main.dart';
import 'package:do_an/models/place.dart';
import 'package:do_an/services/link_launcher.dart';
import 'package:do_an/utils/external_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Place _place({
  String name = 'Quần thể danh thắng Tràng An',
  String location = 'Ninh Bình',
  double? lat,
  double? lng,
}) => Place(
  id: 'x',
  name: name,
  location: location,
  category: 'Văn hóa',
  rating: 0,
  reviewCount: 0,
  description: '',
  imageUrl: '',
  lat: lat,
  lng: lng,
);

void main() {
  group('ExternalLinks', () {
    test('tìm khách sạn theo tên địa danh và tỉnh/thành', () {
      final uri = ExternalLinks.hotelsNear(_place(lat: 20.25, lng: 105.9));
      expect(uri.scheme, 'https');
      expect(uri.host, 'www.google.com');
      expect(uri.path, '/maps/search/');
      expect(uri.queryParameters['api'], '1');
      expect(
        uri.queryParameters['query'],
        'khách sạn gần Quần thể danh thắng Tràng An, Ninh Bình',
      );
    });

    test('tìm nhà hàng theo tên địa danh', () {
      final uri = ExternalLinks.restaurantsNear(_place());
      expect(
        uri.queryParameters['query'],
        'nhà hàng gần Quần thể danh thắng Tràng An, Ninh Bình',
      );
    });

    test('Booking tìm theo tỉnh/thành, thiếu tỉnh thì dùng tên', () {
      expect(
        ExternalLinks.bookingSearch(_place()).toString(),
        'https://www.booking.com/searchresults.html?ss=Ninh+B%C3%ACnh',
      );
      expect(
        ExternalLinks.bookingSearch(_place(name: 'Côn Đảo', location: ''))
            .queryParameters['ss'],
        'Côn Đảo',
      );
    });

    test('mã hoá đúng chữ có dấu và ký tự đặc biệt', () {
      final place = _place(name: 'Phố cổ & Chợ đêm #1', location: 'Hà Nội');
      final uri = ExternalLinks.hotelsNear(place);
      expect(uri.query, isNot(contains('&C')));
      expect(uri.query, isNot(contains('#')));
      expect(uri.query, contains('Ph%E1%BB%91'));
      expect(
        Uri.parse(uri.toString()).queryParameters['query'],
        'khách sạn gần Phố cổ & Chợ đêm #1, Hà Nội',
      );
    });

    test('không lặp tỉnh/thành khi tên đã chứa nó', () {
      expect(
        ExternalLinks.placeQuery(_place(name: 'Đà Lạt', location: 'Lâm Đồng')),
        'Đà Lạt, Lâm Đồng',
      );
      expect(
        ExternalLinks.placeQuery(
          _place(name: 'Phố cổ Hội An', location: 'Hội An'),
        ),
        'Phố cổ Hội An',
      );
    });

    test('LinkLauncher trả false khi mở lỗi', () async {
      final launcher = LinkLauncher(launch: (_) async => throw Exception('x'));
      expect(await launcher.open(Uri.parse('https://example.com')), isFalse);
    });
  });

  group('Mục Lưu trú & ăn uống', () {
    Future<List<Uri>> openDetail(
      WidgetTester tester, {
      bool succeed = true,
    }) async {
      tester.view.physicalSize = const Size(1080, 2400);
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);

      final opened = <Uri>[];
      await tester.pumpWidget(
        MyApp(
          links: LinkLauncher(
            launch: (uri) async {
              opened.add(uri);
              return succeed;
            },
          ),
        ),
      );
      await tester.tap(find.text('Xem với tư cách khách'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'trang an');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quần thể danh thắng Tràng An').last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Đặt phòng trên Booking.com'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('khách bấm nút thì mở đúng link', (tester) async {
      final opened = await openDetail(tester);
      expect(find.text('Lưu trú & ăn uống'), findsOneWidget);

      await tester.tap(find.text('Khách sạn gần đây'));
      await tester.tap(find.text('Quán ăn gần đây'));
      await tester.tap(find.text('Đặt phòng trên Booking.com'));
      await tester.pump();

      expect(opened, hasLength(3));
      expect(
        opened[0].queryParameters['query'],
        'khách sạn gần Quần thể danh thắng Tràng An, Ninh Bình',
      );
      expect(
        opened[1].queryParameters['query'],
        'nhà hàng gần Quần thể danh thắng Tràng An, Ninh Bình',
      );
      expect(opened[2].host, 'www.booking.com');
      expect(
        opened[2].queryParameters['ss'],
        'Ninh Bình',
      );
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('mở lỗi thì báo SnackBar', (tester) async {
      await openDetail(tester, succeed: false);
      await tester.tap(find.text('Khách sạn gần đây'));
      await tester.pumpAndSettle();
      expect(
        find.text('Không mở được liên kết. Vui lòng thử lại.'),
        findsOneWidget,
      );
    });

    testWidgets('không tràn trên màn hẹp khi cỡ chữ lớn', (tester) async {
      await openDetail(tester);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Đặt phòng trên Booking.com'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.pumpAndSettle();

      expect(find.text('Lưu trú & ăn uống'), findsOneWidget);
      await tester.tap(find.text('Đặt phòng trên Booking.com'));
    });
  });
}
