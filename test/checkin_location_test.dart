import 'package:do_an/main.dart';
import 'package:do_an/models/place.dart';
import 'package:do_an/provider/checkin_provider.dart';
import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/screens/checkin_page.dart';
import 'package:do_an/screens/checkin_sheet.dart';
import 'package:do_an/services/geocoding_service.dart';
import 'package:do_an/widgets/error_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'support/fake_location.dart';

/// Đăng nhập tài khoản demo, mở màn Check-in và sheet của địa danh đầu tiên.
Future<Place> _openSheet(
  WidgetTester tester,
  FakeLocation location, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(1080, 2340);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MyApp(location: location));
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'demo@vietdi.vn');
  await tester.enterText(fields.at(1), '123456');
  await tester.tap(find.widgetWithText(FilledButton, 'Đăng nhập'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Check-in'));
  await tester.pumpAndSettle();
  if (textScale != 1) {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
  }
  final place = tester
      .element(find.byType(CheckInPage))
      .read<PlaceProvider>()
      .search()
      .first;
  final open = find.text('Xem và check-in').first;
  await tester.ensureVisible(open);
  await tester.pumpAndSettle();
  await tester.tap(open);
  await tester.pumpAndSettle();
  return place;
}

Future<void> _confirm(WidgetTester tester) async {
  final button = find.text('Xác nhận check-in');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

int _checkInCount(WidgetTester tester) => tester
    .element(find.byType(CheckInPage))
    .read<CheckInProvider>()
    .entries
    .length;

Finder _banner(String text) =>
    find.descendant(of: find.byType(ErrorBanner), matching: find.text(text));

void main() {
  testWidgets(
    'ở xa thì báo khoảng cách, không ghi; lại gần rồi thử lại thì được',
    (tester) async {
      final location = FakeLocation();
      final place = await _openSheet(tester, location);
      location.standNear(place, meters: 12300);
      await _confirm(tester);

      expect(
        _banner(
          'Bạn đang cách ${place.name} 12,3 km. Cần ở trong 500 m để check-in.',
        ),
        findsOneWidget,
      );
      expect(find.byType(CheckInSheet), findsOneWidget);
      expect(_checkInCount(tester), 0);

      location.standNear(place, meters: 120);
      await tester.tap(find.widgetWithText(OutlinedButton, 'Thử lại'));
      await tester.pumpAndSettle();
      expect(find.byType(CheckInSheet), findsNothing);
      expect(_checkInCount(tester), 1);
      expect(find.text('Đã check-in tại ${place.name}'), findsOneWidget);
    },
  );

  testWidgets('GPS tắt thì có nút mở trang bật định vị', (tester) async {
    final location = FakeLocation(
      const LocationResult(reason: LocationFailure.serviceDisabled),
    );
    await _openSheet(tester, location);
    await _confirm(tester);

    expect(_banner('GPS đang tắt. Bật định vị rồi thử lại.'), findsOneWidget);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Bật GPS'));
    await tester.pumpAndSettle();
    expect(location.locationSettingsOpened, 1);
    expect(_checkInCount(tester), 0);
  });

  testWidgets('quyền bị tắt hẳn thì mở Cài đặt của app', (tester) async {
    final location = FakeLocation(
      const LocationResult(reason: LocationFailure.deniedForever),
    );
    await _openSheet(tester, location);
    await _confirm(tester);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Mở Cài đặt'));
    await tester.pumpAndSettle();
    expect(location.appSettingsOpened, 1);
  });

  testWidgets('chưa cấp quyền thì bấm Cấp quyền để hỏi lại', (tester) async {
    final location = FakeLocation(
      const LocationResult(reason: LocationFailure.denied),
    );
    final place = await _openSheet(tester, location);
    await _confirm(tester);
    expect(location.calls, 1);
    expect(
      _banner('Cần quyền vị trí để xác nhận bạn đang ở địa danh.'),
      findsOneWidget,
    );

    location.standNear(place);
    await tester.tap(find.widgetWithText(OutlinedButton, 'Cấp quyền'));
    await tester.pumpAndSettle();
    expect(location.calls, 2);
    expect(_checkInCount(tester), 1);
  });

  testWidgets('lấy vị trí quá lâu thì báo và cho thử lại', (tester) async {
    final location = FakeLocation(
      const LocationResult(reason: LocationFailure.timeout),
    );
    await _openSheet(tester, location);
    await _confirm(tester);
    expect(
      _banner('Lấy vị trí quá lâu. Ra chỗ thoáng hơn rồi thử lại.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Thử lại'), findsOneWidget);
  });

  testWidgets('chữ ×2 trên màn 360dp: thông báo không tràn', (tester) async {
    final location = FakeLocation();
    final place = await _openSheet(tester, location, textScale: 2);
    location.standNear(place, meters: 12300);
    await _confirm(tester);
    expect(find.byType(ErrorBanner), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
