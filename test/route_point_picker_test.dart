import 'dart:convert';

import 'package:do_an/provider/place_provider.dart';
import 'package:do_an/screens/route_point_picker.dart';
import 'package:do_an/services/geocoding_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:provider/provider.dart';

class _FakeGeocoding extends GeocodingService {
  final queries = <String>[];

  @override
  Future<List<RoutePoint>?> search(String query) async {
    queries.add(query);
    return const [
      RoutePoint(
        name: 'Hồ Hoàn Kiếm',
        detail: 'Hà Nội',
        point: LatLng(21.0287, 105.8524),
      ),
    ];
  }
}

class _FakeLocation extends LocationService {
  const _FakeLocation(this.result);

  final LocationResult result;

  @override
  Future<LocationResult> current() async => result;
}

Future<RoutePoint?> _open(
  WidgetTester tester, {
  GeocodingService? geocoding,
  LocationService location = const _FakeLocation(
    LocationResult(point: LatLng(10.8, 106.7)),
  ),
  required Future<void> Function() interact,
}) async {
  RoutePoint? picked;
  await tester.pumpWidget(
    ChangeNotifierProvider(
      create: (_) => PlaceProvider(),
      child: MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              picked = await Navigator.push<RoutePoint>(
                context,
                MaterialPageRoute(
                  builder: (_) => RoutePointPicker(
                    hint: 'Chọn điểm đến',
                    geocoding: geocoding ?? _FakeGeocoding(),
                    location: location,
                  ),
                ),
              );
            },
            child: const Text('mở'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('mở'));
  await tester.pumpAndSettle();
  await interact();
  await tester.pumpAndSettle();
  return picked;
}

void main() {
  test('Nominatim: URL giới hạn Việt Nam và đọc kết quả', () async {
    late http.Request sent;
    final service = GeocodingService(
      baseUrl: 'https://geo.test',
      client: MockClient((request) async {
        sent = request;
        return http.Response.bytes(
          utf8.encode(
            jsonEncode([
              {
                'lat': '10.7725',
                'lon': '106.698',
                'name': 'Chợ Bến Thành',
                'display_name': 'Chợ Bến Thành, Quận 1, Thành phố Hồ Chí Minh',
              },
              {'lat': 'x', 'lon': '1'},
            ]),
          ),
          200,
        );
      }),
    );

    final results = await service.search('chợ bến thành');

    expect(sent.url.path, '/search');
    expect(sent.url.queryParameters['countrycodes'], 'vn');
    expect(sent.url.queryParameters['accept-language'], 'vi');
    expect(sent.headers['User-Agent'], contains('VietDi'));
    expect(results, hasLength(1));
    expect(results!.first.name, 'Chợ Bến Thành');
    expect(results.first.detail, 'Quận 1, Thành phố Hồ Chí Minh');
    expect(results.first.point, const LatLng(10.7725, 106.698));
  });

  test('Nominatim lỗi trả về null', () async {
    final service = GeocodingService(
      client: MockClient((_) async => http.Response('', 503)),
    );
    expect(await service.search('abc'), isNull);
  });

  testWidgets('chọn địa danh trong app khi gõ tên', (tester) async {
    final geocoding = _FakeGeocoding();
    final picked = await _open(
      tester,
      geocoding: geocoding,
      interact: () async {
        await tester.enterText(find.byType(TextField), 'ha long');
        await tester.pump();
        await tester.tap(find.text('Vịnh Hạ Long'));
      },
    );
    expect(picked?.name, 'Vịnh Hạ Long');
    expect(geocoding.queries, isEmpty);
  });

  testWidgets('tìm địa chỉ khi bấm tìm kiếm', (tester) async {
    final geocoding = _FakeGeocoding();
    final picked = await _open(
      tester,
      geocoding: geocoding,
      interact: () async {
        await tester.enterText(find.byType(TextField), 'hồ gươm');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Hồ Hoàn Kiếm'));
      },
    );
    expect(geocoding.queries, ['hồ gươm']);
    expect(picked?.point, const LatLng(21.0287, 105.8524));
  });

  testWidgets('dùng vị trí hiện tại', (tester) async {
    final picked = await _open(
      tester,
      interact: () => tester.tap(find.text('Vị trí của bạn')),
    );
    expect(picked?.name, 'Vị trí của bạn');
    expect(picked?.point, const LatLng(10.8, 106.7));
  });

  testWidgets('báo lỗi khi không lấy được vị trí', (tester) async {
    final picked = await _open(
      tester,
      location: const _FakeLocation(
        LocationResult(error: 'Ứng dụng chưa được cấp quyền vị trí.'),
      ),
      interact: () => tester.tap(find.text('Vị trí của bạn')),
    );
    expect(picked, isNull);
    expect(find.text('Ứng dụng chưa được cấp quyền vị trí.'), findsOneWidget);
  });
}
