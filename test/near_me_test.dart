import 'package:do_an/main.dart';
import 'package:do_an/screens/explore/explore_header.dart';
import 'package:do_an/screens/places_pages.dart';
import 'package:do_an/services/geocoding_service.dart';
import 'package:do_an/widgets/place_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show LatLng;

class _FakeLocation extends LocationService {
  _FakeLocation(this.result);

  final LocationResult result;
  int calls = 0;
  int settingsOpened = 0;

  @override
  Future<LocationResult> current() async {
    calls++;
    return result;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

const _nearTrangAn = LatLng(20.2526, 105.94);

Future<void> _openExplore(WidgetTester tester, _FakeLocation location) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MyApp(location: location));
  await tester.tap(find.text('Xem với tư cách khách'));
  await tester.pumpAndSettle();
}

Finder get _chip => find.widgetWithText(QuickActionTile, 'Gần tôi');

bool _selected(WidgetTester tester) =>
    tester.widget<QuickActionTile>(_chip).selected;

List<String> _cardNames(WidgetTester tester) => tester
    .widgetList<PlaceCard>(find.byType(PlaceCard))
    .map((c) => c.place.name)
    .toList();

void main() {
  testWidgets('được cấp quyền: sắp gần đến xa, hiện km, kết hợp bộ lọc', (
    tester,
  ) async {
    final location = _FakeLocation(const LocationResult(point: _nearTrangAn));
    await _openExplore(tester, location);
    expect(location.calls, 0);
    expect(find.textContaining(' km'), findsNothing);

    await tester.tap(_chip);
    await tester.pumpAndSettle();

    expect(location.calls, 1);
    expect(_selected(tester), isTrue);
    expect(_cardNames(tester).first, 'Quần thể danh thắng Tràng An');
    expect(find.textContaining('2,6 km'), findsOneWidget);
    expect(find.text('90 địa danh'), findsOneWidget);

    await tester.tap(find.byTooltip('Lọc theo tỉnh/thành'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Tìm tỉnh/thành'),
      'ha noi',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hà Nội'));
    await tester.pumpAndSettle();
    final hanoi = _cardNames(tester);
    expect(_selected(tester), isTrue);
    expect(hanoi, isNotEmpty);
    expect(find.text('Quần thể danh thắng Tràng An'), findsNothing);

    await tester.tap(_chip);
    await tester.pumpAndSettle();
    expect(_selected(tester), isFalse);
    expect(find.textContaining(' km'), findsNothing);

    await tester.tap(find.text('Xóa bộ lọc'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'trang an');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Quần thể danh thắng Tràng An').last);
    await tester.pumpAndSettle();
    expect(find.text('Cách bạn 2,6 km'), findsOneWidget);
    expect(location.calls, 1);
  });

  testWidgets('bị từ chối: báo SnackBar, tắt chip, trang chi tiết không hiện', (
    tester,
  ) async {
    final location = _FakeLocation(
      const LocationResult(error: 'Ứng dụng chưa được cấp quyền vị trí.'),
    );
    await _openExplore(tester, location);
    final before = _cardNames(tester);

    await tester.tap(_chip);
    await tester.pumpAndSettle();

    expect(location.calls, 1);
    expect(_selected(tester), isFalse);
    expect(find.text('Ứng dụng chưa được cấp quyền vị trí.'), findsOneWidget);
    expect(find.text('Mở Cài đặt'), findsNothing);
    expect(_cardNames(tester), before);

    await tester.tap(find.byType(PlaceCard).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Cách bạn'), findsNothing);
    expect(location.calls, 1);
  });

  testWidgets('bị từ chối hẳn: có nút mở Cài đặt', (tester) async {
    final location = _FakeLocation(
      const LocationResult(
        error: 'Quyền vị trí đã bị tắt. Hãy bật lại trong Cài đặt.',
        deniedForever: true,
      ),
    );
    await _openExplore(tester, location);

    await tester.tap(_chip);
    await tester.pumpAndSettle();

    expect(_selected(tester), isFalse);
    expect(
      find.text('Quyền vị trí đã bị tắt. Hãy bật lại trong Cài đặt.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mở Cài đặt'));
    await tester.pumpAndSettle();
    expect(location.settingsOpened, 1);
  });

  testWidgets('không tràn khi cỡ chữ lớn', (tester) async {
    final location = _FakeLocation(const LocationResult(point: _nearTrangAn));
    await _openExplore(tester, location);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();

    final explore = find
        .descendant(
          of: find.byType(ExplorePage),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(_chip, 200, scrollable: explore);
    await tester.tap(_chip);
    await tester.pumpAndSettle();
    expect(_selected(tester), isTrue);
    await tester.scrollUntilVisible(
      find.textContaining('2,6 km'),
      200,
      scrollable: explore,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.textContaining('2,6 km'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.textContaining('2,6 km'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Quay lại'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Cách bạn 2,6 km'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(PlaceDetailPage),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('Cách bạn 2,6 km'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
